// =====================================================================
// Grupo 7 - 5K9 | PG2: Base de conocimiento del triage de mesa de ayuda
// 05. Instancias: contactos, tickets y evidencias de los casos de inferencia y de prueba
// Neo4j Community 5.26, sin APOC. Cada sentencia termina en punto y coma.
// =====================================================================

// ---- T5: CI-1 Oficina lenta (ticket real T5)
MERGE (u:Usuario {id:'U-T5'}) SET u.puesto_declarado=null WITH u MATCH (p:Puesto {nombre:'Administrativo'}) MERGE (u)-[:OCUPA {fuente:'padron'}]->(p);
MATCH (u:Usuario {id:'U-T5'}) MERGE (ct:Contacto {id:'C-T5'}) SET ct.canal='llamada', ct.relato='El sistema anda muy lento, se traba y el internet esta igual. Les pasa a todos.', ct.fecha=datetime('2026-10-20T09:40:00') MERGE (u)-[:REALIZA]->(ct) MERGE (t:Ticket {id:'T5'}) SET t:Incidente, t.caso='CI-1 Oficina lenta (ticket real T5)', t.tipo_pedido='incidente', t.fecha=datetime('2026-10-20T09:40:00'), t.alcance='un usuario', t.estado_clasificacion='en_curso', t.usuarios_afectados=10, t.interrupcion=0.7, t.tiempo_en_N1=15, t.reasignaciones=0, t.estado_atencion='en N1' MERGE (ct)-[:SE_DIVIDE_EN {regla:'RC-19'}]->(t) MERGE (t)-[:ES_REPORTADO_POR]->(u);
MATCH (t:Ticket {id:'T5'}), (si:Sintoma {nombre:'Anda lento o no tiene conexion'}) MERGE (t)-[:PRESENTA]->(si);
MATCH (t:Ticket {id:'T5'}), (sv:Servicio {nombre:'Red e internet de la oficina'}) MERGE (t)-[:AFECTA]->(sv);
MATCH (t:Ticket {id:'T5'}), (o:Oficina {nombre:'Oficina Lavalle'}) MERGE (pc:PC {numero:'PC-LAV-03'}) MERGE (pc)-[:UBICADA_EN]->(o) MERGE (t)-[:REFIERE_A]->(pc);
MATCH (t:Ticket {id:'T5'}) MERGE (a:Alternativa {id:'ALT-T5'}) SET a.valor=0.1, a.demora_min=null, a.estado='conocida', a.tipo='ninguna' MERGE (t)-[:DISPONE_DE]->(a);
MATCH (t:Ticket {id:'T5'}) MERGE (e:Evidencia {id:'EV-T5-1'}) SET e.origen='declarada', e.resultado='les pasa a todos', e.valor_num=null, e.descripcion='Respuesta a Q1: les pasa a todos en la oficina' MERGE (t)-[:REGISTRA]->(e);
MATCH (t:Ticket {id:'T5'}) MERGE (e:Evidencia {id:'EV-T5-2'}) SET e.origen='verificada', e.resultado=null, e.valor_num=12, e.descripcion='Ping -n 100 a la puerta de enlace: 12 % de perdida' MERGE (t)-[:REGISTRA]->(e);
MATCH (e:Evidencia {id:'EV-T5-2'}), (v:Verificacion {nombre:'Ping a la puerta de enlace'})-[:PRODUCE_CLASE]->(c:ClaseEvidencia) MERGE (v)-[:PRODUJO]->(e) MERGE (e)-[:ES_UN]->(c);
// ---- T5-B: CI-1 reporte similar
MERGE (u:Usuario {id:'U-T5-B'}) SET u.puesto_declarado=null WITH u MATCH (p:Puesto {nombre:'Administrativo'}) MERGE (u)-[:OCUPA {fuente:'padron'}]->(p);
MATCH (u:Usuario {id:'U-T5-B'}) MERGE (ct:Contacto {id:'C-T5-B'}) SET ct.canal='llamada', ct.relato='No me carga nada, anda lentisimo.', ct.fecha=datetime('2026-10-20T09:46:00') MERGE (u)-[:REALIZA]->(ct) MERGE (t:Ticket {id:'T5-B'}) SET t:Incidente, t.caso='CI-1 reporte similar', t.tipo_pedido='incidente', t.fecha=datetime('2026-10-20T09:46:00'), t.alcance='un usuario', t.estado_clasificacion='en_curso', t.usuarios_afectados=10, t.interrupcion=0.7, t.tiempo_en_N1=5, t.reasignaciones=0, t.estado_atencion='en N1' MERGE (ct)-[:SE_DIVIDE_EN {regla:'RC-19'}]->(t) MERGE (t)-[:ES_REPORTADO_POR]->(u);
MATCH (t:Ticket {id:'T5-B'}), (si:Sintoma {nombre:'Anda lento o no tiene conexion'}) MERGE (t)-[:PRESENTA]->(si);
MATCH (t:Ticket {id:'T5-B'}), (sv:Servicio {nombre:'Red e internet de la oficina'}) MERGE (t)-[:AFECTA]->(sv);
MATCH (t:Ticket {id:'T5-B'}), (o:Oficina {nombre:'Oficina Lavalle'}) MERGE (pc:PC {numero:'PC-LAV-07'}) MERGE (pc)-[:UBICADA_EN]->(o) MERGE (t)-[:REFIERE_A]->(pc);
MATCH (t:Ticket {id:'T5-B'}) MERGE (a:Alternativa {id:'ALT-T5-B'}) SET a.valor=0.1, a.demora_min=null, a.estado='conocida', a.tipo='ninguna' MERGE (t)-[:DISPONE_DE]->(a);
// ---- T5-C: CI-1 reporte similar
MERGE (u:Usuario {id:'U-T5-C'}) SET u.puesto_declarado=null WITH u MATCH (p:Puesto {nombre:'Administrativo'}) MERGE (u)-[:OCUPA {fuente:'padron'}]->(p);
MATCH (u:Usuario {id:'U-T5-C'}) MERGE (ct:Contacto {id:'C-T5-C'}) SET ct.canal='llamada', ct.relato='Se corta el sistema a cada rato.', ct.fecha=datetime('2026-10-20T09:51:00') MERGE (u)-[:REALIZA]->(ct) MERGE (t:Ticket {id:'T5-C'}) SET t:Incidente, t.caso='CI-1 reporte similar', t.tipo_pedido='incidente', t.fecha=datetime('2026-10-20T09:51:00'), t.alcance='un usuario', t.estado_clasificacion='en_curso', t.usuarios_afectados=10, t.interrupcion=0.7, t.tiempo_en_N1=5, t.reasignaciones=0, t.estado_atencion='en N1' MERGE (ct)-[:SE_DIVIDE_EN {regla:'RC-19'}]->(t) MERGE (t)-[:ES_REPORTADO_POR]->(u);
MATCH (t:Ticket {id:'T5-C'}), (si:Sintoma {nombre:'Anda lento o no tiene conexion'}) MERGE (t)-[:PRESENTA]->(si);
MATCH (t:Ticket {id:'T5-C'}), (sv:Servicio {nombre:'Red e internet de la oficina'}) MERGE (t)-[:AFECTA]->(sv);
MATCH (t:Ticket {id:'T5-C'}), (o:Oficina {nombre:'Oficina Lavalle'}) MERGE (pc:PC {numero:'PC-LAV-01'}) MERGE (pc)-[:UBICADA_EN]->(o) MERGE (t)-[:REFIERE_A]->(pc);
MATCH (t:Ticket {id:'T5-C'}) MERGE (a:Alternativa {id:'ALT-T5-C'}) SET a.valor=0.1, a.demora_min=null, a.estado='conocida', a.tipo='ninguna' MERGE (t)-[:DISPONE_DE]->(a);
// ---- T5-D: CI-1 reporte similar
MERGE (u:Usuario {id:'U-T5-D'}) SET u.puesto_declarado=null WITH u MATCH (p:Puesto {nombre:'Administrativo'}) MERGE (u)-[:OCUPA {fuente:'padron'}]->(p);
MATCH (u:Usuario {id:'U-T5-D'}) MERGE (ct:Contacto {id:'C-T5-D'}) SET ct.canal='llamada', ct.relato='No tengo internet.', ct.fecha=datetime('2026-10-20T10:02:00') MERGE (u)-[:REALIZA]->(ct) MERGE (t:Ticket {id:'T5-D'}) SET t:Incidente, t.caso='CI-1 reporte similar', t.tipo_pedido='incidente', t.fecha=datetime('2026-10-20T10:02:00'), t.alcance='un usuario', t.estado_clasificacion='en_curso', t.usuarios_afectados=10, t.interrupcion=0.7, t.tiempo_en_N1=5, t.reasignaciones=0, t.estado_atencion='en N1' MERGE (ct)-[:SE_DIVIDE_EN {regla:'RC-19'}]->(t) MERGE (t)-[:ES_REPORTADO_POR]->(u);
MATCH (t:Ticket {id:'T5-D'}), (si:Sintoma {nombre:'Anda lento o no tiene conexion'}) MERGE (t)-[:PRESENTA]->(si);
MATCH (t:Ticket {id:'T5-D'}), (sv:Servicio {nombre:'Red e internet de la oficina'}) MERGE (t)-[:AFECTA]->(sv);
MATCH (t:Ticket {id:'T5-D'}), (o:Oficina {nombre:'Oficina Lavalle'}) MERGE (pc:PC {numero:'PC-LAV-09'}) MERGE (pc)-[:UBICADA_EN]->(o) MERGE (t)-[:REFIERE_A]->(pc);
MATCH (t:Ticket {id:'T5-D'}) MERGE (a:Alternativa {id:'ALT-T5-D'}) SET a.valor=0.1, a.demora_min=null, a.estado='conocida', a.tipo='ninguna' MERGE (t)-[:DISPONE_DE]->(a);
// ---- CT2: CI-2 Puesto clave sin servicio (CT2)
MERGE (u:Usuario {id:'U-CT2'}) SET u.puesto_declarado=null WITH u MATCH (p:Puesto {nombre:'Escaneo central de expedientes'}) MERGE (u)-[:OCUPA {fuente:'padron'}]->(p);
MATCH (u:Usuario {id:'U-CT2'}) MERGE (ct:Contacto {id:'C-CT2'}) SET ct.canal='llamada', ct.relato='La estacion de escaneo central no anda y esta frenado todo el sector.', ct.fecha=datetime('2026-10-21T11:00:00') MERGE (u)-[:REALIZA]->(ct) MERGE (t:Ticket {id:'CT2'}) SET t:Incidente, t.caso='CI-2 Puesto clave sin servicio (CT2)', t.tipo_pedido='incidente', t.fecha=datetime('2026-10-21T11:00:00'), t.alcance='un usuario', t.estado_clasificacion='en_curso', t.usuarios_afectados=1, t.interrupcion=0.9, t.tiempo_en_N1=3, t.reasignaciones=0, t.estado_atencion='en N1' MERGE (ct)-[:SE_DIVIDE_EN {regla:'RC-19'}]->(t) MERGE (t)-[:ES_REPORTADO_POR]->(u);
MATCH (t:Ticket {id:'CT2'}), (si:Sintoma {nombre:'Equipo fuera de servicio'}) MERGE (t)-[:PRESENTA]->(si);
MATCH (t:Ticket {id:'CT2'}), (sv:Servicio {nombre:'Digitalizacion de expedientes'}) MERGE (t)-[:AFECTA]->(sv);
MATCH (t:Ticket {id:'CT2'}), (o:Oficina {nombre:'Sede central - Digitalizacion'}) MERGE (pc:PC {numero:'PC-DIG-01'}) MERGE (pc)-[:UBICADA_EN]->(o) MERGE (t)-[:REFIERE_A]->(pc);
MATCH (t:Ticket {id:'CT2'}) MERGE (a:Alternativa {id:'ALT-CT2'}) SET a.valor=0.1, a.demora_min=240, a.estado='conocida', a.tipo='ninguna' MERGE (t)-[:DISPONE_DE]->(a);
// ---- CT2-X: PT-08 Puesto clave con alternativa desconocida
MERGE (u:Usuario {id:'U-CT2-X'}) SET u.puesto_declarado=null WITH u MATCH (p:Puesto {nombre:'Escaneo central de expedientes'}) MERGE (u)-[:OCUPA {fuente:'padron'}]->(p);
MATCH (u:Usuario {id:'U-CT2-X'}) MERGE (ct:Contacto {id:'C-CT2-X'}) SET ct.canal='llamada', ct.relato='La estacion de escaneo central no anda.', ct.fecha=datetime('2026-10-22T11:00:00') MERGE (u)-[:REALIZA]->(ct) MERGE (t:Ticket {id:'CT2-X'}) SET t:Incidente, t.caso='PT-08 Puesto clave con alternativa desconocida', t.tipo_pedido='incidente', t.fecha=datetime('2026-10-22T11:00:00'), t.alcance='un usuario', t.estado_clasificacion='en_curso', t.usuarios_afectados=1, t.interrupcion=0.9, t.tiempo_en_N1=3, t.reasignaciones=0, t.estado_atencion='en N1' MERGE (ct)-[:SE_DIVIDE_EN {regla:'RC-19'}]->(t) MERGE (t)-[:ES_REPORTADO_POR]->(u);
MATCH (t:Ticket {id:'CT2-X'}), (si:Sintoma {nombre:'Equipo fuera de servicio'}) MERGE (t)-[:PRESENTA]->(si);
MATCH (t:Ticket {id:'CT2-X'}), (sv:Servicio {nombre:'Digitalizacion de expedientes'}) MERGE (t)-[:AFECTA]->(sv);
MATCH (t:Ticket {id:'CT2-X'}), (o:Oficina {nombre:'Sede central - Digitalizacion'}) MERGE (pc:PC {numero:'PC-DIG-02'}) MERGE (pc)-[:UBICADA_EN]->(o) MERGE (t)-[:REFIERE_A]->(pc);
MATCH (t:Ticket {id:'CT2-X'}) MERGE (a:Alternativa {id:'ALT-CT2-X'}) SET a.valor=null, a.demora_min=null, a.estado='desconocida', a.tipo='desconocida' MERGE (t)-[:DISPONE_DE]->(a);
// ---- CT5: CI-3 Error HTTP 500 en el cierre (CT5)
MERGE (u:Usuario {id:'U-CT5'}) SET u.puesto_declarado=null WITH u MATCH (p:Puesto {nombre:'Administrativo'}) MERGE (u)-[:OCUPA {fuente:'padron'}]->(p);
MATCH (u:Usuario {id:'U-CT5'}), (cg:Cargo {nombre:'Gerente'}) MERGE (u)-[:TIENE_CARGO {fuente:'padron'}]->(cg);
MATCH (u:Usuario {id:'U-CT5'}) MERGE (ct:Contacto {id:'C-CT5'}) SET ct.canal='llamada', ct.relato='La facturacion da error 500 al cerrar el mes.', ct.fecha=datetime('2026-10-30T16:20:00') MERGE (u)-[:REALIZA]->(ct) MERGE (t:Ticket {id:'CT5'}) SET t:Incidente, t.caso='CI-3 Error HTTP 500 en el cierre (CT5)', t.tipo_pedido='incidente', t.fecha=datetime('2026-10-30T16:20:00'), t.alcance='un usuario', t.estado_clasificacion='en_curso', t.usuarios_afectados=12, t.interrupcion=0.9, t.tiempo_en_N1=10, t.reasignaciones=0, t.estado_atencion='en N1' MERGE (ct)-[:SE_DIVIDE_EN {regla:'RC-19'}]->(t) MERGE (t)-[:ES_REPORTADO_POR]->(u);
MATCH (t:Ticket {id:'CT5'}), (si:Sintoma {nombre:'Cartel de error en un sistema corporativo'}) MERGE (t)-[:PRESENTA]->(si);
MATCH (t:Ticket {id:'CT5'}), (sv:Servicio {nombre:'Facturacion'}) MERGE (t)-[:AFECTA]->(sv);
MATCH (t:Ticket {id:'CT5'}), (o:Oficina {nombre:'Sede central - Facturacion'}) MERGE (pc:PC {numero:'PC-FAC-12'}) MERGE (pc)-[:UBICADA_EN]->(o) MERGE (t)-[:REFIERE_A]->(pc);
MATCH (t:Ticket {id:'CT5'}) MERGE (a:Alternativa {id:'ALT-CT5'}) SET a.valor=0.1, a.demora_min=null, a.estado='conocida', a.tipo='ninguna' MERGE (t)-[:DISPONE_DE]->(a);
MATCH (t:Ticket {id:'CT5'}) MERGE (e:Evidencia {id:'EV-CT5-1'}) SET e.origen='verificada', e.resultado='trafica', e.valor_num=0, e.descripcion='Ping a la PC: trafica sin perdidas' MERGE (t)-[:REGISTRA]->(e);
MATCH (e:Evidencia {id:'EV-CT5-1'}), (v:Verificacion {nombre:'Ping a la PC'})-[:PRODUCE_CLASE]->(c:ClaseEvidencia) MERGE (v)-[:PRODUJO]->(e) MERGE (e)-[:ES_UN]->(c);
MATCH (t:Ticket {id:'CT5'}) MERGE (e:Evidencia {id:'EV-CT5-2'}) SET e.origen='verificada', e.resultado='el error persiste', e.valor_num=null, e.descripcion='Se cerro la sesion y se reabrio: el error persiste' MERGE (t)-[:REGISTRA]->(e);
MATCH (e:Evidencia {id:'EV-CT5-2'}), (v:Verificacion {nombre:'Cerrar sesion y reabrir la aplicacion'})-[:PRODUCE_CLASE]->(c:ClaseEvidencia) MERGE (v)-[:PRODUJO]->(e) MERGE (e)-[:ES_UN]->(c);
MATCH (t:Ticket {id:'CT5'}) MERGE (e:Evidencia {id:'EV-CT5-3'}) SET e.origen='verificada', e.resultado='HTTP 500', e.valor_num=null, e.descripcion='Captura del error HTTP 500 al confirmar el cierre' MERGE (t)-[:REGISTRA]->(e);
MATCH (e:Evidencia {id:'EV-CT5-3'}), (v:Verificacion {nombre:'Captura del error'})-[:PRODUCE_CLASE]->(c:ClaseEvidencia) MERGE (v)-[:PRODUJO]->(e) MERGE (e)-[:ES_UN]->(c);
// ---- T1: PT-03 Cuenta bloqueada (T1)
MERGE (u:Usuario {id:'U-T1'}) SET u.puesto_declarado='Ventanilla de atencion comercial' WITH u MATCH (p:Puesto {nombre:'Administrativo'}) MERGE (u)-[:OCUPA {fuente:'padron'}]->(p);
MATCH (u:Usuario {id:'U-T1'}) MERGE (ct:Contacto {id:'C-T1'}) SET ct.canal='llamada', ct.relato='No puedo ingresar al sistema, se me bloqueo la cuenta.', ct.fecha=datetime('2026-10-20T08:15:00') MERGE (u)-[:REALIZA]->(ct) MERGE (t:Ticket {id:'T1'}) SET t:Incidente, t.caso='PT-03 Cuenta bloqueada (T1)', t.tipo_pedido='incidente', t.fecha=datetime('2026-10-20T08:15:00'), t.alcance='un usuario', t.estado_clasificacion='en_curso', t.usuarios_afectados=1, t.interrupcion=0.9, t.tiempo_en_N1=4, t.reasignaciones=0, t.estado_atencion='en N1' MERGE (ct)-[:SE_DIVIDE_EN {regla:'RC-19'}]->(t) MERGE (t)-[:ES_REPORTADO_POR]->(u);
MATCH (t:Ticket {id:'T1'}), (si:Sintoma {nombre:'No puede iniciar sesion'}) MERGE (t)-[:PRESENTA]->(si);
MATCH (t:Ticket {id:'T1'}), (sv:Servicio {nombre:'Inicio de sesion de Windows'}) MERGE (t)-[:AFECTA]->(sv);
MATCH (t:Ticket {id:'T1'}), (o:Oficina {nombre:'Oficina Godoy Cruz'}) MERGE (pc:PC {numero:'PC-GC-04'}) MERGE (pc)-[:UBICADA_EN]->(o) MERGE (t)-[:REFIERE_A]->(pc);
MATCH (t:Ticket {id:'T1'}) MERGE (a:Alternativa {id:'ALT-T1'}) SET a.valor=0.1, a.demora_min=null, a.estado='conocida', a.tipo='ninguna' MERGE (t)-[:DISPONE_DE]->(a);
MATCH (t:Ticket {id:'T1'}) MERGE (e:Evidencia {id:'EV-T1-1'}) SET e.origen='verificada', e.resultado='cuenta bloqueada', e.valor_num=null, e.descripcion='AD: cuenta bloqueada por intentos fallidos' MERGE (t)-[:REGISTRA]->(e);
MATCH (e:Evidencia {id:'EV-T1-1'}), (v:Verificacion {nombre:'Consulta en AD'})-[:PRODUCE_CLASE]->(c:ClaseEvidencia) MERGE (v)-[:PRODUJO]->(e) MERGE (e)-[:ES_UN]->(c);
// ---- EJ2: PT-04 Ping dudoso con un solo usuario
MERGE (u:Usuario {id:'U-EJ2'}) SET u.puesto_declarado=null WITH u MATCH (p:Puesto {nombre:'Administrativo'}) MERGE (u)-[:OCUPA {fuente:'padron'}]->(p);
MATCH (u:Usuario {id:'U-EJ2'}) MERGE (ct:Contacto {id:'C-EJ2'}) SET ct.canal='llamada', ct.relato='No tengo conexion, a veces vuelve.', ct.fecha=datetime('2026-10-23T12:00:00') MERGE (u)-[:REALIZA]->(ct) MERGE (t:Ticket {id:'EJ2'}) SET t:Incidente, t.caso='PT-04 Ping dudoso con un solo usuario', t.tipo_pedido='incidente', t.fecha=datetime('2026-10-23T12:00:00'), t.alcance='un usuario', t.estado_clasificacion='en_curso', t.usuarios_afectados=1, t.interrupcion=0.7, t.tiempo_en_N1=12, t.reasignaciones=0, t.estado_atencion='en N1' MERGE (ct)-[:SE_DIVIDE_EN {regla:'RC-19'}]->(t) MERGE (t)-[:ES_REPORTADO_POR]->(u);
MATCH (t:Ticket {id:'EJ2'}), (si:Sintoma {nombre:'Anda lento o no tiene conexion'}) MERGE (t)-[:PRESENTA]->(si);
MATCH (t:Ticket {id:'EJ2'}), (sv:Servicio {nombre:'Red e internet de la oficina'}) MERGE (t)-[:AFECTA]->(sv);
MATCH (t:Ticket {id:'EJ2'}), (o:Oficina {nombre:'Oficina Godoy Cruz'}) MERGE (pc:PC {numero:'PC-GC-08'}) MERGE (pc)-[:UBICADA_EN]->(o) MERGE (t)-[:REFIERE_A]->(pc);
MATCH (t:Ticket {id:'EJ2'}) MERGE (a:Alternativa {id:'ALT-EJ2'}) SET a.valor=0.1, a.demora_min=null, a.estado='conocida', a.tipo='ninguna' MERGE (t)-[:DISPONE_DE]->(a);
MATCH (t:Ticket {id:'EJ2'}) MERGE (e:Evidencia {id:'EV-EJ2-1'}) SET e.origen='verificada', e.resultado=null, e.valor_num=8, e.descripcion='Ping -n 100 a la puerta de enlace: 8 % de perdida' MERGE (t)-[:REGISTRA]->(e);
MATCH (e:Evidencia {id:'EV-EJ2-1'}), (v:Verificacion {nombre:'Ping a la puerta de enlace'})-[:PRODUCE_CLASE]->(c:ClaseEvidencia) MERGE (v)-[:PRODUJO]->(e) MERGE (e)-[:ES_UN]->(c);
// ---- EJ3: PT-05 PC lenta con 4 dias encendida
MERGE (u:Usuario {id:'U-EJ3'}) SET u.puesto_declarado=null WITH u MATCH (p:Puesto {nombre:'Administrativo'}) MERGE (u)-[:OCUPA {fuente:'padron'}]->(p);
MATCH (u:Usuario {id:'U-EJ3'}) MERGE (ct:Contacto {id:'C-EJ3'}) SET ct.canal='llamada', ct.relato='La PC anda lenta y el Excel no abre.', ct.fecha=datetime('2026-10-23T15:00:00') MERGE (u)-[:REALIZA]->(ct) MERGE (t:Ticket {id:'EJ3'}) SET t:Incidente, t.caso='PT-05 PC lenta con 4 dias encendida', t.tipo_pedido='incidente', t.fecha=datetime('2026-10-23T15:00:00'), t.alcance='un usuario', t.estado_clasificacion='en_curso', t.usuarios_afectados=1, t.interrupcion=0.5, t.tiempo_en_N1=8, t.reasignaciones=0, t.estado_atencion='en N1' MERGE (ct)-[:SE_DIVIDE_EN {regla:'RC-19'}]->(t) MERGE (t)-[:ES_REPORTADO_POR]->(u);
MATCH (t:Ticket {id:'EJ3'}), (si:Sintoma {nombre:'PC lenta o aplicacion que no abre'}) MERGE (t)-[:PRESENTA]->(si);
MATCH (t:Ticket {id:'EJ3'}), (sv:Servicio {nombre:'Sistema comercial'}) MERGE (t)-[:AFECTA]->(sv);
MATCH (t:Ticket {id:'EJ3'}), (o:Oficina {nombre:'Oficina Godoy Cruz'}) MERGE (pc:PC {numero:'PC-GC-02'}) MERGE (pc)-[:UBICADA_EN]->(o) MERGE (t)-[:REFIERE_A]->(pc);
MATCH (t:Ticket {id:'EJ3'}) MERGE (a:Alternativa {id:'ALT-EJ3'}) SET a.valor=0.5, a.demora_min=45, a.estado='conocida', a.tipo='con demora' MERGE (t)-[:DISPONE_DE]->(a);
MATCH (t:Ticket {id:'EJ3'}) MERGE (e:Evidencia {id:'EV-EJ3-1'}) SET e.origen='verificada', e.resultado=null, e.valor_num=4, e.descripcion='Script de dias encendida: 4 dias' MERGE (t)-[:REGISTRA]->(e);
MATCH (e:Evidencia {id:'EV-EJ3-1'}), (v:Verificacion {nombre:'Revision remota de la PC'})-[:PRODUCE_CLASE]->(c:ClaseEvidencia) MERGE (v)-[:PRODUJO]->(e) MERGE (e)-[:ES_UN]->(c);
// ---- TK007: PT-06 Caso limite: 35 minutos en N1
MERGE (u:Usuario {id:'U-TK007'}) SET u.puesto_declarado=null WITH u MATCH (p:Puesto {nombre:'Administrativo'}) MERGE (u)-[:OCUPA {fuente:'padron'}]->(p);
MATCH (u:Usuario {id:'U-TK007'}) MERGE (ct:Contacto {id:'C-TK007'}) SET ct.canal='llamada', ct.relato='El sistema comercial no responde.', ct.fecha=datetime('2026-10-24T09:00:00') MERGE (u)-[:REALIZA]->(ct) MERGE (t:Ticket {id:'TK007'}) SET t:Incidente, t.caso='PT-06 Caso limite: 35 minutos en N1', t.tipo_pedido='incidente', t.fecha=datetime('2026-10-24T09:00:00'), t.alcance='un usuario', t.estado_clasificacion='en_curso', t.usuarios_afectados=1, t.interrupcion=0.9, t.tiempo_en_N1=35, t.reasignaciones=0, t.estado_atencion='en N1' MERGE (ct)-[:SE_DIVIDE_EN {regla:'RC-19'}]->(t) MERGE (t)-[:ES_REPORTADO_POR]->(u);
MATCH (t:Ticket {id:'TK007'}), (si:Sintoma {nombre:'Cartel de error en un sistema corporativo'}) MERGE (t)-[:PRESENTA]->(si);
MATCH (t:Ticket {id:'TK007'}), (sv:Servicio {nombre:'Sistema comercial'}) MERGE (t)-[:AFECTA]->(sv);
MATCH (t:Ticket {id:'TK007'}), (o:Oficina {nombre:'Oficina Godoy Cruz'}) MERGE (pc:PC {numero:'PC-GC-05'}) MERGE (pc)-[:UBICADA_EN]->(o) MERGE (t)-[:REFIERE_A]->(pc);
MATCH (t:Ticket {id:'TK007'}) MERGE (a:Alternativa {id:'ALT-TK007'}) SET a.valor=0.5, a.demora_min=45, a.estado='conocida', a.tipo='con demora' MERGE (t)-[:DISPONE_DE]->(a);
// ---- TK033: PT-07 Contraste: 33 minutos en N1
MERGE (u:Usuario {id:'U-TK033'}) SET u.puesto_declarado=null WITH u MATCH (p:Puesto {nombre:'Administrativo'}) MERGE (u)-[:OCUPA {fuente:'padron'}]->(p);
MATCH (u:Usuario {id:'U-TK033'}) MERGE (ct:Contacto {id:'C-TK033'}) SET ct.canal='llamada', ct.relato='El sistema comercial no responde.', ct.fecha=datetime('2026-10-24T11:00:00') MERGE (u)-[:REALIZA]->(ct) MERGE (t:Ticket {id:'TK033'}) SET t:Incidente, t.caso='PT-07 Contraste: 33 minutos en N1', t.tipo_pedido='incidente', t.fecha=datetime('2026-10-24T11:00:00'), t.alcance='un usuario', t.estado_clasificacion='en_curso', t.usuarios_afectados=1, t.interrupcion=0.9, t.tiempo_en_N1=33, t.reasignaciones=0, t.estado_atencion='en N1' MERGE (ct)-[:SE_DIVIDE_EN {regla:'RC-19'}]->(t) MERGE (t)-[:ES_REPORTADO_POR]->(u);
MATCH (t:Ticket {id:'TK033'}), (si:Sintoma {nombre:'Cartel de error en un sistema corporativo'}) MERGE (t)-[:PRESENTA]->(si);
MATCH (t:Ticket {id:'TK033'}), (sv:Servicio {nombre:'Sistema comercial'}) MERGE (t)-[:AFECTA]->(sv);
MATCH (t:Ticket {id:'TK033'}), (o:Oficina {nombre:'Oficina Godoy Cruz'}) MERGE (pc:PC {numero:'PC-GC-06'}) MERGE (pc)-[:UBICADA_EN]->(o) MERGE (t)-[:REFIERE_A]->(pc);
MATCH (t:Ticket {id:'TK033'}) MERGE (a:Alternativa {id:'ALT-TK033'}) SET a.valor=0.5, a.demora_min=45, a.estado='conocida', a.tipo='con demora' MERGE (t)-[:DISPONE_DE]->(a);
// ---- V060: PT-09 Vencimiento en 60 min sin alternativa
MERGE (u:Usuario {id:'U-V060'}) SET u.puesto_declarado=null WITH u MATCH (p:Puesto {nombre:'Administrativo'}) MERGE (u)-[:OCUPA {fuente:'padron'}]->(p);
MATCH (u:Usuario {id:'U-V060'}) MERGE (ct:Contacto {id:'C-V060'}) SET ct.canal='llamada', ct.relato='Tengo que presentar un tramite que vence en una hora y no anda el sistema.', ct.fecha=datetime('2026-10-26T12:00:00') MERGE (u)-[:REALIZA]->(ct) MERGE (t:Ticket {id:'V060'}) SET t:Incidente, t.caso='PT-09 Vencimiento en 60 min sin alternativa', t.tipo_pedido='incidente', t.fecha=datetime('2026-10-26T12:00:00'), t.alcance='un usuario', t.estado_clasificacion='en_curso', t.usuarios_afectados=1, t.interrupcion=0.9, t.tiempo_en_N1=5, t.reasignaciones=0, t.estado_atencion='en N1' MERGE (ct)-[:SE_DIVIDE_EN {regla:'RC-19'}]->(t) MERGE (t)-[:ES_REPORTADO_POR]->(u);
MATCH (t:Ticket {id:'V060'}), (si:Sintoma {nombre:'Cartel de error en un sistema corporativo'}) MERGE (t)-[:PRESENTA]->(si);
MATCH (t:Ticket {id:'V060'}), (sv:Servicio {nombre:'Sistema comercial'}) MERGE (t)-[:AFECTA]->(sv);
MATCH (t:Ticket {id:'V060'}), (o:Oficina {nombre:'Oficina Godoy Cruz'}) MERGE (pc:PC {numero:'PC-GC-10'}) MERGE (pc)-[:UBICADA_EN]->(o) MERGE (t)-[:REFIERE_A]->(pc);
MATCH (t:Ticket {id:'V060'}) MERGE (a:Alternativa {id:'ALT-V060'}) SET a.valor=0.1, a.demora_min=180, a.estado='conocida', a.tipo='ninguna' MERGE (t)-[:DISPONE_DE]->(a);
MATCH (t:Ticket {id:'V060'}) MERGE (v:Vencimiento {id:'VTO-V060'}) SET v.minutos_restantes=60, v.verificado=true MERGE (t)-[:TIENE_VENCIMIENTO]->(v);
// ---- V119: PT-10 Vencimiento en 119 min
MERGE (u:Usuario {id:'U-V119'}) SET u.puesto_declarado=null WITH u MATCH (p:Puesto {nombre:'Administrativo'}) MERGE (u)-[:OCUPA {fuente:'padron'}]->(p);
MATCH (u:Usuario {id:'U-V119'}) MERGE (ct:Contacto {id:'C-V119'}) SET ct.canal='llamada', ct.relato='Vence un tramite en dos horas.', ct.fecha=datetime('2026-10-28T09:00:00') MERGE (u)-[:REALIZA]->(ct) MERGE (t:Ticket {id:'V119'}) SET t:Incidente, t.caso='PT-10 Vencimiento en 119 min', t.tipo_pedido='incidente', t.fecha=datetime('2026-10-28T09:00:00'), t.alcance='un usuario', t.estado_clasificacion='en_curso', t.usuarios_afectados=1, t.interrupcion=0.9, t.tiempo_en_N1=5, t.reasignaciones=0, t.estado_atencion='en N1' MERGE (ct)-[:SE_DIVIDE_EN {regla:'RC-19'}]->(t) MERGE (t)-[:ES_REPORTADO_POR]->(u);
MATCH (t:Ticket {id:'V119'}), (si:Sintoma {nombre:'Cartel de error en un sistema corporativo'}) MERGE (t)-[:PRESENTA]->(si);
MATCH (t:Ticket {id:'V119'}), (sv:Servicio {nombre:'Sistema comercial'}) MERGE (t)-[:AFECTA]->(sv);
MATCH (t:Ticket {id:'V119'}), (o:Oficina {nombre:'Oficina Godoy Cruz'}) MERGE (pc:PC {numero:'PC-GC-11'}) MERGE (pc)-[:UBICADA_EN]->(o) MERGE (t)-[:REFIERE_A]->(pc);
MATCH (t:Ticket {id:'V119'}) MERGE (a:Alternativa {id:'ALT-V119'}) SET a.valor=0.1, a.demora_min=240, a.estado='conocida', a.tipo='ninguna' MERGE (t)-[:DISPONE_DE]->(a);
MATCH (t:Ticket {id:'V119'}) MERGE (v:Vencimiento {id:'VTO-V119'}) SET v.minutos_restantes=119, v.verificado=true MERGE (t)-[:TIENE_VENCIMIENTO]->(v);
// ---- V121: PT-11 Vencimiento en 121 min
MERGE (u:Usuario {id:'U-V121'}) SET u.puesto_declarado=null WITH u MATCH (p:Puesto {nombre:'Administrativo'}) MERGE (u)-[:OCUPA {fuente:'padron'}]->(p);
MATCH (u:Usuario {id:'U-V121'}) MERGE (ct:Contacto {id:'C-V121'}) SET ct.canal='llamada', ct.relato='Vence un tramite en dos horas.', ct.fecha=datetime('2026-10-28T13:00:00') MERGE (u)-[:REALIZA]->(ct) MERGE (t:Ticket {id:'V121'}) SET t:Incidente, t.caso='PT-11 Vencimiento en 121 min', t.tipo_pedido='incidente', t.fecha=datetime('2026-10-28T13:00:00'), t.alcance='un usuario', t.estado_clasificacion='en_curso', t.usuarios_afectados=1, t.interrupcion=0.9, t.tiempo_en_N1=5, t.reasignaciones=0, t.estado_atencion='en N1' MERGE (ct)-[:SE_DIVIDE_EN {regla:'RC-19'}]->(t) MERGE (t)-[:ES_REPORTADO_POR]->(u);
MATCH (t:Ticket {id:'V121'}), (si:Sintoma {nombre:'Cartel de error en un sistema corporativo'}) MERGE (t)-[:PRESENTA]->(si);
MATCH (t:Ticket {id:'V121'}), (sv:Servicio {nombre:'Sistema comercial'}) MERGE (t)-[:AFECTA]->(sv);
MATCH (t:Ticket {id:'V121'}), (o:Oficina {nombre:'Oficina Godoy Cruz'}) MERGE (pc:PC {numero:'PC-GC-12'}) MERGE (pc)-[:UBICADA_EN]->(o) MERGE (t)-[:REFIERE_A]->(pc);
MATCH (t:Ticket {id:'V121'}) MERGE (a:Alternativa {id:'ALT-V121'}) SET a.valor=0.1, a.demora_min=240, a.estado='conocida', a.tipo='ninguna' MERGE (t)-[:DISPONE_DE]->(a);
MATCH (t:Ticket {id:'V121'}) MERGE (v:Vencimiento {id:'VTO-V121'}) SET v.minutos_restantes=121, v.verificado=true MERGE (t)-[:TIENE_VENCIMIENTO]->(v);
// ---- VDES: PT-12 Vencimiento con demora desconocida
MERGE (u:Usuario {id:'U-VDES'}) SET u.puesto_declarado=null WITH u MATCH (p:Puesto {nombre:'Administrativo'}) MERGE (u)-[:OCUPA {fuente:'padron'}]->(p);
MATCH (u:Usuario {id:'U-VDES'}) MERGE (ct:Contacto {id:'C-VDES'}) SET ct.canal='llamada', ct.relato='Vence un tramite en una hora; no se si me pueden pasar a otra PC.', ct.fecha=datetime('2026-10-29T10:00:00') MERGE (u)-[:REALIZA]->(ct) MERGE (t:Ticket {id:'VDES'}) SET t:Incidente, t.caso='PT-12 Vencimiento con demora desconocida', t.tipo_pedido='incidente', t.fecha=datetime('2026-10-29T10:00:00'), t.alcance='un usuario', t.estado_clasificacion='en_curso', t.usuarios_afectados=1, t.interrupcion=0.9, t.tiempo_en_N1=5, t.reasignaciones=0, t.estado_atencion='en N1' MERGE (ct)-[:SE_DIVIDE_EN {regla:'RC-19'}]->(t) MERGE (t)-[:ES_REPORTADO_POR]->(u);
MATCH (t:Ticket {id:'VDES'}), (si:Sintoma {nombre:'Cartel de error en un sistema corporativo'}) MERGE (t)-[:PRESENTA]->(si);
MATCH (t:Ticket {id:'VDES'}), (sv:Servicio {nombre:'Sistema comercial'}) MERGE (t)-[:AFECTA]->(sv);
MATCH (t:Ticket {id:'VDES'}), (o:Oficina {nombre:'Oficina Godoy Cruz'}) MERGE (pc:PC {numero:'PC-GC-13'}) MERGE (pc)-[:UBICADA_EN]->(o) MERGE (t)-[:REFIERE_A]->(pc);
MATCH (t:Ticket {id:'VDES'}) MERGE (a:Alternativa {id:'ALT-VDES'}) SET a.valor=null, a.demora_min=null, a.estado='desconocida', a.tipo='desconocida' MERGE (t)-[:DISPONE_DE]->(a);
MATCH (t:Ticket {id:'VDES'}) MERGE (v:Vencimiento {id:'VTO-VDES'}) SET v.minutos_restantes=60, v.verificado=true MERGE (t)-[:TIENE_VENCIMIENTO]->(v);
// ---- T6: PT-13 Permisos de carpeta (T6)
MERGE (u:Usuario {id:'U-T6'}) SET u.puesto_declarado=null WITH u MATCH (p:Puesto {nombre:'Administrativo'}) MERGE (u)-[:OCUPA {fuente:'padron'}]->(p);
MATCH (u:Usuario {id:'U-T6'}) MERGE (ct:Contacto {id:'C-T6'}) SET ct.canal='llamada', ct.relato='No tengo permisos para abrir una carpeta que me compartieron.', ct.fecha=datetime('2026-10-20T11:30:00') MERGE (u)-[:REALIZA]->(ct) MERGE (t:Ticket {id:'T6'}) SET t:Solicitud, t.caso='PT-13 Permisos de carpeta (T6)', t.tipo_pedido='solicitud', t.fecha=datetime('2026-10-20T11:30:00'), t.alcance='un usuario', t.estado_clasificacion='en_curso', t.usuarios_afectados=1, t.interrupcion=0.9, t.tiempo_en_N1=5, t.reasignaciones=0, t.estado_atencion='en N1' MERGE (ct)-[:SE_DIVIDE_EN {regla:'RC-19'}]->(t) MERGE (t)-[:ES_REPORTADO_POR]->(u);
MATCH (t:Ticket {id:'T6'}), (si:Sintoma {nombre:'No puede abrir una carpeta compartida'}) MERGE (t)-[:PRESENTA]->(si);
MATCH (t:Ticket {id:'T6'}), (sv:Servicio {nombre:'Carpetas compartidas'}) MERGE (t)-[:AFECTA]->(sv);
MATCH (t:Ticket {id:'T6'}), (o:Oficina {nombre:'Oficina Godoy Cruz'}) MERGE (pc:PC {numero:'PC-GC-03'}) MERGE (pc)-[:UBICADA_EN]->(o) MERGE (t)-[:REFIERE_A]->(pc);
MATCH (t:Ticket {id:'T6'}) MERGE (a:Alternativa {id:'ALT-T6'}) SET a.valor=0.9, a.demora_min=0, a.estado='conocida', a.tipo='respaldo configurado' MERGE (t)-[:DISPONE_DE]->(a);
MATCH (t:Ticket {id:'T6'}) MERGE (e:Evidencia {id:'EV-T6-1'}) SET e.origen='verificada', e.resultado='corte antes de la carpeta', e.valor_num=null, e.descripcion='La ruta se corta en \\\\srv\\compartido\\area antes de la carpeta' MERGE (t)-[:REGISTRA]->(e);
MATCH (e:Evidencia {id:'EV-T6-1'}), (v:Verificacion {nombre:'Recorrido de la ruta'})-[:PRODUCE_CLASE]->(c:ClaseEvidencia) MERGE (v)-[:PRODUJO]->(e) MERGE (e)-[:ES_UN]->(c);
// ---- HW1: PT-14 Evidencia fisica sin equipo confirmado
MERGE (u:Usuario {id:'U-HW1'}) SET u.puesto_declarado=null WITH u MATCH (p:Puesto {nombre:'Administrativo'}) MERGE (u)-[:OCUPA {fuente:'padron'}]->(p);
MATCH (u:Usuario {id:'U-HW1'}) MERGE (ct:Contacto {id:'C-HW1'}) SET ct.canal='llamada', ct.relato='La PC no prende.', ct.fecha=datetime('2026-10-27T10:00:00') MERGE (u)-[:REALIZA]->(ct) MERGE (t:Ticket {id:'HW1'}) SET t:Incidente, t.caso='PT-14 Evidencia fisica sin equipo confirmado', t.tipo_pedido='incidente', t.fecha=datetime('2026-10-27T10:00:00'), t.alcance='un usuario', t.estado_clasificacion='en_curso', t.usuarios_afectados=1, t.interrupcion=0.9, t.tiempo_en_N1=5, t.reasignaciones=0, t.estado_atencion='en N1' MERGE (ct)-[:SE_DIVIDE_EN {regla:'RC-19'}]->(t) MERGE (t)-[:ES_REPORTADO_POR]->(u);
MATCH (t:Ticket {id:'HW1'}), (si:Sintoma {nombre:'Equipo fuera de servicio'}) MERGE (t)-[:PRESENTA]->(si);
MATCH (t:Ticket {id:'HW1'}), (sv:Servicio {nombre:'Sistema comercial'}) MERGE (t)-[:AFECTA]->(sv);
MATCH (t:Ticket {id:'HW1'}), (o:Oficina {nombre:'Oficina Godoy Cruz'}) MERGE (pc:PC {numero:'PC-GC-14'}) MERGE (pc)-[:UBICADA_EN]->(o) MERGE (t)-[:REFIERE_A]->(pc);
MATCH (t:Ticket {id:'HW1'}) MERGE (a:Alternativa {id:'ALT-HW1'}) SET a.valor=0.9, a.demora_min=10, a.estado='conocida', a.tipo='respaldo configurado' MERGE (t)-[:DISPONE_DE]->(a);
MATCH (t:Ticket {id:'HW1'}) MERGE (e:Evidencia {id:'EV-HW1-1'}) SET e.origen='verificada', e.resultado='no enciende', e.valor_num=null, e.descripcion='Prueba de encendido remota y con el usuario: no enciende' MERGE (t)-[:REGISTRA]->(e);
MATCH (e:Evidencia {id:'EV-HW1-1'}), (v:Verificacion {nombre:'Prueba de encendido'})-[:PRODUCE_CLASE]->(c:ClaseEvidencia) MERGE (v)-[:PRODUJO]->(e) MERGE (e)-[:ES_UN]->(c);
