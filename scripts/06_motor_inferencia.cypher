// =====================================================================
// Grupo 7 - 5K9 | PG2: Base de conocimiento del triage de mesa de ayuda
// 06. Motor de inferencia: entradas, Mamdani generico y reglas de los cuatro submodulos
// Neo4j Community 5.26, sin APOC. Cada sentencia termina en punto y coma.
// =====================================================================

// ---- Paso 0. Limpiar resultados de una corrida anterior (el conocimiento no se toca)
MATCH (:Ticket)-[x:VALOR_DE|ACTIVA|RESULTADO|EVALUA_HIPOTESIS|EVALUA_PRIORIDAD|TIENE_PRIORIDAD|DISPARO|CLASIFICADO_EN|OCURRE_EN|HABILITA]->() DELETE x;
MATCH (n) WHERE n:IncidenteMasivo OR n:Derivacion OR n:Escalamiento DETACH DELETE n;
MATCH (e:Evidencia)-[x:CONFIRMA|DESCARTA|FAVORECE]->() DELETE x;
MATCH (t:Ticket) SET t.alcance='un usuario', t.estado_clasificacion='en_curso', t.estado_atencion='en N1', t.marcas=[], t.impacto=null, t.urgencia=null, t.prioridad_base=null, t.prioridad_final=null, t.prioridad_provisoria=null;

// ---- Paso 1. RS-04: fecha del ticket contra el calendario operativo (SM2)
MATCH (t:Ticket), (ev:EventoCalendario) WHERE date(t.fecha) = ev.fecha
MERGE (t)-[o:OCURRE_EN]->(ev) SET o.regla = 'RS-04';
MATCH (t:Ticket)-[:OCURRE_EN]->(:EventoCalendario) MATCH (r:Regla {id:'RS-04'}) MERGE (t)-[d:DISPARO {regla:'RS-04', escenario:'base'}]->(r) SET d.submodulo='SM2', d.efecto='momento operativo critico', d.orden=1;

// ---- Paso 1b. Entradas: el dato observado de cada variable difusa queda en (t)-[:VALOR_DE]->(variable)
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

// ---- Paso 2. RE-05 (SM4) y RC-25 (SM1): incidente masivo por proporcion de la oficina (PA7)
MATCH (t:Ticket)-[x:VALOR_DE]->(v:VariableDifusa {nombre:'proporcion_afectados'})-[:TIENE_ETIQUETA]->(e:EtiquetaDifusa {nombre:'oficina'})
MATCH (ac:Accion {nombre:'AgruparTickets'})
WITH t, ac, toFloat(x.valor) AS x, e
WITH t, ac, CASE e.funcion WHEN 'trapecio' THEN CASE WHEN x < e.a OR x > e.d THEN 0.0 WHEN x >= e.b AND x <= e.c THEN 1.0 WHEN x < e.b THEN (x - e.a) / (e.b - e.a) ELSE (e.d - x) / (e.d - e.c) END WHEN 'hombro_izq' THEN CASE WHEN x <= e.centro THEN 1.0 ELSE exp(-1.0 * (x - e.centro)^2 / (2.0 * e.sigma^2)) END WHEN 'hombro_der' THEN CASE WHEN x >= e.centro THEN 1.0 ELSE exp(-1.0 * (x - e.centro)^2 / (2.0 * e.sigma^2)) END ELSE exp(-1.0 * (x - e.centro)^2 / (2.0 * e.sigma^2)) END AS mu_oficina
WHERE mu_oficina >= ac.alpha
MATCH (t)-[:PRESENTA]->(si:Sintoma), (t)-[:REFIERE_A]->(:PC)-[:UBICADA_EN]->(of:Oficina)
MERGE (im:IncidenteMasivo {id: 'IM-' + of.nombre + '-' + si.nombre})
  ON CREATE SET im.sintoma = si.nombre, im.oficina = of.nombre, im.regla = 'RE-05'
