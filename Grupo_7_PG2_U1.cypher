// =====================================================================
// Grupo 7 - 5K9 | Inteligencia Artificial, UTN FRM
// PG2: Implementacion de la base de conocimiento en Neo4j (script unico)
// Contiene los scripts 00 a 07 en orden. Neo4j 5 Community, sin APOC.
// Ejecucion: Neo4j Browser con "Enable multi statement query editor", o
//            cypher-shell -u neo4j -p <clave> -f Grupo_7_PG2_U1.cypher
// =====================================================================

// #####################################################################
// Archivo: 00_limpieza_restricciones.cypher
// #####################################################################
// =====================================================================
// Grupo 7 - 5K9 | PG2: Base de conocimiento del triage de mesa de ayuda
// 00. Limpieza inicial y restricciones
// Neo4j Community 5.26, sin APOC. Cada sentencia termina en punto y coma.
// =====================================================================

MATCH (n) DETACH DELETE n;

CREATE CONSTRAINT ticket_id IF NOT EXISTS FOR (n:Ticket) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT regla_id IF NOT EXISTS FOR (n:Regla) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT regladifusa_id IF NOT EXISTS FOR (n:ReglaDifusa) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT variabledifusa_nombre IF NOT EXISTS FOR (n:VariableDifusa) REQUIRE n.nombre IS UNIQUE;
CREATE CONSTRAINT basereglas_id IF NOT EXISTS FOR (n:BaseReglas) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT frame_nombre IF NOT EXISTS FOR (n:Frame) REQUIRE n.nombre IS UNIQUE;
CREATE CONSTRAINT submodulo_id IF NOT EXISTS FOR (n:Submodulo) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT evidencia_id IF NOT EXISTS FOR (n:Evidencia) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT subcategoria_nombre IF NOT EXISTS FOR (n:Subcategoria) REQUIRE n.nombre IS UNIQUE;
CREATE CONSTRAINT categoria_nombre IF NOT EXISTS FOR (n:Categoria) REQUIRE n.nombre IS UNIQUE;
CREATE CONSTRAINT equiporesolutor_nombre IF NOT EXISTS FOR (n:EquipoResolutor) REQUIRE n.nombre IS UNIQUE;
CREATE CONSTRAINT prioridad_codigo IF NOT EXISTS FOR (n:Prioridad) REQUIRE n.codigo IS UNIQUE;
CREATE CONSTRAINT hipotesis_nombre IF NOT EXISTS FOR (n:Hipotesis) REQUIRE n.nombre IS UNIQUE;
CREATE CONSTRAINT servicio_nombre IF NOT EXISTS FOR (n:Servicio) REQUIRE n.nombre IS UNIQUE;
CREATE CONSTRAINT puesto_nombre IF NOT EXISTS FOR (n:Puesto) REQUIRE n.nombre IS UNIQUE;
CREATE CONSTRAINT oficina_nombre IF NOT EXISTS FOR (n:Oficina) REQUIRE n.nombre IS UNIQUE;
CREATE CONSTRAINT accion_nombre IF NOT EXISTS FOR (n:Accion) REQUIRE n.nombre IS UNIQUE;
CREATE CONSTRAINT usuario_id IF NOT EXISTS FOR (n:Usuario) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT pc_numero IF NOT EXISTS FOR (n:PC) REQUIRE n.numero IS UNIQUE;
CREATE CONSTRAINT sintoma_nombre IF NOT EXISTS FOR (n:Sintoma) REQUIRE n.nombre IS UNIQUE;
CREATE CONSTRAINT verificacion_nombre IF NOT EXISTS FOR (n:Verificacion) REQUIRE n.nombre IS UNIQUE;
CREATE INDEX etiqueta_nombre IF NOT EXISTS FOR (e:EtiquetaDifusa) ON (e.variable, e.nombre);

// #####################################################################
// Archivo: 01_frames_submodulos.cypher
// #####################################################################
// =====================================================================
// Grupo 7 - 5K9 | PG2: Base de conocimiento del triage de mesa de ayuda
// 01. Submodulos y frames (matriz de traduccion del PG1 al grafo)
// Neo4j Community 5.26, sin APOC. Cada sentencia termina en punto y coma.
// =====================================================================

