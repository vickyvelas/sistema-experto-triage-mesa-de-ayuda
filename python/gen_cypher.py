"""Genera los scripts Cypher del PG2 (Grupo 7, 5K9) a partir de las definiciones."""
import json, os, sys
from difuso_def import VARIABLES, BASES, ACCIONES
from dominio_def import *
from reglas_def import REGLAS

OUT = sys.argv[1] if len(sys.argv) > 1 else 'scripts'
os.makedirs(OUT, exist_ok=True)


def q(s):
    if s is None:
        return 'null'
    if isinstance(s, bool):
        return 'true' if s else 'false'
    if isinstance(s, (int, float)):
        return repr(s)
    if isinstance(s, (list, tuple)):
        return '[' + ', '.join(q(x) for x in s) + ']'
    return "'" + str(s).replace('\\', '\\\\').replace("'", "\\'") + "'"


def MU(e, x):
    """Expresion Cypher de la pertenencia de x a la etiqueta e (gaussiana, hombros o trapecio)."""
    g = f"exp(-1.0 * ({x} - {e}.centro)^2 / (2.0 * {e}.sigma^2))"
    return (f"CASE {e}.funcion "
            f"WHEN 'trapecio' THEN CASE WHEN {x} < {e}.a OR {x} > {e}.d THEN 0.0 "
            f"WHEN {x} >= {e}.b AND {x} <= {e}.c THEN 1.0 "
            f"WHEN {x} < {e}.b THEN ({x} - {e}.a) / ({e}.b - {e}.a) "
            f"ELSE ({e}.d - {x}) / ({e}.d - {e}.c) END "
            f"WHEN 'hombro_izq' THEN CASE WHEN {x} <= {e}.centro THEN 1.0 ELSE {g} END "
            f"WHEN 'hombro_der' THEN CASE WHEN {x} >= {e}.centro THEN 1.0 ELSE {g} END "
            f"ELSE {g} END")


HDR = """// =====================================================================
// Grupo 7 - 5K9 | PG2: Base de conocimiento del triage de mesa de ayuda
// {titulo}
// Neo4j Community 5.26, sin APOC. Cada sentencia termina en punto y coma.
// =====================================================================
"""

files = {}

# ---------------------------------------------------------------------------
# 00 Limpieza y restricciones
# ---------------------------------------------------------------------------
s = [HDR.format(titulo='00. Limpieza inicial y restricciones'),
     'MATCH (n) DETACH DELETE n;\n']
uniq = [('Ticket', 'id'), ('Regla', 'id'), ('ReglaDifusa', 'id'), ('VariableDifusa', 'nombre'),
        ('BaseReglas', 'id'), ('Frame', 'nombre'), ('Submodulo', 'id'), ('Evidencia', 'id'),
        ('Subcategoria', 'nombre'), ('Categoria', 'nombre'), ('EquipoResolutor', 'nombre'), ('Prioridad', 'codigo'),
        ('Hipotesis', 'nombre'), ('Servicio', 'nombre'), ('Puesto', 'nombre'), ('Oficina', 'nombre'),
        ('Accion', 'nombre'), ('Usuario', 'id'), ('PC', 'numero'), ('Sintoma', 'nombre'), ('Verificacion', 'nombre')]
for lab, prop in uniq:
    s.append(f'CREATE CONSTRAINT {lab.lower()}_{prop} IF NOT EXISTS FOR (n:{lab}) REQUIRE n.{prop} IS UNIQUE;')
s.append('CREATE INDEX etiqueta_nombre IF NOT EXISTS FOR (e:EtiquetaDifusa) ON (e.variable, e.nombre);')
files['00_limpieza_restricciones.cypher'] = '\n'.join(s) + '\n'

# ---------------------------------------------------------------------------
# 01 Frames (matriz de traduccion) y submodulos
# ---------------------------------------------------------------------------
FRAMES = [
    ('Contacto', 'SM1', None, [('canal', 'Enum', 'llamada | mail', 'SM1'), ('relato', 'String', '', 'SM1'), ('fecha', 'DateTime', '', 'SM1')]),
    ('Ticket', 'SM1-SM4', None, [
        ('tipo_pedido', 'Enum', 'incidente | solicitud | consulta', 'SM1'), ('alcance', 'Enum', 'un usuario | una oficina | varias oficinas', 'SM1'),
        ('estado_clasificacion', 'Enum', 'en_curso | clasificada | incompleta', 'SM1'), ('usuarios_afectados', 'Integer', '0..60', 'SM1'),
        ('interrupcion', 'Float', '0..1', 'SM2'), ('impacto', 'Float', '0..100', 'SM2'), ('urgencia', 'Float', '0..100', 'SM2'),
        ('marca_supuesto', 'Boolean', '', 'SM2'), ('prioridad_base', 'Enum', 'P1..P4', 'SM3'), ('prioridad_final', 'Enum', 'P1..P4', 'SM3'),
        ('marcas', 'List<String>', 'atencion inmediata | frontera | provisional | conflicto | supuesto', 'SM3'),
        ('tiempo_en_N1', 'Integer', '0..60 min (demonio DM04)', 'SM4'), ('reasignaciones', 'Integer', '0..5', 'SM4'),
        ('estado_atencion', 'Enum', 'en N1 | derivado | escalado | en revision | vuelve al operador | agrupado', 'SM4')]),
    ('Incidente', 'SM1', 'Ticket', []), ('Solicitud', 'SM1', 'Ticket', []), ('Consulta', 'SM1', 'Ticket', []),
    ('Usuario', 'SM1', None, [('puesto', 'Ref Puesto', 'padron', 'padron'), ('puesto_declarado', 'String', '', 'SM1'), ('cargo', 'Ref Cargo', '0..1', 'padron')]),
    ('Puesto', 'SM2-SM3', None, [('tipo', 'Enum', 'clave | ventanilla | general', 'padron'), ('dependencia', 'Integer', '0..10', 'padron (RS-02)'), ('piso_prioridad', 'Enum', 'P1 | P2 | ninguno', 'SM3')]),
    ('PuestoClave', 'SM2-SM3', 'Puesto', []), ('Ventanilla', 'SM2-SM3', 'Puesto', []), ('PuestoGeneral', 'SM2-SM3', 'Puesto', []),
    ('Oficina', 'SM1', None, [('tipo', 'Enum', 'central | interior', 'carga'), ('puestos', 'Integer', '>0 (slot nuevo PI3 SM1)', 'carga'), ('subred', 'String', '', 'carga')]),
    ('Evidencia', 'SM1-SM4', None, [('origen', 'Enum', 'declarada | verificada', 'SM1'), ('resultado', 'String', '', 'SM1'), ('valor_num', 'Float', 'segun la variable (slot nuevo PI3 SM1)', 'SM1'), ('descripcion', 'String', '', 'SM1')]),
    ('EvidenciaDeRed', 'SM4', 'Evidencia', []), ('EvidenciaDeAplicacion', 'SM4', 'Evidencia', []), ('EvidenciaFisica', 'SM4', 'Evidencia', []), ('EvidenciaDeCuenta', 'SM4', 'Evidencia', []),
    ('Hipotesis', 'SM1', None, [('estado', 'Enum', 'abierta | confirmada | descartada (en EVALUA_HIPOTESIS)', 'SM1'), ('plausibilidad', 'Float', '0..1 (calculada, PI3 SM1)', 'SM1'), ('etiqueta', 'Enum', 'baja | media | alta', 'SM1')]),
    ('Servicio', 'SM2', None, [('criticidad', 'Integer', '0..10', 'carga'), ('es_critico', 'Boolean', 'criticidad >= 9', 'carga')]),
    ('Alternativa', 'SM2-SM3', None, [('valor', 'Float', '0..1 o null', 'SM2'), ('tipo', 'Enum', 'ninguna | con demora | respaldo configurado | desconocida', 'SM3 (RP-16)'), ('demora_min', 'Integer', '0..240 o null (desconocida)', 'SM3')]),
    ('CeldaMatriz', 'SM3', None, [('impacto', 'Enum', 'BAJO | MEDIO | ALTO | CRITICO', 'carga'), ('urgencia', 'Enum', 'BAJA | MEDIA | ALTA', 'carga')]),
    ('Prioridad', 'SM3-SM4', None, [('codigo', 'Enum', 'P1..P4', 'carga'), ('nivel', 'Integer', '1..4', 'carga'), ('tiempo_referencia', 'String', 'de prueba (RP-17)', 'carga')]),
    ('EquipoResolutor', 'SM4', None, [('nivel', 'Enum', 'N1 | N2 | N3', 'carga'), ('estado', 'Enum', 'confirmado | a_confirmar', 'carga'), ('evidencias_requeridas', 'List<String>', '', 'carga'), ('medio', 'String', '', 'carga')]),
    ('AccionEnrutamiento', 'SM4', None, [('regla', 'String', '', 'SM4'), ('motivo', 'String', '', 'SM4'), ('notifica_coordinador', 'Boolean', '', 'SM4')]),
    ('Derivacion', 'SM4', 'AccionEnrutamiento', []), ('Escalamiento', 'SM4', 'AccionEnrutamiento', []),
    ('IncidenteMasivo', 'SM4', None, [('sintoma', 'Ref Sintoma', '', 'SM4'), ('oficina', 'Ref Oficina', '', 'SM4'), ('tickets', 'List<Ref Ticket>', '', 'SM4')]),
    ('Regla', 'SM1-SM4', None, [('tipo', 'Enum', '', 'carga'), ('saliencia', 'Integer', '', 'carga'), ('estado', 'Enum', 'relevada | a_validar | reemplazada | suspendida | pendiente', 'carga'), ('fuente', 'String', '', 'carga')]),
    ('VariableDifusa', 'SM1-SM4', None, [('universo_min', 'Float', '', 'carga'), ('universo_max', 'Float', '', 'carga'), ('rol', 'Enum', 'entrada | salida', 'carga'), ('origen', 'String', 'slot que la alimenta', 'carga')]),
    ('EtiquetaDifusa', 'SM1-SM4', None, [('funcion', 'Enum', 'gauss | hombro_izq | hombro_der | trapecio', 'carga'), ('centro', 'Float', '', 'carga'), ('sigma', 'Float', '', 'carga'), ('a,b,c,d', 'Float', 'solo trapecio', 'carga'), ('estado', 'Enum', 'relevada | a_validar', 'carga')]),
    ('ReglaDifusa', 'SM1-SM4', None, [('implicacion', 'Enum', 'MIN', 'carga'), ('agregacion', 'Enum', 'MAX', 'carga'), ('estado', 'Enum', 'relevada | a_validar', 'carga')]),
]
s = [HDR.format(titulo='01. Submodulos y frames (matriz de traduccion del PG1 al grafo)')]
for sid, nom, resp in SUBMODULOS:
    s.append(f"MERGE (:Submodulo {{id:{q(sid)}, nombre:{q(nom)}, responsable:{q(resp)}}});")