SET im.mu_oficina = mu_oficina
MERGE (t)-[:FORMA_PARTE_DE {regla:'RE-05'}]->(im)
MERGE (im)-[:REABRE {regla:'RC-25'}]->(t)
SET t.alcance = 'una oficina'
WITH t, mu_oficina
MATCH (r5:Regla {id:'RE-05'}), (r25:Regla {id:'RC-25'})
MERGE (t)-[d1:DISPARO {regla:'RE-05', escenario:'base'}]->(r5) SET d1.submodulo='SM4', d1.orden=2, d1.efecto='agrupado en incidente masivo', d1.grado=mu_oficina
MERGE (t)-[d2:DISPARO {regla:'RC-25', escenario:'base'}]->(r25) SET d2.submodulo='SM1', d2.orden=3, d2.efecto='alcance pasa a una oficina y se reabre la clasificacion';
// El ticket principal del incidente es el que tiene la evidencia verificada; los demas quedan agrupados y no se derivan solos
MATCH (im:IncidenteMasivo)<-[:FORMA_PARTE_DE]-(t:Ticket)
OPTIONAL MATCH (t)-[:REGISTRA]->(e:Evidencia {origen:'verificada'})
WITH im, t, count(e) AS ev ORDER BY ev DESC, t.fecha ASC
WITH im, collect(t) AS ts
WITH im, head(ts) AS principal, tail(ts) AS otros
SET im.principal = principal.id
FOREACH (o IN otros | SET o.estado_atencion = 'agrupado');

