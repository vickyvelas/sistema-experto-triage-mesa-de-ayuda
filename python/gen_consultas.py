"""Consultas de inferencia y de soporte del PG2 (Grupo 7). Genera 07_consultas.cypher
y deja el texto de cada consulta en consultas.json para el informe y las pruebas."""
import json, sys, os
from gen_cypher import MU  # reutiliza la expresion de pertenencia

OUT = sys.argv[1] if len(sys.argv) > 1 else 'scripts'
C = []

def add(cid, pregunta, tipo, cypher, explicacion):
    C.append(dict(id=cid, pregunta=pregunta, tipo=tipo, cypher=cypher.strip(), explicacion=explicacion))

add('Q1', '¿A qué equipo y nivel corresponde derivar cada ticket clasificado según su evidencia verificada, y le falta alguna evidencia?',
    'Inferencia crisp (RD-01, RD-04, RD-05, RD-07, RD-11, RD-12)', """
MATCH (t:Ticket {estado_clasificacion:'clasificada'})-[c:CLASIFICADO_EN]->(sc:Subcategoria)-[:PERTENECE_A]->(cat:Categoria)
MATCH (t)-[:EVALUA_HIPOTESIS {estado:'confirmada'}]->(h:Hipotesis)<-[:CONFIRMA]-(e:Evidencia {origen:'verificada'})-[:ES_UN]->(ce:ClaseEvidencia)
OPTIONAL MATCH (sc)-[:SE_RESUELVE_EN]->(n1:EquipoResolutor)
OPTIONAL MATCH (sc)-[:ES_ATENDIDA_POR]->(sol:EquipoResolutor)
OPTIONAL MATCH (ce)-[ind:INDICA]->(eq:EquipoResolutor)
WITH t, sc, cat, h, e, ce, n1, sol, ind, eq,
     [(t)-[:REGISTRA]->(:Evidencia {origen:'verificada'})<-[:PRODUJO]-(v:Verificacion) | toLower(v.nombre)] AS hechas
WITH t, sc, cat, h, e, ce, ind,
     CASE WHEN n1 IS NOT NULL THEN n1 WHEN sol IS NOT NULL AND t.tipo_pedido = 'solicitud' THEN sol ELSE eq END AS destino,
     CASE WHEN n1 IS NOT NULL THEN 'RD-01' WHEN sol IS NOT NULL AND t.tipo_pedido = 'solicitud' THEN 'RD-11' ELSE ind.regla END AS regla,
     hechas
WITH t, sc, cat, h, e, ce, destino, regla,
     [x IN coalesce(destino.evidencias_requeridas, []) WHERE NOT x IN hechas] AS faltantes
RETURN t.id AS ticket, cat.nombre + ' / ' + sc.nombre AS clasificacion, e.descripcion AS evidencia_verificada, ce.nombre AS clase,
       regla, destino.nombre AS equipo, destino.nivel AS nivel, faltantes,
       CASE WHEN destino.estado <> 'confirmado' THEN 'RD-12: ' + regla + ' suspendida, en revision del coordinador'
            WHEN size(faltantes) > 0 AND t.prioridad_final <> 'P1' THEN 'RD-07: vuelve al operador'
            WHEN destino.nivel = 'N1' THEN 'Queda en N1'
            ELSE 'Derivar a ' + destino.nivel + ', ' + destino.nombre END AS conclusion
ORDER BY ticket;
""", 'Recorre Ticket, hipótesis confirmada, evidencia verificada, clase de evidencia y equipo resolutor. Aplica las reglas determinísticas de derivación sin leer el resultado del motor: el destino lo elige la evidencia (R35 indica) salvo que la subcategoría se resuelva en N1 o sea una solicitud. Devuelve además las evidencias que pide el equipo y faltan (RD-07).')

