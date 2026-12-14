# Grupo 7 (5K9) · PG2: base de conocimiento del triage de mesa de ayuda en Neo4j

Documentación técnica complementaria del informe `Grupo_7_PG2_U1.pdf`.

Integrantes: Fabio Escudero (SM1 Interpretación y clasificación, experto del dominio), Tomás Mezzabotta (SM2 Impacto y urgencia), Matías Fernández Rossi (SM3 Prioridad), Victoria Velasco Rodriguez (SM4 Derivación y escalamiento).

## Contenido

```
Grupo_7_PG2_U1.pdf        informe
Grupo_7_PG2_U1.cypher     script único (00 a 07 concatenados)
scripts/                  scripts Cypher por bloque
python/                   archivos de carga, motor de referencia y pruebas
csv/                      variables, etiquetas, reglas, acciones y casos
capturas/                 capturas de Neo4j Browser
graficos/                 funciones de pertenencia y resultados
```

## Requisitos

- Neo4j 5 Community (probado con 5.26.0). No usa APOC ni plugins.
- Python 3.10 o superior con `pip install neo4j` (solo para cargar desde la terminal, regenerar scripts y correr las pruebas).

## Instalación y ejecución

1. Levantar Neo4j:

   ```
   docker run -d --name neo4j -p 7474:7474 -p 7687:7687 -e NEO4J_AUTH=neo4j/grupo7pg2 neo4j:5.26.0-community
   ```