MERGE (:Submodulo {id:'SM1', nombre:'Interpretacion y clasificacion', responsable:'Fabio Escudero'});
MERGE (:Submodulo {id:'SM2', nombre:'Impacto y urgencia', responsable:'Tomas Mezzabotta'});
MERGE (:Submodulo {id:'SM3', nombre:'Prioridad', responsable:'Matias Fernandez Rossi'});
MERGE (:Submodulo {id:'SM4', nombre:'Derivacion y escalamiento', responsable:'Victoria Velasco Rodriguez'});
MERGE (f:Frame {nombre:'Contacto'}) SET f.submodulo = 'SM1', f.label_neo4j = ':Contacto';
MATCH (f:Frame {nombre:'Contacto'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Contacto', nombre:'canal', tipo:'Enum', rango:'llamada | mail', escrito_por:'SM1'});
MATCH (f:Frame {nombre:'Contacto'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Contacto', nombre:'relato', tipo:'String', rango:'', escrito_por:'SM1'});
MATCH (f:Frame {nombre:'Contacto'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Contacto', nombre:'fecha', tipo:'DateTime', rango:'', escrito_por:'SM1'});
MERGE (f:Frame {nombre:'Ticket'}) SET f.submodulo = 'SM1-SM4', f.label_neo4j = ':Ticket';
MATCH (f:Frame {nombre:'Ticket'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Ticket', nombre:'tipo_pedido', tipo:'Enum', rango:'incidente | solicitud | consulta', escrito_por:'SM1'});
MATCH (f:Frame {nombre:'Ticket'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Ticket', nombre:'alcance', tipo:'Enum', rango:'un usuario | una oficina | varias oficinas', escrito_por:'SM1'});
MATCH (f:Frame {nombre:'Ticket'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Ticket', nombre:'estado_clasificacion', tipo:'Enum', rango:'en_curso | clasificada | incompleta', escrito_por:'SM1'});
MATCH (f:Frame {nombre:'Ticket'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Ticket', nombre:'usuarios_afectados', tipo:'Integer', rango:'0..60', escrito_por:'SM1'});
MATCH (f:Frame {nombre:'Ticket'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Ticket', nombre:'interrupcion', tipo:'Float', rango:'0..1', escrito_por:'SM2'});
MATCH (f:Frame {nombre:'Ticket'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Ticket', nombre:'impacto', tipo:'Float', rango:'0..100', escrito_por:'SM2'});
MATCH (f:Frame {nombre:'Ticket'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Ticket', nombre:'urgencia', tipo:'Float', rango:'0..100', escrito_por:'SM2'});
MATCH (f:Frame {nombre:'Ticket'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Ticket', nombre:'marca_supuesto', tipo:'Boolean', rango:'', escrito_por:'SM2'});
MATCH (f:Frame {nombre:'Ticket'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Ticket', nombre:'prioridad_base', tipo:'Enum', rango:'P1..P4', escrito_por:'SM3'});
MATCH (f:Frame {nombre:'Ticket'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Ticket', nombre:'prioridad_final', tipo:'Enum', rango:'P1..P4', escrito_por:'SM3'});
MATCH (f:Frame {nombre:'Ticket'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Ticket', nombre:'marcas', tipo:'List<String>', rango:'atencion inmediata | frontera | provisional | conflicto | supuesto', escrito_por:'SM3'});
MATCH (f:Frame {nombre:'Ticket'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Ticket', nombre:'tiempo_en_N1', tipo:'Integer', rango:'0..60 min (demonio DM04)', escrito_por:'SM4'});
MATCH (f:Frame {nombre:'Ticket'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Ticket', nombre:'reasignaciones', tipo:'Integer', rango:'0..5', escrito_por:'SM4'});
MATCH (f:Frame {nombre:'Ticket'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Ticket', nombre:'estado_atencion', tipo:'Enum', rango:'en N1 | derivado | escalado | en revision | vuelve al operador | agrupado', escrito_por:'SM4'});
MERGE (f:Frame {nombre:'Incidente'}) SET f.submodulo = 'SM1', f.label_neo4j = ':Incidente';
MATCH (h:Frame {nombre:'Incidente'}), (p:Frame {nombre:'Ticket'}) MERGE (h)-[:ES_UN]->(p);
MERGE (f:Frame {nombre:'Solicitud'}) SET f.submodulo = 'SM1', f.label_neo4j = ':Solicitud';
MATCH (h:Frame {nombre:'Solicitud'}), (p:Frame {nombre:'Ticket'}) MERGE (h)-[:ES_UN]->(p);
MERGE (f:Frame {nombre:'Consulta'}) SET f.submodulo = 'SM1', f.label_neo4j = ':Consulta';
MATCH (h:Frame {nombre:'Consulta'}), (p:Frame {nombre:'Ticket'}) MERGE (h)-[:ES_UN]->(p);
MERGE (f:Frame {nombre:'Usuario'}) SET f.submodulo = 'SM1', f.label_neo4j = ':Usuario';
MATCH (f:Frame {nombre:'Usuario'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Usuario', nombre:'puesto', tipo:'Ref Puesto', rango:'padron', escrito_por:'padron'});
MATCH (f:Frame {nombre:'Usuario'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Usuario', nombre:'puesto_declarado', tipo:'String', rango:'', escrito_por:'SM1'});
MATCH (f:Frame {nombre:'Usuario'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Usuario', nombre:'cargo', tipo:'Ref Cargo', rango:'0..1', escrito_por:'padron'});
MERGE (f:Frame {nombre:'Puesto'}) SET f.submodulo = 'SM2-SM3', f.label_neo4j = ':Puesto';
MATCH (f:Frame {nombre:'Puesto'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Puesto', nombre:'tipo', tipo:'Enum', rango:'clave | ventanilla | general', escrito_por:'padron'});
MATCH (f:Frame {nombre:'Puesto'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Puesto', nombre:'dependencia', tipo:'Integer', rango:'0..10', escrito_por:'padron (RS-02)'});
MATCH (f:Frame {nombre:'Puesto'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Puesto', nombre:'piso_prioridad', tipo:'Enum', rango:'P1 | P2 | ninguno', escrito_por:'SM3'});
MERGE (f:Frame {nombre:'PuestoClave'}) SET f.submodulo = 'SM2-SM3', f.label_neo4j = ':PuestoClave';
MATCH (h:Frame {nombre:'PuestoClave'}), (p:Frame {nombre:'Puesto'}) MERGE (h)-[:ES_UN]->(p);
MERGE (f:Frame {nombre:'Ventanilla'}) SET f.submodulo = 'SM2-SM3', f.label_neo4j = ':Ventanilla';
MATCH (h:Frame {nombre:'Ventanilla'}), (p:Frame {nombre:'Puesto'}) MERGE (h)-[:ES_UN]->(p);
MERGE (f:Frame {nombre:'PuestoGeneral'}) SET f.submodulo = 'SM2-SM3', f.label_neo4j = ':PuestoGeneral';
MATCH (h:Frame {nombre:'PuestoGeneral'}), (p:Frame {nombre:'Puesto'}) MERGE (h)-[:ES_UN]->(p);
MERGE (f:Frame {nombre:'Oficina'}) SET f.submodulo = 'SM1', f.label_neo4j = ':Oficina';
MATCH (f:Frame {nombre:'Oficina'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Oficina', nombre:'tipo', tipo:'Enum', rango:'central | interior', escrito_por:'carga'});
MATCH (f:Frame {nombre:'Oficina'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Oficina', nombre:'puestos', tipo:'Integer', rango:'>0 (slot nuevo PI3 SM1)', escrito_por:'carga'});
MATCH (f:Frame {nombre:'Oficina'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Oficina', nombre:'subred', tipo:'String', rango:'', escrito_por:'carga'});
MERGE (f:Frame {nombre:'Evidencia'}) SET f.submodulo = 'SM1-SM4', f.label_neo4j = ':Evidencia';
MATCH (f:Frame {nombre:'Evidencia'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Evidencia', nombre:'origen', tipo:'Enum', rango:'declarada | verificada', escrito_por:'SM1'});
MATCH (f:Frame {nombre:'Evidencia'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Evidencia', nombre:'resultado', tipo:'String', rango:'', escrito_por:'SM1'});
MATCH (f:Frame {nombre:'Evidencia'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Evidencia', nombre:'valor_num', tipo:'Float', rango:'segun la variable (slot nuevo PI3 SM1)', escrito_por:'SM1'});
MATCH (f:Frame {nombre:'Evidencia'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Evidencia', nombre:'descripcion', tipo:'String', rango:'', escrito_por:'SM1'});
MERGE (f:Frame {nombre:'EvidenciaDeRed'}) SET f.submodulo = 'SM4', f.label_neo4j = ':EvidenciaDeRed';
MATCH (h:Frame {nombre:'EvidenciaDeRed'}), (p:Frame {nombre:'Evidencia'}) MERGE (h)-[:ES_UN]->(p);
MERGE (f:Frame {nombre:'EvidenciaDeAplicacion'}) SET f.submodulo = 'SM4', f.label_neo4j = ':EvidenciaDeAplicacion';
MATCH (h:Frame {nombre:'EvidenciaDeAplicacion'}), (p:Frame {nombre:'Evidencia'}) MERGE (h)-[:ES_UN]->(p);
MERGE (f:Frame {nombre:'EvidenciaFisica'}) SET f.submodulo = 'SM4', f.label_neo4j = ':EvidenciaFisica';
MATCH (h:Frame {nombre:'EvidenciaFisica'}), (p:Frame {nombre:'Evidencia'}) MERGE (h)-[:ES_UN]->(p);
MERGE (f:Frame {nombre:'EvidenciaDeCuenta'}) SET f.submodulo = 'SM4', f.label_neo4j = ':EvidenciaDeCuenta';
MATCH (h:Frame {nombre:'EvidenciaDeCuenta'}), (p:Frame {nombre:'Evidencia'}) MERGE (h)-[:ES_UN]->(p);
MERGE (f:Frame {nombre:'Hipotesis'}) SET f.submodulo = 'SM1', f.label_neo4j = ':Hipotesis';
MATCH (f:Frame {nombre:'Hipotesis'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Hipotesis', nombre:'estado', tipo:'Enum', rango:'abierta | confirmada | descartada (en EVALUA_HIPOTESIS)', escrito_por:'SM1'});
MATCH (f:Frame {nombre:'Hipotesis'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Hipotesis', nombre:'plausibilidad', tipo:'Float', rango:'0..1 (calculada, PI3 SM1)', escrito_por:'SM1'});
MATCH (f:Frame {nombre:'Hipotesis'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Hipotesis', nombre:'etiqueta', tipo:'Enum', rango:'baja | media | alta', escrito_por:'SM1'});
MERGE (f:Frame {nombre:'Servicio'}) SET f.submodulo = 'SM2', f.label_neo4j = ':Servicio';
MATCH (f:Frame {nombre:'Servicio'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Servicio', nombre:'criticidad', tipo:'Integer', rango:'0..10', escrito_por:'carga'});
MATCH (f:Frame {nombre:'Servicio'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Servicio', nombre:'es_critico', tipo:'Boolean', rango:'criticidad >= 9', escrito_por:'carga'});
MERGE (f:Frame {nombre:'Alternativa'}) SET f.submodulo = 'SM2-SM3', f.label_neo4j = ':Alternativa';
MATCH (f:Frame {nombre:'Alternativa'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Alternativa', nombre:'valor', tipo:'Float', rango:'0..1 o null', escrito_por:'SM2'});
MATCH (f:Frame {nombre:'Alternativa'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Alternativa', nombre:'tipo', tipo:'Enum', rango:'ninguna | con demora | respaldo configurado | desconocida', escrito_por:'SM3 (RP-16)'});
MATCH (f:Frame {nombre:'Alternativa'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Alternativa', nombre:'demora_min', tipo:'Integer', rango:'0..240 o null (desconocida)', escrito_por:'SM3'});
MERGE (f:Frame {nombre:'CeldaMatriz'}) SET f.submodulo = 'SM3', f.label_neo4j = ':CeldaMatriz';
MATCH (f:Frame {nombre:'CeldaMatriz'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'CeldaMatriz', nombre:'impacto', tipo:'Enum', rango:'BAJO | MEDIO | ALTO | CRITICO', escrito_por:'carga'});
MATCH (f:Frame {nombre:'CeldaMatriz'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'CeldaMatriz', nombre:'urgencia', tipo:'Enum', rango:'BAJA | MEDIA | ALTA', escrito_por:'carga'});
MERGE (f:Frame {nombre:'Prioridad'}) SET f.submodulo = 'SM3-SM4', f.label_neo4j = ':Prioridad';
MATCH (f:Frame {nombre:'Prioridad'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Prioridad', nombre:'codigo', tipo:'Enum', rango:'P1..P4', escrito_por:'carga'});
MATCH (f:Frame {nombre:'Prioridad'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Prioridad', nombre:'nivel', tipo:'Integer', rango:'1..4', escrito_por:'carga'});
MATCH (f:Frame {nombre:'Prioridad'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Prioridad', nombre:'tiempo_referencia', tipo:'String', rango:'de prueba (RP-17)', escrito_por:'carga'});
MERGE (f:Frame {nombre:'EquipoResolutor'}) SET f.submodulo = 'SM4', f.label_neo4j = ':EquipoResolutor';
MATCH (f:Frame {nombre:'EquipoResolutor'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'EquipoResolutor', nombre:'nivel', tipo:'Enum', rango:'N1 | N2 | N3', escrito_por:'carga'});
MATCH (f:Frame {nombre:'EquipoResolutor'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'EquipoResolutor', nombre:'estado', tipo:'Enum', rango:'confirmado | a_confirmar', escrito_por:'carga'});
MATCH (f:Frame {nombre:'EquipoResolutor'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'EquipoResolutor', nombre:'evidencias_requeridas', tipo:'List<String>', rango:'', escrito_por:'carga'});
MATCH (f:Frame {nombre:'EquipoResolutor'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'EquipoResolutor', nombre:'medio', tipo:'String', rango:'', escrito_por:'carga'});
MERGE (f:Frame {nombre:'AccionEnrutamiento'}) SET f.submodulo = 'SM4', f.label_neo4j = ':AccionEnrutamiento';
MATCH (f:Frame {nombre:'AccionEnrutamiento'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'AccionEnrutamiento', nombre:'regla', tipo:'String', rango:'', escrito_por:'SM4'});
MATCH (f:Frame {nombre:'AccionEnrutamiento'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'AccionEnrutamiento', nombre:'motivo', tipo:'String', rango:'', escrito_por:'SM4'});
MATCH (f:Frame {nombre:'AccionEnrutamiento'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'AccionEnrutamiento', nombre:'notifica_coordinador', tipo:'Boolean', rango:'', escrito_por:'SM4'});
MERGE (f:Frame {nombre:'Derivacion'}) SET f.submodulo = 'SM4', f.label_neo4j = ':Derivacion';
MATCH (h:Frame {nombre:'Derivacion'}), (p:Frame {nombre:'AccionEnrutamiento'}) MERGE (h)-[:ES_UN]->(p);
MERGE (f:Frame {nombre:'Escalamiento'}) SET f.submodulo = 'SM4', f.label_neo4j = ':Escalamiento';
MATCH (h:Frame {nombre:'Escalamiento'}), (p:Frame {nombre:'AccionEnrutamiento'}) MERGE (h)-[:ES_UN]->(p);
MERGE (f:Frame {nombre:'IncidenteMasivo'}) SET f.submodulo = 'SM4', f.label_neo4j = ':IncidenteMasivo';
MATCH (f:Frame {nombre:'IncidenteMasivo'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'IncidenteMasivo', nombre:'sintoma', tipo:'Ref Sintoma', rango:'', escrito_por:'SM4'});
MATCH (f:Frame {nombre:'IncidenteMasivo'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'IncidenteMasivo', nombre:'oficina', tipo:'Ref Oficina', rango:'', escrito_por:'SM4'});
MATCH (f:Frame {nombre:'IncidenteMasivo'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'IncidenteMasivo', nombre:'tickets', tipo:'List<Ref Ticket>', rango:'', escrito_por:'SM4'});
MERGE (f:Frame {nombre:'Regla'}) SET f.submodulo = 'SM1-SM4', f.label_neo4j = ':Regla';
MATCH (f:Frame {nombre:'Regla'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Regla', nombre:'tipo', tipo:'Enum', rango:'', escrito_por:'carga'});
MATCH (f:Frame {nombre:'Regla'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Regla', nombre:'saliencia', tipo:'Integer', rango:'', escrito_por:'carga'});
MATCH (f:Frame {nombre:'Regla'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Regla', nombre:'estado', tipo:'Enum', rango:'relevada | a_validar | reemplazada | suspendida | pendiente', escrito_por:'carga'});
MATCH (f:Frame {nombre:'Regla'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'Regla', nombre:'fuente', tipo:'String', rango:'', escrito_por:'carga'});
MERGE (f:Frame {nombre:'VariableDifusa'}) SET f.submodulo = 'SM1-SM4', f.label_neo4j = ':VariableDifusa';
MATCH (f:Frame {nombre:'VariableDifusa'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'VariableDifusa', nombre:'universo_min', tipo:'Float', rango:'', escrito_por:'carga'});
MATCH (f:Frame {nombre:'VariableDifusa'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'VariableDifusa', nombre:'universo_max', tipo:'Float', rango:'', escrito_por:'carga'});
MATCH (f:Frame {nombre:'VariableDifusa'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'VariableDifusa', nombre:'rol', tipo:'Enum', rango:'entrada | salida', escrito_por:'carga'});
MATCH (f:Frame {nombre:'VariableDifusa'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'VariableDifusa', nombre:'origen', tipo:'String', rango:'slot que la alimenta', escrito_por:'carga'});
MERGE (f:Frame {nombre:'EtiquetaDifusa'}) SET f.submodulo = 'SM1-SM4', f.label_neo4j = ':EtiquetaDifusa';
MATCH (f:Frame {nombre:'EtiquetaDifusa'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'EtiquetaDifusa', nombre:'funcion', tipo:'Enum', rango:'gauss | hombro_izq | hombro_der | trapecio', escrito_por:'carga'});
MATCH (f:Frame {nombre:'EtiquetaDifusa'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'EtiquetaDifusa', nombre:'centro', tipo:'Float', rango:'', escrito_por:'carga'});
MATCH (f:Frame {nombre:'EtiquetaDifusa'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'EtiquetaDifusa', nombre:'sigma', tipo:'Float', rango:'', escrito_por:'carga'});
MATCH (f:Frame {nombre:'EtiquetaDifusa'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'EtiquetaDifusa', nombre:'a,b,c,d', tipo:'Float', rango:'solo trapecio', escrito_por:'carga'});
MATCH (f:Frame {nombre:'EtiquetaDifusa'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'EtiquetaDifusa', nombre:'estado', tipo:'Enum', rango:'relevada | a_validar', escrito_por:'carga'});
MERGE (f:Frame {nombre:'ReglaDifusa'}) SET f.submodulo = 'SM1-SM4', f.label_neo4j = ':ReglaDifusa';
MATCH (f:Frame {nombre:'ReglaDifusa'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'ReglaDifusa', nombre:'implicacion', tipo:'Enum', rango:'MIN', escrito_por:'carga'});
MATCH (f:Frame {nombre:'ReglaDifusa'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'ReglaDifusa', nombre:'agregacion', tipo:'Enum', rango:'MAX', escrito_por:'carga'});
MATCH (f:Frame {nombre:'ReglaDifusa'}) MERGE (f)-[:TIENE_SLOT]->(:Slot {frame:'ReglaDifusa', nombre:'estado', tipo:'Enum', rango:'relevada | a_validar', escrito_por:'carga'});

// #####################################################################
// Archivo: 02_dominio.cypher
// #####################################################################
// =====================================================================
// Grupo 7 - 5K9 | PG2: Base de conocimiento del triage de mesa de ayuda
// 02. Conocimiento del dominio: red semantica integrada (clases y conceptos)
// Neo4j Community 5.26, sin APOC. Cada sentencia termina en punto y coma.
// =====================================================================

MERGE (:NivelSoporte {codigo:'N1', nombre:'Mesa de ayuda', estado:'confirmado'});
MERGE (:NivelSoporte {codigo:'N2', nombre:'Soporte en sitio', estado:'a_confirmar'});
MERGE (:NivelSoporte {codigo:'N3', nombre:'Especialistas', estado:'confirmado'});
MATCH (n:NivelSoporte {codigo:'N1'}) MERGE (e:EquipoResolutor {nombre:'Mesa de ayuda'}) SET e.nivel='N1', e.estado='confirmado', e.medio='atencion remota', e.evidencias_requeridas=[] MERGE (e)-[:PERTENECE_A]->(n);
MATCH (n:NivelSoporte {codigo:'N2'}) MERGE (e:EquipoResolutor {nombre:'Soporte en sitio'}) SET e.nivel='N2', e.estado='a_confirmar', e.medio='visita al puesto', e.evidencias_requeridas=['descripcion de la falla fisica'] MERGE (e)-[:PERTENECE_A]->(n);
MATCH (n:NivelSoporte {codigo:'N3'}) MERGE (e:EquipoResolutor {nombre:'Telecomunicaciones'}) SET e.nivel='N3', e.estado='confirmado', e.medio='mail', e.evidencias_requeridas=['ping a la puerta de enlace'] MERGE (e)-[:PERTENECE_A]->(n);
MATCH (n:NivelSoporte {codigo:'N3'}) MERGE (e:EquipoResolutor {nombre:'Seguridad Informatica'}) SET e.nivel='N3', e.estado='confirmado', e.medio='mail', e.evidencias_requeridas=[] MERGE (e)-[:PERTENECE_A]->(n);
MATCH (n:NivelSoporte {codigo:'N3'}) MERGE (e:EquipoResolutor {nombre:'Desarrollo'}) SET e.nivel='N3', e.estado='confirmado', e.medio='sistema de tickets', e.evidencias_requeridas=['captura del error'] MERGE (e)-[:PERTENECE_A]->(n);
MERGE (:Coordinador {nombre:'Coordinador de la mesa'});
MATCH (e:EquipoResolutor {nombre:'Telecomunicaciones'}) MERGE (c:ClaseEvidencia {nombre:'de red'}) MERGE (c)-[:INDICA {regla:'RD-04', adjuntar:['quien llama', 'oficina afectada', 'capturas del ping']}]->(e);
MATCH (e:EquipoResolutor {nombre:'Desarrollo'}) MERGE (c:ClaseEvidencia {nombre:'de aplicacion'}) MERGE (c)-[:INDICA {regla:'RD-05', adjuntar:['captura del error', 'hora', 'pasos']}]->(e);
MATCH (e:EquipoResolutor {nombre:'Soporte en sitio'}) MERGE (c:ClaseEvidencia {nombre:'fisica'}) MERGE (c)-[:INDICA {regla:'RD-02', adjuntar:['descripcion de la falla fisica']}]->(e);
MATCH (e:EquipoResolutor {nombre:'Mesa de ayuda'}) MERGE (c:ClaseEvidencia {nombre:'de cuenta'}) MERGE (c)-[:INDICA {regla:'RD-01', adjuntar:[]}]->(e);
MERGE (:Categoria {nombre:'Acceso y Cuentas'});
MERGE (:Categoria {nombre:'Hardware y Puesto'});
MERGE (:Categoria {nombre:'Software y Herramientas de Oficina'});
MERGE (:Categoria {nombre:'Impresion y Digitalizacion'});
MERGE (:Categoria {nombre:'Conectividad y Red'});
MERGE (:Categoria {nombre:'Seguridad'});
MERGE (:Categoria {nombre:'Aplicaciones corporativas'});
MERGE (:Categoria {nombre:'Telefonia'});
MATCH (c:Categoria {nombre:'Acceso y Cuentas'}) MERGE (s:Subcategoria {nombre:'Cuenta bloqueada'}) SET s.resuelve_en_n1=true MERGE (s)-[:PERTENECE_A]->(c);
MATCH (s:Subcategoria {nombre:'Cuenta bloqueada'}), (e:EquipoResolutor {nombre:'Mesa de ayuda'}) MERGE (s)-[:SE_RESUELVE_EN {regla:'RD-01'}]->(e);
MATCH (c:Categoria {nombre:'Acceso y Cuentas'}) MERGE (s:Subcategoria {nombre:'Contrasena olvidada o vencida'}) SET s.resuelve_en_n1=true MERGE (s)-[:PERTENECE_A]->(c);
MATCH (s:Subcategoria {nombre:'Contrasena olvidada o vencida'}), (e:EquipoResolutor {nombre:'Mesa de ayuda'}) MERGE (s)-[:SE_RESUELVE_EN {regla:'RD-01'}]->(e);
MATCH (c:Categoria {nombre:'Acceso y Cuentas'}) MERGE (s:Subcategoria {nombre:'Permisos de carpeta'}) SET s.resuelve_en_n1=false MERGE (s)-[:PERTENECE_A]->(c);
MATCH (s:Subcategoria {nombre:'Permisos de carpeta'}), (e:EquipoResolutor {nombre:'Seguridad Informatica'}) MERGE (s)-[:ES_ATENDIDA_POR {regla:'RD-11', solo:'solicitudes'}]->(e);
MATCH (c:Categoria {nombre:'Hardware y Puesto'}) MERGE (s:Subcategoria {nombre:'Rendimiento del puesto'}) SET s.resuelve_en_n1=true MERGE (s)-[:PERTENECE_A]->(c);
MATCH (s:Subcategoria {nombre:'Rendimiento del puesto'}), (e:EquipoResolutor {nombre:'Mesa de ayuda'}) MERGE (s)-[:SE_RESUELVE_EN {regla:'RD-01'}]->(e);
MATCH (c:Categoria {nombre:'Hardware y Puesto'}) MERGE (s:Subcategoria {nombre:'Equipo que no enciende'}) SET s.resuelve_en_n1=false MERGE (s)-[:PERTENECE_A]->(c);
MATCH (c:Categoria {nombre:'Software y Herramientas de Oficina'}) MERGE (s:Subcategoria {nombre:'Instalacion danada de la aplicacion'}) SET s.resuelve_en_n1=false MERGE (s)-[:PERTENECE_A]->(c);
MATCH (c:Categoria {nombre:'Conectividad y Red'}) MERGE (s:Subcategoria {nombre:'Vinculo de la oficina'}) SET s.resuelve_en_n1=false MERGE (s)-[:PERTENECE_A]->(c);
MATCH (c:Categoria {nombre:'Conectividad y Red'}) MERGE (s:Subcategoria {nombre:'Falla de red del puesto'}) SET s.resuelve_en_n1=false MERGE (s)-[:PERTENECE_A]->(c);
MATCH (c:Categoria {nombre:'Aplicaciones corporativas'}) MERGE (s:Subcategoria {nombre:'Aplicacion o sesion colgada'}) SET s.resuelve_en_n1=true MERGE (s)-[:PERTENECE_A]->(c);
MATCH (s:Subcategoria {nombre:'Aplicacion o sesion colgada'}), (e:EquipoResolutor {nombre:'Mesa de ayuda'}) MERGE (s)-[:SE_RESUELVE_EN {regla:'RD-01'}]->(e);
MATCH (c:Categoria {nombre:'Aplicaciones corporativas'}) MERGE (s:Subcategoria {nombre:'Error del sistema corporativo'}) SET s.resuelve_en_n1=false MERGE (s)-[:PERTENECE_A]->(c);
MATCH (s:Subcategoria {nombre:'Cuenta bloqueada'}) MERGE (h:Hipotesis {nombre:'Cuenta bloqueada'}) MERGE (h)-[:DEFINE {regla:'RC-26'}]->(s);
MATCH (s:Subcategoria {nombre:'Rendimiento del puesto'}) MERGE (h:Hipotesis {nombre:'Rendimiento del puesto'}) MERGE (h)-[:DEFINE {regla:'RC-26'}]->(s);
MATCH (s:Subcategoria {nombre:'Instalacion danada de la aplicacion'}) MERGE (h:Hipotesis {nombre:'Instalacion danada de la aplicacion'}) MERGE (h)-[:DEFINE {regla:'RC-26'}]->(s);
MATCH (s:Subcategoria {nombre:'Vinculo de la oficina'}) MERGE (h:Hipotesis {nombre:'Vinculo de la oficina degradado'}) MERGE (h)-[:DEFINE {regla:'RC-26'}]->(s);
MATCH (s:Subcategoria {nombre:'Falla de red del puesto'}) MERGE (h:Hipotesis {nombre:'Falla de red del puesto'}) MERGE (h)-[:DEFINE {regla:'RC-26'}]->(s);
MATCH (s:Subcategoria {nombre:'Aplicacion o sesion colgada'}) MERGE (h:Hipotesis {nombre:'Aplicacion o sesion colgada'}) MERGE (h)-[:DEFINE {regla:'RC-26'}]->(s);
MATCH (s:Subcategoria {nombre:'Error del sistema corporativo'}) MERGE (h:Hipotesis {nombre:'Error del sistema corporativo'}) MERGE (h)-[:DEFINE {regla:'RC-26'}]->(s);
MATCH (s:Subcategoria {nombre:'Permisos de carpeta'}) MERGE (h:Hipotesis {nombre:'Falta de permisos en la carpeta'}) MERGE (h)-[:DEFINE {regla:'RC-26'}]->(s);
MATCH (s:Subcategoria {nombre:'Equipo que no enciende'}) MERGE (h:Hipotesis {nombre:'Falla de hardware del equipo'}) MERGE (h)-[:DEFINE {regla:'RC-26'}]->(s);
MERGE (:Sintoma {nombre:'Anda lento o no tiene conexion'});
MATCH (si:Sintoma {nombre:'Anda lento o no tiene conexion'}), (h:Hipotesis {nombre:'Vinculo de la oficina degradado'}) MERGE (si)-[:SUGIERE {regla:'RC-11'}]->(h);
MATCH (si:Sintoma {nombre:'Anda lento o no tiene conexion'}), (h:Hipotesis {nombre:'Falla de red del puesto'}) MERGE (si)-[:SUGIERE {regla:'RC-11'}]->(h);
MATCH (si:Sintoma {nombre:'Anda lento o no tiene conexion'}), (h:Hipotesis {nombre:'Rendimiento del puesto'}) MERGE (si)-[:SUGIERE {regla:'RC-11'}]->(h);
MATCH (si:Sintoma {nombre:'Anda lento o no tiene conexion'}), (h:Hipotesis {nombre:'Error del sistema corporativo'}) MERGE (si)-[:SUGIERE {regla:'RC-11'}]->(h);
MERGE (:Sintoma {nombre:'No puede iniciar sesion'});
MATCH (si:Sintoma {nombre:'No puede iniciar sesion'}), (h:Hipotesis {nombre:'Cuenta bloqueada'}) MERGE (si)-[:SUGIERE {regla:'RC-03'}]->(h);
MERGE (:Sintoma {nombre:'Cartel de error en un sistema corporativo'});
MATCH (si:Sintoma {nombre:'Cartel de error en un sistema corporativo'}), (h:Hipotesis {nombre:'Aplicacion o sesion colgada'}) MERGE (si)-[:SUGIERE {regla:'RC-18'}]->(h);
MATCH (si:Sintoma {nombre:'Cartel de error en un sistema corporativo'}), (h:Hipotesis {nombre:'Error del sistema corporativo'}) MERGE (si)-[:SUGIERE {regla:'RC-18'}]->(h);
MERGE (:Sintoma {nombre:'No puede abrir una carpeta compartida'});
MATCH (si:Sintoma {nombre:'No puede abrir una carpeta compartida'}), (h:Hipotesis {nombre:'Falta de permisos en la carpeta'}) MERGE (si)-[:SUGIERE {regla:'RC-14'}]->(h);
MATCH (si:Sintoma {nombre:'No puede abrir una carpeta compartida'}), (h:Hipotesis {nombre:'Falla de red del puesto'}) MERGE (si)-[:SUGIERE {regla:'RC-14'}]->(h);
MERGE (:Sintoma {nombre:'Equipo fuera de servicio'});
MATCH (si:Sintoma {nombre:'Equipo fuera de servicio'}), (h:Hipotesis {nombre:'Falla de hardware del equipo'}) MERGE (si)-[:SUGIERE {regla:'Grupo'}]->(h);
MERGE (:Sintoma {nombre:'PC lenta o aplicacion que no abre'});
MATCH (si:Sintoma {nombre:'PC lenta o aplicacion que no abre'}), (h:Hipotesis {nombre:'Rendimiento del puesto'}) MERGE (si)-[:SUGIERE {regla:'RC-05'}]->(h);
MATCH (si:Sintoma {nombre:'PC lenta o aplicacion que no abre'}), (h:Hipotesis {nombre:'Instalacion danada de la aplicacion'}) MERGE (si)-[:SUGIERE {regla:'RC-05'}]->(h);
MATCH (c:ClaseEvidencia {nombre:'de red'}) MERGE (v:Verificacion {nombre:'Ping a la puerta de enlace'}) MERGE (v)-[:PRODUCE_CLASE]->(c);
MATCH (c:ClaseEvidencia {nombre:'de red'}) MERGE (v:Verificacion {nombre:'Ping a la PC'}) MERGE (v)-[:PRODUCE_CLASE]->(c);
MATCH (v:Verificacion {nombre:'Ping a la PC'}), (h:Hipotesis {nombre:'Falla de red del puesto'}) MERGE (v)-[:DESCARTA_SI {resultado:'trafica', regla:'RC-18'}]->(h);
MATCH (c:ClaseEvidencia {nombre:'de cuenta'}) MERGE (v:Verificacion {nombre:'Consulta en AD'}) MERGE (v)-[:PRODUCE_CLASE]->(c);
MATCH (v:Verificacion {nombre:'Consulta en AD'}), (h:Hipotesis {nombre:'Cuenta bloqueada'}) MERGE (v)-[:CONFIRMA_SI {resultado:'cuenta bloqueada', regla:'RC-04a'}]->(h);
MATCH (c:ClaseEvidencia {nombre:'fisica'}) MERGE (v:Verificacion {nombre:'Revision remota de la PC'}) MERGE (v)-[:PRODUCE_CLASE]->(c);
MATCH (c:ClaseEvidencia {nombre:'de aplicacion'}) MERGE (v:Verificacion {nombre:'Cerrar sesion y reabrir la aplicacion'}) MERGE (v)-[:PRODUCE_CLASE]->(c);
MATCH (v:Verificacion {nombre:'Cerrar sesion y reabrir la aplicacion'}), (h:Hipotesis {nombre:'Error del sistema corporativo'}) MERGE (v)-[:CONFIRMA_SI {resultado:'el error persiste', regla:'RC-28'}]->(h);
MATCH (v:Verificacion {nombre:'Cerrar sesion y reabrir la aplicacion'}), (h:Hipotesis {nombre:'Aplicacion o sesion colgada'}) MERGE (v)-[:DESCARTA_SI {resultado:'el error persiste', regla:'RC-28'}]->(h);
MATCH (v:Verificacion {nombre:'Cerrar sesion y reabrir la aplicacion'}), (h:Hipotesis {nombre:'Aplicacion o sesion colgada'}) MERGE (v)-[:CONFIRMA_SI {resultado:'el error no vuelve', regla:'RC-28'}]->(h);
MATCH (c:ClaseEvidencia {nombre:'de aplicacion'}) MERGE (v:Verificacion {nombre:'Captura del error'}) MERGE (v)-[:PRODUCE_CLASE]->(c);
MATCH (c:ClaseEvidencia {nombre:'de cuenta'}) MERGE (v:Verificacion {nombre:'Recorrido de la ruta'}) MERGE (v)-[:PRODUCE_CLASE]->(c);
MATCH (v:Verificacion {nombre:'Recorrido de la ruta'}), (h:Hipotesis {nombre:'Falta de permisos en la carpeta'}) MERGE (v)-[:CONFIRMA_SI {resultado:'corte antes de la carpeta', regla:'RC-14'}]->(h);
MATCH (c:ClaseEvidencia {nombre:'fisica'}) MERGE (v:Verificacion {nombre:'Prueba de encendido'}) MERGE (v)-[:PRODUCE_CLASE]->(c);
MATCH (v:Verificacion {nombre:'Prueba de encendido'}), (h:Hipotesis {nombre:'Falla de hardware del equipo'}) MERGE (v)-[:CONFIRMA_SI {resultado:'no enciende', regla:'Grupo (a validar)'}]->(h);
MATCH (p:Sintoma {nombre:'No puede iniciar sesion'}) MERGE (pf:PatronFrecuente {nombre:'P-BLOQ', texto:'se me bloqueo la cuenta'}) MERGE (p)-[:COINCIDE_CON {regla:'RC-03'}]->(pf) WITH pf MATCH (h:Hipotesis {nombre:'Cuenta bloqueada'}) MERGE (pf)-[:PROPONE]->(h);
MERGE (q1:Pregunta {codigo:'Q1', texto:'Son todos en la oficina o solo tu PC?'}) WITH q1 MATCH (h:Hipotesis) WHERE h.nombre IN ['Vinculo de la oficina degradado','Falla de red del puesto','Rendimiento del puesto'] MERGE (q1)-[:DISCRIMINA {regla:'RC-16', estado:'a_validar'}]->(h);
MERGE (s:Servicio {nombre:'Facturacion'}) SET s.criticidad=10, s.es_critico=true, s.estado_valor='relevada';
MERGE (s:Servicio {nombre:'Liquidacion de sueldos'}) SET s.criticidad=9, s.es_critico=true, s.estado_valor='relevada';
MERGE (s:Servicio {nombre:'Red e internet de la oficina'}) SET s.criticidad=6, s.es_critico=false, s.estado_valor='a_validar';
MERGE (s:Servicio {nombre:'Sistema comercial'}) SET s.criticidad=7, s.es_critico=false, s.estado_valor='a_validar';
MERGE (s:Servicio {nombre:'Inicio de sesion de Windows'}) SET s.criticidad=7, s.es_critico=false, s.estado_valor='a_validar';
MERGE (s:Servicio {nombre:'Digitalizacion de expedientes'}) SET s.criticidad=5, s.es_critico=false, s.estado_valor='a_validar';
MERGE (s:Servicio {nombre:'Carpetas compartidas'}) SET s.criticidad=4, s.es_critico=false, s.estado_valor='a_validar';
MERGE (p:Puesto {nombre:'Escaneo central de expedientes'}) SET p:PuestoClave, p.tipo='clave', p.dependencia=9, p.piso_prioridad='P1';
MERGE (p:Puesto {nombre:'Despacho de emergencias'}) SET p:PuestoClave, p.tipo='clave', p.dependencia=10, p.piso_prioridad='P1';
MERGE (p:Puesto {nombre:'Ventanilla de atencion comercial'}) SET p:Ventanilla, p.tipo='ventanilla', p.dependencia=6, p.piso_prioridad='P2';
MERGE (p:Puesto {nombre:'Administrativo'}) SET p:PuestoGeneral, p.tipo='general', p.dependencia=3, p.piso_prioridad=null;
MERGE (:Cargo {nombre:'Gerente'});
MERGE (:Cargo {nombre:'Presidente'});
MERGE (o:Oficina {nombre:'Oficina Lavalle'}) SET o.tipo='interior', o.puestos=10, o.subred='10.20.5.0/24';
MERGE (o:Oficina {nombre:'Oficina Godoy Cruz'}) SET o.tipo='interior', o.puestos=10, o.subred='10.20.8.0/24';
MERGE (o:Oficina {nombre:'Sede central - Facturacion'}) SET o.tipo='central', o.puestos=25, o.subred='10.10.2.0/24';
MERGE (o:Oficina {nombre:'Sede central - Digitalizacion'}) SET o.tipo='central', o.puestos=12, o.subred='10.10.4.0/24';
MERGE (e:EventoCalendario {nombre:'Cierre de facturacion mensual'}) SET e.fecha=date('2026-10-30'), e.momento=9, e.estado='a_validar';
MERGE (p:Prioridad {codigo:'P1'}) SET p.nivel=1, p.tiempo_referencia='menos de 15 min', p.estado_tiempo='a_validar (RP-17)';
MERGE (p:Prioridad {codigo:'P2'}) SET p.nivel=2, p.tiempo_referencia='menos de 1 h', p.estado_tiempo='a_validar (RP-17)';
MERGE (p:Prioridad {codigo:'P3'}) SET p.nivel=3, p.tiempo_referencia='4 a 8 h', p.estado_tiempo='a_validar (RP-17)';
MERGE (p:Prioridad {codigo:'P4'}) SET p.nivel=4, p.tiempo_referencia='segun agenda', p.estado_tiempo='a_validar (RP-17)';
MATCH (p:Prioridad {codigo:'P1'}) MERGE (c:CeldaMatriz {impacto:'CRITICO', urgencia:'ALTA'}) MERGE (c)-[:ASIGNA {regla:'RP-M'}]->(p);
MATCH (p:Prioridad {codigo:'P1'}) MERGE (c:CeldaMatriz {impacto:'CRITICO', urgencia:'MEDIA'}) MERGE (c)-[:ASIGNA {regla:'RP-M'}]->(p);
MATCH (p:Prioridad {codigo:'P2'}) MERGE (c:CeldaMatriz {impacto:'CRITICO', urgencia:'BAJA'}) MERGE (c)-[:ASIGNA {regla:'RP-M'}]->(p);
MATCH (p:Prioridad {codigo:'P1'}) MERGE (c:CeldaMatriz {impacto:'ALTO', urgencia:'ALTA'}) MERGE (c)-[:ASIGNA {regla:'RP-M'}]->(p);
MATCH (p:Prioridad {codigo:'P2'}) MERGE (c:CeldaMatriz {impacto:'ALTO', urgencia:'MEDIA'}) MERGE (c)-[:ASIGNA {regla:'RP-M'}]->(p);
MATCH (p:Prioridad {codigo:'P3'}) MERGE (c:CeldaMatriz {impacto:'ALTO', urgencia:'BAJA'}) MERGE (c)-[:ASIGNA {regla:'RP-M'}]->(p);
MATCH (p:Prioridad {codigo:'P2'}) MERGE (c:CeldaMatriz {impacto:'MEDIO', urgencia:'ALTA'}) MERGE (c)-[:ASIGNA {regla:'RP-M'}]->(p);
MATCH (p:Prioridad {codigo:'P3'}) MERGE (c:CeldaMatriz {impacto:'MEDIO', urgencia:'MEDIA'}) MERGE (c)-[:ASIGNA {regla:'RP-M'}]->(p);
MATCH (p:Prioridad {codigo:'P4'}) MERGE (c:CeldaMatriz {impacto:'MEDIO', urgencia:'BAJA'}) MERGE (c)-[:ASIGNA {regla:'RP-M'}]->(p);
MATCH (p:Prioridad {codigo:'P3'}) MERGE (c:CeldaMatriz {impacto:'BAJO', urgencia:'ALTA'}) MERGE (c)-[:ASIGNA {regla:'RP-M'}]->(p);
MATCH (p:Prioridad {codigo:'P4'}) MERGE (c:CeldaMatriz {impacto:'BAJO', urgencia:'MEDIA'}) MERGE (c)-[:ASIGNA {regla:'RP-M'}]->(p);
MATCH (p:Prioridad {codigo:'P4'}) MERGE (c:CeldaMatriz {impacto:'BAJO', urgencia:'BAJA'}) MERGE (c)-[:ASIGNA {regla:'RP-M'}]->(p);
MERGE (:Marca {nombre:'atencion inmediata'});
MERGE (:Marca {nombre:'frontera'});
MERGE (:Marca {nombre:'provisional'});
MERGE (:Marca {nombre:'conflicto'});
MERGE (:Marca {nombre:'supuesto'});
MERGE (:Marca {nombre:'frontera de vencimiento'});
MERGE (:ContextoMesa {tipo:'Campana de concientizacion', vigente:false});
MERGE (r:RequisitoTecnico {id:'RT-01'}) SET r.texto='El ping a la puerta de enlace se mide con unos 100 paquetes (ping -n 100) y se registra el porcentaje de perdida en Evidencia.valor_num. Con el ping por omision de 4 paquetes solo se observan 0, 25, 50, 75 o 100 %.', r.origen='Correccion de la catedra a la PI3 de SM1';
MERGE (r:RequisitoTecnico {id:'RT-02'}) SET r.texto='Cada Oficina tiene cargado el slot puestos; sin ese dato no se calcula proporcion_afectados.', r.origen='PI3 SM1 f.4';
MERGE (r:RequisitoTecnico {id:'RT-03'}) SET r.texto='Si el usuario no sabe cuanto demora la alternativa, Alternativa.demora_min queda en null (desconocida); no se reemplaza por 240.', r.origen='Correccion de la catedra a la PI3 de SM3';
MERGE (r:RequisitoTecnico {id:'RT-04'}) SET r.texto='El tiempo en N1 lo actualiza el demonio DM04 (if-modified) y se recalcula la urgencia de escalamiento.', r.origen='PI3 SM4 f.6';

// #####################################################################
// Archivo: 03_reglas_crisp.cypher
// #####################################################################
// =====================================================================
// Grupo 7 - 5K9 | PG2: Base de conocimiento del triage de mesa de ayuda
// 03. Reglas consolidadas (PG1) con su estado al inicio del PG2
// Neo4j Community 5.26, sin APOC. Cada sentencia termina en punto y coma.
// =====================================================================

MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-01'}) SET r.tipo='deterministica', r.saliencia=null, r.estado='relevada', r.fuente='B2', r.enunciado='SI el relato reporta una falla ENTONCES tipo de pedido incidente (provisorio)', r.implementacion='dato de carga' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-02a'}) SET r.tipo='deterministica', r.saliencia=null, r.estado='relevada', r.fuente='B2; T3', r.enunciado='SI el relato pide algo ENTONCES tipo de pedido solicitud', r.implementacion='dato de carga' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-02b'}) SET r.tipo='deterministica', r.saliencia=null, r.estado='relevada', r.fuente='B2; EX4', r.enunciado='SI pregunta si algo es normal ENTONCES tipo de pedido consulta', r.implementacion='no cubierta por los casos' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-03'}) SET r.tipo='heuristica', r.saliencia=null, r.estado='relevada', r.fuente='T1; B8', r.enunciado='SI el sintoma coincide con P-BLOQ ENTONCES hipotesis cuenta bloqueada y consulta en AD', r.implementacion='relacion SUGIERE' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-04a'}) SET r.tipo='deterministica', r.saliencia=null, r.estado='relevada', r.fuente='T1; B8', r.enunciado='SI AD (verificada) muestra la cuenta bloqueada ENTONCES se confirma cuenta bloqueada', r.implementacion='CONFIRMA_SI (motor paso 3)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-04b'}) SET r.tipo='deterministica', r.saliencia=null, r.estado='relevada', r.fuente='B8', r.enunciado='SI AD muestra contrasena vencida ENTONCES se confirma contrasena olvidada o vencida', r.implementacion='no cubierta por los casos' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-05'}) SET r.tipo='heuristica', r.saliencia=null, r.estado='relevada', r.fuente='T2', r.enunciado='SI la PC anda lenta y le pasa solo a ese usuario ENTONCES hipotesis rendimiento del puesto', r.implementacion='relacion SUGIERE; BR-SM1-RENDIMIENTO' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-06'}) SET r.tipo='heuristica', r.saliencia=null, r.estado='reemplazada', r.fuente='T2; PA6', r.enunciado='SI la PC lleva mas de 5 dias encendida ENTONCES plausibilidad alta de rendimiento', r.implementacion='reemplazada por RFC-05 y RFC-06' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-07'}) SET r.tipo='heuristica', r.saliencia=null, r.estado='relevada', r.fuente='T2; CL1', r.enunciado='SI tras el reinicio sigue sin abrir ENTONCES se descarta rendimiento e instalacion danada', r.implementacion='complementa RFC-07' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-08'}) SET r.tipo='deterministica', r.saliencia=null, r.estado='relevada', r.fuente='T3', r.enunciado='SI pide una impresora publicada ENTONCES solicitud de impresora compartida', r.implementacion='no cubierta por los casos' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-09'}) SET r.tipo='contextual', r.saliencia=null, r.estado='relevada', r.fuente='T4; EX5', r.enunciado='SI buzon lleno en Exchange ENTONCES buzon excedido (no aplica en M365)', r.implementacion='no cubierta por los casos' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-10'}) SET r.tipo='contextual', r.saliencia=null, r.estado='relevada', r.fuente='B9; EX1; PA2', r.enunciado='SI correo sospechoso ENTONCES Seguridad, salvo campana vigente', r.implementacion='no cubierta por los casos' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-11'}) SET r.tipo='heuristica', r.saliencia=null, r.estado='reemplazada', r.fuente='T5; B1', r.enunciado='SI lentitud y alcance oficina ENTONCES sube plausibilidad de vinculo y se propone el ping', r.implementacion='reemplazada por RFC-01' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-12'}) SET r.tipo='deterministica', r.saliencia=null, r.estado='reemplazada', r.fuente='T5; B12; C9; PA1', r.enunciado='SI el ping verificado tiene perdidas constantes ENTONCES se confirma vinculo', r.implementacion='reemplazada por RFC-01 + RC-26' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-13'}) SET r.tipo='heuristica', r.saliencia=null, r.estado='reemplazada', r.fuente='T5; E-P5; PA1', r.enunciado='SI un usuario y el ping trafica ENTONCES queda abierta red del puesto', r.implementacion='reemplazada por RFC-03' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-14'}) SET r.tipo='deterministica', r.saliencia=null, r.estado='relevada', r.fuente='T6', r.enunciado='SI la ruta se corta antes de la carpeta ENTONCES permisos de carpeta y solicitud', r.implementacion='CONFIRMA_SI (motor paso 3)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-15'}) SET r.tipo='heuristica', r.saliencia=null, r.estado='relevada', r.fuente='T6; CL2', r.enunciado='SI no entra a ninguna carpeta ENTONCES abierta red del puesto', r.implementacion='no cubierta por los casos' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-16'}) SET r.tipo='heuristica', r.saliencia=null, r.estado='a_validar', r.fuente='B1; C10; E-P5', r.enunciado='SI nombra una aplicacion ENTONCES verificacion directa; si no, la pregunta que mas discrimina', r.implementacion='relacion DISCRIMINA' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-17'}) SET r.tipo='deterministica', r.saliencia=null, r.estado='relevada', r.fuente='B5', r.enunciado='SI la evidencia es declarada ENTONCES favorece o descarta pero nunca confirma', r.implementacion='motor paso 3 (filtro origen)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-18'}) SET r.tipo='heuristica', r.saliencia=null, r.estado='relevada', r.fuente='C1; C9; PA4', r.enunciado='SI cartel de error y el ping a la PC trafica ENTONCES hipotesis sesion colgada y error del sistema', r.implementacion='relacion SUGIERE; DESCARTA_SI' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-19'}) SET r.tipo='deterministica', r.saliencia=null, r.estado='relevada', r.fuente='B7; EX2', r.enunciado='SI el contacto trae varios problemas ENTONCES un ticket por problema', r.implementacion='relacion SE_DIVIDE_EN' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-20'}) SET r.tipo='heuristica', r.saliencia=null, r.estado='a_validar', r.fuente='B6', r.enunciado='SI hay antecedente ENTONCES sube la plausibilidad sin confirmar', r.implementacion='no cubierta (sin registro)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-21'}) SET r.tipo='heuristica', r.saliencia=null, r.estado='relevada', r.fuente='B4; CL3', r.enunciado='SI hay conectividad confirmada y sintoma derivado ENTONCES no se crea otro ticket', r.implementacion='no cubierta por los casos' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-22'}) SET r.tipo='heuristica', r.saliencia=null, r.estado='relevada', r.fuente='Grupo; B8; PA5-PA7', r.enunciado='SI plausibilidad entre 0,25 y 0,75 ENTONCES seguir verificando', r.implementacion='Accion SeguirVerificando (alpha 0,25)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-23'}) SET r.tipo='deterministica', r.saliencia=null, r.estado='relevada', r.fuente='Grupo (PG0)', r.enunciado='SI no quedan pruebas y ninguna confirmada ENTONCES clasificacion incompleta', r.implementacion='estado del ticket' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-24'}) SET r.tipo='deterministica', r.saliencia=null, r.estado='relevada', r.fuente='T1', r.enunciado='SI no puede ingresar y no se sabe a que ENTONCES pregunta Q0', r.implementacion='no cubierta por los casos' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-25'}) SET r.tipo='deterministica', r.saliencia=null, r.estado='relevada', r.fuente='Respuesta a SM3; RE-05', r.enunciado='SI el SM4 agrupa reportes de la misma oficina ENTONCES alcance oficina y se reabre la clasificacion', r.implementacion='motor paso 2 (REABRE)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-26'}) SET r.tipo='deterministica', r.saliencia=null, r.estado='relevada', r.fuente='D3 y P6 PI1 SM1', r.enunciado='SI una hipotesis confirmada con evidencia verificada ENTONCES clasificacion cerrada con su subcategoria', r.implementacion='motor paso 3' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-27'}) SET r.tipo='deterministica', r.saliencia=null, r.estado='relevada', r.fuente='C1; PA3', r.enunciado='SI telefono IP o celular ENTONCES categoria Telefonia', r.implementacion='no cubierta por los casos' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (r:Regla {id:'RC-28'}) SET r.tipo='deterministica', r.saliencia=null, r.estado='relevada', r.fuente='PA4', r.enunciado='SI tras reabrir el error persiste ENTONCES error del sistema; si no vuelve, sesion colgada', r.implementacion='CONFIRMA_SI / DESCARTA_SI' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RI-01'}) SET r.tipo='heuristica (difusa)', r.saliencia=null, r.estado='reemplazada', r.fuente='PG1', r.enunciado='Regla de impacto del PG1 (trapecios)', r.implementacion='reemplazada por RB-01 (gaussianas, PI3)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RI-02'}) SET r.tipo='heuristica (difusa)', r.saliencia=null, r.estado='pendiente', r.fuente='PG1', r.enunciado='Regla de impacto con interrupcion o alternativa en el antecedente', r.implementacion='pendiente: la PI3 de SM2 deja interrupcion y alternativa para una ampliacion' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RI-03'}) SET r.tipo='heuristica (difusa)', r.saliencia=null, r.estado='reemplazada', r.fuente='PG1', r.enunciado='Regla de impacto del PG1 (trapecios)', r.implementacion='reemplazada por RB-02 (gaussianas, PI3)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RI-04'}) SET r.tipo='heuristica (difusa)', r.saliencia=null, r.estado='reemplazada', r.fuente='PG1', r.enunciado='Regla de impacto del PG1 (trapecios)', r.implementacion='reemplazada por RB-04 (gaussianas, PI3)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RI-05'}) SET r.tipo='heuristica (difusa)', r.saliencia=null, r.estado='pendiente', r.fuente='PG1', r.enunciado='Regla de impacto con interrupcion o alternativa en el antecedente', r.implementacion='pendiente: la PI3 de SM2 deja interrupcion y alternativa para una ampliacion' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RI-06'}) SET r.tipo='heuristica (difusa)', r.saliencia=null, r.estado='pendiente', r.fuente='PG1', r.enunciado='Regla de impacto con interrupcion o alternativa en el antecedente', r.implementacion='pendiente: la PI3 de SM2 deja interrupcion y alternativa para una ampliacion' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RI-07'}) SET r.tipo='heuristica (difusa)', r.saliencia=null, r.estado='reemplazada', r.fuente='PG1', r.enunciado='Regla de impacto del PG1 (trapecios)', r.implementacion='reemplazada por RB-03 (gaussianas, PI3)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RI-08'}) SET r.tipo='heuristica (difusa)', r.saliencia=null, r.estado='reemplazada', r.fuente='PG1', r.enunciado='Regla de impacto del PG1 (trapecios)', r.implementacion='reemplazada por RB-05 (gaussianas, PI3)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RI-09'}) SET r.tipo='heuristica (difusa)', r.saliencia=null, r.estado='reemplazada', r.fuente='PG1', r.enunciado='Regla de impacto del PG1 (trapecios)', r.implementacion='reemplazada por RB-06 (gaussianas, PI3)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RI-10'}) SET r.tipo='heuristica (difusa)', r.saliencia=null, r.estado='reemplazada', r.fuente='PG1', r.enunciado='Regla de impacto del PG1 (trapecios)', r.implementacion='reemplazada por RB-07 (gaussianas, PI3)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RI-11'}) SET r.tipo='heuristica (difusa)', r.saliencia=null, r.estado='pendiente', r.fuente='PG1', r.enunciado='Regla de impacto con interrupcion o alternativa en el antecedente', r.implementacion='pendiente: la PI3 de SM2 deja interrupcion y alternativa para una ampliacion' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RI-12'}) SET r.tipo='heuristica (difusa)', r.saliencia=null, r.estado='reemplazada', r.fuente='PG1', r.enunciado='Regla de impacto del PG1 (trapecios)', r.implementacion='reemplazada por RB-07 (gaussianas, PI3)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RU-01'}) SET r.tipo='heuristica (difusa)', r.saliencia=null, r.estado='relevada', r.fuente='PG1', r.enunciado='Regla de urgencia (ver ReglaDifusa)', r.implementacion='BR-SM2-URGENCIA' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RU-02'}) SET r.tipo='heuristica (difusa)', r.saliencia=null, r.estado='relevada', r.fuente='PG1', r.enunciado='Regla de urgencia (ver ReglaDifusa)', r.implementacion='BR-SM2-URGENCIA' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RU-03'}) SET r.tipo='heuristica (difusa)', r.saliencia=null, r.estado='a_validar', r.fuente='PG1', r.enunciado='Regla de urgencia (ver ReglaDifusa)', r.implementacion='BR-SM2-URGENCIA' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RU-04'}) SET r.tipo='heuristica (difusa)', r.saliencia=null, r.estado='relevada', r.fuente='PG1', r.enunciado='Regla de urgencia (ver ReglaDifusa)', r.implementacion='BR-SM2-URGENCIA' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RU-05'}) SET r.tipo='heuristica (difusa)', r.saliencia=null, r.estado='relevada', r.fuente='PG1', r.enunciado='Regla de urgencia (ver ReglaDifusa)', r.implementacion='BR-SM2-URGENCIA' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RU-06'}) SET r.tipo='heuristica (difusa)', r.saliencia=null, r.estado='a_validar', r.fuente='PG1', r.enunciado='Regla de urgencia (ver ReglaDifusa)', r.implementacion='BR-SM2-URGENCIA' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RU-07'}) SET r.tipo='heuristica (difusa)', r.saliencia=null, r.estado='relevada', r.fuente='PG1', r.enunciado='Regla de urgencia (ver ReglaDifusa)', r.implementacion='BR-SM2-URGENCIA' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RU-08'}) SET r.tipo='heuristica (difusa)', r.saliencia=null, r.estado='relevada', r.fuente='PG1', r.enunciado='Regla de urgencia (ver ReglaDifusa)', r.implementacion='BR-SM2-URGENCIA' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RS-01'}) SET r.tipo='deterministica', r.saliencia=null, r.estado='relevada', r.fuente='Devolucion PI1 SM2; PG1', r.enunciado='SI no se registra la alternativa ENTONCES desconocida: se evalua con los dos extremos y marca de supuesto', r.implementacion='escenarios peor/mejor en VALOR_DE' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RS-02'}) SET r.tipo='deterministica', r.saliencia=null, r.estado='relevada', r.fuente='E-P9', r.enunciado='SI el puesto es clave segun el padron ENTONCES dependencia 9 o 10', r.implementacion='dato del padron (Puesto.dependencia)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RS-04'}) SET r.tipo='contextual', r.saliencia=null, r.estado='a_validar', r.fuente='E-P8', r.enunciado='SI la fecha coincide con un evento del calendario ENTONCES momento critico', r.implementacion='motor paso 1 (OCURRE_EN)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (r:Regla {id:'RS-05'}) SET r.tipo='deterministica', r.saliencia=null, r.estado='relevada', r.fuente='PG0; PI1 SM2', r.enunciado='SI falta un dato de entrada ENTONCES el SM2 no evalua', r.implementacion='motor paso 4 (base completa)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM3'}) MERGE (r:Regla {id:'RP-M'}) SET r.tipo='documental y empirica', r.saliencia=90, r.estado='relevada', r.fuente='ITIL 4; E-P4', r.enunciado='SI impacto i Y urgencia u ENTONCES prioridad base de la celda (i, u)', r.implementacion='motor paso 5 (CeldaMatriz)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM3'}) MERGE (r:Regla {id:'RP-01'}) SET r.tipo='deterministica', r.saliencia=40, r.estado='relevada', r.fuente='E-P9; C6; D1', r.enunciado='SI puesto clave Y falla total Y sin alternativa ENTONCES minimo P1', r.implementacion='motor paso 5' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM3'}) MERGE (r:Regla {id:'RP-02'}) SET r.tipo='deterministica', r.saliencia=40, r.estado='relevada', r.fuente='E-P8; C5; S4; D1', r.enunciado='SI ventanilla Y falla total Y sin respaldo ENTONCES minimo P2', r.implementacion='motor paso 5' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM3'}) MERGE (r:Regla {id:'RP-03'}) SET r.tipo='deterministica', r.saliencia=30, r.estado='relevada', r.fuente='E-P10; S1; D2', r.enunciado='SI gerente o presidente ENTONCES marca atencion inmediata sin cambiar la prioridad', r.implementacion='motor paso 5' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM3'}) MERGE (r:Regla {id:'RP-04'}) SET r.tipo='deterministica', r.saliencia=40, r.estado='relevada', r.fuente='E-P8; C4; C5; S2', r.enunciado='SI servicio critico Y momento critico Y falla total Y sin alternativa ENTONCES minimo P2', r.implementacion='motor paso 5' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM3'}) MERGE (r:Regla {id:'RP-05'}) SET r.tipo='heuristica', r.saliencia=80, r.estado='a_validar', r.fuente='Catedra; Grupo', r.enunciado='SI vencimiento comprobable cercano Y sin alternativa ENTONCES sube un nivel', r.implementacion='condicion difusa BR-SM3-VENCIMIENTO (RFV-01 a RFV-05)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM3'}) MERGE (r:Regla {id:'RP-06'}) SET r.tipo='deterministica', r.saliencia=60, r.estado='relevada', r.fuente='E-P9; C6; S3', r.enunciado='SI respaldo configurado ENTONCES maximo P3', r.implementacion='motor paso 5' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM3'}) MERGE (r:Regla {id:'RP-07'}) SET r.tipo='deterministica', r.saliencia=60, r.estado='relevada', r.fuente='E-P4; B2; D7', r.enunciado='SI solicitud o consulta ENTONCES P4', r.implementacion='motor paso 5' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM3'}) MERGE (r:Regla {id:'RP-08'}) SET r.tipo='deterministica', r.saliencia=30, r.estado='relevada', r.fuente='Caso real 3; B5', r.enunciado='SI dice que es urgente ENTONCES solo traza', r.implementacion='no cubierta por los casos' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM3'}) MERGE (r:Regla {id:'RP-09'}) SET r.tipo='deterministica', r.saliencia=50, r.estado='relevada', r.fuente='PG0; H1', r.enunciado='SI minimo y maximo se contradicen ENTONCES minimo provisorio y marca de conflicto', r.implementacion='motor paso 5' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM3'}) MERGE (r:Regla {id:'RP-10'}) SET r.tipo='deterministica', r.saliencia=null, r.estado='relevada', r.fuente='H2; S2', r.enunciado='Momento, dependencia o alternativa solo pueden ser minimo o maximo', r.implementacion='restriccion de diseno' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM3'}) MERGE (r:Regla {id:'RP-11'}) SET r.tipo='deterministica', r.saliencia=10, r.estado='relevada', r.fuente='H5', r.enunciado='SI una regla se dispara sin cambiar la prioridad ENTONCES se registra sin efecto', r.implementacion='DISPARO {efecto: sin efecto}' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM3'}) MERGE (r:Regla {id:'RP-12'}) SET r.tipo='heuristica (difusa)', r.saliencia=90, r.estado='a_validar', r.fuente='PI1 SM3', r.enunciado='SI las dos prioridades con mas grado difieren en menos de 0,15 ENTONCES la mas urgente y marca de frontera', r.implementacion='motor paso 5' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM3'}) MERGE (r:Regla {id:'RP-13'}) SET r.tipo='deterministica', r.saliencia=30, r.estado='relevada', r.fuente='RC-23', r.enunciado='SI clasificacion incompleta ENTONCES marca provisional', r.implementacion='motor paso 5' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM3'}) MERGE (r:Regla {id:'RP-14'}) SET r.tipo='deterministica', r.saliencia=100, r.estado='relevada', r.fuente='B5; S5', r.enunciado='SI el puesto declarado no coincide con el padron ENTONCES vale el padron y queda en la traza', r.implementacion='motor paso 5' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM3'}) MERGE (r:Regla {id:'RP-15'}) SET r.tipo='deterministica y empirica', r.saliencia=10, r.estado='relevada', r.fuente='S6; D6', r.enunciado='SI el SM4 agrupa reportes ENTONCES la prioridad se mantiene', r.implementacion='motor paso 5' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM3'}) MERGE (r:Regla {id:'RP-16'}) SET r.tipo='deterministica', r.saliencia=10, r.estado='relevada', r.fuente='H4; D5; S4', r.enunciado='Mapa de la alternativa a tipo; si es desconocida, extremos, la mas urgente provisoria y revision', r.implementacion='motor paso 6' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM3'}) MERGE (r:Regla {id:'RP-17'}) SET r.tipo='empirica', r.saliencia=10, r.estado='a_validar', r.fuente='E-P4; C2; D3', r.enunciado='Tiempo de referencia por prioridad (parametros de prueba)', r.implementacion='propiedad Prioridad.tiempo_referencia' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM3'}) MERGE (r:Regla {id:'RP-18'}) SET r.tipo='deterministica', r.saliencia=80, r.estado='a_validar', r.fuente='Correccion de la catedra a la PI3 de SM3 (PG2)', r.enunciado='SI la demora de la alternativa es desconocida ENTONCES la subida por vencimiento no se aplica sola: se informa el intervalo y marca de supuesto', r.implementacion='motor paso 5 (nueva en PG2)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM4'}) MERGE (r:Regla {id:'RE-01'}) SET r.tipo='deterministica', r.saliencia=100, r.estado='relevada', r.fuente='Entrevista PG0', r.enunciado='SI prioridad P1 ENTONCES escalar al especialista y avisar al coordinador sin esperar el checklist', r.implementacion='motor paso 7' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM4'}) MERGE (r:Regla {id:'RE-02'}) SET r.tipo='heuristica (difusa)', r.saliencia=95, r.estado='a_validar', r.fuente='Entrevista PG0; caso limite', r.enunciado='SI en N1 sin causa Y urgencia de escalamiento >= alpha ENTONCES escalar al especialista (y coordinador con 0,75)', r.implementacion='motor paso 7; condicion difusa BR-SM4-ESCALAMIENTO' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM4'}) MERGE (r:Regla {id:'RE-03'}) SET r.tipo='heuristica', r.saliencia=85, r.estado='a_validar', r.fuente='PI1 SM4', r.enunciado='SI 2 o mas reasignaciones ENTONCES escalar al coordinador', r.implementacion='motor paso 7' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM4'}) MERGE (r:Regla {id:'RE-04'}) SET r.tipo='deterministica', r.saliencia=90, r.estado='suspendida', r.fuente='PG1', r.enunciado='SI supera el tiempo de referencia ENTONCES escalar al coordinador', r.implementacion='suspendida: tiempos sin relevar' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM4'}) MERGE (r:Regla {id:'RE-05'}) SET r.tipo='contextual', r.saliencia=80, r.estado='relevada', r.fuente='PI1 SM4; S6; PA7', r.enunciado='SI reportes del mismo sintoma en la misma oficina con pertenencia a oficina >= 0,5 ENTONCES incidente masivo y aviso al SM1', r.implementacion='motor paso 2' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM4'}) MERGE (r:Regla {id:'RD-01'}) SET r.tipo='deterministica y empirica', r.saliencia=60, r.estado='relevada', r.fuente='E-P11; C1; T1-T4', r.enunciado='SI la causa se resuelve en la llamada ENTONCES queda en N1', r.implementacion='motor paso 8' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM4'}) MERGE (r:Regla {id:'RD-02'}) SET r.tipo='deterministica', r.saliencia=50, r.estado='suspendida', r.fuente='PG1', r.enunciado='SI evidencia fisica ENTONCES N2 Soporte en sitio', r.implementacion='suspendida: equipo sin confirmar -> RD-12' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM4'}) MERGE (r:Regla {id:'RD-04'}) SET r.tipo='deterministica y empirica', r.saliencia=50, r.estado='relevada', r.fuente='Caso real 1; T5; PA1', r.enunciado='SI evidencia de red verificada ENTONCES N3 Telecomunicaciones con capturas', r.implementacion='motor paso 8 (INDICA)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM4'}) MERGE (r:Regla {id:'RD-05'}) SET r.tipo='deterministica y empirica', r.saliencia=50, r.estado='relevada', r.fuente='Caso real 2; C1; C9; PA4', r.enunciado='SI la red responde y el error interno persiste ENTONCES N3 Desarrollo', r.implementacion='motor paso 8 (INDICA)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM4'}) MERGE (r:Regla {id:'RD-07'}) SET r.tipo='deterministica', r.saliencia=70, r.estado='a_validar', r.fuente='PI1 SM4; PI3 SM1 f.4', r.enunciado='SI hay que derivar Y faltan evidencias o la plausibilidad no es alta Y no es P1 ENTONCES vuelve al operador', r.implementacion='motor paso 8' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM4'}) MERGE (r:Regla {id:'RD-09'}) SET r.tipo='contextual', r.saliencia=55, r.estado='relevada', r.fuente='PI1 SM4; B9; PA2', r.enunciado='SI sospecha de seguridad sin campana ENTONCES N3 Seguridad Informatica', r.implementacion='no cubierta por los casos' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM4'}) MERGE (r:Regla {id:'RD-10'}) SET r.tipo='deterministica', r.saliencia=50, r.estado='suspendida', r.fuente='PG1', r.enunciado='SI un servicio central no responde ENTONCES Servidores e Infraestructura', r.implementacion='suspendida: sector sin relevar' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM4'}) MERGE (r:Regla {id:'RD-11'}) SET r.tipo='deterministica y empirica', r.saliencia=50, r.estado='relevada', r.fuente='T6; C1', r.enunciado='SI solicitud de permisos de carpeta ENTONCES Seguridad Informatica', r.implementacion='motor paso 8 (ES_ATENDIDA_POR)' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM4'}) MERGE (r:Regla {id:'RD-12'}) SET r.tipo='deterministica', r.saliencia=10, r.estado='a_validar', r.fuente='Correccion PG0', r.enunciado='SI ninguna regla de derivacion aplica ENTONCES en revision y al coordinador', r.implementacion='motor paso 8' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (sm:Submodulo {id:'SM4'}) MERGE (r:Regla {id:'RD-13'}) SET r.tipo='deterministica', r.saliencia=50, r.estado='relevada', r.fuente='C1; PA3', r.enunciado='SI categoria Telefonia ENTONCES Telecomunicaciones', r.implementacion='no cubierta por los casos' MERGE (r)-[:DEFINIDA_EN]->(sm);
MATCH (a:Regla {id:'RE-05'}), (b:Regla {id:'RC-25'}) MERGE (a)-[:AVISA_A {motivo:'reabrir alcance'}]->(b);
MATCH (a:Regla {id:'RE-05'}), (b:Regla {id:'RP-15'}) MERGE (a)-[:AVISA_A {motivo:'la prioridad no cambia'}]->(b);

// #####################################################################
// Archivo: 04_conocimiento_difuso.cypher
// #####################################################################
// =====================================================================
// Grupo 7 - 5K9 | PG2: Base de conocimiento del triage de mesa de ayuda
// 04. Conocimiento difuso integrado de las cuatro PI3 (variables, etiquetas, reglas y acciones)
// Neo4j Community 5.26, sin APOC. Cada sentencia termina en punto y coma.
// =====================================================================

MATCH (sm:Submodulo {id:'SM1'}) MERGE (v:VariableDifusa {nombre:'perdida_ping'}) SET v.rol='entrada', v.universo_min=0.0, v.universo_max=100.0, v.unidad='% de paquetes perdidos (ping -n 100 a la puerta de enlace)', v.origen='Evidencia.valor_num (Verificacion Ping, evidencia de red)', v.fuente='PA1; PA5 (calibracion 12/10/2026)', v.calibracion='experto_unico', v.puntos=null MERGE (v)-[:DEFINIDA_EN]->(sm);
MATCH (v:VariableDifusa {nombre:'perdida_ping'}) MERGE (e:EtiquetaDifusa {variable:'perdida_ping', nombre:'trafica'}) SET e.funcion='hombro_izq', e.centro=2.0, e.sigma=3.8, e.estado='relevada', e.justificacion='PA5: hasta 2 % trafica', e.calibracion='experto_unico' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'perdida_ping'}) MERGE (e:EtiquetaDifusa {variable:'perdida_ping', nombre:'intermitente'}) SET e.funcion='gauss', e.centro=11.0, e.sigma=3.8, e.estado='relevada', e.justificacion='PA5: centro de la zona de duda [2, 20]', e.calibracion='experto_unico' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'perdida_ping'}) MERGE (e:EtiquetaDifusa {variable:'perdida_ping', nombre:'constantes'}) SET e.funcion='hombro_der', e.centro=20.0, e.sigma=3.8, e.estado='relevada', e.justificacion='PA5: desde 20 % perdidas constantes', e.calibracion='experto_unico' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (v:VariableDifusa {nombre:'dias_encendida'}) SET v.rol='entrada', v.universo_min=0.0, v.universo_max=30.0, v.unidad='dias desde el ultimo reinicio', v.origen='Evidencia.valor_num (Revision remota de la PC)', v.fuente='PA6; T2', v.calibracion='experto_unico', v.puntos=null MERGE (v)-[:DEFINIDA_EN]->(sm);
MATCH (v:VariableDifusa {nombre:'dias_encendida'}) MERGE (e:EtiquetaDifusa {variable:'dias_encendida', nombre:'reciente'}) SET e.funcion='hombro_izq', e.centro=1.0, e.sigma=0.85, e.estado='relevada', e.justificacion='PA6: hasta 1 dia', e.calibracion='experto_unico' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'dias_encendida'}) MERGE (e:EtiquetaDifusa {variable:'dias_encendida', nombre:'normal'}) SET e.funcion='gauss', e.centro=3.0, e.sigma=0.85, e.estado='relevada', e.justificacion='PA6: centro de [1, 5]', e.calibracion='experto_unico' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'dias_encendida'}) MERGE (e:EtiquetaDifusa {variable:'dias_encendida', nombre:'prolongado'}) SET e.funcion='hombro_der', e.centro=5.0, e.sigma=0.85, e.estado='relevada', e.justificacion='PA6 y T2: desde 5 dias', e.calibracion='experto_unico' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (v:VariableDifusa {nombre:'proporcion_afectados'}) SET v.rol='entrada', v.universo_min=0.0, v.universo_max=1.0, v.unidad='reportes similares de la oficina / Oficina.puestos', v.origen='Consulta de reportes similares (misma oficina, mismo sintoma, ventana de 60 min) / Oficina.puestos', v.fuente='PA7', v.calibracion='experto_unico', v.puntos=null MERGE (v)-[:DEFINIDA_EN]->(sm);
MATCH (v:VariableDifusa {nombre:'proporcion_afectados'}) MERGE (e:EtiquetaDifusa {variable:'proporcion_afectados', nombre:'individual'}) SET e.funcion='hombro_izq', e.centro=0.1, e.sigma=0.0425, e.estado='relevada', e.justificacion='PA7: 1 de 10', e.calibracion='experto_unico' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'proporcion_afectados'}) MERGE (e:EtiquetaDifusa {variable:'proporcion_afectados', nombre:'parcial'}) SET e.funcion='gauss', e.centro=0.2, e.sigma=0.0425, e.estado='relevada', e.justificacion='PA7: 2 de 10, duda', e.calibracion='experto_unico' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'proporcion_afectados'}) MERGE (e:EtiquetaDifusa {variable:'proporcion_afectados', nombre:'oficina'}) SET e.funcion='hombro_der', e.centro=0.3, e.sigma=0.0425, e.estado='relevada', e.justificacion='PA7: 3 o mas de 10', e.calibracion='experto_unico' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (sm:Submodulo {id:'SM1'}) MERGE (v:VariableDifusa {nombre:'plausibilidad'}) SET v.rol='salida', v.universo_min=0.0, v.universo_max=1.0, v.unidad='grado (0 a 1)', v.origen='Inferencia SM1 -> relacion EVALUA_HIPOTESIS', v.fuente='PI3 SM1 c.5', v.calibracion='criterio_de_cruce', v.puntos=101 MERGE (v)-[:DEFINIDA_EN]->(sm);
MATCH (v:VariableDifusa {nombre:'plausibilidad'}) MERGE (e:EtiquetaDifusa {variable:'plausibilidad', nombre:'baja'}) SET e.funcion='gauss', e.centro=0.0, e.sigma=0.21, e.estado='relevada', e.justificacion='cruce con media en 0,25', e.calibracion='criterio_de_cruce' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'plausibilidad'}) MERGE (e:EtiquetaDifusa {variable:'plausibilidad', nombre:'media'}) SET e.funcion='gauss', e.centro=0.5, e.sigma=0.21, e.estado='relevada', e.justificacion='zona de seguir verificando', e.calibracion='criterio_de_cruce' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'plausibilidad'}) MERGE (e:EtiquetaDifusa {variable:'plausibilidad', nombre:'alta'}) SET e.funcion='gauss', e.centro=1.0, e.sigma=0.21, e.estado='relevada', e.justificacion='cruce con media en 0,75', e.calibracion='criterio_de_cruce' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (v:VariableDifusa {nombre:'usuarios_afectados'}) SET v.rol='entrada', v.universo_min=0.0, v.universo_max=60.0, v.unidad='usuarios (mas de 60 se toma como 60)', v.origen='Ticket.usuarios_afectados (alcance del SM1)', v.fuente='PI3 SM2 c; valores iniciales', v.calibracion='propuesta_grupo', v.puntos=null MERGE (v)-[:DEFINIDA_EN]->(sm);
MATCH (v:VariableDifusa {nombre:'usuarios_afectados'}) MERGE (e:EtiquetaDifusa {variable:'usuarios_afectados', nombre:'pocos'}) SET e.funcion='hombro_izq', e.centro=1.0, e.sigma=2.5, e.estado='a_validar', e.justificacion='CU1: un usuario', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'usuarios_afectados'}) MERGE (e:EtiquetaDifusa {variable:'usuarios_afectados', nombre:'varios'}) SET e.funcion='gauss', e.centro=10.0, e.sigma=4.5, e.estado='a_validar', e.justificacion='grupo de trabajo chico', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'usuarios_afectados'}) MERGE (e:EtiquetaDifusa {variable:'usuarios_afectados', nombre:'muchos'}) SET e.funcion='hombro_der', e.centro=35.0, e.sigma=12.0, e.estado='a_validar', e.justificacion='sector completo o sede chica', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (v:VariableDifusa {nombre:'criticidad_servicio'}) SET v.rol='entrada', v.universo_min=0.0, v.universo_max=10.0, v.unidad='escala 0 a 10', v.origen='Servicio.criticidad (relacion AFECTA)', v.fuente='E-P7 (criticos 9 y 10); resto propuesta del grupo', v.calibracion='propuesta_grupo', v.puntos=null MERGE (v)-[:DEFINIDA_EN]->(sm);
MATCH (v:VariableDifusa {nombre:'criticidad_servicio'}) MERGE (e:EtiquetaDifusa {variable:'criticidad_servicio', nombre:'baja'}) SET e.funcion='hombro_izq', e.centro=3.0, e.sigma=1.5, e.estado='a_validar', e.justificacion='programas de un solo puesto', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'criticidad_servicio'}) MERGE (e:EtiquetaDifusa {variable:'criticidad_servicio', nombre:'media'}) SET e.funcion='gauss', e.centro=5.5, e.sigma=1.5, e.estado='a_validar', e.justificacion='digitalizacion, correo, VPN', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'criticidad_servicio'}) MERGE (e:EtiquetaDifusa {variable:'criticidad_servicio', nombre:'alta'}) SET e.funcion='hombro_der', e.centro=8.0, e.sigma=1.5, e.estado='relevada', e.justificacion='criticos de E-P7', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (v:VariableDifusa {nombre:'impacto'}) SET v.rol='salida', v.universo_min=0.0, v.universo_max=100.0, v.unidad='puntos (0 a 100)', v.origen='Inferencia SM2 -> Ticket.impacto', v.fuente='PI3 SM2; centros heredados del PG1', v.calibracion='propuesta_grupo', v.puntos=1001 MERGE (v)-[:DEFINIDA_EN]->(sm);
MATCH (v:VariableDifusa {nombre:'impacto'}) MERGE (e:EtiquetaDifusa {variable:'impacto', nombre:'BAJO'}) SET e.funcion='hombro_izq', e.centro=10.0, e.sigma=12.0, e.estado='a_validar', e.justificacion='rango bajo del PG1', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'impacto'}) MERGE (e:EtiquetaDifusa {variable:'impacto', nombre:'MEDIO'}) SET e.funcion='gauss', e.centro=45.0, e.sigma=10.0, e.estado='a_validar', e.justificacion='valor medio del PG1', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'impacto'}) MERGE (e:EtiquetaDifusa {variable:'impacto', nombre:'ALTO'}) SET e.funcion='gauss', e.centro=70.0, e.sigma=8.0, e.estado='a_validar', e.justificacion='valor alto del PG1 (CU3)', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'impacto'}) MERGE (e:EtiquetaDifusa {variable:'impacto', nombre:'CRITICO'}) SET e.funcion='hombro_der', e.centro=90.0, e.sigma=8.0, e.estado='a_validar', e.justificacion='extremo alto', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (v:VariableDifusa {nombre:'interrupcion'}) SET v.rol='entrada', v.universo_min=0.0, v.universo_max=1.0, v.unidad='grado de corte del servicio', v.origen='Ticket.interrupcion', v.fuente='PG1 h.1', v.calibracion='propuesta_grupo', v.puntos=null MERGE (v)-[:DEFINIDA_EN]->(sm);
MATCH (v:VariableDifusa {nombre:'interrupcion'}) MERGE (e:EtiquetaDifusa {variable:'interrupcion', nombre:'PARCIAL'}) SET e.funcion='trapecio', e.a=0, e.b=0, e.c=0.4, e.d=0.7, e.estado='a_validar', e.justificacion='lentitud', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'interrupcion'}) MERGE (e:EtiquetaDifusa {variable:'interrupcion', nombre:'TOTAL'}) SET e.funcion='trapecio', e.a=0.4, e.b=0.7, e.c=1, e.d=1, e.estado='a_validar', e.justificacion='no anda', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (v:VariableDifusa {nombre:'alternativa'}) SET v.rol='entrada', v.universo_min=0.0, v.universo_max=1.0, v.unidad='grado de alternativa', v.origen='Alternativa.valor (relacion DISPONE_DE); desconocida -> escenarios RS-01', v.fuente='PG1 h.1; RS-01', v.calibracion='propuesta_grupo', v.puntos=null MERGE (v)-[:DEFINIDA_EN]->(sm);
MATCH (v:VariableDifusa {nombre:'alternativa'}) MERGE (e:EtiquetaDifusa {variable:'alternativa', nombre:'BAJA'}) SET e.funcion='trapecio', e.a=0, e.b=0, e.c=0.2, e.d=0.4, e.estado='a_validar', e.justificacion='sin alternativa', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'alternativa'}) MERGE (e:EtiquetaDifusa {variable:'alternativa', nombre:'MEDIA'}) SET e.funcion='trapecio', e.a=0.3, e.b=0.5, e.c=0.5, e.d=0.7, e.estado='a_validar', e.justificacion='con demora', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'alternativa'}) MERGE (e:EtiquetaDifusa {variable:'alternativa', nombre:'ALTA'}) SET e.funcion='trapecio', e.a=0.6, e.b=0.8, e.c=1, e.d=1, e.estado='a_validar', e.justificacion='respaldo configurado', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (v:VariableDifusa {nombre:'momento_operativo'}) SET v.rol='entrada', v.universo_min=0.0, v.universo_max=10.0, v.unidad='escala 0 a 10', v.origen='RS-04: fecha del ticket contra el calendario operativo', v.fuente='PG1 h.1; E-P8', v.calibracion='propuesta_grupo', v.puntos=null MERGE (v)-[:DEFINIDA_EN]->(sm);
MATCH (v:VariableDifusa {nombre:'momento_operativo'}) MERGE (e:EtiquetaDifusa {variable:'momento_operativo', nombre:'NORMAL'}) SET e.funcion='trapecio', e.a=0, e.b=0, e.c=2, e.d=4, e.estado='a_validar', e.justificacion='dia comun', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'momento_operativo'}) MERGE (e:EtiquetaDifusa {variable:'momento_operativo', nombre:'SENSIBLE'}) SET e.funcion='trapecio', e.a=3, e.b=5, e.c=5, e.d=7, e.estado='a_validar', e.justificacion='dias previos', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'momento_operativo'}) MERGE (e:EtiquetaDifusa {variable:'momento_operativo', nombre:'CRITICO'}) SET e.funcion='trapecio', e.a=6, e.b=8, e.c=10, e.d=10, e.estado='a_validar', e.justificacion='evento del calendario', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (v:VariableDifusa {nombre:'dependencia_puesto'}) SET v.rol='entrada', v.universo_min=0.0, v.universo_max=10.0, v.unidad='escala 0 a 10', v.origen='Puesto.dependencia (padron, RS-02)', v.fuente='PG1 h.1; E-P9', v.calibracion='propuesta_grupo', v.puntos=null MERGE (v)-[:DEFINIDA_EN]->(sm);
MATCH (v:VariableDifusa {nombre:'dependencia_puesto'}) MERGE (e:EtiquetaDifusa {variable:'dependencia_puesto', nombre:'BAJA'}) SET e.funcion='trapecio', e.a=0, e.b=0, e.c=2, e.d=4, e.estado='a_validar', e.justificacion='puesto general', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'dependencia_puesto'}) MERGE (e:EtiquetaDifusa {variable:'dependencia_puesto', nombre:'MEDIA'}) SET e.funcion='trapecio', e.a=3, e.b=5, e.c=5, e.d=7, e.estado='a_validar', e.justificacion='ventanilla', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'dependencia_puesto'}) MERGE (e:EtiquetaDifusa {variable:'dependencia_puesto', nombre:'ALTA'}) SET e.funcion='trapecio', e.a=6, e.b=8, e.c=10, e.d=10, e.estado='relevada', e.justificacion='puesto clave (E-P9)', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (sm:Submodulo {id:'SM2'}) MERGE (v:VariableDifusa {nombre:'urgencia'}) SET v.rol='salida', v.universo_min=0.0, v.universo_max=100.0, v.unidad='puntos (0 a 100)', v.origen='Inferencia SM2 -> Ticket.urgencia', v.fuente='PG1 h.1', v.calibracion='propuesta_grupo', v.puntos=1001 MERGE (v)-[:DEFINIDA_EN]->(sm);
MATCH (v:VariableDifusa {nombre:'urgencia'}) MERGE (e:EtiquetaDifusa {variable:'urgencia', nombre:'BAJA'}) SET e.funcion='trapecio', e.a=0, e.b=0, e.c=20, e.d=40, e.estado='a_validar', e.justificacion='', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'urgencia'}) MERGE (e:EtiquetaDifusa {variable:'urgencia', nombre:'MEDIA'}) SET e.funcion='trapecio', e.a=30, e.b=50, e.c=50, e.d=70, e.estado='a_validar', e.justificacion='', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'urgencia'}) MERGE (e:EtiquetaDifusa {variable:'urgencia', nombre:'ALTA'}) SET e.funcion='trapecio', e.a=60, e.b=80, e.c=100, e.d=100, e.estado='a_validar', e.justificacion='', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (sm:Submodulo {id:'SM3'}) MERGE (v:VariableDifusa {nombre:'vencimiento_min'}) SET v.rol='entrada', v.universo_min=0.0, v.universo_max=480.0, v.unidad='minutos que faltan para el vencimiento (mas de 480 = 480)', v.origen='Vencimiento.minutos_restantes, solo si esta verificado (RP-14)', v.fuente='PI3 SM3 c.2; D4 pendiente', v.calibracion='propuesta_grupo', v.puntos=null MERGE (v)-[:DEFINIDA_EN]->(sm);
MATCH (v:VariableDifusa {nombre:'vencimiento_min'}) MERGE (e:EtiquetaDifusa {variable:'vencimiento_min', nombre:'INMINENTE'}) SET e.funcion='gauss', e.centro=0.0, e.sigma=60.0, e.estado='a_validar', e.justificacion='pleno cuando ya vence', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'vencimiento_min'}) MERGE (e:EtiquetaDifusa {variable:'vencimiento_min', nombre:'PROXIMO'}) SET e.funcion='gauss', e.centro=180.0, e.sigma=60.0, e.estado='a_validar', e.justificacion='vence en la tarde', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'vencimiento_min'}) MERGE (e:EtiquetaDifusa {variable:'vencimiento_min', nombre:'LEJANO'}) SET e.funcion='gauss', e.centro=480.0, e.sigma=110.0, e.estado='a_validar', e.justificacion='fin de la jornada', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (sm:Submodulo {id:'SM3'}) MERGE (v:VariableDifusa {nombre:'demora_alt_min'}) SET v.rol='entrada', v.universo_min=0.0, v.universo_max=240.0, v.unidad='minutos hasta poder seguir trabajando', v.origen='Alternativa.demora_min (pregunta al operador); si el usuario no sabe queda DESCONOCIDA', v.fuente='D5; PI3 SM3 c.2; correccion de la catedra', v.calibracion='propuesta_grupo', v.puntos=null MERGE (v)-[:DEFINIDA_EN]->(sm);
MATCH (v:VariableDifusa {nombre:'demora_alt_min'}) MERGE (e:EtiquetaDifusa {variable:'demora_alt_min', nombre:'INMEDIATA'}) SET e.funcion='gauss', e.centro=0.0, e.sigma=10.0, e.estado='a_validar', e.justificacion='otra PC al lado', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'demora_alt_min'}) MERGE (e:EtiquetaDifusa {variable:'demora_alt_min', nombre:'CON_DEMORA'}) SET e.funcion='gauss', e.centro=45.0, e.sigma=25.0, e.estado='relevada', e.justificacion='D5: media hora a una hora', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'demora_alt_min'}) MERGE (e:EtiquetaDifusa {variable:'demora_alt_min', nombre:'SIN_ALTERNATIVA'}) SET e.funcion='gauss', e.centro=240.0, e.sigma=70.0, e.estado='a_validar', e.justificacion='sin trabajar hasta la reparacion', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (sm:Submodulo {id:'SM3'}) MERGE (v:VariableDifusa {nombre:'ajuste_prioridad'}) SET v.rol='salida', v.universo_min=0.0, v.universo_max=100.0, v.unidad='puntos (0 a 100)', v.origen='Inferencia SM3 -> condicion de RP-05', v.fuente='PI3 SM3 c.2', v.calibracion='propuesta_grupo', v.puntos=1001 MERGE (v)-[:DEFINIDA_EN]->(sm);
MATCH (v:VariableDifusa {nombre:'ajuste_prioridad'}) MERGE (e:EtiquetaDifusa {variable:'ajuste_prioridad', nombre:'MANTENER'}) SET e.funcion='gauss', e.centro=0.0, e.sigma=18.0, e.estado='a_validar', e.justificacion='', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'ajuste_prioridad'}) MERGE (e:EtiquetaDifusa {variable:'ajuste_prioridad', nombre:'CONSIDERAR'}) SET e.funcion='gauss', e.centro=50.0, e.sigma=15.0, e.estado='a_validar', e.justificacion='', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'ajuste_prioridad'}) MERGE (e:EtiquetaDifusa {variable:'ajuste_prioridad', nombre:'SUBIR'}) SET e.funcion='gauss', e.centro=100.0, e.sigma=18.0, e.estado='a_validar', e.justificacion='', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (sm:Submodulo {id:'SM4'}) MERGE (v:VariableDifusa {nombre:'tiempo_n1'}) SET v.rol='entrada', v.universo_min=0.0, v.universo_max=60.0, v.unidad='minutos en N1 sin causa encontrada', v.origen='Ticket.tiempo_en_N1 (demonio DM04 if-modified)', v.fuente='Entrevista PG0 (entre 30 y 40 min); caso limite PI1', v.calibracion='propuesta_grupo', v.puntos=null MERGE (v)-[:DEFINIDA_EN]->(sm);
MATCH (v:VariableDifusa {nombre:'tiempo_n1'}) MERGE (e:EtiquetaDifusa {variable:'tiempo_n1', nombre:'razonable'}) SET e.funcion='hombro_izq', e.centro=30.0, e.sigma=4.25, e.estado='a_validar', e.justificacion='pleno hasta 30 min', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'tiempo_n1'}) MERGE (e:EtiquetaDifusa {variable:'tiempo_n1', nombre:'limite'}) SET e.funcion='gauss', e.centro=35.0, e.sigma=4.25, e.estado='a_validar', e.justificacion='centro de la franja 30 a 40', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'tiempo_n1'}) MERGE (e:EtiquetaDifusa {variable:'tiempo_n1', nombre:'prolongado'}) SET e.funcion='hombro_der', e.centro=40.0, e.sigma=4.25, e.estado='a_validar', e.justificacion='pleno desde 40 min', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (sm:Submodulo {id:'SM4'}) MERGE (v:VariableDifusa {nombre:'reportes_similares'}) SET v.rol='entrada', v.universo_min=0.0, v.universo_max=10.0, v.unidad='reportes del mismo sintoma en la ventana (toda la organizacion)', v.origen='Consulta de reportes similares (mismo sintoma, ventana de 60 min)', v.fuente='PI2 y PI3 SM4; PA7 como referencia', v.calibracion='propuesta_grupo', v.puntos=null MERGE (v)-[:DEFINIDA_EN]->(sm);
MATCH (v:VariableDifusa {nombre:'reportes_similares'}) MERGE (e:EtiquetaDifusa {variable:'reportes_similares', nombre:'individual'}) SET e.funcion='hombro_izq', e.centro=1.0, e.sigma=0.85, e.estado='a_validar', e.justificacion='un reporte', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'reportes_similares'}) MERGE (e:EtiquetaDifusa {variable:'reportes_similares', nombre:'grupal'}) SET e.funcion='gauss', e.centro=3.0, e.sigma=0.85, e.estado='a_validar', e.justificacion='dos a cuatro usuarios', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'reportes_similares'}) MERGE (e:EtiquetaDifusa {variable:'reportes_similares', nombre:'masivo'}) SET e.funcion='hombro_der', e.centro=5.0, e.sigma=0.85, e.estado='a_validar', e.justificacion='cinco usuarios (PI2)', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (sm:Submodulo {id:'SM4'}) MERGE (v:VariableDifusa {nombre:'urgencia_escalamiento'}) SET v.rol='salida', v.universo_min=0.0, v.universo_max=100.0, v.unidad='puntos (0 a 100)', v.origen='Inferencia SM4 -> condicion de RE-02 y del aviso al coordinador', v.fuente='PI3 SM4 c.2', v.calibracion='propuesta_grupo', v.puntos=1001 MERGE (v)-[:DEFINIDA_EN]->(sm);
MATCH (v:VariableDifusa {nombre:'urgencia_escalamiento'}) MERGE (e:EtiquetaDifusa {variable:'urgencia_escalamiento', nombre:'baja'}) SET e.funcion='gauss', e.centro=0.0, e.sigma=15.0, e.estado='a_validar', e.justificacion='seguir el flujo normal', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'urgencia_escalamiento'}) MERGE (e:EtiquetaDifusa {variable:'urgencia_escalamiento', nombre:'media'}) SET e.funcion='gauss', e.centro=50.0, e.sigma=12.0, e.estado='a_validar', e.justificacion='escalar al especialista', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (v:VariableDifusa {nombre:'urgencia_escalamiento'}) MERGE (e:EtiquetaDifusa {variable:'urgencia_escalamiento', nombre:'alta'}) SET e.funcion='gauss', e.centro=100.0, e.sigma=15.0, e.estado='a_validar', e.justificacion='escalar y avisar al coordinador', e.calibracion='propuesta_grupo' MERGE (v)-[:TIENE_ETIQUETA]->(e);
MATCH (r:RequisitoTecnico {id:'RT-01'}), (v:VariableDifusa {nombre:'perdida_ping'}) MERGE (r)-[:CONDICIONA]->(v);
MATCH (r:RequisitoTecnico {id:'RT-02'}), (v:VariableDifusa {nombre:'proporcion_afectados'}) MERGE (r)-[:CONDICIONA]->(v);
MATCH (r:RequisitoTecnico {id:'RT-03'}), (v:VariableDifusa {nombre:'demora_alt_min'}) MERGE (r)-[:CONDICIONA]->(v);
MATCH (r:RequisitoTecnico {id:'RT-04'}), (v:VariableDifusa {nombre:'tiempo_n1'}) MERGE (r)-[:CONDICIONA]->(v);
MATCH (r:RequisitoTecnico {id:'RT-01'}), (v:Verificacion {nombre:'Ping a la puerta de enlace'}) MERGE (r)-[:APLICA_A]->(v);
MATCH (v:Verificacion {nombre:'Ping a la puerta de enlace'}), (x:VariableDifusa {nombre:'perdida_ping'}) MERGE (v)-[:MIDE]->(x);
MATCH (v:Verificacion {nombre:'Revision remota de la PC'}), (x:VariableDifusa {nombre:'dias_encendida'}) MERGE (v)-[:MIDE]->(x);
MATCH (e:EtiquetaDifusa {variable:'perdida_ping', nombre:'trafica'}) SET e.punto_a_contrastar='2 %', e.validacion_pendiente='contrastar con un segundo operador de la mesa';
MATCH (e:EtiquetaDifusa {variable:'perdida_ping', nombre:'constantes'}) SET e.punto_a_contrastar='20 %', e.validacion_pendiente='contrastar con un segundo operador de la mesa';
MATCH (e:EtiquetaDifusa {variable:'dias_encendida', nombre:'reciente'}) SET e.punto_a_contrastar='1 dia', e.validacion_pendiente='contrastar con un segundo operador de la mesa';
MATCH (e:EtiquetaDifusa {variable:'dias_encendida', nombre:'prolongado'}) SET e.punto_a_contrastar='5 dias', e.validacion_pendiente='contrastar con un segundo operador de la mesa';
MATCH (e:EtiquetaDifusa {variable:'proporcion_afectados', nombre:'individual'}) SET e.punto_a_contrastar='1 de 10', e.validacion_pendiente='contrastar con un segundo operador de la mesa';
MATCH (e:EtiquetaDifusa {variable:'proporcion_afectados', nombre:'parcial'}) SET e.punto_a_contrastar='2 de 10', e.validacion_pendiente='contrastar con un segundo operador de la mesa';
MATCH (e:EtiquetaDifusa {variable:'proporcion_afectados', nombre:'oficina'}) SET e.punto_a_contrastar='3 de 10', e.validacion_pendiente='contrastar con un segundo operador de la mesa';
MATCH (sm:Submodulo {id:'SM1'}), (vo:VariableDifusa {nombre:'plausibilidad'}) MERGE (b:BaseReglas {id:'BR-SM1-VINCULO'}) SET b.descripcion='Plausibilidad de que falle el vinculo de la oficina (situacion S1 de la PI3 de SM1)', b.metodo='Mamdani', b.and_='MIN', b.or_='MAX', b.not_='1 - mu', b.implicacion='MIN', b.agregacion='MAX', b.desborrosificacion='centroide' MERGE (b)-[:DEFINIDA_EN]->(sm) MERGE (b)-[:SALIDA]->(vo);
MATCH (b:BaseReglas {id:'BR-SM1-VINCULO'}), (v:VariableDifusa {nombre:'perdida_ping'}) MERGE (b)-[:ENTRADA]->(v);
MATCH (b:BaseReglas {id:'BR-SM1-VINCULO'}), (v:VariableDifusa {nombre:'proporcion_afectados'}) MERGE (b)-[:ENTRADA]->(v);
MATCH (b:BaseReglas {id:'BR-SM1-VINCULO'}), (h:Hipotesis {nombre:'Vinculo de la oficina degradado'}) MERGE (b)-[:EVALUA]->(h);
MATCH (b:BaseReglas {id:'BR-SM1-VINCULO'}), (o:EtiquetaDifusa {variable:'plausibilidad', nombre:'alta'}) MERGE (r:ReglaDifusa {id:'RFC-01'}) SET r.texto='SI perdida ES constantes O (perdida NO ES trafica Y afectados ES oficina) ENTONCES plausibilidad ES alta', r.codigo_pi3='RF-01 (SM1)', r.estado='relevada', r.fuente='RC-12; T5; PA7; respuesta a SM3', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RFC-01'}), (e:EtiquetaDifusa {variable:'perdida_ping', nombre:'constantes'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFC-01-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RFC-01'}), (e:EtiquetaDifusa {variable:'perdida_ping', nombre:'trafica'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFC-01-C2', operador:'MIN'}) MERGE (c)-[:USA {negada:true}]->(e);
MATCH (r:ReglaDifusa {id:'RFC-01'}), (e:EtiquetaDifusa {variable:'proporcion_afectados', nombre:'oficina'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFC-01-C2', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (a:ReglaDifusa {id:'RFC-01'}), (b:Regla {id:'RC-12'}) MERGE (a)-[:REEMPLAZA_CONDICION_DE]->(b);
MATCH (a:ReglaDifusa {id:'RFC-01'}), (b:Regla {id:'RC-11'}) MERGE (a)-[:REEMPLAZA_CONDICION_DE]->(b);
MATCH (b:BaseReglas {id:'BR-SM1-VINCULO'}), (o:EtiquetaDifusa {variable:'plausibilidad', nombre:'media'}) MERGE (r:ReglaDifusa {id:'RFC-02'}) SET r.texto='SI perdida ES intermitente Y (afectados ES individual O afectados ES parcial) ENTONCES plausibilidad ES media', r.codigo_pi3='RF-02 (SM1)', r.estado='relevada', r.fuente='PA1; PA5', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RFC-02'}), (e:EtiquetaDifusa {variable:'perdida_ping', nombre:'intermitente'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFC-02-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RFC-02'}), (e:EtiquetaDifusa {variable:'proporcion_afectados', nombre:'individual'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFC-02-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RFC-02'}), (e:EtiquetaDifusa {variable:'perdida_ping', nombre:'intermitente'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFC-02-C2', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RFC-02'}), (e:EtiquetaDifusa {variable:'proporcion_afectados', nombre:'parcial'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFC-02-C2', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (b:BaseReglas {id:'BR-SM1-VINCULO'}), (o:EtiquetaDifusa {variable:'plausibilidad', nombre:'baja'}) MERGE (r:ReglaDifusa {id:'RFC-03'}) SET r.texto='SI perdida ES trafica Y afectados ES individual ENTONCES plausibilidad ES baja', r.codigo_pi3='RF-03 (SM1)', r.estado='relevada', r.fuente='RC-13; T5', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RFC-03'}), (e:EtiquetaDifusa {variable:'perdida_ping', nombre:'trafica'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFC-03-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RFC-03'}), (e:EtiquetaDifusa {variable:'proporcion_afectados', nombre:'individual'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFC-03-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (a:ReglaDifusa {id:'RFC-03'}), (b:Regla {id:'RC-13'}) MERGE (a)-[:REEMPLAZA_CONDICION_DE]->(b);
MATCH (b:BaseReglas {id:'BR-SM1-VINCULO'}), (o:EtiquetaDifusa {variable:'plausibilidad', nombre:'media'}) MERGE (r:ReglaDifusa {id:'RFC-04'}) SET r.texto='SI perdida ES trafica Y (afectados ES parcial O afectados ES oficina) ENTONCES plausibilidad ES media', r.codigo_pi3='RF-04 (SM1)', r.estado='relevada', r.fuente='RC-25; confirmacion del experto 12/10/2026', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RFC-04'}), (e:EtiquetaDifusa {variable:'perdida_ping', nombre:'trafica'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFC-04-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RFC-04'}), (e:EtiquetaDifusa {variable:'proporcion_afectados', nombre:'parcial'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFC-04-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RFC-04'}), (e:EtiquetaDifusa {variable:'perdida_ping', nombre:'trafica'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFC-04-C2', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RFC-04'}), (e:EtiquetaDifusa {variable:'proporcion_afectados', nombre:'oficina'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFC-04-C2', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (a:ReglaDifusa {id:'RFC-04'}), (b:Regla {id:'RC-25'}) MERGE (a)-[:REEMPLAZA_CONDICION_DE]->(b);
MATCH (sm:Submodulo {id:'SM1'}), (vo:VariableDifusa {nombre:'plausibilidad'}) MERGE (b:BaseReglas {id:'BR-SM1-RENDIMIENTO'}) SET b.descripcion='Plausibilidad de que un reinicio resuelva la lentitud (situacion S2 de la PI3 de SM1)', b.metodo='Mamdani', b.and_='MIN', b.or_='MAX', b.not_='1 - mu', b.implicacion='MIN', b.agregacion='MAX', b.desborrosificacion='centroide' MERGE (b)-[:DEFINIDA_EN]->(sm) MERGE (b)-[:SALIDA]->(vo);
MATCH (b:BaseReglas {id:'BR-SM1-RENDIMIENTO'}), (v:VariableDifusa {nombre:'dias_encendida'}) MERGE (b)-[:ENTRADA]->(v);
MATCH (b:BaseReglas {id:'BR-SM1-RENDIMIENTO'}), (v:VariableDifusa {nombre:'proporcion_afectados'}) MERGE (b)-[:ENTRADA]->(v);
MATCH (b:BaseReglas {id:'BR-SM1-RENDIMIENTO'}), (h:Hipotesis {nombre:'Rendimiento del puesto'}) MERGE (b)-[:EVALUA]->(h);
MATCH (b:BaseReglas {id:'BR-SM1-RENDIMIENTO'}), (o:EtiquetaDifusa {variable:'plausibilidad', nombre:'alta'}) MERGE (r:ReglaDifusa {id:'RFC-05'}) SET r.texto='SI dias ES prolongado Y afectados NO ES oficina ENTONCES plausibilidad ES alta', r.codigo_pi3='RF-05 (SM1)', r.estado='relevada', r.fuente='T2; PA6', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RFC-05'}), (e:EtiquetaDifusa {variable:'dias_encendida', nombre:'prolongado'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFC-05-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RFC-05'}), (e:EtiquetaDifusa {variable:'proporcion_afectados', nombre:'oficina'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFC-05-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:true}]->(e);
MATCH (a:ReglaDifusa {id:'RFC-05'}), (b:Regla {id:'RC-06'}) MERGE (a)-[:REEMPLAZA_CONDICION_DE]->(b);
MATCH (b:BaseReglas {id:'BR-SM1-RENDIMIENTO'}), (o:EtiquetaDifusa {variable:'plausibilidad', nombre:'media'}) MERGE (r:ReglaDifusa {id:'RFC-06'}) SET r.texto='SI dias ES normal Y afectados NO ES oficina ENTONCES plausibilidad ES media', r.codigo_pi3='RF-06 (SM1)', r.estado='relevada', r.fuente='PA6', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RFC-06'}), (e:EtiquetaDifusa {variable:'dias_encendida', nombre:'normal'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFC-06-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RFC-06'}), (e:EtiquetaDifusa {variable:'proporcion_afectados', nombre:'oficina'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFC-06-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:true}]->(e);
MATCH (a:ReglaDifusa {id:'RFC-06'}), (b:Regla {id:'RC-06'}) MERGE (a)-[:REEMPLAZA_CONDICION_DE]->(b);
MATCH (b:BaseReglas {id:'BR-SM1-RENDIMIENTO'}), (o:EtiquetaDifusa {variable:'plausibilidad', nombre:'baja'}) MERGE (r:ReglaDifusa {id:'RFC-07'}) SET r.texto='SI dias ES reciente O afectados ES oficina ENTONCES plausibilidad ES baja', r.codigo_pi3='RF-07 (SM1)', r.estado='relevada', r.fuente='CL1; respuesta a SM3', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RFC-07'}), (e:EtiquetaDifusa {variable:'dias_encendida', nombre:'reciente'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFC-07-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RFC-07'}), (e:EtiquetaDifusa {variable:'proporcion_afectados', nombre:'oficina'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFC-07-C2', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (a:ReglaDifusa {id:'RFC-07'}), (b:Regla {id:'RC-07'}) MERGE (a)-[:REEMPLAZA_CONDICION_DE]->(b);
MATCH (a:ReglaDifusa {id:'RFC-07'}), (b:Regla {id:'RC-05'}) MERGE (a)-[:REEMPLAZA_CONDICION_DE]->(b);
MATCH (sm:Submodulo {id:'SM2'}), (vo:VariableDifusa {nombre:'impacto'}) MERGE (b:BaseReglas {id:'BR-SM2-IMPACTO'}) SET b.descripcion='Impacto del ticket a partir de la criticidad del servicio y los usuarios afectados (PI3 de SM2)', b.metodo='Mamdani', b.and_='MIN', b.or_='MAX', b.not_='1 - mu', b.implicacion='MIN', b.agregacion='MAX', b.desborrosificacion='centroide' MERGE (b)-[:DEFINIDA_EN]->(sm) MERGE (b)-[:SALIDA]->(vo);
MATCH (b:BaseReglas {id:'BR-SM2-IMPACTO'}), (v:VariableDifusa {nombre:'criticidad_servicio'}) MERGE (b)-[:ENTRADA]->(v);
MATCH (b:BaseReglas {id:'BR-SM2-IMPACTO'}), (v:VariableDifusa {nombre:'usuarios_afectados'}) MERGE (b)-[:ENTRADA]->(v);
MATCH (b:BaseReglas {id:'BR-SM2-IMPACTO'}), (o:EtiquetaDifusa {variable:'impacto', nombre:'CRITICO'}) MERGE (r:ReglaDifusa {id:'RB-01'}) SET r.texto='SI criticidad ES alta Y usuarios ES muchos ENTONCES impacto ES CRITICO', r.codigo_pi3='RB-01 (SM2)', r.estado='relevada', r.fuente='RI-01; E-P4; catedra', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RB-01'}), (e:EtiquetaDifusa {variable:'criticidad_servicio', nombre:'alta'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RB-01-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RB-01'}), (e:EtiquetaDifusa {variable:'usuarios_afectados', nombre:'muchos'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RB-01-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (a:ReglaDifusa {id:'RB-01'}), (b:Regla {id:'RI-01'}) MERGE (a)-[:REEMPLAZA_CONDICION_DE]->(b);
MATCH (b:BaseReglas {id:'BR-SM2-IMPACTO'}), (o:EtiquetaDifusa {variable:'impacto', nombre:'ALTO'}) MERGE (r:ReglaDifusa {id:'RB-02'}) SET r.texto='SI criticidad ES alta Y usuarios ES varios ENTONCES impacto ES ALTO', r.codigo_pi3='RB-02 (SM2)', r.estado='relevada', r.fuente='RI-03; E-P7', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RB-02'}), (e:EtiquetaDifusa {variable:'criticidad_servicio', nombre:'alta'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RB-02-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RB-02'}), (e:EtiquetaDifusa {variable:'usuarios_afectados', nombre:'varios'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RB-02-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (a:ReglaDifusa {id:'RB-02'}), (b:Regla {id:'RI-03'}) MERGE (a)-[:REEMPLAZA_CONDICION_DE]->(b);
MATCH (b:BaseReglas {id:'BR-SM2-IMPACTO'}), (o:EtiquetaDifusa {variable:'impacto', nombre:'MEDIO'}) MERGE (r:ReglaDifusa {id:'RB-03'}) SET r.texto='SI criticidad ES alta Y usuarios ES pocos ENTONCES impacto ES MEDIO', r.codigo_pi3='RB-03 (SM2)', r.estado='a_validar', r.fuente='RI-07; Grupo', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RB-03'}), (e:EtiquetaDifusa {variable:'criticidad_servicio', nombre:'alta'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RB-03-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RB-03'}), (e:EtiquetaDifusa {variable:'usuarios_afectados', nombre:'pocos'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RB-03-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (a:ReglaDifusa {id:'RB-03'}), (b:Regla {id:'RI-07'}) MERGE (a)-[:REEMPLAZA_CONDICION_DE]->(b);
MATCH (b:BaseReglas {id:'BR-SM2-IMPACTO'}), (o:EtiquetaDifusa {variable:'impacto', nombre:'ALTO'}) MERGE (r:ReglaDifusa {id:'RB-04'}) SET r.texto='SI criticidad ES media Y usuarios ES muchos ENTONCES impacto ES ALTO', r.codigo_pi3='RB-04 (SM2)', r.estado='a_validar', r.fuente='RI-04; Grupo', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RB-04'}), (e:EtiquetaDifusa {variable:'criticidad_servicio', nombre:'media'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RB-04-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RB-04'}), (e:EtiquetaDifusa {variable:'usuarios_afectados', nombre:'muchos'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RB-04-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (a:ReglaDifusa {id:'RB-04'}), (b:Regla {id:'RI-04'}) MERGE (a)-[:REEMPLAZA_CONDICION_DE]->(b);
MATCH (b:BaseReglas {id:'BR-SM2-IMPACTO'}), (o:EtiquetaDifusa {variable:'impacto', nombre:'MEDIO'}) MERGE (r:ReglaDifusa {id:'RB-05'}) SET r.texto='SI criticidad ES media Y usuarios ES varios ENTONCES impacto ES MEDIO', r.codigo_pi3='RB-05 (SM2)', r.estado='a_validar', r.fuente='RI-08; Grupo', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RB-05'}), (e:EtiquetaDifusa {variable:'criticidad_servicio', nombre:'media'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RB-05-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RB-05'}), (e:EtiquetaDifusa {variable:'usuarios_afectados', nombre:'varios'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RB-05-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (a:ReglaDifusa {id:'RB-05'}), (b:Regla {id:'RI-08'}) MERGE (a)-[:REEMPLAZA_CONDICION_DE]->(b);
MATCH (b:BaseReglas {id:'BR-SM2-IMPACTO'}), (o:EtiquetaDifusa {variable:'impacto', nombre:'BAJO'}) MERGE (r:ReglaDifusa {id:'RB-06'}) SET r.texto='SI criticidad ES media Y usuarios ES pocos ENTONCES impacto ES BAJO', r.codigo_pi3='RB-06 (SM2)', r.estado='relevada', r.fuente='RI-09; E-P4', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RB-06'}), (e:EtiquetaDifusa {variable:'criticidad_servicio', nombre:'media'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RB-06-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RB-06'}), (e:EtiquetaDifusa {variable:'usuarios_afectados', nombre:'pocos'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RB-06-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (a:ReglaDifusa {id:'RB-06'}), (b:Regla {id:'RI-09'}) MERGE (a)-[:REEMPLAZA_CONDICION_DE]->(b);
MATCH (b:BaseReglas {id:'BR-SM2-IMPACTO'}), (o:EtiquetaDifusa {variable:'impacto', nombre:'BAJO'}) MERGE (r:ReglaDifusa {id:'RB-07'}) SET r.texto='SI criticidad ES baja Y (usuarios ES pocos O usuarios ES varios) ENTONCES impacto ES BAJO', r.codigo_pi3='RB-07 (SM2)', r.estado='a_validar', r.fuente='RI-10 (E-P4) y RI-12 (Grupo)', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RB-07'}), (e:EtiquetaDifusa {variable:'criticidad_servicio', nombre:'baja'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RB-07-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RB-07'}), (e:EtiquetaDifusa {variable:'usuarios_afectados', nombre:'pocos'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RB-07-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RB-07'}), (e:EtiquetaDifusa {variable:'criticidad_servicio', nombre:'baja'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RB-07-C2', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RB-07'}), (e:EtiquetaDifusa {variable:'usuarios_afectados', nombre:'varios'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RB-07-C2', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (a:ReglaDifusa {id:'RB-07'}), (b:Regla {id:'RI-10'}) MERGE (a)-[:REEMPLAZA_CONDICION_DE]->(b);
MATCH (a:ReglaDifusa {id:'RB-07'}), (b:Regla {id:'RI-12'}) MERGE (a)-[:REEMPLAZA_CONDICION_DE]->(b);
MATCH (b:BaseReglas {id:'BR-SM2-IMPACTO'}), (o:EtiquetaDifusa {variable:'impacto', nombre:'MEDIO'}) MERGE (r:ReglaDifusa {id:'RB-08'}) SET r.texto='SI criticidad ES baja Y usuarios ES muchos ENTONCES impacto ES MEDIO', r.codigo_pi3='RB-08 (SM2)', r.estado='a_validar', r.fuente='Propuesta del grupo (hueco de la grilla)', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RB-08'}), (e:EtiquetaDifusa {variable:'criticidad_servicio', nombre:'baja'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RB-08-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RB-08'}), (e:EtiquetaDifusa {variable:'usuarios_afectados', nombre:'muchos'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RB-08-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (sm:Submodulo {id:'SM2'}), (vo:VariableDifusa {nombre:'urgencia'}) MERGE (b:BaseReglas {id:'BR-SM2-URGENCIA'}) SET b.descripcion='Urgencia del ticket (reglas RU del PG1, trapecios)', b.metodo='Mamdani', b.and_='MIN', b.or_='MAX', b.not_='1 - mu', b.implicacion='MIN', b.agregacion='MAX', b.desborrosificacion='centroide' MERGE (b)-[:DEFINIDA_EN]->(sm) MERGE (b)-[:SALIDA]->(vo);
MATCH (b:BaseReglas {id:'BR-SM2-URGENCIA'}), (v:VariableDifusa {nombre:'alternativa'}) MERGE (b)-[:ENTRADA]->(v);
MATCH (b:BaseReglas {id:'BR-SM2-URGENCIA'}), (v:VariableDifusa {nombre:'dependencia_puesto'}) MERGE (b)-[:ENTRADA]->(v);
MATCH (b:BaseReglas {id:'BR-SM2-URGENCIA'}), (v:VariableDifusa {nombre:'interrupcion'}) MERGE (b)-[:ENTRADA]->(v);
MATCH (b:BaseReglas {id:'BR-SM2-URGENCIA'}), (v:VariableDifusa {nombre:'momento_operativo'}) MERGE (b)-[:ENTRADA]->(v);
MATCH (b:BaseReglas {id:'BR-SM2-URGENCIA'}), (o:EtiquetaDifusa {variable:'urgencia', nombre:'ALTA'}) MERGE (r:ReglaDifusa {id:'RU-01'}) SET r.texto='SI momento ES CRITICO Y alternativa ES BAJA ENTONCES urgencia ES ALTA', r.codigo_pi3='RU-01 (PG1)', r.estado='relevada', r.fuente='E-P8', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RU-01'}), (e:EtiquetaDifusa {variable:'momento_operativo', nombre:'CRITICO'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RU-01-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RU-01'}), (e:EtiquetaDifusa {variable:'alternativa', nombre:'BAJA'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RU-01-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (b:BaseReglas {id:'BR-SM2-URGENCIA'}), (o:EtiquetaDifusa {variable:'urgencia', nombre:'ALTA'}) MERGE (r:ReglaDifusa {id:'RU-02'}) SET r.texto='SI dependencia ES ALTA Y interrupcion ES TOTAL ENTONCES urgencia ES ALTA', r.codigo_pi3='RU-02 (PG1)', r.estado='relevada', r.fuente='E-P9', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RU-02'}), (e:EtiquetaDifusa {variable:'dependencia_puesto', nombre:'ALTA'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RU-02-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RU-02'}), (e:EtiquetaDifusa {variable:'interrupcion', nombre:'TOTAL'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RU-02-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (b:BaseReglas {id:'BR-SM2-URGENCIA'}), (o:EtiquetaDifusa {variable:'urgencia', nombre:'MEDIA'}) MERGE (r:ReglaDifusa {id:'RU-03'}) SET r.texto='SI momento ES SENSIBLE Y interrupcion ES TOTAL ENTONCES urgencia ES MEDIA', r.codigo_pi3='RU-03 (PG1)', r.estado='a_validar', r.fuente='Grupo', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RU-03'}), (e:EtiquetaDifusa {variable:'momento_operativo', nombre:'SENSIBLE'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RU-03-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RU-03'}), (e:EtiquetaDifusa {variable:'interrupcion', nombre:'TOTAL'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RU-03-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (b:BaseReglas {id:'BR-SM2-URGENCIA'}), (o:EtiquetaDifusa {variable:'urgencia', nombre:'MEDIA'}) MERGE (r:ReglaDifusa {id:'RU-04'}) SET r.texto='SI dependencia ES MEDIA Y alternativa ES BAJA ENTONCES urgencia ES MEDIA', r.codigo_pi3='RU-04 (PG1)', r.estado='relevada', r.fuente='E-P8', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RU-04'}), (e:EtiquetaDifusa {variable:'dependencia_puesto', nombre:'MEDIA'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RU-04-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RU-04'}), (e:EtiquetaDifusa {variable:'alternativa', nombre:'BAJA'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RU-04-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (b:BaseReglas {id:'BR-SM2-URGENCIA'}), (o:EtiquetaDifusa {variable:'urgencia', nombre:'MEDIA'}) MERGE (r:ReglaDifusa {id:'RU-05'}) SET r.texto='SI momento ES NORMAL Y interrupcion ES TOTAL Y alternativa ES BAJA ENTONCES urgencia ES MEDIA', r.codigo_pi3='RU-05 (PG1)', r.estado='relevada', r.fuente='E-P8', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RU-05'}), (e:EtiquetaDifusa {variable:'momento_operativo', nombre:'NORMAL'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RU-05-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RU-05'}), (e:EtiquetaDifusa {variable:'interrupcion', nombre:'TOTAL'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RU-05-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RU-05'}), (e:EtiquetaDifusa {variable:'alternativa', nombre:'BAJA'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RU-05-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (b:BaseReglas {id:'BR-SM2-URGENCIA'}), (o:EtiquetaDifusa {variable:'urgencia', nombre:'MEDIA'}) MERGE (r:ReglaDifusa {id:'RU-06'}) SET r.texto='SI momento ES NORMAL Y interrupcion ES TOTAL Y alternativa ES MEDIA ENTONCES urgencia ES MEDIA', r.codigo_pi3='RU-06 (PG1)', r.estado='a_validar', r.fuente='Grupo', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RU-06'}), (e:EtiquetaDifusa {variable:'momento_operativo', nombre:'NORMAL'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RU-06-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RU-06'}), (e:EtiquetaDifusa {variable:'interrupcion', nombre:'TOTAL'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RU-06-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RU-06'}), (e:EtiquetaDifusa {variable:'alternativa', nombre:'MEDIA'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RU-06-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (b:BaseReglas {id:'BR-SM2-URGENCIA'}), (o:EtiquetaDifusa {variable:'urgencia', nombre:'BAJA'}) MERGE (r:ReglaDifusa {id:'RU-07'}) SET r.texto='SI alternativa ES ALTA Y momento ES NORMAL ENTONCES urgencia ES BAJA', r.codigo_pi3='RU-07 (PG1)', r.estado='relevada', r.fuente='E-P9', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RU-07'}), (e:EtiquetaDifusa {variable:'alternativa', nombre:'ALTA'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RU-07-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RU-07'}), (e:EtiquetaDifusa {variable:'momento_operativo', nombre:'NORMAL'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RU-07-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (b:BaseReglas {id:'BR-SM2-URGENCIA'}), (o:EtiquetaDifusa {variable:'urgencia', nombre:'BAJA'}) MERGE (r:ReglaDifusa {id:'RU-08'}) SET r.texto='SI interrupcion ES PARCIAL Y momento ES NORMAL Y dependencia ES BAJA ENTONCES urgencia ES BAJA', r.codigo_pi3='RU-08 (PG1)', r.estado='relevada', r.fuente='E-P4', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RU-08'}), (e:EtiquetaDifusa {variable:'interrupcion', nombre:'PARCIAL'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RU-08-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RU-08'}), (e:EtiquetaDifusa {variable:'momento_operativo', nombre:'NORMAL'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RU-08-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RU-08'}), (e:EtiquetaDifusa {variable:'dependencia_puesto', nombre:'BAJA'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RU-08-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (sm:Submodulo {id:'SM3'}), (vo:VariableDifusa {nombre:'ajuste_prioridad'}) MERGE (b:BaseReglas {id:'BR-SM3-VENCIMIENTO'}) SET b.descripcion='Ajuste de prioridad por vencimiento comprobable (reemplaza el corte de 2 h de RP-05)', b.metodo='Mamdani', b.and_='MIN', b.or_='MAX', b.not_='1 - mu', b.implicacion='MIN', b.agregacion='MAX', b.desborrosificacion='centroide' MERGE (b)-[:DEFINIDA_EN]->(sm) MERGE (b)-[:SALIDA]->(vo);
MATCH (b:BaseReglas {id:'BR-SM3-VENCIMIENTO'}), (v:VariableDifusa {nombre:'demora_alt_min'}) MERGE (b)-[:ENTRADA]->(v);
MATCH (b:BaseReglas {id:'BR-SM3-VENCIMIENTO'}), (v:VariableDifusa {nombre:'vencimiento_min'}) MERGE (b)-[:ENTRADA]->(v);
MATCH (b:BaseReglas {id:'BR-SM3-VENCIMIENTO'}), (o:EtiquetaDifusa {variable:'ajuste_prioridad', nombre:'SUBIR'}) MERGE (r:ReglaDifusa {id:'RFV-01'}) SET r.texto='SI vencimiento ES INMINENTE Y demora ES SIN_ALTERNATIVA ENTONCES ajuste ES SUBIR', r.codigo_pi3='RD-1 (SM3)', r.estado='a_validar', r.fuente='RP-05; D4 pendiente', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RFV-01'}), (e:EtiquetaDifusa {variable:'vencimiento_min', nombre:'INMINENTE'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFV-01-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RFV-01'}), (e:EtiquetaDifusa {variable:'demora_alt_min', nombre:'SIN_ALTERNATIVA'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFV-01-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (a:ReglaDifusa {id:'RFV-01'}), (b:Regla {id:'RP-05'}) MERGE (a)-[:REEMPLAZA_CONDICION_DE]->(b);
MATCH (b:BaseReglas {id:'BR-SM3-VENCIMIENTO'}), (o:EtiquetaDifusa {variable:'ajuste_prioridad', nombre:'MANTENER'}) MERGE (r:ReglaDifusa {id:'RFV-02'}) SET r.texto='SI vencimiento ES INMINENTE Y demora ES CON_DEMORA ENTONCES ajuste ES MANTENER', r.codigo_pi3='RD-2 (SM3)', r.estado='relevada', r.fuente='D5', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RFV-02'}), (e:EtiquetaDifusa {variable:'vencimiento_min', nombre:'INMINENTE'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFV-02-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RFV-02'}), (e:EtiquetaDifusa {variable:'demora_alt_min', nombre:'CON_DEMORA'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFV-02-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (b:BaseReglas {id:'BR-SM3-VENCIMIENTO'}), (o:EtiquetaDifusa {variable:'ajuste_prioridad', nombre:'CONSIDERAR'}) MERGE (r:ReglaDifusa {id:'RFV-03'}) SET r.texto='SI vencimiento ES PROXIMO Y demora ES SIN_ALTERNATIVA ENTONCES ajuste ES CONSIDERAR', r.codigo_pi3='RD-3 (SM3)', r.estado='a_validar', r.fuente='Grupo', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RFV-03'}), (e:EtiquetaDifusa {variable:'vencimiento_min', nombre:'PROXIMO'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFV-03-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RFV-03'}), (e:EtiquetaDifusa {variable:'demora_alt_min', nombre:'SIN_ALTERNATIVA'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFV-03-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (b:BaseReglas {id:'BR-SM3-VENCIMIENTO'}), (o:EtiquetaDifusa {variable:'ajuste_prioridad', nombre:'MANTENER'}) MERGE (r:ReglaDifusa {id:'RFV-04'}) SET r.texto='SI vencimiento ES LEJANO O demora ES INMEDIATA ENTONCES ajuste ES MANTENER', r.codigo_pi3='RD-4 (SM3)', r.estado='a_validar', r.fuente='Grupo', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RFV-04'}), (e:EtiquetaDifusa {variable:'vencimiento_min', nombre:'LEJANO'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFV-04-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RFV-04'}), (e:EtiquetaDifusa {variable:'demora_alt_min', nombre:'INMEDIATA'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFV-04-C2', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (b:BaseReglas {id:'BR-SM3-VENCIMIENTO'}), (o:EtiquetaDifusa {variable:'ajuste_prioridad', nombre:'MANTENER'}) MERGE (r:ReglaDifusa {id:'RFV-05'}) SET r.texto='SI vencimiento ES PROXIMO Y demora ES CON_DEMORA ENTONCES ajuste ES MANTENER', r.codigo_pi3='RD-5 (SM3)', r.estado='a_validar', r.fuente='Prueba del prototipo (zona sin cubrir)', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RFV-05'}), (e:EtiquetaDifusa {variable:'vencimiento_min', nombre:'PROXIMO'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFV-05-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RFV-05'}), (e:EtiquetaDifusa {variable:'demora_alt_min', nombre:'CON_DEMORA'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFV-05-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (sm:Submodulo {id:'SM4'}), (vo:VariableDifusa {nombre:'urgencia_escalamiento'}) MERGE (b:BaseReglas {id:'BR-SM4-ESCALAMIENTO'}) SET b.descripcion='Urgencia de escalamiento (reemplaza la condicion de tiempo de RE-02)', b.metodo='Mamdani', b.and_='MIN', b.or_='MAX', b.not_='1 - mu', b.implicacion='MIN', b.agregacion='MAX', b.desborrosificacion='centroide' MERGE (b)-[:DEFINIDA_EN]->(sm) MERGE (b)-[:SALIDA]->(vo);
MATCH (b:BaseReglas {id:'BR-SM4-ESCALAMIENTO'}), (v:VariableDifusa {nombre:'reportes_similares'}) MERGE (b)-[:ENTRADA]->(v);
MATCH (b:BaseReglas {id:'BR-SM4-ESCALAMIENTO'}), (v:VariableDifusa {nombre:'tiempo_n1'}) MERGE (b)-[:ENTRADA]->(v);
MATCH (b:BaseReglas {id:'BR-SM4-ESCALAMIENTO'}), (o:EtiquetaDifusa {variable:'urgencia_escalamiento', nombre:'baja'}) MERGE (r:ReglaDifusa {id:'RFE-01'}) SET r.texto='SI tiempo_n1 ES razonable Y reportes ES individual ENTONCES urgencia_escalamiento ES baja', r.codigo_pi3='RF-01 (SM4)', r.estado='a_validar', r.fuente='PI2 SM4', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RFE-01'}), (e:EtiquetaDifusa {variable:'tiempo_n1', nombre:'razonable'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFE-01-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RFE-01'}), (e:EtiquetaDifusa {variable:'reportes_similares', nombre:'individual'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFE-01-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (b:BaseReglas {id:'BR-SM4-ESCALAMIENTO'}), (o:EtiquetaDifusa {variable:'urgencia_escalamiento', nombre:'media'}) MERGE (r:ReglaDifusa {id:'RFE-02'}) SET r.texto='SI tiempo_n1 ES limite Y reportes ES individual ENTONCES urgencia_escalamiento ES media', r.codigo_pi3='RF-02 (SM4)', r.estado='a_validar', r.fuente='Entrevista PG0; caso limite PI1', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RFE-02'}), (e:EtiquetaDifusa {variable:'tiempo_n1', nombre:'limite'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFE-02-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RFE-02'}), (e:EtiquetaDifusa {variable:'reportes_similares', nombre:'individual'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFE-02-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (a:ReglaDifusa {id:'RFE-02'}), (b:Regla {id:'RE-02'}) MERGE (a)-[:REEMPLAZA_CONDICION_DE]->(b);
MATCH (b:BaseReglas {id:'BR-SM4-ESCALAMIENTO'}), (o:EtiquetaDifusa {variable:'urgencia_escalamiento', nombre:'media'}) MERGE (r:ReglaDifusa {id:'RFE-03'}) SET r.texto='SI tiempo_n1 ES razonable Y reportes ES grupal ENTONCES urgencia_escalamiento ES media', r.codigo_pi3='RF-03 (SM4)', r.estado='a_validar', r.fuente='PI2 SM4', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RFE-03'}), (e:EtiquetaDifusa {variable:'tiempo_n1', nombre:'razonable'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFE-03-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RFE-03'}), (e:EtiquetaDifusa {variable:'reportes_similares', nombre:'grupal'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFE-03-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (b:BaseReglas {id:'BR-SM4-ESCALAMIENTO'}), (o:EtiquetaDifusa {variable:'urgencia_escalamiento', nombre:'alta'}) MERGE (r:ReglaDifusa {id:'RFE-04'}) SET r.texto='SI tiempo_n1 ES limite Y reportes ES grupal ENTONCES urgencia_escalamiento ES alta', r.codigo_pi3='RF-04 (SM4)', r.estado='a_validar', r.fuente='Criterio del experto (dos senales moderadas)', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RFE-04'}), (e:EtiquetaDifusa {variable:'tiempo_n1', nombre:'limite'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFE-04-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RFE-04'}), (e:EtiquetaDifusa {variable:'reportes_similares', nombre:'grupal'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFE-04-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (b:BaseReglas {id:'BR-SM4-ESCALAMIENTO'}), (o:EtiquetaDifusa {variable:'urgencia_escalamiento', nombre:'alta'}) MERGE (r:ReglaDifusa {id:'RFE-05'}) SET r.texto='SI tiempo_n1 ES prolongado O reportes ES masivo ENTONCES urgencia_escalamiento ES alta', r.codigo_pi3='RF-05 (SM4)', r.estado='a_validar', r.fuente='PI2 SM4', r.implicacion='MIN', r.agregacion='MAX' MERGE (r)-[:PERTENECE_A]->(b) MERGE (r)-[:CONCLUYE]->(o);
MATCH (r:ReglaDifusa {id:'RFE-05'}), (e:EtiquetaDifusa {variable:'tiempo_n1', nombre:'prolongado'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFE-05-C1', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (r:ReglaDifusa {id:'RFE-05'}), (e:EtiquetaDifusa {variable:'reportes_similares', nombre:'masivo'}) MERGE (r)-[:TIENE_CLAUSULA]->(c:Clausula {id:'RFE-05-C2', operador:'MIN'}) MERGE (c)-[:USA {negada:false}]->(e);
MATCH (a:ReglaDifusa {id:'RFE-05'}), (b:Regla {id:'RE-02'}) MERGE (a)-[:REEMPLAZA_CONDICION_DE]->(b);
MATCH (r:Regla {id:'RC-26'}), (v:VariableDifusa {nombre:'plausibilidad'}) MERGE (ac:Accion {nombre:'ConfirmarHipotesis'}) SET ac.alpha=0.75, ac.texto='La hipotesis se confirma si la plausibilidad es alta Y la evidencia que la sostiene es verificada', ac.sobre='salida normalizada', ac.estado='a_validar' MERGE (ac)-[:EJECUTADA_POR]->(r) MERGE (ac)-[:REQUIERE_GRADO]->(v);
MATCH (r:Regla {id:'RC-22'}), (v:VariableDifusa {nombre:'plausibilidad'}) MERGE (ac:Accion {nombre:'SeguirVerificando'}) SET ac.alpha=0.25, ac.texto='Con plausibilidad entre 0,25 y 0,75 el SM1 propone la verificacion que separa hipotesis', ac.sobre='salida normalizada', ac.estado='a_validar' MERGE (ac)-[:EJECUTADA_POR]->(r) MERGE (ac)-[:REQUIERE_GRADO]->(v);
MATCH (r:Regla {id:'RP-05'}), (v:VariableDifusa {nombre:'ajuste_prioridad'}) MERGE (ac:Accion {nombre:'SubirUnNivel'}) SET ac.alpha=0.6, ac.texto='Con ajuste 60 o mas sube un nivel (solo con vencimiento verificado y demora conocida)', ac.sobre='salida normalizada', ac.estado='a_validar' MERGE (ac)-[:EJECUTADA_POR]->(r) MERGE (ac)-[:REQUIERE_GRADO]->(v);
MATCH (r:Regla {id:'RP-05'}), (v:VariableDifusa {nombre:'ajuste_prioridad'}) MERGE (ac:Accion {nombre:'MarcarFronteraVencimiento'}) SET ac.alpha=0.4, ac.texto='Entre 40 y 60 no cambia la prioridad y se agrega la marca de frontera', ac.sobre='salida normalizada', ac.estado='a_validar' MERGE (ac)-[:EJECUTADA_POR]->(r) MERGE (ac)-[:REQUIERE_GRADO]->(v);
MATCH (r:Regla {id:'RE-02'}), (v:VariableDifusa {nombre:'urgencia_escalamiento'}) MERGE (ac:Accion {nombre:'EscalarEspecialista'}) SET ac.alpha=0.5, ac.texto='Escalar al especialista probable registrando las pruebas hechas', ac.sobre='salida normalizada', ac.estado='a_validar' MERGE (ac)-[:EJECUTADA_POR]->(r) MERGE (ac)-[:REQUIERE_GRADO]->(v);
MATCH (r:Regla {id:'RE-02'}), (v:VariableDifusa {nombre:'urgencia_escalamiento'}) MERGE (ac:Accion {nombre:'AvisarCoordinador'}) SET ac.alpha=0.75, ac.texto='Escalar y avisar al coordinador', ac.sobre='salida normalizada', ac.estado='a_validar' MERGE (ac)-[:EJECUTADA_POR]->(r) MERGE (ac)-[:REQUIERE_GRADO]->(v);
MATCH (r:Regla {id:'RE-05'}), (v:VariableDifusa {nombre:'proporcion_afectados'}) MERGE (ac:Accion {nombre:'AgruparTickets'}) SET ac.alpha=0.5, ac.texto='Agrupar en un incidente masivo cuando la pertenencia a oficina es 0,5 o mas (PA7)', ac.sobre='oficina', ac.estado='a_validar' MERGE (ac)-[:EJECUTADA_POR]->(r) MERGE (ac)-[:REQUIERE_GRADO]->(v);

// #####################################################################
// Archivo: 05_casos.cypher
// #####################################################################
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

// #####################################################################
// Archivo: 06_motor_inferencia.cypher
// #####################################################################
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


// #####################################################################
// Archivo: 07_consultas.cypher
// #####################################################################
// =====================================================================
// Grupo 7 - 5K9 | PG2: Base de conocimiento del triage de mesa de ayuda
// 07. Consultas de inferencia y de soporte (cada una responde una pregunta experta)
// Las consultas con $ticket se ejecutan en Neo4j Browser con, por ejemplo:  :param ticket => 'T5'
// =====================================================================
:param ticket => 'T5'

// ---- Q1. ¿A qué equipo y nivel corresponde derivar cada ticket clasificado según su evidencia verificada, y le falta alguna evidencia?
// Tipo: Inferencia crisp (RD-01, RD-04, RD-05, RD-07, RD-11, RD-12)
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

// ---- Q2. ¿Con qué grado pertenece cada dato observado del ticket a las etiquetas lingüísticas de los cuatro submódulos?
// Tipo: Fuzificación (funciones gaussianas, con hombro y trapecios)
MATCH (t:Ticket {id: $ticket})-[val:VALOR_DE]->(v:VariableDifusa)-[:TIENE_ETIQUETA]->(e:EtiquetaDifusa)
MATCH (v)-[:DEFINIDA_EN]->(sm:Submodulo)
WITH sm, v, val, e, toFloat(val.valor) AS x
WITH sm, v, val, e, x, CASE e.funcion WHEN 'trapecio' THEN CASE WHEN x < e.a OR x > e.d THEN 0.0 WHEN x >= e.b AND x <= e.c THEN 1.0 WHEN x < e.b THEN (x - e.a) / (e.b - e.a) ELSE (e.d - x) / (e.d - e.c) END WHEN 'hombro_izq' THEN CASE WHEN x <= e.centro THEN 1.0 ELSE exp(-1.0 * (x - e.centro)^2 / (2.0 * e.sigma^2)) END WHEN 'hombro_der' THEN CASE WHEN x >= e.centro THEN 1.0 ELSE exp(-1.0 * (x - e.centro)^2 / (2.0 * e.sigma^2)) END ELSE exp(-1.0 * (x - e.centro)^2 / (2.0 * e.sigma^2)) END AS mu
RETURN sm.id AS submodulo, v.nombre AS variable, val.escenario AS escenario, x AS valor, e.nombre AS etiqueta, e.funcion AS funcion,
       CASE e.funcion WHEN 'trapecio' THEN '(' + toString(e.a) + '; ' + toString(e.b) + '; ' + toString(e.c) + '; ' + toString(e.d) + ')'
            ELSE 'c=' + toString(e.centro) + ', s=' + toString(e.sigma) END AS parametros,
       round(mu, 3) AS mu, e.estado AS estado
ORDER BY submodulo, variable, escenario, mu DESC;

// ---- Q3. ¿Por qué el ticket T5 se deriva a Telecomunicaciones con prioridad P3 y qué aportó cada submódulo?
// Tipo: Inferencia cruzada (SM1, SM2, SM3 y SM4)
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

// ---- Q3G. Vista gráfica del recorrido de T5 por los cuatro submódulos (para Neo4j Browser).
// Tipo: Inferencia cruzada (grafo)
MATCH p1 = (:Contacto)-[:SE_DIVIDE_EN]->(t:Ticket {id:'T5'})-[:PRESENTA]->(:Sintoma)-[:SUGIERE]->(h:Hipotesis {nombre:'Vinculo de la oficina degradado'})
MATCH p2 = (t)-[:REGISTRA]->(:Evidencia {id:'EV-T5-2'})-[:CONFIRMA]->(h)-[:DEFINE]->(:Subcategoria)-[:PERTENECE_A]->(:Categoria)
MATCH p3 = (t)-[:TIENE_PRIORIDAD]->(:Prioridad)
MATCH p4 = (t)-[:RECIBE]->(:Derivacion)-[:ASIGNA]->(:EquipoResolutor)-[:PERTENECE_A]->(:NivelSoporte)
MATCH p5 = (t)-[:FORMA_PARTE_DE]->(:IncidenteMasivo)
MATCH p6 = (t)-[:EVALUA_HIPOTESIS]->(h)<-[:EVALUA]-(:BaseReglas)<-[:PERTENECE_A]-(:ReglaDifusa {id:'RFC-01'})
MATCH p7 = (t)-[:AFECTA]->(:Servicio)
RETURN p1, p2, p3, p4, p5, p6, p7;

// ---- Q4. ¿Qué evidencias sostienen la conclusión «Vínculo de la oficina degradado» en cada ticket, y con qué origen y efecto?
// Tipo: Evidencias asociadas a una conclusión
MATCH (h:Hipotesis {nombre:'Vinculo de la oficina degradado'})<-[eh:EVALUA_HIPOTESIS]-(t:Ticket)
OPTIONAL MATCH (t)-[:REGISTRA]->(e:Evidencia)-[ef:CONFIRMA|FAVORECE|DESCARTA]->(h)
RETURN t.id AS ticket, eh.estado AS estado, round(eh.plausibilidad, 3) AS plausibilidad, eh.etiqueta AS etiqueta,
       e.descripcion AS evidencia, e.origen AS origen, type(ef) AS efecto, ef.regla AS regla
ORDER BY ticket, efecto;

// ---- Q5. ¿Qué hipótesis sugiere el síntoma «Anda lento o no tiene conexión», qué pregunta las discrimina y qué verificación aporta el dato difuso?
// Tipo: Conceptos relacionados (red semántica)
MATCH (s:Sintoma {nombre:'Anda lento o no tiene conexion'})-[sg:SUGIERE]->(h:Hipotesis)-[:DEFINE]->(sc:Subcategoria)-[:PERTENECE_A]->(cat:Categoria)
OPTIONAL MATCH (q:Pregunta)-[:DISCRIMINA]->(h)
OPTIONAL MATCH (b:BaseReglas)-[:EVALUA]->(h)
OPTIONAL MATCH (b)-[:ENTRADA]->(v:VariableDifusa)<-[:MIDE]-(vf:Verificacion)
RETURN h.nombre AS hipotesis, sg.regla AS regla, cat.nombre + ' / ' + sc.nombre AS clasificacion,
       collect(DISTINCT q.codigo) AS preguntas, b.id AS base_difusa, collect(DISTINCT vf.nombre + ' -> ' + v.nombre) AS verificacion_difusa
ORDER BY hipotesis;

// ---- Q6. ¿Qué conclusiones del ticket se apoyan en reglas o parámetros todavía a validar con el experto?
// Tipo: Trazabilidad del estado del conocimiento
MATCH (t:Ticket {id: $ticket})-[a:ACTIVA]->(r:ReglaDifusa)
WHERE a.grado >= 0.3
OPTIONAL MATCH (r)-[:TIENE_CLAUSULA]->(:Clausula)-[:USA]->(e:EtiquetaDifusa {estado:'a_validar'})
WITH t, r, a, collect(DISTINCT e.variable + '.' + e.nombre) AS etiquetas_a_validar
WHERE r.estado = 'a_validar' OR size(etiquetas_a_validar) > 0
RETURN DISTINCT t.id AS ticket, a.escenario AS escenario, r.id AS regla, r.estado AS estado_regla, round(a.grado, 2) AS grado, etiquetas_a_validar
ORDER BY escenario, grado DESC;

// ---- Q7. ¿Qué reglas crisp del PG1 quedaron reemplazadas o condicionadas por las reglas difusas de las PI3?
// Tipo: Trazabilidad PG1 - PI3 - PG2
MATCH (rd:ReglaDifusa)-[:REEMPLAZA_CONDICION_DE]->(r:Regla)
MATCH (rd)-[:PERTENECE_A]->(b:BaseReglas)-[:DEFINIDA_EN]->(sm:Submodulo)
RETURN sm.id AS submodulo, r.id AS regla_pg1, r.estado AS estado, collect(rd.id + ' (' + rd.codigo_pi3 + ')') AS reglas_difusas
ORDER BY submodulo, regla_pg1;

// ---- Q8. ¿Qué información necesita el LLM para explicar la decisión sobre un ticket?
// Tipo: Contrato de salida para PI4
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

// ---- Q9. ¿Cada slot del Ticket lo escribe un solo submódulo? (control de compatibilidad entre módulos)
// Tipo: Validación del esquema
MATCH (:Frame {nombre:'Ticket'})-[:TIENE_SLOT]->(s:Slot)
RETURN s.escrito_por AS submodulo, collect(s.nombre) AS slots, count(*) AS cantidad
ORDER BY submodulo;

// ---- Q10. ¿Qué variables difusas tiene el sistema, con qué función y escala, y qué submódulo las usa?
// Tipo: Documentación del conocimiento difuso
MATCH (sm:Submodulo)<-[:DEFINIDA_EN]-(v:VariableDifusa)-[:TIENE_ETIQUETA]->(e:EtiquetaDifusa)
OPTIONAL MATCH (b:BaseReglas)-[:ENTRADA|SALIDA]->(v)
RETURN sm.id AS submodulo, v.nombre AS variable, v.rol AS rol, '[' + toString(v.universo_min) + ', ' + toString(v.universo_max) + ']' AS universo,
       collect(DISTINCT e.nombre) AS etiquetas, collect(DISTINCT e.funcion) AS funciones, collect(DISTINCT b.id) AS bases, v.calibracion AS calibracion
ORDER BY submodulo, rol, variable;