mu = MU('e', 'x')
add('Q2', '¿Con qué grado pertenece cada dato observado del ticket a las etiquetas lingüísticas de los cuatro submódulos?',
    'Fuzificación (funciones gaussianas, con hombro y trapecios)', f"""
MATCH (t:Ticket {{id: $ticket}})-[val:VALOR_DE]->(v:VariableDifusa)-[:TIENE_ETIQUETA]->(e:EtiquetaDifusa)
MATCH (v)-[:DEFINIDA_EN]->(sm:Submodulo)
WITH sm, v, val, e, toFloat(val.valor) AS x
WITH sm, v, val, e, x, {mu} AS mu
RETURN sm.id AS submodulo, v.nombre AS variable, val.escenario AS escenario, x AS valor, e.nombre AS etiqueta, e.funcion AS funcion,
       CASE e.funcion WHEN 'trapecio' THEN '(' + toString(e.a) + '; ' + toString(e.b) + '; ' + toString(e.c) + '; ' + toString(e.d) + ')'
            ELSE 'c=' + toString(e.centro) + ', s=' + toString(e.sigma) END AS parametros,
       round(mu, 3) AS mu, e.estado AS estado
ORDER BY submodulo, variable, escenario, mu DESC;
""", 'Toma el valor observado (VALOR_DE) y lee los parámetros de cada etiqueta desde el grafo. La pertenencia se calcula en Cypher con exp() para la gaussiana, la variante con hombro para las etiquetas extremas y la fórmula por tramos para los trapecios del SM2. Ningún parámetro está escrito en la consulta.')

add('Q3', '¿Por qué el ticket T5 se deriva a Telecomunicaciones con prioridad P3 y qué aportó cada submódulo?',
    'Inferencia cruzada (SM1, SM2, SM3 y SM4)', """
MATCH (t:Ticket {id: $ticket})
// SM1: hipotesis evaluada con logica difusa y reglas que la sostienen
OPTIONAL MATCH (t)-[eh:EVALUA_HIPOTESIS {estado:'confirmada'}]->(h:Hipotesis)-[:DEFINE]->(sc:Subcategoria)
OPTIONAL MATCH (t)-[a1:ACTIVA]->(r1:ReglaDifusa)-[:PERTENECE_A]->(:BaseReglas {id: eh.base}) WHERE a1.grado >= 0.05
WITH t, eh, h, sc, collect(r1.id + '=' + toString(round(a1.grado, 3))) AS reglas_sm1
OPTIONAL MATCH (t)-[:CLASIFICADO_EN]->(scc:Subcategoria)
OPTIONAL MATCH (t)-[dc:DISPARO {submodulo:'SM1'}]->(rc:Regla)
WITH t, eh, h, sc, scc, reglas_sm1, collect(rc.id + ': ' + dc.efecto) AS crisp_sm1
WITH t, eh, h, sc, scc, CASE WHEN size(reglas_sm1) > 0 THEN reglas_sm1 ELSE crisp_sm1 END AS reglas_sm1,
     CASE WHEN h IS NOT NULL AND eh.plausibilidad IS NOT NULL THEN h.nombre + ' confirmada (plausibilidad ' + toString(round(eh.plausibilidad, 3)) + ', ' + eh.etiqueta + ') -> ' + sc.nombre
          WHEN scc IS NOT NULL THEN 'clasificado por reglas crisp en ' + scc.nombre
          ELSE 'clasificacion en curso (' + t.estado_clasificacion + ')' END AS aporte_sm1
// SM2: impacto y urgencia con sus reglas dominantes
OPTIONAL MATCH (t)-[ri0:RESULTADO {base:'BR-SM2-IMPACTO'}]->()
WITH t, aporte_sm1, reglas_sm1, ri0 ORDER BY ri0.escenario DESC
WITH t, aporte_sm1, reglas_sm1, head(collect(ri0)) AS ri
OPTIONAL MATCH (t)-[ru0:RESULTADO {base:'BR-SM2-URGENCIA'}]->()
WITH t, aporte_sm1, reglas_sm1, ri, ru0 ORDER BY ru0.escenario DESC
WITH t, aporte_sm1, reglas_sm1, ri, head(collect(ru0)) AS ru
OPTIONAL MATCH (t)-[a2:ACTIVA]->(r2:ReglaDifusa)-[:PERTENECE_A]->(b2:BaseReglas)-[:DEFINIDA_EN]->(:Submodulo {id:'SM2'}) WHERE a2.grado >= 0.3
WITH t, aporte_sm1, reglas_sm1, ri, ru, collect(DISTINCT r2.id + '=' + toString(round(a2.grado, 2))) AS reglas_sm2
// SM3: prioridad por escenario
OPTIONAL MATCH (t)-[ep:EVALUA_PRIORIDAD]->(p:Prioridad)
WITH t, aporte_sm1, reglas_sm1, ri, ru, reglas_sm2, collect(ep.escenario + ': base ' + ep.base + ' -> ' + ep.final + ' (grados ' + reduce(acc = '', g IN ep.grados | acc + CASE WHEN acc = '' THEN '' ELSE ', ' END + g) + ')') AS prioridad
// SM4: incidente masivo, accion de enrutamiento y equipo
OPTIONAL MATCH (t)-[:FORMA_PARTE_DE]->(im:IncidenteMasivo)<-[:FORMA_PARTE_DE]-(otro:Ticket)
WITH t, aporte_sm1, reglas_sm1, ri, ru, reglas_sm2, prioridad, im, count(DISTINCT otro) + CASE WHEN im IS NULL THEN 0 ELSE 1 END AS tickets_agrupados
OPTIONAL MATCH (t)-[:RECIBE]->(d:Derivacion)-[:ASIGNA]->(eq:EquipoResolutor)-[:PERTENECE_A]->(n:NivelSoporte)
OPTIONAL MATCH (d)-[:ADJUNTA]->(adj:Evidencia)
WITH t, aporte_sm1, reglas_sm1, ri, ru, reglas_sm2, prioridad, im, tickets_agrupados, d, eq, n, collect(adj.descripcion) AS adjuntos
UNWIND [
  {sm:'SM1', aporte: aporte_sm1, sostenido_por: reglas_sm1},
  {sm:'SM2', aporte: 'impacto ' + toString(round(ri.valor, 1)) + ' (' + ri.etiqueta + '), urgencia ' + toString(round(ru.valor, 1)) + ' (' + ru.etiqueta + ')', sostenido_por: reglas_sm2},
  {sm:'SM3', aporte: 'prioridad final ' + t.prioridad_final + ' (tiempo de referencia ' + t.tiempo_referencia + ', de prueba)', sostenido_por: prioridad},
  {sm:'SM4', aporte: CASE WHEN im IS NULL THEN '' ELSE 'incidente masivo de ' + toString(tickets_agrupados) + ' tickets; ' END + CASE WHEN d IS NULL THEN 'atencion: ' + t.estado_atencion ELSE d.regla + ': ' + n.codigo + ', ' + eq.nombre END, sostenido_por: adjuntos}
] AS fila
RETURN fila.sm AS submodulo, fila.aporte AS conclusion, fila.sostenido_por AS sostenido_por;
""", 'Atraviesa los cuatro submódulos en una sola consulta: la hipótesis confirmada por la lógica difusa del SM1, el impacto y la urgencia del SM2, la evaluación de la matriz del SM3 con sus grados y la agrupación y derivación del SM4. Devuelve una fila por submódulo con la conclusión y lo que la sostiene, que es exactamente la traza que necesita el LLM.')