for fname, sm, padre, slots in FRAMES:
    s.append(f"MERGE (f:Frame {{nombre:{q(fname)}}}) SET f.submodulo = {q(sm)}, f.label_neo4j = {q(':' + fname)};")
    for (sn, st, rg, quien) in slots:
        s.append(f"MATCH (f:Frame {{nombre:{q(fname)}}}) MERGE (f)-[:TIENE_SLOT]->(:Slot {{frame:{q(fname)}, nombre:{q(sn)}, tipo:{q(st)}, rango:{q(rg)}, escrito_por:{q(quien)}}});")
    if padre:
        s.append(f"MATCH (h:Frame {{nombre:{q(fname)}}}), (p:Frame {{nombre:{q(padre)}}}) MERGE (h)-[:ES_UN]->(p);")
files['01_frames_submodulos.cypher'] = '\n'.join(s) + '\n'

# ---------------------------------------------------------------------------
# 02 Conocimiento del dominio (red semantica a nivel de clases)
# ---------------------------------------------------------------------------
s = [HDR.format(titulo='02. Conocimiento del dominio: red semantica integrada (clases y conceptos)')]
for cod, nom, est in NIVELES:
    s.append(f"MERGE (:NivelSoporte {{codigo:{q(cod)}, nombre:{q(nom)}, estado:{q(est)}}});")
for nom, niv, est, medio, req in EQUIPOS:
    s.append(f"MATCH (n:NivelSoporte {{codigo:{q(niv)}}}) MERGE (e:EquipoResolutor {{nombre:{q(nom)}}}) SET e.nivel={q(niv)}, e.estado={q(est)}, e.medio={q(medio)}, e.evidencias_requeridas={q(req)} MERGE (e)-[:PERTENECE_A]->(n);")
s.append("MERGE (:Coordinador {nombre:'Coordinador de la mesa'});")
for cl, eq, regla, adj in CLASES_EVIDENCIA:
    s.append(f"MATCH (e:EquipoResolutor {{nombre:{q(eq)}}}) MERGE (c:ClaseEvidencia {{nombre:{q(cl)}}}) MERGE (c)-[:INDICA {{regla:{q(regla)}, adjuntar:{q(adj)}}}]->(e);")
for c in CATEGORIAS:
    s.append(f"MERGE (:Categoria {{nombre:{q(c)}}});")
for sc, cat, n1, eq in SUBCATEGORIAS:
    s.append(f"MATCH (c:Categoria {{nombre:{q(cat)}}}) MERGE (s:Subcategoria {{nombre:{q(sc)}}}) SET s.resuelve_en_n1={q(n1)} MERGE (s)-[:PERTENECE_A]->(c);")
    if n1:
        s.append(f"MATCH (s:Subcategoria {{nombre:{q(sc)}}}), (e:EquipoResolutor {{nombre:'Mesa de ayuda'}}) MERGE (s)-[:SE_RESUELVE_EN {{regla:'RD-01'}}]->(e);")
    if eq:
        s.append(f"MATCH (s:Subcategoria {{nombre:{q(sc)}}}), (e:EquipoResolutor {{nombre:{q(eq)}}}) MERGE (s)-[:ES_ATENDIDA_POR {{regla:'RD-11', solo:'solicitudes'}}]->(e);")
for h, sc in HIPOTESIS:
    s.append(f"MATCH (s:Subcategoria {{nombre:{q(sc)}}}) MERGE (h:Hipotesis {{nombre:{q(h)}}}) MERGE (h)-[:DEFINE {{regla:'RC-26'}}]->(s);")
for si, hs, regla in SINTOMAS:
    s.append(f"MERGE (:Sintoma {{nombre:{q(si)}}});")
    for h in hs:
        s.append(f"MATCH (si:Sintoma {{nombre:{q(si)}}}), (h:Hipotesis {{nombre:{q(h)}}}) MERGE (si)-[:SUGIERE {{regla:{q(regla)}}}]->(h);")
for v, clase, crit, var in VERIFICACIONES:
    s.append(f"MATCH (c:ClaseEvidencia {{nombre:{q(clase)}}}) MERGE (v:Verificacion {{nombre:{q(v)}}}) MERGE (v)-[:PRODUCE_CLASE]->(c);")
    for res, ef, h, regla in crit:
        s.append(f"MATCH (v:Verificacion {{nombre:{q(v)}}}), (h:Hipotesis {{nombre:{q(h)}}}) MERGE (v)-[:{ef}_SI {{resultado:{q(res)}, regla:{q(regla)}}}]->(h);")
s.append("MATCH (p:Sintoma {nombre:'No puede iniciar sesion'}) MERGE (pf:PatronFrecuente {nombre:'P-BLOQ', texto:'se me bloqueo la cuenta'}) MERGE (p)-[:COINCIDE_CON {regla:'RC-03'}]->(pf) WITH pf MATCH (h:Hipotesis {nombre:'Cuenta bloqueada'}) MERGE (pf)-[:PROPONE]->(h);")
s.append("MERGE (q1:Pregunta {codigo:'Q1', texto:'Son todos en la oficina o solo tu PC?'}) WITH q1 MATCH (h:Hipotesis) WHERE h.nombre IN ['Vinculo de la oficina degradado','Falla de red del puesto','Rendimiento del puesto'] MERGE (q1)-[:DISCRIMINA {regla:'RC-16', estado:'a_validar'}]->(h);")
for nom, crit, est in SERVICIOS:
    s.append(f"MERGE (s:Servicio {{nombre:{q(nom)}}}) SET s.criticidad={crit}, s.es_critico={q(crit >= 9)}, s.estado_valor={q(est)};")
lab = {'clave': 'PuestoClave', 'ventanilla': 'Ventanilla', 'general': 'PuestoGeneral'}
for nom, tipo, dep, piso in PUESTOS:
    s.append(f"MERGE (p:Puesto {{nombre:{q(nom)}}}) SET p:{lab[tipo]}, p.tipo={q(tipo)}, p.dependencia={dep}, p.piso_prioridad={q(piso)};")
s.append("MERGE (:Cargo {nombre:'Gerente'}); MERGE (:Cargo {nombre:'Presidente'});".replace('; ', ';\n'))
for nom, tipo, pu, sub in OFICINAS:
    s.append(f"MERGE (o:Oficina {{nombre:{q(nom)}}}) SET o.tipo={q(tipo)}, o.puestos={pu}, o.subred={q(sub)};")
for nom, fecha, mom, est in EVENTOS_CALENDARIO:
    s.append(f"MERGE (e:EventoCalendario {{nombre:{q(nom)}}}) SET e.fecha=date({q(fecha)}), e.momento={mom}, e.estado={q(est)};")
for cod, niv, tr in PRIORIDADES:
    s.append(f"MERGE (p:Prioridad {{codigo:{q(cod)}}}) SET p.nivel={niv}, p.tiempo_referencia={q(tr)}, p.estado_tiempo='a_validar (RP-17)';")
for (i, u), p in MATRIZ.items():
    s.append(f"MATCH (p:Prioridad {{codigo:{q(p)}}}) MERGE (c:CeldaMatriz {{impacto:{q(i)}, urgencia:{q(u)}}}) MERGE (c)-[:ASIGNA {{regla:'RP-M'}}]->(p);")
for m in MARCAS:
    s.append(f"MERGE (:Marca {{nombre:{q(m)}}});")
