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