// ---- Paso 3. Mamdani generico (una sola consulta para las seis bases de reglas)
// Activacion de cada regla: MAX sobre clausulas de MIN sobre literales; NO = 1 - mu.
// Una base se evalua solo si el ticket tiene dato para todas sus entradas (RS-05).
MATCH (t:Ticket)
OPTIONAL MATCH (t)-[s:VALOR_DE]->() WHERE s.escenario <> 'base'
WITH t, collect(DISTINCT s.escenario) AS escs
WITH t, CASE WHEN size(escs) = 0 THEN ['base'] ELSE escs END AS escenarios
UNWIND escenarios AS esc
MATCH (b:BaseReglas)
WHERE all(iv IN [(b)-[:ENTRADA]->(iv) | iv] WHERE exists { (t)-[:VALOR_DE]->(iv) })
MATCH (b)<-[:PERTENECE_A]-(r:ReglaDifusa)-[:TIENE_CLAUSULA]->(c:Clausula)-[u:USA]->(e:EtiquetaDifusa)<-[:TIENE_ETIQUETA]-(v:VariableDifusa)
MATCH (t)-[val:VALOR_DE]->(v) WHERE val.escenario = esc OR (val.escenario = 'base' AND NOT exists { (t)-[:VALOR_DE {escenario: esc}]->(v) })
WITH t, esc, b, r, c, u, e, toFloat(val.valor) AS x
WITH t, esc, b, r, c, CASE WHEN u.negada THEN 1.0 - (CASE e.funcion WHEN 'trapecio' THEN CASE WHEN x < e.a OR x > e.d THEN 0.0 WHEN x >= e.b AND x <= e.c THEN 1.0 WHEN x < e.b THEN (x - e.a) / (e.b - e.a) ELSE (e.d - x) / (e.d - e.c) END WHEN 'hombro_izq' THEN CASE WHEN x <= e.centro THEN 1.0 ELSE exp(-1.0 * (x - e.centro)^2 / (2.0 * e.sigma^2)) END WHEN 'hombro_der' THEN CASE WHEN x >= e.centro THEN 1.0 ELSE exp(-1.0 * (x - e.centro)^2 / (2.0 * e.sigma^2)) END ELSE exp(-1.0 * (x - e.centro)^2 / (2.0 * e.sigma^2)) END) ELSE CASE e.funcion WHEN 'trapecio' THEN CASE WHEN x < e.a OR x > e.d THEN 0.0 WHEN x >= e.b AND x <= e.c THEN 1.0 WHEN x < e.b THEN (x - e.a) / (e.b - e.a) ELSE (e.d - x) / (e.d - e.c) END WHEN 'hombro_izq' THEN CASE WHEN x <= e.centro THEN 1.0 ELSE exp(-1.0 * (x - e.centro)^2 / (2.0 * e.sigma^2)) END WHEN 'hombro_der' THEN CASE WHEN x >= e.centro THEN 1.0 ELSE exp(-1.0 * (x - e.centro)^2 / (2.0 * e.sigma^2)) END ELSE exp(-1.0 * (x - e.centro)^2 / (2.0 * e.sigma^2)) END END AS mu_literal
WITH t, esc, b, r, c, min(mu_literal) AS w_clausula
WITH t, esc, b, r, max(w_clausula) AS w
MERGE (t)-[a:ACTIVA {escenario: esc}]->(r) SET a.grado = w, a.base = b.id;
// Implicacion MIN, agregacion MAX y centroide discreto sobre el universo de salida
MATCH (t:Ticket)-[a:ACTIVA]->(r:ReglaDifusa)-[:PERTENECE_A]->(b:BaseReglas)-[:SALIDA]->(vo:VariableDifusa)
MATCH (r)-[:CONCLUYE]->(o:EtiquetaDifusa)
WITH t, a.escenario AS esc, b, vo, collect({w: a.grado, o: o}) AS consecuentes
UNWIND range(0, vo.puntos - 1) AS i
WITH t, esc, b, vo, consecuentes, vo.universo_min + i * (vo.universo_max - vo.universo_min) / toFloat(vo.puntos - 1) AS y
UNWIND consecuentes AS k
WITH t, esc, b, vo, y, k.w AS w, k.o AS e
WITH t, esc, b, vo, y, w, CASE e.funcion WHEN 'trapecio' THEN CASE WHEN y < e.a OR y > e.d THEN 0.0 WHEN y >= e.b AND y <= e.c THEN 1.0 WHEN y < e.b THEN (y - e.a) / (e.b - e.a) ELSE (e.d - y) / (e.d - e.c) END WHEN 'hombro_izq' THEN CASE WHEN y <= e.centro THEN 1.0 ELSE exp(-1.0 * (y - e.centro)^2 / (2.0 * e.sigma^2)) END WHEN 'hombro_der' THEN CASE WHEN y >= e.centro THEN 1.0 ELSE exp(-1.0 * (y - e.centro)^2 / (2.0 * e.sigma^2)) END ELSE exp(-1.0 * (y - e.centro)^2 / (2.0 * e.sigma^2)) END AS m
WITH t, esc, b, vo, y, max(CASE WHEN m < w THEN m ELSE w END) AS agregado
WITH t, esc, b, vo, sum(y * agregado) AS num, sum(agregado) AS den
WHERE den > 0
MERGE (t)-[res:RESULTADO {base: b.id, escenario: esc}]->(vo)
SET res.valor = num / den, res.valor_norm = (num / den - vo.universo_min) / (vo.universo_max - vo.universo_min);
// Etiqueta de salida: la de mayor pertenencia del valor desborrosificado
MATCH (t:Ticket)-[res:RESULTADO]->(vo:VariableDifusa)-[:TIENE_ETIQUETA]->(e:EtiquetaDifusa)
WITH t, res, e, res.valor AS x
WITH res, e, CASE e.funcion WHEN 'trapecio' THEN CASE WHEN x < e.a OR x > e.d THEN 0.0 WHEN x >= e.b AND x <= e.c THEN 1.0 WHEN x < e.b THEN (x - e.a) / (e.b - e.a) ELSE (e.d - x) / (e.d - e.c) END WHEN 'hombro_izq' THEN CASE WHEN x <= e.centro THEN 1.0 ELSE exp(-1.0 * (x - e.centro)^2 / (2.0 * e.sigma^2)) END WHEN 'hombro_der' THEN CASE WHEN x >= e.centro THEN 1.0 ELSE exp(-1.0 * (x - e.centro)^2 / (2.0 * e.sigma^2)) END ELSE exp(-1.0 * (x - e.centro)^2 / (2.0 * e.sigma^2)) END AS m ORDER BY m DESC
WITH res, collect(e.nombre)[0] AS etiqueta, max(m) AS grado
SET res.etiqueta = etiqueta, res.grado_etiqueta = grado;