s.append("MERGE (:ContextoMesa {tipo:'Campana de concientizacion', vigente:false});")
# requisitos tecnicos (correcciones de la catedra)
REQ = [
    ('RT-01', 'El ping a la puerta de enlace se mide con unos 100 paquetes (ping -n 100) y se registra el porcentaje de perdida en Evidencia.valor_num. Con el ping por omision de 4 paquetes solo se observan 0, 25, 50, 75 o 100 %.', 'Correccion de la catedra a la PI3 de SM1', 'perdida_ping'),
    ('RT-02', 'Cada Oficina tiene cargado el slot puestos; sin ese dato no se calcula proporcion_afectados.', 'PI3 SM1 f.4', 'proporcion_afectados'),
    ('RT-03', 'Si el usuario no sabe cuanto demora la alternativa, Alternativa.demora_min queda en null (desconocida); no se reemplaza por 240.', 'Correccion de la catedra a la PI3 de SM3', 'demora_alt_min'),
    ('RT-04', 'El tiempo en N1 lo actualiza el demonio DM04 (if-modified) y se recalcula la urgencia de escalamiento.', 'PI3 SM4 f.6', 'tiempo_n1'),
]
for rid, txt, src, var in REQ:
    s.append(f"MERGE (r:RequisitoTecnico {{id:{q(rid)}}}) SET r.texto={q(txt)}, r.origen={q(src)};")
files['02_dominio.cypher'] = '\n'.join(s) + '\n'
REQUISITOS = REQ

# ---------------------------------------------------------------------------
# 03 Reglas crisp consolidadas
# ---------------------------------------------------------------------------
s = [HDR.format(titulo='03. Reglas consolidadas (PG1) con su estado al inicio del PG2')]
for rg in REGLAS:
    s.append(f"MATCH (sm:Submodulo {{id:{q(rg['submodulo'])}}}) MERGE (r:Regla {{id:{q(rg['id'])}}}) SET r.tipo={q(rg['tipo'])}, r.saliencia={q(rg['saliencia'])}, r.estado={q(rg['estado'])}, r.fuente={q(rg['fuente'])}, r.enunciado={q(rg['enunciado'])}, r.implementacion={q(rg['implementacion'])} MERGE (r)-[:DEFINIDA_EN]->(sm);")
s.append("MATCH (a:Regla {id:'RE-05'}), (b:Regla {id:'RC-25'}) MERGE (a)-[:AVISA_A {motivo:'reabrir alcance'}]->(b);")
s.append("MATCH (a:Regla {id:'RE-05'}), (b:Regla {id:'RP-15'}) MERGE (a)-[:AVISA_A {motivo:'la prioridad no cambia'}]->(b);")
files['03_reglas_crisp.cypher'] = '\n'.join(s) + '\n'

# ---------------------------------------------------------------------------
# 04 Conocimiento difuso
# ---------------------------------------------------------------------------
s = [HDR.format(titulo='04. Conocimiento difuso integrado de las cuatro PI3 (variables, etiquetas, reglas y acciones)')]
for v in VARIABLES:
    s.append(f"MATCH (sm:Submodulo {{id:{q(v['submodulo'])}}}) MERGE (v:VariableDifusa {{nombre:{q(v['nombre'])}}}) SET v.rol={q(v['rol'])}, v.universo_min={float(v['min'])}, v.universo_max={float(v['max'])}, v.unidad={q(v['unidad'])}, v.origen={q(v['origen'])}, v.fuente={q(v['fuente'])}, v.calibracion={q(v['calibracion'])}, v.puntos={v.get('puntos', 'null')} MERGE (v)-[:DEFINIDA_EN]->(sm);")
    for (en, f, p, est, just) in v['etiquetas']:
        params = f"e.a={p[0]}, e.b={p[1]}, e.c={p[2]}, e.d={p[3]}" if f == 'trapecio' else f"e.centro={float(p[0])}, e.sigma={float(p[1])}"
        s.append(f"MATCH (v:VariableDifusa {{nombre:{q(v['nombre'])}}}) MERGE (e:EtiquetaDifusa {{variable:{q(v['nombre'])}, nombre:{q(en)}}}) SET e.funcion={q(f)}, {params}, e.estado={q(est)}, e.justificacion={q(just)}, e.calibracion={q(v['calibracion'])} MERGE (v)-[:TIENE_ETIQUETA]->(e);")
for rid, txt, src, var in REQUISITOS:
    s.append(f"MATCH (r:RequisitoTecnico {{id:{q(rid)}}}), (v:VariableDifusa {{nombre:{q(var)}}}) MERGE (r)-[:CONDICIONA]->(v);")
s.append("MATCH (r:RequisitoTecnico {id:'RT-01'}), (v:Verificacion {nombre:'Ping a la puerta de enlace'}) MERGE (r)-[:APLICA_A]->(v);")
s.append("MATCH (v:Verificacion {nombre:'Ping a la puerta de enlace'}), (x:VariableDifusa {nombre:'perdida_ping'}) MERGE (v)-[:MIDE]->(x);")
s.append("MATCH (v:Verificacion {nombre:'Revision remota de la PC'}), (x:VariableDifusa {nombre:'dias_encendida'}) MERGE (v)-[:MIDE]->(x);")
# puntos de calibracion a contrastar (correccion a la PI3 de SM1)
for var, et, punto in [('perdida_ping', 'trafica', '2 %'), ('perdida_ping', 'constantes', '20 %'), ('dias_encendida', 'reciente', '1 dia'),
                       ('dias_encendida', 'prolongado', '5 dias'), ('proporcion_afectados', 'individual', '1 de 10'),
                       ('proporcion_afectados', 'parcial', '2 de 10'), ('proporcion_afectados', 'oficina', '3 de 10')]:
    s.append(f"MATCH (e:EtiquetaDifusa {{variable:{q(var)}, nombre:{q(et)}}}) SET e.punto_a_contrastar={q(punto)}, e.validacion_pendiente='contrastar con un segundo operador de la mesa';")
for b in BASES:
    s.append(f"MATCH (sm:Submodulo {{id:{q(b['submodulo'])}}}), (vo:VariableDifusa {{nombre:{q(b['salida'])}}}) MERGE (b:BaseReglas {{id:{q(b['id'])}}}) SET b.descripcion={q(b['descripcion'])}, b.metodo='Mamdani', b.and_='MIN', b.or_='MAX', b.not_='1 - mu', b.implicacion='MIN', b.agregacion='MAX', b.desborrosificacion='centroide' MERGE (b)-[:DEFINIDA_EN]->(sm) MERGE (b)-[:SALIDA]->(vo);")
    entradas = sorted({lit[0] for r in b['reglas'] for cl in r['clausulas'] for lit in cl})
    for iv in entradas:
        s.append(f"MATCH (b:BaseReglas {{id:{q(b['id'])}}}), (v:VariableDifusa {{nombre:{q(iv)}}}) MERGE (b)-[:ENTRADA]->(v);")
    if b['hipotesis']:
        s.append(f"MATCH (b:BaseReglas {{id:{q(b['id'])}}}), (h:Hipotesis {{nombre:{q(b['hipotesis'])}}}) MERGE (b)-[:EVALUA]->(h);")
    for r in b['reglas']:
        s.append(f"MATCH (b:BaseReglas {{id:{q(b['id'])}}}), (o:EtiquetaDifusa {{variable:{q(b['salida'])}, nombre:{q(r['concluye'])}}}) MERGE (r:ReglaDifusa {{id:{q(r['id'])}}}) SET r.texto={q(r['texto'])}, r.codigo_pi3={q(r['pi3'])}, r.estado={q(r['estado'])}, r.fuente={q(r['fuente'])}, r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);")
        for i, cl in enumerate(r['clausulas'], 1):
            for (v, e, neg) in cl:
                s.append(f"MATCH (r:ReglaDifusa {{id:{q(r['id'])}}}), (e:EtiquetaDifusa {{variable:{q(v)}, nombre:{q(e)}}}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {{id:{q(r['id'] + '-C' + str(i))}, operador:'MIN'}}) MERGE (c)-[:USA {{negada:{q(neg)}}}]->(e);")
        for rc in r['reemplaza']:
            s.append(f"MATCH (a:ReglaDifusa {{id:{q(r['id'])}}}), (b:Regla {{id:{q(rc)}}}) MERGE (a)-[:REEMPLAZA_CONDICION_DE]->(b);")
for a in ACCIONES:
    s.append(f"MATCH (r:Regla {{id:{q(a['regla'])}}}), (v:VariableDifusa {{nombre:{q(a['variable'])}}}) MERGE (ac:Accion {{nombre:{q(a['nombre'])}}}) SET ac.alpha={a['alpha']}, ac.texto={q(a['texto'])}, ac.sobre={q(a.get('etiqueta', 'salida normalizada'))}, ac.estado='a_validar' MERGE (ac)-[:EJECUTADA_POR]->(r) MERGE (ac)-[:REQUIERE_GRADO]->(v);")
files['04_conocimiento_difuso.cypher'] = '\n'.join(s) + '\n'