add('Q3G', 'Vista gráfica del recorrido de T5 por los cuatro submódulos (para Neo4j Browser).', 'Inferencia cruzada (grafo)', """
MATCH p1 = (:Contacto)-[:SE_DIVIDE_EN]->(t:Ticket {id:'T5'})-[:PRESENTA]->(:Sintoma)-[:SUGIERE]->(h:Hipotesis {nombre:'Vinculo de la oficina degradado'})
MATCH p2 = (t)-[:REGISTRA]->(:Evidencia {id:'EV-T5-2'})-[:CONFIRMA]->(h)-[:DEFINE]->(:Subcategoria)-[:PERTENECE_A]->(:Categoria)
MATCH p3 = (t)-[:TIENE_PRIORIDAD]->(:Prioridad)
MATCH p4 = (t)-[:RECIBE]->(:Derivacion)-[:ASIGNA]->(:EquipoResolutor)-[:PERTENECE_A]->(:NivelSoporte)
MATCH p5 = (t)-[:FORMA_PARTE_DE]->(:IncidenteMasivo)
MATCH p6 = (t)-[:EVALUA_HIPOTESIS]->(h)<-[:EVALUA]-(:BaseReglas)<-[:PERTENECE_A]-(:ReglaDifusa {id:'RFC-01'})
MATCH p7 = (t)-[:AFECTA]->(:Servicio)
RETURN p1, p2, p3, p4, p5, p6, p7;
""", '')

add('Q4', '¿Qué evidencias sostienen la conclusión «Vínculo de la oficina degradado» en cada ticket, y con qué origen y efecto?',
    'Evidencias asociadas a una conclusión', """
MATCH (h:Hipotesis {nombre:'Vinculo de la oficina degradado'})<-[eh:EVALUA_HIPOTESIS]-(t:Ticket)
OPTIONAL MATCH (t)-[:REGISTRA]->(e:Evidencia)-[ef:CONFIRMA|FAVORECE|DESCARTA]->(h)
RETURN t.id AS ticket, eh.estado AS estado, round(eh.plausibilidad, 3) AS plausibilidad, eh.etiqueta AS etiqueta,
       e.descripcion AS evidencia, e.origen AS origen, type(ef) AS efecto, ef.regla AS regla
ORDER BY ticket, efecto;
""", 'Recupera, para una conclusión del SM1, las evidencias que la confirman, favorecen o descartan, con su origen. Muestra el criterio del experto (RC-17): la respuesta declarada solo favorece; la que confirma es el ping verificado.')