// ---- Paso 4. SM1: reglas crisp de verificacion y confirmacion por plausibilidad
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

// ---- Paso 5. SM2: impacto y urgencia al frame Ticket (si hay escenarios, se guarda el rango y la marca de supuesto)
MATCH (t:Ticket)-[ri:RESULTADO {base:'BR-SM2-IMPACTO'}]->()
WITH t, collect(ri.valor) AS imps
MATCH (t)-[ru:RESULTADO {base:'BR-SM2-URGENCIA'}]->()
WITH t, imps, collect(ru.valor) AS urgs
SET t.impacto = reduce(m = 0.0, v IN imps | CASE WHEN v > m THEN v ELSE m END),
    t.urgencia = reduce(m = 0.0, v IN urgs | CASE WHEN v > m THEN v ELSE m END),
    t.urgencia_rango = CASE WHEN size(urgs) > 1 THEN urgs ELSE null END,
    t.marca_supuesto = size(urgs) > 1;

// ---- Paso 6. SM3: matriz difusa (RP-M, RP-12) y excepciones en orden de saliencia, por escenario
MATCH (t:Incidente)-[ri:RESULTADO {base:'BR-SM2-IMPACTO'}]->()
MATCH (t)-[ru:RESULTADO {base:'BR-SM2-URGENCIA', escenario: ri.escenario}]->()
MATCH (:VariableDifusa {nombre:'impacto'})-[:TIENE_ETIQUETA]->(ei:EtiquetaDifusa)
MATCH (:VariableDifusa {nombre:'urgencia'})-[:TIENE_ETIQUETA]->(eu:EtiquetaDifusa)
MATCH (cm:CeldaMatriz {impacto: ei.nombre, urgencia: eu.nombre})-[:ASIGNA]->(p:Prioridad)
WITH t, ri.escenario AS esc, ri.valor AS imp, ru.valor AS urg, p, ei, eu
WITH t, esc, imp, urg, p, CASE ei.funcion WHEN 'trapecio' THEN CASE WHEN imp < ei.a OR imp > ei.d THEN 0.0 WHEN imp >= ei.b AND imp <= ei.c THEN 1.0 WHEN imp < ei.b THEN (imp - ei.a) / (ei.b - ei.a) ELSE (ei.d - imp) / (ei.d - ei.c) END WHEN 'hombro_izq' THEN CASE WHEN imp <= ei.centro THEN 1.0 ELSE exp(-1.0 * (imp - ei.centro)^2 / (2.0 * ei.sigma^2)) END WHEN 'hombro_der' THEN CASE WHEN imp >= ei.centro THEN 1.0 ELSE exp(-1.0 * (imp - ei.centro)^2 / (2.0 * ei.sigma^2)) END ELSE exp(-1.0 * (imp - ei.centro)^2 / (2.0 * ei.sigma^2)) END AS m_i, CASE eu.funcion WHEN 'trapecio' THEN CASE WHEN urg < eu.a OR urg > eu.d THEN 0.0 WHEN urg >= eu.b AND urg <= eu.c THEN 1.0 WHEN urg < eu.b THEN (urg - eu.a) / (eu.b - eu.a) ELSE (eu.d - urg) / (eu.d - eu.c) END WHEN 'hombro_izq' THEN CASE WHEN urg <= eu.centro THEN 1.0 ELSE exp(-1.0 * (urg - eu.centro)^2 / (2.0 * eu.sigma^2)) END WHEN 'hombro_der' THEN CASE WHEN urg >= eu.centro THEN 1.0 ELSE exp(-1.0 * (urg - eu.centro)^2 / (2.0 * eu.sigma^2)) END ELSE exp(-1.0 * (urg - eu.centro)^2 / (2.0 * eu.sigma^2)) END AS m_u
WITH t, esc, imp, urg, p, max(CASE WHEN m_i < m_u THEN m_i ELSE m_u END) AS grado
ORDER BY grado DESC, p.nivel ASC
WITH t, esc, imp, urg, collect({n: p.nivel, g: grado}) AS ranking
WITH t, esc, imp, urg, ranking, ranking[0] AS r1, ranking[1] AS r2
WITH t, esc, imp, urg, ranking,
     CASE WHEN r2.g > 0.05 AND r1.g - r2.g < 0.15 AND r2.n < r1.n THEN r2.n ELSE r1.n END AS base,
     (r2.g > 0.05 AND r1.g - r2.g < 0.15) AS frontera