# ---------------------------------------------------------------------------
# 05 Casos de prueba (instancias)
# ---------------------------------------------------------------------------
s = [HDR.format(titulo='05. Instancias: contactos, tickets y evidencias de los casos de inferencia y de prueba')]
for i, c in enumerate(CASOS):
    uid = 'U-' + c['id']
    s.append(f"// ---- {c['id']}: {c['caso']}")
    s.append(f"MERGE (u:Usuario {{id:{q(uid)}}}) SET u.puesto_declarado={q(c['puesto_declarado'])} WITH u MATCH (p:Puesto {{nombre:{q(c['puesto'])}}}) MERGE (u)-[:OCUPA {{fuente:'padron'}}]->(p);")
    if c['cargo']:
        s.append(f"MATCH (u:Usuario {{id:{q(uid)}}}), (cg:Cargo {{nombre:{q(c['cargo'])}}}) MERGE (u)-[:TIENE_CARGO {{fuente:'padron'}}]->(cg);")
    lab = {'incidente': 'Incidente', 'solicitud': 'Solicitud', 'consulta': 'Consulta'}[c['tipo_pedido']]
    s.append(f"MATCH (u:Usuario {{id:{q(uid)}}}) MERGE (ct:Contacto {{id:{q('C-' + c['id'])}}}) SET ct.canal={q(c['canal'])}, ct.relato={q(c['relato'])}, ct.fecha=datetime({q(c['fecha'])}) MERGE (u)-[:REALIZA]->(ct) "
             f"MERGE (t:Ticket {{id:{q(c['id'])}}}) SET t:{lab}, t.caso={q(c['caso'])}, t.tipo_pedido={q(c['tipo_pedido'])}, t.fecha=datetime({q(c['fecha'])}), t.alcance='un usuario', t.estado_clasificacion='en_curso', "
             f"t.usuarios_afectados={c['usuarios_afectados']}, t.interrupcion={c['interrupcion']}, t.tiempo_en_N1={c['tiempo_en_N1']}, t.reasignaciones={c['reasignaciones']}, t.estado_atencion='en N1' "
             f"MERGE (ct)-[:SE_DIVIDE_EN {{regla:'RC-19'}}]->(t) MERGE (t)-[:ES_REPORTADO_POR]->(u);")
    s.append(f"MATCH (t:Ticket {{id:{q(c['id'])}}}), (si:Sintoma {{nombre:{q(c['sintoma'])}}}) MERGE (t)-[:PRESENTA]->(si);")
    if c['servicio']:
        s.append(f"MATCH (t:Ticket {{id:{q(c['id'])}}}), (sv:Servicio {{nombre:{q(c['servicio'])}}}) MERGE (t)-[:AFECTA]->(sv);")
    if c['pc']:
        s.append(f"MATCH (t:Ticket {{id:{q(c['id'])}}}), (o:Oficina {{nombre:{q(c['oficina'])}}}) MERGE (pc:PC {{numero:{q(c['pc'])}}}) MERGE (pc)-[:UBICADA_EN]->(o) MERGE (t)-[:REFIERE_A]->(pc);")
    val, dem = c['alternativa']
    estado = 'conocida' if val is not None else 'desconocida'
    tipo = None if val is None else ('ninguna' if val <= 0.3 else ('respaldo configurado' if val >= 0.9 else 'con demora'))
    s.append(f"MATCH (t:Ticket {{id:{q(c['id'])}}}) MERGE (a:Alternativa {{id:{q('ALT-' + c['id'])}}}) SET a.valor={q(val)}, a.demora_min={q(dem)}, a.estado={q(estado)}, a.tipo={q(tipo if tipo else 'desconocida')} MERGE (t)-[:DISPONE_DE]->(a);")
    if c['vencimiento']:
        m, ver = c['vencimiento']
        s.append(f"MATCH (t:Ticket {{id:{q(c['id'])}}}) MERGE (v:Vencimiento {{id:{q('VTO-' + c['id'])}}}) SET v.minutos_restantes={m}, v.verificado={q(ver)} MERGE (t)-[:TIENE_VENCIMIENTO]->(v);")
    for (eid, verif, origen, res, vn, desc) in c['evidencias']:
        s.append(f"MATCH (t:Ticket {{id:{q(c['id'])}}}) MERGE (e:Evidencia {{id:{q(eid)}}}) SET e.origen={q(origen)}, e.resultado={q(res)}, e.valor_num={q(vn)}, e.descripcion={q(desc)} MERGE (t)-[:REGISTRA]->(e);")
        if verif:
            s.append(f"MATCH (e:Evidencia {{id:{q(eid)}}}), (v:Verificacion {{nombre:{q(verif)}}})-[:PRODUCE_CLASE]->(c:ClaseEvidencia) MERGE (v)-[:PRODUJO]->(e) MERGE (e)-[:ES_UN]->(c);")
files['05_casos.cypher'] = '\n'.join(s) + '\n'