add('Q5', '¿Qué hipótesis sugiere el síntoma «Anda lento o no tiene conexión», qué pregunta las discrimina y qué verificación aporta el dato difuso?',
    'Conceptos relacionados (red semántica)', """
MATCH (s:Sintoma {nombre:'Anda lento o no tiene conexion'})-[sg:SUGIERE]->(h:Hipotesis)-[:DEFINE]->(sc:Subcategoria)-[:PERTENECE_A]->(cat:Categoria)
OPTIONAL MATCH (q:Pregunta)-[:DISCRIMINA]->(h)
OPTIONAL MATCH (b:BaseReglas)-[:EVALUA]->(h)
OPTIONAL MATCH (b)-[:ENTRADA]->(v:VariableDifusa)<-[:MIDE]-(vf:Verificacion)
RETURN h.nombre AS hipotesis, sg.regla AS regla, cat.nombre + ' / ' + sc.nombre AS clasificacion,
       collect(DISTINCT q.codigo) AS preguntas, b.id AS base_difusa, collect(DISTINCT vf.nombre + ' -> ' + v.nombre) AS verificacion_difusa
ORDER BY hipotesis;
""", 'Recorre la red semántica a nivel de conceptos: síntoma, hipótesis, subcategoría, categoría, pregunta que discrimina y la base de reglas difusas que la evalúa con la verificación que alimenta su variable.')

add('Q6', '¿Qué conclusiones del ticket se apoyan en reglas o parámetros todavía a validar con el experto?',
    'Trazabilidad del estado del conocimiento', """
MATCH (t:Ticket {id: $ticket})-[a:ACTIVA]->(r:ReglaDifusa)
WHERE a.grado >= 0.3
OPTIONAL MATCH (r)-[:TIENE_CLAUSULA]->(:Clausula)-[:USA]->(e:EtiquetaDifusa {estado:'a_validar'})
WITH t, r, a, collect(DISTINCT e.variable + '.' + e.nombre) AS etiquetas_a_validar
WHERE r.estado = 'a_validar' OR size(etiquetas_a_validar) > 0
RETURN DISTINCT t.id AS ticket, a.escenario AS escenario, r.id AS regla, r.estado AS estado_regla, round(a.grado, 2) AS grado, etiquetas_a_validar
ORDER BY escenario, grado DESC;
""", 'Cumple la indicación de la cátedra para el SM2: conservar la diferencia entre conocimiento relevado y propuesta del grupo. Lista, por ticket, las reglas con peso en la conclusión que son hipótesis del equipo o usan parámetros a validar.')

add('Q7', '¿Qué reglas crisp del PG1 quedaron reemplazadas o condicionadas por las reglas difusas de las PI3?',
    'Trazabilidad PG1 - PI3 - PG2', """
MATCH (rd:ReglaDifusa)-[:REEMPLAZA_CONDICION_DE]->(r:Regla)
MATCH (rd)-[:PERTENECE_A]->(b:BaseReglas)-[:DEFINIDA_EN]->(sm:Submodulo)
RETURN sm.id AS submodulo, r.id AS regla_pg1, r.estado AS estado, collect(rd.id + ' (' + rd.codigo_pi3 + ')') AS reglas_difusas
ORDER BY submodulo, regla_pg1;
""", 'Muestra la trazabilidad entre el PG1 y el PG2: cada regla difusa conserva el código que tenía en su PI3 y apunta a la regla crisp cuya condición reemplaza.')