// datos para las excepciones
OPTIONAL MATCH (t)-[:ES_REPORTADO_POR]->(u:Usuario)-[:OCUPA]->(pu:Puesto)
OPTIONAL MATCH (u)-[:TIENE_CARGO]->(cg:Cargo)
OPTIONAL MATCH (t)-[:AFECTA]->(sv:Servicio)
OPTIONAL MATCH (t)-[:DISPONE_DE]->(alt:Alternativa)
OPTIONAL MATCH (t)-[va:VALOR_DE]->(:VariableDifusa {nombre:'alternativa'}) WHERE va.escenario IN [esc, 'base']
OPTIONAL MATCH (t)-[aj:RESULTADO {base:'BR-SM3-VENCIMIENTO', escenario: esc}]->()
OPTIONAL MATCH (sube:Accion {nombre:'SubirUnNivel'}), (marca:Accion {nombre:'MarcarFronteraVencimiento'})
WITH t, esc, imp, urg, ranking, base, frontera, u, pu, cg, sv, alt, aj, sube, marca,
     max(va.valor) AS alt_valor,
     t.interrupcion >= 0.7 AS falla_total,
     exists { (t)-[:OCURRE_EN]->(:EventoCalendario) } AS momento_critico,
     exists { (t)-[:FORMA_PARTE_DE]->(:IncidenteMasivo) } AS agrupado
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
          {r:'RP-M', ef:'prioridad base P' + toString(base) + CASE WHEN frontera THEN ' (frontera, RP-12)' ELSE '' END},
          CASE WHEN frontera THEN {r:'RP-12', ef:'marca de frontera: se toma la mas urgente'} END,
          CASE WHEN aplica_subida THEN {r:'RP-05', ef: CASE WHEN p80 < base THEN 'sube un nivel (ajuste ' + toString(round(aj.valor, 1)) + ')' ELSE 'sin efecto' END} END,
          CASE WHEN aj IS NOT NULL AND NOT aplica_subida AND NOT rp18 THEN {r:'RP-05', ef: CASE WHEN round(aj.valor_norm, 3) >= marca.alpha THEN 'no sube: marca de frontera de vencimiento (ajuste ' + toString(round(aj.valor, 1)) + ')' ELSE 'sin efecto (ajuste ' + toString(round(aj.valor, 1)) + ')' END} END,
          CASE WHEN rp18 THEN {r:'RP-18', ef:'demora desconocida: no sube sola, ajuste ' + toString(round(aj.valor, 1)) + ' en el escenario ' + esc} END,
          CASE WHEN rp06 THEN {r:'RP-06', ef: CASE WHEN p60 > p80 THEN 'maximo P3' ELSE 'sin efecto' END} END,
          CASE WHEN rp01 THEN {r:'RP-01', ef: CASE WHEN p40 < p60 THEN 'minimo P1' ELSE 'sin efecto' END} END,
          CASE WHEN rp02 THEN {r:'RP-02', ef: CASE WHEN p40 < p60 THEN 'minimo P2' ELSE 'sin efecto' END} END,
          CASE WHEN rp04 THEN {r:'RP-04', ef: CASE WHEN p40 < p60 THEN 'minimo P2' ELSE 'sin efecto (RP-11)' END} END,
          CASE WHEN cg IS NOT NULL THEN {r:'RP-03', ef:'marca de atencion inmediata (' + cg.nombre + '), la prioridad no cambia'} END,
          CASE WHEN u.puesto_declarado IS NOT NULL AND u.puesto_declarado <> pu.nombre THEN {r:'RP-14', ef:'vale el padron (' + pu.nombre + '), no el declarado (' + u.puesto_declarado + ')'} END,
          CASE WHEN agrupado THEN {r:'RP-15', ef:'incidente masivo: la prioridad se mantiene'} END
        ] WHERE x IS NOT NULL] AS disparos