2. Cargar la base y correr el motor (cualquiera de las tres opciones):

   - **Neo4j Browser** (http://localhost:7474): activar *Enable multi statement query editor* en la configuración, pegar `Grupo_7_PG2_U1.cypher` y ejecutar.
   - **cypher-shell**: `cypher-shell -u neo4j -p grupo7pg2 -f Grupo_7_PG2_U1.cypher` (probado: carga completa sin errores en unos 10 s).
   - **Python**: `python3 python/cargar.py scripts/0[0-6]_*.cypher`

   Si la clave o el puerto son otros: variables `NEO4J_URI`, `NEO4J_USER` y `NEO4J_PASS`.

3. Consultar en el Browser: `:param ticket => 'T5'` y luego cualquier consulta de `scripts/07_consultas.cypher`. Para ver el esquema: `CALL db.schema.visualization()`.

4. Probar: `python3 python/pruebas.py` recarga la base desde cero, ejecuta los 17 casos, compara cada salida difusa de Cypher con el motor de Python y escribe `resultados_pruebas.json`.

5. Modificar el conocimiento: editar `python/difuso_def.py`, `reglas_def.py` o `dominio_def.py` y regenerar con `python3 python/gen_cypher.py scripts` y `python3 python/gen_consultas.py scripts`. También se puede cambiar un parámetro en el grafo (por ejemplo `MATCH (e:EtiquetaDifusa {variable:'tiempo_n1', nombre:'limite'}) SET e.sigma = 5.0`) y volver a correr solo `06_motor_inferencia.cypher`.

## Scripts

| Script | Contenido |
|---|---|
| 00_limpieza_restricciones | Borra el grafo y crea las restricciones de unicidad |
| 01_frames_submodulos | Submódulos, 30 frames con herencia `ES_UN` y 69 slots (`escrito_por`) |
| 02_dominio | Catálogo del dominio: categorías, hipótesis, síntomas, verificaciones, servicios, puestos, oficinas, equipos, matriz de prioridad |
| 03_reglas_crisp | 88 reglas crisp como nodos `Regla` con estado, fuente y saliencia |
| 04_conocimiento_difuso | 17 variables, 54 etiquetas, 6 bases, 33 reglas difusas, 7 acciones con alfa, 4 requisitos técnicos |
| 05_casos | 18 tickets de prueba |
| 06_motor_inferencia | Motor en 8 pasos: entradas, agrupación (RE-05), Mamdani genérico, SM1, SM2, SM3, escalamiento y derivación |
| 07_consultas | Consultas de inferencia y soporte |

## Modelo difuso en el grafo

- `(:VariableDifusa)-[:TIENE_ETIQUETA]->(:EtiquetaDifusa {funcion, centro, sigma | a, b, c, d, estado})`
- `(:ReglaDifusa)-[:TIENE_CLAUSULA]->(:Clausula)-[:USA {negada}]->(:EtiquetaDifusa)` y `(:ReglaDifusa)-[:CONCLUYE]->(:EtiquetaDifusa)` (forma normal disyuntiva).
- Entradas: `(:Ticket)-[:VALOR_DE {valor, escenario, origen}]->(:VariableDifusa)`. Un dato desconocido genera los escenarios `peor` y `mejor`; nunca se inventa un valor.
- Salidas: `ACTIVA {grado, escenario}`, `RESULTADO {valor, valor_norm, etiqueta}`, `HABILITA {mu}` hacia `(:Accion {alpha})`.
- Traza de las reglas crisp: `(:Ticket)-[:DISPARO {regla, efecto, orden, escenario, submodulo}]->(:Regla)`.
- Operadores: AND = mín, OR = máx, NO = 1 − μ, implicación mín, agregación máx, centroide discreto.

## Consultas

| Id | Pregunta | Tipo |
|---|---|---|
| Q1 | ¿A qué equipo y nivel corresponde derivar cada ticket clasificado según su evidencia verificada, y le falta alguna evidencia? | Inferencia crisp (RD-01, RD-04, RD-05, RD-07, RD-11, RD-12) |
| Q2 | ¿Con qué grado pertenece cada dato observado del ticket a las etiquetas lingüísticas de los cuatro submódulos? | Fuzificación (funciones gaussianas, con hombro y trapecios) |
| Q3 | ¿Por qué el ticket T5 se deriva a Telecomunicaciones con prioridad P3 y qué aportó cada submódulo? | Inferencia cruzada (SM1, SM2, SM3 y SM4) |
| Q3G | Vista gráfica del recorrido de T5 por los cuatro submódulos (para Neo4j Browser). | Inferencia cruzada (grafo) |
| Q4 | ¿Qué evidencias sostienen la conclusión «Vínculo de la oficina degradado» en cada ticket, y con qué origen y efecto? | Evidencias asociadas a una conclusión |
| Q5 | ¿Qué hipótesis sugiere el síntoma «Anda lento o no tiene conexión», qué pregunta las discrimina y qué verificación aporta el dato difuso? | Conceptos relacionados (red semántica) |
| Q6 | ¿Qué conclusiones del ticket se apoyan en reglas o parámetros todavía a validar con el experto? | Trazabilidad del estado del conocimiento |
| Q7 | ¿Qué reglas crisp del PG1 quedaron reemplazadas o condicionadas por las reglas difusas de las PI3? | Trazabilidad PG1 - PI3 - PG2 |
| Q8 | ¿Qué información necesita el LLM para explicar la decisión sobre un ticket? | Contrato de salida para PI4 |
| Q9 | ¿Cada slot del Ticket lo escribe un solo submódulo? (control de compatibilidad entre módulos) | Validación del esquema |
| Q10 | ¿Qué variables difusas tiene el sistema, con qué función y escala, y qué submódulo las usa? | Documentación del conocimiento difuso |

## Casos de prueba (17/17 pasados; 66 salidas difusas iguales a Python, diferencia máxima 0e+00)

| Id | Caso | Estado |
|---|---|---|
| PT-01 | Oficina lenta: 4 reportes y ping con 12 % de perdida (T5) | Pasado |
| PT-02 | Puesto clave sin servicio (CT2) | Pasado |
| PT-03 | Error HTTP 500 en el cierre, usuario gerente (CT5) | Pasado |
| PT-04 | Cuenta bloqueada con puesto declarado distinto del padron (T1) | Pasado |
| PT-05 | Ping dudoso con un solo usuario (EJ-2) | Pasado |
| PT-06 | PC lenta con 4 dias encendida (EJ-3) | Pasado |
| PT-07 | Caso limite: 35 minutos en N1 sin causa (ticket_007) | Pasado |
| PT-08 | Contraste: 33 minutos en N1 | Pasado |
| PT-09 | Puesto clave con alternativa desconocida (CT2-X) | Pasado |
| PT-10 | Vencimiento en 60 min sin alternativa (180 min de demora) | Pasado |
| PT-11 | Vencimiento en 119 min | Pasado |
| PT-12 | Vencimiento en 121 min | Pasado |
| PT-13 | Vencimiento en 60 min con demora desconocida (correccion de la catedra) | Pasado |
| PT-14 | Permisos de carpeta (T6) | Pasado |
| PT-15 | Evidencia fisica con el equipo de N2 sin confirmar | Pasado |
| PT-16 | Frontera de la matriz (RP-12) con impacto entre BAJO y MEDIO | Pasado |
| PT-17 | Reportes agrupados no se derivan por separado | Pasado |

## Decisiones de integración (resumen)

- Códigos renombrados por submódulo: RFC (SM1), RFV (SM3), RFE (SM4); RB y RU sin cambios. El código original queda en `codigo_pi3`.
- La salida del SM4 se llama `urgencia_escalamiento` para no chocar con la `urgencia` del SM2.
- RE-05 agrupa con μ_oficina(proporción de afectados) ≥ 0,5 (punto PA7 del experto).
- El conteo de reportes similares es una consulta sobre los datos (mismo síntoma, ±60 min), lo que rompe la dependencia circular SM1 ↔ SM4.
- Las acciones comparan `valor_norm` en [0, 1] con su alfa; el grado difuso y la regla que actúa quedan separados (RE-02).
- Demora de la alternativa desconocida: null (RT-03), intervalo por escenarios y nueva regla RP-18 que impide la subida automática.

## Limitaciones conocidas

- Calibración del SM1 de un único experto (contrastar 2/20 %, 1/5 días y 1/2/3 usuarios).
- 39 de 54 etiquetas y 16 de 33 reglas difusas siguen a validar.
- RI-02, RI-05, RI-06 y RI-11 pendientes; RE-04 y RD-02 suspendidas; tiempos de referencia de prueba.
- Sin APOC no hay disparadores: el motor se vuelve a correr completo cuando cambia un dato.