add('Q8', '¿Qué información necesita el LLM para explicar la decisión sobre un ticket?', 'Contrato de salida para PI4', """
MATCH (t:Ticket {id: $ticket})-[:ES_REPORTADO_POR]->(u:Usuario)-[:OCUPA]->(pu:Puesto)
OPTIONAL MATCH (t)-[:AFECTA]->(sv:Servicio)
OPTIONAL MATCH (t)<-[:SE_DIVIDE_EN]-(ct:Contacto)
OPTIONAL MATCH (t)-[d:DISPARO]->(r:Regla)
WITH t, u, pu, sv, ct, d, r ORDER BY d.orden
WITH t, pu, sv, ct, collect({regla: r.id, submodulo: d.submodulo, escenario: d.escenario, efecto: d.efecto, estado: r.estado, fuente: r.fuente}) AS traza
OPTIONAL MATCH (t)-[a:ACTIVA]->(rd:ReglaDifusa) WHERE a.grado >= 0.05
WITH t, pu, sv, ct, traza, collect({regla: rd.id, grado: round(a.grado, 3), escenario: a.escenario, texto: rd.texto, estado: rd.estado}) AS difusas
OPTIONAL MATCH (t)-[res:RESULTADO]->(vo:VariableDifusa)
WITH t, pu, sv, ct, traza, difusas, collect({variable: vo.nombre, base: res.base, escenario: res.escenario, valor: round(res.valor, 3), etiqueta: res.etiqueta}) AS salidas
OPTIONAL MATCH (t)-[:RECIBE]->(acc:AccionEnrutamiento)
WITH t, pu, sv, ct, traza, difusas, salidas, collect(DISTINCT acc.regla + ': ' + acc.motivo) AS acciones
RETURN {
  ticket: t.id, relato: ct.relato, puesto: pu.nombre, servicio: sv.nombre,
  clasificacion: {estado: t.estado_clasificacion, categoria: t.categoria, subcategoria: t.subcategoria, alcance: t.alcance},
  evaluacion: {impacto: round(t.impacto, 1), urgencia: round(t.urgencia, 1), marca_supuesto: t.marca_supuesto},
  prioridad: {final: t.prioridad_final, base: t.prioridad_base, provisoria: t.prioridad_provisoria, marcas: t.marcas, tiempo_referencia: t.tiempo_referencia},
  atencion: {estado: t.estado_atencion, equipo: t.equipo_destino, acciones: acciones},
  salidas_difusas: salidas, reglas_difusas: difusas, traza: traza
} AS contexto_llm;
""", 'Arma en una sola salida (mapa JSON) todo lo que el LLM necesita para redactar la explicación sin agregar conclusiones propias: datos del caso, clasificación, evaluación, prioridad con sus marcas, acción de enrutamiento, salidas difusas y la traza ordenada con el estado de cada regla.')

add('Q9', '¿Cada slot del Ticket lo escribe un solo submódulo? (control de compatibilidad entre módulos)', 'Validación del esquema', """
MATCH (:Frame {nombre:'Ticket'})-[:TIENE_SLOT]->(s:Slot)
RETURN s.escrito_por AS submodulo, collect(s.nombre) AS slots, count(*) AS cantidad
ORDER BY submodulo;
""", 'Verifica la regla de diseño del PG1 que evita conflictos entre submódulos: la clasificación la escribe el SM1, la evaluación el SM2, la prioridad el SM3 y la atención el SM4.')

add('Q10', '¿Qué variables difusas tiene el sistema, con qué función y escala, y qué submódulo las usa?', 'Documentación del conocimiento difuso', """
MATCH (sm:Submodulo)<-[:DEFINIDA_EN]-(v:VariableDifusa)-[:TIENE_ETIQUETA]->(e:EtiquetaDifusa)
OPTIONAL MATCH (b:BaseReglas)-[:ENTRADA|SALIDA]->(v)
RETURN sm.id AS submodulo, v.nombre AS variable, v.rol AS rol, '[' + toString(v.universo_min) + ', ' + toString(v.universo_max) + ']' AS universo,
       collect(DISTINCT e.nombre) AS etiquetas, collect(DISTINCT e.funcion) AS funciones, collect(DISTINCT b.id) AS bases, v.calibracion AS calibracion
ORDER BY submodulo, rol, variable;
""", '')

with open(os.path.join(OUT, '07_consultas.cypher'), 'w', encoding='utf-8') as f:
    f.write("""// =====================================================================
// Grupo 7 - 5K9 | PG2: Base de conocimiento del triage de mesa de ayuda
// 07. Consultas de inferencia y de soporte (cada una responde una pregunta experta)
// Las consultas con $ticket se ejecutan en Neo4j Browser con, por ejemplo:  :param ticket => 'T5'
// =====================================================================
""")
    for c in C:
        f.write(f"\n// ---- {c['id']}. {c['pregunta']}\n// Tipo: {c['tipo']}\n{c['cypher']}\n")
json.dump(C, open('consultas.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('ok', len(C))