MATCH (pf:Prioridad {nivel: p40})
MERGE (t)-[ep:EVALUA_PRIORIDAD {escenario: esc}]->(pf)
SET ep.impacto = imp, ep.urgencia = urg, ep.base = 'P' + toString(base), ep.final = pf.codigo, ep.marcas = marcas,
    ep.grados = [x IN ranking | 'P' + toString(x.n) + '=' + toString(round(x.g, 3))]
WITH t, esc, disparos UNWIND range(0, size(disparos) - 1) AS i
WITH t, esc, disparos[i] AS dsp, i
MATCH (r:Regla {id: dsp.r})
MERGE (t)-[d:DISPARO {regla: dsp.r, escenario: esc}]->(r) SET d.submodulo='SM3', d.orden = 10 + i, d.efecto = dsp.ef;
// RP-07: solicitudes y consultas que no impiden trabajar van a P4
MATCH (t:Ticket) WHERE t.tipo_pedido IN ['solicitud', 'consulta']
MATCH (p4:Prioridad {codigo:'P4'}), (r:Regla {id:'RP-07'})
MERGE (t)-[ep:EVALUA_PRIORIDAD {escenario:'base'}]->(p4) SET ep.base = 'P4', ep.final = 'P4', ep.marcas = []
MERGE (t)-[d:DISPARO {regla:'RP-07', escenario:'base'}]->(r) SET d.submodulo='SM3', d.orden=10, d.efecto='solicitud: P4, se agenda';
// ---- Paso 6b. RP-16: si los escenarios dan prioridades distintas, la mas urgente queda provisoria con marca de supuesto
MATCH (t:Ticket)-[ep:EVALUA_PRIORIDAD]->(p:Prioridad)
WITH t, collect(p) AS ps, collect(ep) AS eps
WITH t, eps, reduce(m = 4, x IN ps | CASE WHEN x.nivel < m THEN x.nivel ELSE m END) AS mejor,
     reduce(m = 1, x IN ps | CASE WHEN x.nivel > m THEN x.nivel ELSE m END) AS peor
WITH t, eps, mejor, peor, reduce(acc = [], e IN eps | acc + e.marcas) AS marcas
MATCH (pf:Prioridad {nivel: mejor})
MERGE (t)-[tp:TIENE_PRIORIDAD]->(pf)
SET tp.provisoria = mejor <> peor, tp.rango = CASE WHEN mejor <> peor THEN ['P' + toString(mejor), 'P' + toString(peor)] ELSE null END,
    t.prioridad_final = pf.codigo, t.prioridad_base = head([e IN eps WHERE e.escenario IN ['base', 'peor'] | e.base]),
    t.prioridad_provisoria = mejor <> peor,
    t.marcas = reduce(acc = [], m IN marcas + CASE WHEN mejor <> peor THEN ['supuesto', 'revision del coordinador'] ELSE [] END | CASE WHEN m IN acc THEN acc ELSE acc + m END),
    t.tiempo_referencia = pf.tiempo_referencia
WITH t, mejor, peor WHERE mejor <> peor
MATCH (r:Regla {id:'RP-16'})
MERGE (t)-[d:DISPARO {regla:'RP-16', escenario:'combinado'}]->(r) SET d.submodulo='SM3', d.orden=30, d.efecto='escenarios P' + toString(mejor) + ' y P' + toString(peor) + ': P' + toString(mejor) + ' provisoria, supuesto y revision del coordinador';

// ---- Paso 7. SM4: escalamiento. RE-01 por prioridad; RE-02 con la urgencia difusa (el grado y la accion quedan separados)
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