# ---------------------------------------------------------------------------
# 06 Motor de inferencia (pasos encadenados, todo en Cypher)
# ---------------------------------------------------------------------------
M = [HDR.format(titulo='06. Motor de inferencia: entradas, Mamdani generico y reglas de los cuatro submodulos')]
M.append("""// ---- Paso 0. Limpiar resultados de una corrida anterior (el conocimiento no se toca)
MATCH (:Ticket)-[x:VALOR_DE|ACTIVA|RESULTADO|EVALUA_HIPOTESIS|EVALUA_PRIORIDAD|TIENE_PRIORIDAD|DISPARO|CLASIFICADO_EN|OCURRE_EN|HABILITA]->() DELETE x;
MATCH (n) WHERE n:IncidenteMasivo OR n:Derivacion OR n:Escalamiento DETACH DELETE n;
MATCH (e:Evidencia)-[x:CONFIRMA|DESCARTA|FAVORECE]->() DELETE x;
MATCH (t:Ticket) SET t.alcance='un usuario', t.estado_clasificacion='en_curso', t.estado_atencion='en N1', t.marcas=[], t.impacto=null, t.urgencia=null, t.prioridad_base=null, t.prioridad_final=null, t.prioridad_provisoria=null;
""")
M.append("""// ---- Paso 1. RS-04: fecha del ticket contra el calendario operativo (SM2)
MATCH (t:Ticket), (ev:EventoCalendario) WHERE date(t.fecha) = ev.fecha
MERGE (t)-[o:OCURRE_EN]->(ev) SET o.regla = 'RS-04';
MATCH (t:Ticket)-[:OCURRE_EN]->(:EventoCalendario) MATCH (r:Regla {id:'RS-04'}) MERGE (t)-[d:DISPARO {regla:'RS-04', escenario:'base'}]->(r) SET d.submodulo='SM2', d.efecto='momento operativo critico', d.orden=1;
""")
# entradas
M.append("""// ---- Paso 1b. Entradas: el dato observado de cada variable difusa queda en (t)-[:VALOR_DE]->(variable)
// Evidencias verificadas que miden una variable (RC-17: lo declarado no alimenta la inferencia)
MATCH (t:Ticket)-[:REGISTRA]->(e:Evidencia {origen:'verificada'})<-[:PRODUJO]-(:Verificacion)-[:MIDE]->(v:VariableDifusa)
WHERE e.valor_num IS NOT NULL
MERGE (t)-[x:VALOR_DE {escenario:'base'}]->(v) SET x.valor = toFloat(e.valor_num), x.origen = 'Evidencia ' + e.id;
// Reportes similares: mismo sintoma en una ventana de 60 minutos (SM4) y, dentro de la misma oficina, proporcion (SM1)
MATCH (t:Ticket)-[:PRESENTA]->(si:Sintoma)
MATCH (o:Ticket)-[:PRESENTA]->(si)
WHERE abs(duration.inSeconds(t.fecha, o.fecha).seconds) <= 3600
WITH t, count(DISTINCT o) AS similares
MATCH (v:VariableDifusa {nombre:'reportes_similares'})
MERGE (t)-[x:VALOR_DE {escenario:'base'}]->(v) SET x.valor = toFloat(CASE WHEN similares > 10 THEN 10 ELSE similares END), x.origen = 'consulta de reportes similares';
MATCH (t:Ticket)-[:REFIERE_A]->(:PC)-[:UBICADA_EN]->(of:Oficina), (t)-[:PRESENTA]->(si:Sintoma)
MATCH (o:Ticket)-[:PRESENTA]->(si), (o)-[:REFIERE_A]->(:PC)-[:UBICADA_EN]->(of)
WHERE abs(duration.inSeconds(t.fecha, o.fecha).seconds) <= 3600
WITH t, of, count(DISTINCT o) AS en_oficina
MATCH (v:VariableDifusa {nombre:'proporcion_afectados'})
MERGE (t)-[x:VALOR_DE {escenario:'base'}]->(v) SET x.valor = toFloat(en_oficina) / of.puestos, x.origen = toString(en_oficina) + ' reportes / ' + toString(of.puestos) + ' puestos de ' + of.nombre;
// SM2 (solo incidentes; RS-05: si falta un dato la base no se evalua)
MATCH (t:Incidente) MATCH (v:VariableDifusa {nombre:'usuarios_afectados'})
MERGE (t)-[x:VALOR_DE {escenario:'base'}]->(v) SET x.valor = toFloat(CASE WHEN t.usuarios_afectados > 60 THEN 60 ELSE t.usuarios_afectados END), x.origen='Ticket.usuarios_afectados';
MATCH (t:Incidente)-[:AFECTA]->(s:Servicio) MATCH (v:VariableDifusa {nombre:'criticidad_servicio'})
MERGE (t)-[x:VALOR_DE {escenario:'base'}]->(v) SET x.valor = toFloat(s.criticidad), x.origen='Servicio ' + s.nombre;
MATCH (t:Incidente) MATCH (v:VariableDifusa {nombre:'interrupcion'})
MERGE (t)-[x:VALOR_DE {escenario:'base'}]->(v) SET x.valor = toFloat(t.interrupcion), x.origen='Ticket.interrupcion';
MATCH (t:Incidente)-[:ES_REPORTADO_POR]->(:Usuario)-[:OCUPA]->(p:Puesto) MATCH (v:VariableDifusa {nombre:'dependencia_puesto'})
MERGE (t)-[x:VALOR_DE {escenario:'base'}]->(v) SET x.valor = toFloat(p.dependencia), x.origen='padron: ' + p.nombre;
MATCH (t:Incidente) OPTIONAL MATCH (t)-[:OCURRE_EN]->(ev:EventoCalendario) MATCH (v:VariableDifusa {nombre:'momento_operativo'})
MERGE (t)-[x:VALOR_DE {escenario:'base'}]->(v) SET x.valor = toFloat(coalesce(ev.momento, 1)), x.origen = coalesce('calendario: ' + ev.nombre, 'dia normal (RS-04)');
// Alternativa: conocida -> un valor; desconocida -> dos escenarios con los extremos (RS-01), nunca un valor inventado
MATCH (t:Incidente)-[:DISPONE_DE]->(a:Alternativa {estado:'conocida'}) MATCH (v:VariableDifusa {nombre:'alternativa'})
MERGE (t)-[x:VALOR_DE {escenario:'base'}]->(v) SET x.valor = toFloat(a.valor), x.origen='Alternativa (' + a.tipo + ')';
MATCH (t:Incidente)-[:DISPONE_DE]->(a:Alternativa {estado:'desconocida'}) MATCH (v:VariableDifusa {nombre:'alternativa'})
UNWIND [['peor', 0.1], ['mejor', 0.9]] AS ex
MERGE (t)-[x:VALOR_DE {escenario: ex[0]}]->(v) SET x.valor = ex[1], x.origen = 'RS-01: extremo ' + ex[0] + ' (dato desconocido)';
// SM3: vencimiento verificado (RP-14) y demora de la alternativa
MATCH (t:Ticket)-[:TIENE_VENCIMIENTO]->(vt:Vencimiento {verificado:true}) MATCH (v:VariableDifusa {nombre:'vencimiento_min'})
MERGE (t)-[x:VALOR_DE {escenario:'base'}]->(v) SET x.valor = toFloat(CASE WHEN vt.minutos_restantes > 480 THEN 480 ELSE vt.minutos_restantes END), x.origen='Vencimiento verificado';
MATCH (t:Ticket)-[:DISPONE_DE]->(a:Alternativa) WHERE a.demora_min IS NOT NULL MATCH (v:VariableDifusa {nombre:'demora_alt_min'})
MERGE (t)-[x:VALOR_DE {escenario:'base'}]->(v) SET x.valor = toFloat(CASE WHEN a.demora_min > 240 THEN 240 ELSE a.demora_min END), x.origen='Alternativa.demora_min';
MATCH (t:Ticket)-[:DISPONE_DE]->(a:Alternativa) WHERE a.demora_min IS NULL AND (t)-[:TIENE_VENCIMIENTO]->()
MATCH (v:VariableDifusa {nombre:'demora_alt_min'})
UNWIND [['peor', 240.0], ['mejor', 0.0]] AS ex
MERGE (t)-[x:VALOR_DE {escenario: ex[0]}]->(v) SET x.valor = ex[1], x.origen = 'RP-18: extremo ' + ex[0] + ' (demora desconocida)';
// SM4: tiempo en N1
MATCH (t:Ticket) MATCH (v:VariableDifusa {nombre:'tiempo_n1'})
MERGE (t)-[x:VALOR_DE {escenario:'base'}]->(v) SET x.valor = toFloat(CASE WHEN t.tiempo_en_N1 > 60 THEN 60 ELSE t.tiempo_en_N1 END), x.origen='Ticket.tiempo_en_N1 (DM04)';
""")
mu_e = MU('e', 'x')
M.append(f"""// ---- Paso 2. RE-05 (SM4) y RC-25 (SM1): incidente masivo por proporcion de la oficina (PA7)
MATCH (t:Ticket)-[x:VALOR_DE]->(v:VariableDifusa {{nombre:'proporcion_afectados'}})-[:TIENE_ETIQUETA]->(e:EtiquetaDifusa {{nombre:'oficina'}})
MATCH (ac:Accion {{nombre:'AgruparTickets'}})
WITH t, ac, toFloat(x.valor) AS x, e
WITH t, ac, {mu_e} AS mu_oficina
WHERE mu_oficina >= ac.alpha
MATCH (t)-[:PRESENTA]->(si:Sintoma), (t)-[:REFIERE_A]->(:PC)-[:UBICADA_EN]->(of:Oficina)
MERGE (im:IncidenteMasivo {{id: 'IM-' + of.nombre + '-' + si.nombre}})
  ON CREATE SET im.sintoma = si.nombre, im.oficina = of.nombre, im.regla = 'RE-05'
SET im.mu_oficina = mu_oficina
MERGE (t)-[:FORMA_PARTE_DE {{regla:'RE-05'}}]->(im)
MERGE (im)-[:REABRE {{regla:'RC-25'}}]->(t)
SET t.alcance = 'una oficina'
WITH t, mu_oficina
MATCH (r5:Regla {{id:'RE-05'}}), (r25:Regla {{id:'RC-25'}})
MERGE (t)-[d1:DISPARO {{regla:'RE-05', escenario:'base'}}]->(r5) SET d1.submodulo='SM4', d1.orden=2, d1.efecto='agrupado en incidente masivo', d1.grado=mu_oficina
MERGE (t)-[d2:DISPARO {{regla:'RC-25', escenario:'base'}}]->(r25) SET d2.submodulo='SM1', d2.orden=3, d2.efecto='alcance pasa a una oficina y se reabre la clasificacion';
// El ticket principal del incidente es el que tiene la evidencia verificada; los demas quedan agrupados y no se derivan solos
MATCH (im:IncidenteMasivo)<-[:FORMA_PARTE_DE]-(t:Ticket)
OPTIONAL MATCH (t)-[:REGISTRA]->(e:Evidencia {{origen:'verificada'}})
WITH im, t, count(e) AS ev ORDER BY ev DESC, t.fecha ASC
WITH im, collect(t) AS ts
WITH im, head(ts) AS principal, tail(ts) AS otros
SET im.principal = principal.id
FOREACH (o IN otros | SET o.estado_atencion = 'agrupado');
""")
# Mamdani generico
M.append(f"""// ---- Paso 3. Mamdani generico (una sola consulta para las seis bases de reglas)
// Activacion de cada regla: MAX sobre clausulas de MIN sobre literales; NO = 1 - mu.
// Una base se evalua solo si el ticket tiene dato para todas sus entradas (RS-05).
MATCH (t:Ticket)
OPTIONAL MATCH (t)-[s:VALOR_DE]->() WHERE s.escenario <> 'base'
WITH t, collect(DISTINCT s.escenario) AS escs
WITH t, CASE WHEN size(escs) = 0 THEN ['base'] ELSE escs END AS escenarios
UNWIND escenarios AS esc
MATCH (b:BaseReglas)
WHERE all(iv IN [(b)-[:ENTRADA]->(iv) | iv] WHERE exists {{ (t)-[:VALOR_DE]->(iv) }})
MATCH (b)<-[:PERTENECE_A]-(r:ReglaDifusa)-[:TIENE_CLAUSULA]->(c:Clausula)-[u:USA]->(e:EtiquetaDifusa)<-[:TIENE_ETIQUETA]-(v:VariableDifusa)
MATCH (t)-[val:VALOR_DE]->(v) WHERE val.escenario = esc OR (val.escenario = 'base' AND NOT exists {{ (t)-[:VALOR_DE {{escenario: esc}}]->(v) }})
WITH t, esc, b, r, c, u, e, toFloat(val.valor) AS x
WITH t, esc, b, r, c, CASE WHEN u.negada THEN 1.0 - ({mu_e}) ELSE {mu_e} END AS mu_literal
WITH t, esc, b, r, c, min(mu_literal) AS w_clausula
WITH t, esc, b, r, max(w_clausula) AS w
MERGE (t)-[a:ACTIVA {{escenario: esc}}]->(r) SET a.grado = w, a.base = b.id;
// Implicacion MIN, agregacion MAX y centroide discreto sobre el universo de salida
MATCH (t:Ticket)-[a:ACTIVA]->(r:ReglaDifusa)-[:PERTENECE_A]->(b:BaseReglas)-[:SALIDA]->(vo:VariableDifusa)
MATCH (r)-[:CONCLUYE]->(o:EtiquetaDifusa)
WITH t, a.escenario AS esc, b, vo, collect({{w: a.grado, o: o}}) AS consecuentes
UNWIND range(0, vo.puntos - 1) AS i
WITH t, esc, b, vo, consecuentes, vo.universo_min + i * (vo.universo_max - vo.universo_min) / toFloat(vo.puntos - 1) AS y
UNWIND consecuentes AS k
WITH t, esc, b, vo, y, k.w AS w, k.o AS e
WITH t, esc, b, vo, y, w, {MU('e', 'y')} AS m
WITH t, esc, b, vo, y, max(CASE WHEN m < w THEN m ELSE w END) AS agregado
WITH t, esc, b, vo, sum(y * agregado) AS num, sum(agregado) AS den
WHERE den > 0
MERGE (t)-[res:RESULTADO {{base: b.id, escenario: esc}}]->(vo)
SET res.valor = num / den, res.valor_norm = (num / den - vo.universo_min) / (vo.universo_max - vo.universo_min);
// Etiqueta de salida: la de mayor pertenencia del valor desborrosificado
MATCH (t:Ticket)-[res:RESULTADO]->(vo:VariableDifusa)-[:TIENE_ETIQUETA]->(e:EtiquetaDifusa)
WITH t, res, e, res.valor AS x
WITH res, e, {mu_e} AS m ORDER BY m DESC
WITH res, collect(e.nombre)[0] AS etiqueta, max(m) AS grado
SET res.etiqueta = etiqueta, res.grado_etiqueta = grado;
""")
M.append("""// ---- Paso 4. SM1: reglas crisp de verificacion y confirmacion por plausibilidad
// RC-04a, RC-14, RC-28 y similares: la verificacion conoce el resultado que confirma o descarta (solo evidencia verificada, RC-17)
MATCH (t:Ticket)-[:REGISTRA]->(e:Evidencia {origen:'verificada'})<-[:PRODUJO]-(v:Verificacion)-[k:CONFIRMA_SI]->(h:Hipotesis)
WHERE e.resultado = k.resultado
MERGE (e)-[:CONFIRMA {regla: k.regla}]->(h)
MERGE (t)-[eh:EVALUA_HIPOTESIS]->(h) SET eh.estado = 'confirmada', eh.regla = k.regla, eh.evidencia = e.id
WITH t, k MATCH (r:Regla {id: k.regla}) MERGE (t)-[d:DISPARO {regla: k.regla, escenario:'base'}]->(r) SET d.submodulo='SM1', d.orden=4, d.efecto='hipotesis confirmada';
MATCH (t:Ticket)-[:REGISTRA]->(e:Evidencia {origen:'verificada'})<-[:PRODUJO]-(v:Verificacion)-[k:DESCARTA_SI]->(h:Hipotesis)
WHERE e.resultado = k.resultado
MERGE (e)-[:DESCARTA {regla: k.regla}]->(h)
MERGE (t)-[eh:EVALUA_HIPOTESIS]->(h) SET eh.estado = 'descartada', eh.regla = k.regla;
// Evidencia declarada: favorece las hipotesis que sugiere el sintoma, nunca confirma (RC-17)
MATCH (t:Ticket)-[:REGISTRA]->(e:Evidencia {origen:'declarada'}), (t)-[:PRESENTA]->(:Sintoma)-[:SUGIERE]->(h:Hipotesis)
WHERE e.resultado = 'les pasa a todos' AND h.nombre = 'Vinculo de la oficina degradado'
MERGE (e)-[:FAVORECE {regla:'RC-17'}]->(h);
// Plausibilidad difusa (BR-SM1-*). Se confirma solo si es alta (alpha 0,75) Y hay evidencia verificada que alimento la base (RC-26)
MATCH (t:Ticket)-[res:RESULTADO]->(:VariableDifusa {nombre:'plausibilidad'})
MATCH (b:BaseReglas {id: res.base})-[:EVALUA]->(h:Hipotesis)
MATCH (conf:Accion {nombre:'ConfirmarHipotesis'}), (seg:Accion {nombre:'SeguirVerificando'})
OPTIONAL MATCH (t)-[:REGISTRA]->(e:Evidencia {origen:'verificada'})<-[:PRODUJO]-(:Verificacion)-[:MIDE]->(:VariableDifusa)<-[:ENTRADA]-(b)
WITH t, res, b, h, conf, seg, collect(e) AS evs
MERGE (t)-[eh:EVALUA_HIPOTESIS]->(h)
SET eh.plausibilidad = res.valor, eh.etiqueta = res.etiqueta, eh.base = b.id,
    eh.estado = CASE WHEN round(res.valor, 3) >= conf.alpha AND size(evs) > 0 THEN 'confirmada'
                     WHEN round(res.valor, 3) >= seg.alpha THEN 'abierta' ELSE 'debilitada' END,
    eh.accion = CASE WHEN round(res.valor, 3) >= conf.alpha AND size(evs) > 0 THEN 'ConfirmarHipotesis'
                     WHEN round(res.valor, 3) >= seg.alpha THEN 'SeguirVerificando' ELSE 'Verificar la hipotesis rival' END
FOREACH (e IN CASE WHEN round(res.valor, 3) >= conf.alpha THEN evs ELSE [] END | MERGE (e)-[:CONFIRMA {regla: b.id + ' + RC-26'}]->(h))
WITH t, eh, b MATCH (r:Regla {id: CASE eh.accion WHEN 'ConfirmarHipotesis' THEN 'RC-26' ELSE 'RC-22' END})
MERGE (t)-[d:DISPARO {regla: r.id, escenario:'base'}]->(r) SET d.submodulo='SM1', d.orden=5, d.efecto = eh.accion + ' (' + b.id + ', plausibilidad ' + toString(round(eh.plausibilidad, 3)) + ')';
// RC-26: exactamente una hipotesis confirmada -> clasificacion cerrada con su subcategoria y categoria
MATCH (t:Ticket)-[eh:EVALUA_HIPOTESIS {estado:'confirmada'}]->(h:Hipotesis)
WITH t, collect(h) AS hs WHERE size(hs) = 1
WITH t, hs[0] AS h
MATCH (h)-[:DEFINE]->(sc:Subcategoria)-[:PERTENECE_A]->(cat:Categoria)
MERGE (t)-[c:CLASIFICADO_EN]->(sc) SET c.regla = 'RC-26', c.categoria = cat.nombre
SET t.estado_clasificacion = 'clasificada', t.subcategoria = sc.nombre, t.categoria = cat.nombre
WITH t MATCH (r:Regla {id:'RC-26'}) MERGE (t)-[d:DISPARO {regla:'RC-26', escenario:'base'}]->(r) SET d.submodulo='SM1', d.orden=6, d.efecto='clasificacion cerrada: ' + t.subcategoria;
""")
# SM2 resultados al ticket
M.append("""// ---- Paso 5. SM2: impacto y urgencia al frame Ticket (si hay escenarios, se guarda el rango y la marca de supuesto)
MATCH (t:Ticket)-[ri:RESULTADO {base:'BR-SM2-IMPACTO'}]->()
WITH t, collect(ri.valor) AS imps
MATCH (t)-[ru:RESULTADO {base:'BR-SM2-URGENCIA'}]->()
WITH t, imps, collect(ru.valor) AS urgs
SET t.impacto = reduce(m = 0.0, v IN imps | CASE WHEN v > m THEN v ELSE m END),
    t.urgencia = reduce(m = 0.0, v IN urgs | CASE WHEN v > m THEN v ELSE m END),
    t.urgencia_rango = CASE WHEN size(urgs) > 1 THEN urgs ELSE null END,
    t.marca_supuesto = size(urgs) > 1;
""")
mu_ei = MU('ei', 'imp'); mu_eu = MU('eu', 'urg')
M.append(f"""// ---- Paso 6. SM3: matriz difusa (RP-M, RP-12) y excepciones en orden de saliencia, por escenario
MATCH (t:Incidente)-[ri:RESULTADO {{base:'BR-SM2-IMPACTO'}}]->()
MATCH (t)-[ru:RESULTADO {{base:'BR-SM2-URGENCIA', escenario: ri.escenario}}]->()
MATCH (:VariableDifusa {{nombre:'impacto'}})-[:TIENE_ETIQUETA]->(ei:EtiquetaDifusa)
MATCH (:VariableDifusa {{nombre:'urgencia'}})-[:TIENE_ETIQUETA]->(eu:EtiquetaDifusa)
MATCH (cm:CeldaMatriz {{impacto: ei.nombre, urgencia: eu.nombre}})-[:ASIGNA]->(p:Prioridad)
WITH t, ri.escenario AS esc, ri.valor AS imp, ru.valor AS urg, p, ei, eu
WITH t, esc, imp, urg, p, {mu_ei} AS m_i, {mu_eu} AS m_u
WITH t, esc, imp, urg, p, max(CASE WHEN m_i < m_u THEN m_i ELSE m_u END) AS grado
ORDER BY grado DESC, p.nivel ASC
WITH t, esc, imp, urg, collect({{n: p.nivel, g: grado}}) AS ranking
WITH t, esc, imp, urg, ranking, ranking[0] AS r1, ranking[1] AS r2
WITH t, esc, imp, urg, ranking,
     CASE WHEN r2.g > 0.05 AND r1.g - r2.g < 0.15 AND r2.n < r1.n THEN r2.n ELSE r1.n END AS base,
     (r2.g > 0.05 AND r1.g - r2.g < 0.15) AS frontera
// datos para las excepciones
OPTIONAL MATCH (t)-[:ES_REPORTADO_POR]->(u:Usuario)-[:OCUPA]->(pu:Puesto)
OPTIONAL MATCH (u)-[:TIENE_CARGO]->(cg:Cargo)
OPTIONAL MATCH (t)-[:AFECTA]->(sv:Servicio)
OPTIONAL MATCH (t)-[:DISPONE_DE]->(alt:Alternativa)
OPTIONAL MATCH (t)-[va:VALOR_DE]->(:VariableDifusa {{nombre:'alternativa'}}) WHERE va.escenario IN [esc, 'base']
OPTIONAL MATCH (t)-[aj:RESULTADO {{base:'BR-SM3-VENCIMIENTO', escenario: esc}}]->()
OPTIONAL MATCH (sube:Accion {{nombre:'SubirUnNivel'}}), (marca:Accion {{nombre:'MarcarFronteraVencimiento'}})
WITH t, esc, imp, urg, ranking, base, frontera, u, pu, cg, sv, alt, aj, sube, marca,
     max(va.valor) AS alt_valor,
     t.interrupcion >= 0.7 AS falla_total,
     exists {{ (t)-[:OCURRE_EN]->(:EventoCalendario) }} AS momento_critico,
     exists {{ (t)-[:FORMA_PARTE_DE]->(:IncidenteMasivo) }} AS agrupado
WITH t, esc, imp, urg, ranking, base, frontera, u, pu, cg, sv, alt, aj, sube, marca, falla_total, momento_critico, agrupado,
     CASE WHEN alt_valor <= 0.3 THEN 'ninguna' WHEN alt_valor >= 0.9 THEN 'respaldo configurado' ELSE 'con demora' END AS alt_tipo
// 80: subida por vencimiento (RP-05 con la condicion difusa RFV); RP-18 si la demora es desconocida
WITH *, (aj IS NOT NULL AND round(aj.valor_norm, 3) >= sube.alpha AND alt.demora_min IS NOT NULL) AS aplica_subida,
        (aj IS NOT NULL AND alt.demora_min IS NULL) AS rp18
WITH *, CASE WHEN aplica_subida AND base > 1 THEN base - 1 ELSE base END AS p80
// 60: maximo P3 con respaldo configurado (RP-06)
WITH *, alt_tipo = 'respaldo configurado' AS rp06
WITH *, CASE WHEN rp06 AND p80 < 3 THEN 3 ELSE p80 END AS p60
// 40: minimos RP-01, RP-02, RP-04
WITH *, (pu.tipo = 'clave' AND falla_total AND alt_tipo = 'ninguna') AS rp01,
        (pu.tipo = 'ventanilla' AND falla_total AND alt_tipo <> 'respaldo configurado') AS rp02,
        (sv.criticidad >= 9 AND momento_critico AND falla_total AND alt_tipo = 'ninguna') AS rp04
WITH *, CASE WHEN rp01 THEN 1 WHEN (rp02 OR rp04) AND p60 > 2 THEN 2 ELSE p60 END AS p40
WITH *, [x IN [
          CASE WHEN frontera THEN 'frontera' END,
          CASE WHEN aj IS NOT NULL AND NOT aplica_subida AND round(aj.valor_norm, 3) >= marca.alpha AND NOT rp18 THEN 'frontera de vencimiento' END,
          CASE WHEN rp18 THEN 'supuesto' END,
          CASE WHEN cg IS NOT NULL THEN 'atencion inmediata' END,
          CASE WHEN t.estado_clasificacion = 'incompleta' THEN 'provisional' END] WHERE x IS NOT NULL] AS marcas,
     [x IN [
          {{r:'RP-M', ef:'prioridad base P' + toString(base) + CASE WHEN frontera THEN ' (frontera, RP-12)' ELSE '' END}},
          CASE WHEN frontera THEN {{r:'RP-12', ef:'marca de frontera: se toma la mas urgente'}} END,
          CASE WHEN aplica_subida THEN {{r:'RP-05', ef: CASE WHEN p80 < base THEN 'sube un nivel (ajuste ' + toString(round(aj.valor, 1)) + ')' ELSE 'sin efecto' END}} END,
          CASE WHEN aj IS NOT NULL AND NOT aplica_subida AND NOT rp18 THEN {{r:'RP-05', ef: CASE WHEN round(aj.valor_norm, 3) >= marca.alpha THEN 'no sube: marca de frontera de vencimiento (ajuste ' + toString(round(aj.valor, 1)) + ')' ELSE 'sin efecto (ajuste ' + toString(round(aj.valor, 1)) + ')' END}} END,
          CASE WHEN rp18 THEN {{r:'RP-18', ef:'demora desconocida: no sube sola, ajuste ' + toString(round(aj.valor, 1)) + ' en el escenario ' + esc}} END,
          CASE WHEN rp06 THEN {{r:'RP-06', ef: CASE WHEN p60 > p80 THEN 'maximo P3' ELSE 'sin efecto' END}} END,
          CASE WHEN rp01 THEN {{r:'RP-01', ef: CASE WHEN p40 < p60 THEN 'minimo P1' ELSE 'sin efecto' END}} END,
          CASE WHEN rp02 THEN {{r:'RP-02', ef: CASE WHEN p40 < p60 THEN 'minimo P2' ELSE 'sin efecto' END}} END,
          CASE WHEN rp04 THEN {{r:'RP-04', ef: CASE WHEN p40 < p60 THEN 'minimo P2' ELSE 'sin efecto (RP-11)' END}} END,
          CASE WHEN cg IS NOT NULL THEN {{r:'RP-03', ef:'marca de atencion inmediata (' + cg.nombre + '), la prioridad no cambia'}} END,
          CASE WHEN u.puesto_declarado IS NOT NULL AND u.puesto_declarado <> pu.nombre THEN {{r:'RP-14', ef:'vale el padron (' + pu.nombre + '), no el declarado (' + u.puesto_declarado + ')'}} END,
          CASE WHEN agrupado THEN {{r:'RP-15', ef:'incidente masivo: la prioridad se mantiene'}} END
        ] WHERE x IS NOT NULL] AS disparos
MATCH (pf:Prioridad {{nivel: p40}})
MERGE (t)-[ep:EVALUA_PRIORIDAD {{escenario: esc}}]->(pf)
SET ep.impacto = imp, ep.urgencia = urg, ep.base = 'P' + toString(base), ep.final = pf.codigo, ep.marcas = marcas,
    ep.grados = [x IN ranking | 'P' + toString(x.n) + '=' + toString(round(x.g, 3))]
WITH t, esc, disparos UNWIND range(0, size(disparos) - 1) AS i
WITH t, esc, disparos[i] AS dsp, i
MATCH (r:Regla {{id: dsp.r}})
MERGE (t)-[d:DISPARO {{regla: dsp.r, escenario: esc}}]->(r) SET d.submodulo='SM3', d.orden = 10 + i, d.efecto = dsp.ef;
// RP-07: solicitudes y consultas que no impiden trabajar van a P4
MATCH (t:Ticket) WHERE t.tipo_pedido IN ['solicitud', 'consulta']
MATCH (p4:Prioridad {{codigo:'P4'}}), (r:Regla {{id:'RP-07'}})
MERGE (t)-[ep:EVALUA_PRIORIDAD {{escenario:'base'}}]->(p4) SET ep.base = 'P4', ep.final = 'P4', ep.marcas = []
MERGE (t)-[d:DISPARO {{regla:'RP-07', escenario:'base'}}]->(r) SET d.submodulo='SM3', d.orden=10, d.efecto='solicitud: P4, se agenda';
// ---- Paso 6b. RP-16: si los escenarios dan prioridades distintas, la mas urgente queda provisoria con marca de supuesto
MATCH (t:Ticket)-[ep:EVALUA_PRIORIDAD]->(p:Prioridad)
WITH t, collect(p) AS ps, collect(ep) AS eps
WITH t, eps, reduce(m = 4, x IN ps | CASE WHEN x.nivel < m THEN x.nivel ELSE m END) AS mejor,
     reduce(m = 1, x IN ps | CASE WHEN x.nivel > m THEN x.nivel ELSE m END) AS peor
WITH t, eps, mejor, peor, reduce(acc = [], e IN eps | acc + e.marcas) AS marcas
MATCH (pf:Prioridad {{nivel: mejor}})
MERGE (t)-[tp:TIENE_PRIORIDAD]->(pf)
SET tp.provisoria = mejor <> peor, tp.rango = CASE WHEN mejor <> peor THEN ['P' + toString(mejor), 'P' + toString(peor)] ELSE null END,
    t.prioridad_final = pf.codigo, t.prioridad_base = head([e IN eps WHERE e.escenario IN ['base', 'peor'] | e.base]),
    t.prioridad_provisoria = mejor <> peor,
    t.marcas = reduce(acc = [], m IN marcas + CASE WHEN mejor <> peor THEN ['supuesto', 'revision del coordinador'] ELSE [] END | CASE WHEN m IN acc THEN acc ELSE acc + m END),
    t.tiempo_referencia = pf.tiempo_referencia
WITH t, mejor, peor WHERE mejor <> peor
MATCH (r:Regla {{id:'RP-16'}})
MERGE (t)-[d:DISPARO {{regla:'RP-16', escenario:'combinado'}}]->(r) SET d.submodulo='SM3', d.orden=30, d.efecto='escenarios P' + toString(mejor) + ' y P' + toString(peor) + ': P' + toString(mejor) + ' provisoria, supuesto y revision del coordinador';
""")
M.append("""// ---- Paso 7. SM4: escalamiento. RE-01 por prioridad; RE-02 con la urgencia difusa (el grado y la accion quedan separados)
MATCH (t:Ticket {prioridad_final:'P1'}), (coord:Coordinador), (r:Regla {id:'RE-01'})
MERGE (t)-[:RECIBE]->(es:Escalamiento:AccionEnrutamiento {id:'ESC-' + t.id + '-RE01'})
SET es.regla='RE-01', es.motivo='prioridad P1' + CASE WHEN t.prioridad_provisoria THEN ' (provisoria)' ELSE '' END, es.destino='especialista del area', es.notifica_coordinador=true
MERGE (es)-[:NOTIFICA_A]->(coord)
MERGE (t)-[d:DISPARO {regla:'RE-01', escenario:'base'}]->(r) SET d.submodulo='SM4', d.orden=40, d.efecto='escala de inmediato y avisa al coordinador, sin esperar el checklist';
MATCH (t:Ticket)-[res:RESULTADO {base:'BR-SM4-ESCALAMIENTO'}]->()
MATCH (esp:Accion {nombre:'EscalarEspecialista'}), (avi:Accion {nombre:'AvisarCoordinador'}), (r:Regla {id:'RE-02'})
WITH t, res, esp, avi, r, t.estado_clasificacion <> 'clasificada' AS sin_causa,
     exists { (t)-[:RECIBE]->(:Escalamiento) } AS ya_escalado,
     t.estado_atencion = 'agrupado' AS agrupado
WITH t, res, esp, avi, r, sin_causa, ya_escalado, agrupado,
     CASE WHEN NOT sin_causa THEN 'sin efecto: la causa ya se encontro'
          WHEN agrupado THEN 'sin efecto: el ticket esta agrupado en un incidente masivo'
          WHEN ya_escalado THEN 'sin efecto: ya escalado por RE-01'
          WHEN round(res.valor_norm, 3) >= avi.alpha THEN 'escala y avisa al coordinador'
          WHEN round(res.valor_norm, 3) >= esp.alpha THEN 'escala al especialista probable'
          ELSE 'sigue en N1' END AS efecto
MERGE (t)-[d:DISPARO {regla:'RE-02', escenario: res.escenario}]->(r)
SET d.submodulo='SM4', d.orden=41, d.grado = res.valor_norm, d.efecto = efecto + ' (urgencia de escalamiento ' + toString(round(res.valor, 1)) + ')'
WITH t, res, efecto, esp, avi WHERE efecto STARTS WITH 'escala'
MERGE (t)-[:RECIBE]->(es:Escalamiento:AccionEnrutamiento {id:'ESC-' + t.id + '-RE02'})
SET es.regla='RE-02', es.motivo='tiempo en N1 sin causa: urgencia ' + toString(round(res.valor, 1)), es.destino='especialista probable',
    es.notifica_coordinador = round(res.valor_norm, 3) >= avi.alpha, es.grado = res.valor_norm
MERGE (t)-[h:HABILITA]->(esp) SET h.mu = res.valor_norm
FOREACH (_ IN CASE WHEN round(res.valor_norm, 3) >= avi.alpha THEN [1] ELSE [] END | MERGE (t)-[:HABILITA {mu: res.valor_norm}]->(avi));
MATCH (t:Ticket) WHERE t.reasignaciones >= 2
MATCH (coord:Coordinador), (r:Regla {id:'RE-03'})
MERGE (t)-[:RECIBE]->(es:Escalamiento:AccionEnrutamiento {id:'ESC-' + t.id + '-RE03'}) SET es.regla='RE-03', es.motivo='rebote entre equipos', es.destino='coordinador', es.notifica_coordinador=true
MERGE (es)-[:NOTIFICA_A]->(coord)
MERGE (t)-[d:DISPARO {regla:'RE-03', escenario:'base'}]->(r) SET d.submodulo='SM4', d.orden=42, d.efecto='escala al coordinador';
// ---- Paso 8. SM4: derivacion por evidencia (agenda: RD-07 70, RD-01 60, RD-04/05/11 50, RD-12 10)
MATCH (t:Ticket) WHERE t.estado_atencion <> 'agrupado'
OPTIONAL MATCH (t)-[:CLASIFICADO_EN]->(sc:Subcategoria)
OPTIONAL MATCH (sc)-[:SE_RESUELVE_EN]->(n1:EquipoResolutor)
OPTIONAL MATCH (sc)-[:ES_ATENDIDA_POR]->(sol:EquipoResolutor)
OPTIONAL MATCH (t)-[:EVALUA_HIPOTESIS {estado:'confirmada'}]->(h:Hipotesis)<-[:CONFIRMA]-(ev:Evidencia)-[:ES_UN]->(ce:ClaseEvidencia)-[ind:INDICA]->(eq:EquipoResolutor)
OPTIONAL MATCH (t)-[eh:EVALUA_HIPOTESIS]->(:Hipotesis) WHERE eh.plausibilidad IS NOT NULL
WITH t, sc, n1, sol, eq, ind, ce, collect(DISTINCT eh.etiqueta) AS plaus,
     exists { (t)-[:RECIBE]->(:Escalamiento) } AS escalado
OPTIONAL MATCH (t)-[:REGISTRA]->(e2:Evidencia {origen:'verificada'})<-[:PRODUJO]-(v2:Verificacion)
WITH t, sc, n1, sol, eq, ind, ce, plaus, escalado, collect(DISTINCT v2.nombre) AS verifs, collect(DISTINCT e2) AS evs
WITH t, sc, eq, ind, ce, plaus, escalado, verifs, evs,
     CASE
       WHEN n1 IS NOT NULL THEN {regla:'RD-01', equipo: n1.nombre, motivo:'se resuelve en la llamada: ' + sc.nombre}
       WHEN sol IS NOT NULL AND t.tipo_pedido = 'solicitud' THEN {regla:'RD-11', equipo: sol.nombre, motivo:'solicitud de ' + sc.nombre}
       WHEN sc IS NOT NULL AND sc.nombre IS NOT NULL AND t.categoria = 'Telefonia' THEN {regla:'RD-13', equipo:'Telecomunicaciones', motivo:'categoria Telefonia'}
       WHEN eq IS NOT NULL AND eq.estado = 'confirmado' THEN
            CASE WHEN all(x IN eq.evidencias_requeridas WHERE x IN [y IN verifs | toLower(y)]) OR t.prioridad_final = 'P1'
                 THEN {regla: ind.regla, equipo: eq.nombre, motivo:'la evidencia ' + ce.nombre + ' verificada indica ' + eq.nombre}
                 ELSE {regla:'RD-07', equipo: null, motivo:'faltan evidencias que pide ' + eq.nombre} END
       WHEN eq IS NOT NULL AND eq.estado <> 'confirmado' THEN {regla:'RD-12', equipo:'Coordinador', motivo: ind.regla + ' suspendida (' + eq.nombre + ' sin confirmar): en revision'}
       WHEN sc IS NULL AND escalado THEN {regla:'-', equipo: null, motivo:'escalado; la clasificacion sigue en curso'}
       WHEN sc IS NULL AND 'media' IN plaus AND t.prioridad_final <> 'P1' THEN {regla:'RD-07', equipo: null, motivo:'plausibilidad media: el pase no esta listo, vuelve al operador'}
       WHEN sc IS NULL THEN {regla:'-', equipo: null, motivo:'diagnostico en curso: sin causa confirmada todavia'}
       ELSE {regla:'RD-12', equipo:'Coordinador', motivo:'ninguna regla de derivacion aplica'}
     END AS dec
SET t.estado_atencion = CASE
       WHEN dec.regla = 'RD-01' THEN 'en N1 (resuelto en la llamada)'
       WHEN dec.regla = 'RD-12' THEN 'en revision (coordinador)'
       WHEN dec.regla = 'RD-07' THEN 'vuelve al operador'
       WHEN dec.equipo IS NOT NULL AND escalado THEN 'escalado y derivado'
       WHEN dec.equipo IS NOT NULL THEN 'derivado'
       WHEN escalado THEN 'escalado' WHEN dec.regla = '-' THEN 'en N1 (diagnostico en curso)' ELSE t.estado_atencion END,
    t.equipo_destino = dec.equipo
WITH t, dec, evs, eq
FOREACH (_ IN CASE WHEN dec.equipo IS NOT NULL AND dec.regla <> 'RD-01' THEN [1] ELSE [] END |
   MERGE (t)-[:RECIBE]->(d:Derivacion:AccionEnrutamiento {id:'DER-' + t.id}) SET d.regla = dec.regla, d.motivo = dec.motivo, d.equipo = dec.equipo)
WITH t, dec, evs
OPTIONAL MATCH (r:Regla {id: dec.regla})
FOREACH (_ IN CASE WHEN r IS NOT NULL THEN [1] ELSE [] END |
   MERGE (t)-[d:DISPARO {regla: dec.regla, escenario:'base'}]->(r) SET d.submodulo='SM4', d.orden=50, d.efecto = dec.motivo);
MATCH (d:Derivacion), (eq:EquipoResolutor {nombre: d.equipo}) MERGE (d)-[:ASIGNA]->(eq);
MATCH (d:Derivacion {equipo:'Coordinador'}), (c:Coordinador) MERGE (d)-[:NOTIFICA_A]->(c);
MATCH (t:Ticket)-[:RECIBE]->(d:Derivacion), (t)-[:REGISTRA]->(e:Evidencia {origen:'verificada'}) MERGE (d)-[:ADJUNTA]->(e);
MATCH (t:Ticket {estado_atencion:'agrupado'})-[:FORMA_PARTE_DE]->(im:IncidenteMasivo), (r:Regla {id:'RE-05'})
MERGE (t)-[d:DISPARO {regla:'RE-05', escenario:'base'}]->(r) SET d.efecto = 'agrupado en ' + im.id + ': no se deriva por separado (principal ' + im.principal + ')';
""")
files['06_motor_inferencia.cypher'] = '\n'.join(M) + '\n'
CONSULTAS_MU = mu_e

for name, txt in files.items():
    with open(os.path.join(OUT, name), 'w', encoding='utf-8') as f:
        f.write(txt)
print('ok', list(files))
