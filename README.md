# Sistema experto de triage para mesa de ayuda

![Neo4j](https://img.shields.io/badge/Neo4j-5.26-4581C3?logo=neo4j&logoColor=white)
![Cypher](https://img.shields.io/badge/Cypher-grafo%20de%20conocimiento-008CC1)
![Python](https://img.shields.io/badge/Python-3.10+-3776AB?logo=python&logoColor=white)
![Pruebas](https://img.shields.io/badge/pruebas-17%2F17-2EA44F)

Proyecto grupal de **Inteligencia Artificial** · UTN FRM · 2026 · comisión 5K9, grupo 7
(Fabio Escudero, Tomás Mezzabotta, Matías Fernández Rossi, Victoria Velasco).

Un sistema experto que hace el **triage de los incidentes** de la mesa de ayuda informática de una empresa estatal de
servicios públicos de Mendoza (nombre reservado por confidencialidad): interpreta el reclamo, mide impacto y urgencia,
asigna la prioridad y decide **a qué equipo y nivel se deriva** y **cuándo hay que escalar**.

Las decisiones salen de las reglas del experto guardadas en un grafo de Neo4j. Un LLM solo interpreta el pedido y
explica el resultado: **nunca decide**. Si falta un dato, el sistema calcula el peor y el mejor escenario en vez de
inventarlo.

## Cómo se reparte el trabajo

| Submódulo | Responsable | Qué resuelve |
|---|---|---|
| SM1 · Interpretación y clasificación | Fabio Escudero (experto del dominio) | Qué le pasa al usuario y a qué categoría pertenece |
| SM2 · Impacto y urgencia | Tomás Mezzabotta | Cuánto afecta y qué tan urgente es (lógica difusa) |
| SM3 · Prioridad | Matías Fernández Rossi | Prioridad P1 a P4 con la matriz impacto × urgencia |
| **SM4 · Derivación y escalamiento** | **Victoria Velasco** | **Si hay que escalar, a qué equipo y a qué nivel va, y con qué regla** |

Cada submódulo recibe lo que produjo el anterior y escribe solo sus propios datos del ticket (se verifica con una
consulta de compatibilidad).

![Recorrido de un ticket por los cuatro submódulos](capturas/q3g_grafo_T5.png)

*Recorrido del ticket T5 (oficina con conexión lenta, 4 reportes): se agrupa como incidente masivo, se confirma
el vínculo degradado, sale con prioridad P3 y se deriva a Telecomunicaciones de nivel 3.*

## Qué hay en el grafo

| Elemento | Cantidad |
|---|---|
| Nodos / relaciones | 563 / 1.627 |
| Frames con herencia (`ES_UN`) y slots | 30 frames, 69 slots |
| Reglas crisp (con estado, fuente y saliencia) | 88 |
| Variables, etiquetas y reglas difusas | 17 variables, 54 etiquetas, 33 reglas |
| Casos de prueba | 18 tickets |

El conocimiento difuso vive en el grafo, no en el código: cambiar un parámetro es un `SET` sobre un nodo y volver a
correr el motor. El motor de inferencia (Mamdani, centroide discreto) está escrito en Cypher y se verifica contra un
motor de referencia en Python.

![Superficie de decisión del SM4](graficos/superficie_SM4.png)

## Pruebas

`python3 python/pruebas.py` recarga la base desde cero, corre los 17 casos y compara cada salida difusa de Cypher con
el motor de Python: **17 de 17 pasados, 66 salidas iguales, diferencia máxima 0**. Incluye casos límite (35 contra
33 minutos en nivel 1, vencimientos a 119 y 121 minutos), datos desconocidos y reportes que se tienen que agrupar en
vez de derivarse por separado.

## Cómo correrlo

```bash
docker run -d --name neo4j -p 7474:7474 -p 7687:7687 -e NEO4J_AUTH=neo4j/grupo7pg2 neo4j:5.26.0-community
pip install neo4j
python3 python/cargar.py scripts/0[0-6]_*.cypher   # o pegar Grupo_7_PG2_U1.cypher en Neo4j Browser
python3 python/pruebas.py
```

En Neo4j Browser: `:param ticket => 'T5'` y cualquier consulta de `scripts/07_consultas.cypher`
(por ejemplo, *¿por qué T5 se deriva a Telecomunicaciones con prioridad P3 y qué aportó cada submódulo?*).

## Estructura

```
Grupo_7_PG2_U1.cypher   script completo (scripts 00 a 07 concatenados)
scripts/                scripts Cypher por bloque: frames, dominio, reglas, difuso, casos, motor, consultas
python/                 definiciones del conocimiento, generadores de Cypher, motor de referencia y pruebas
csv/                    variables, etiquetas, reglas, acciones y casos
capturas/, graficos/    capturas de Neo4j Browser, funciones de pertenencia y resultados
docs/informe.pdf        informe completo (39 páginas)
docs/README_tecnico.md  documentación técnica: modelo en el grafo, consultas, decisiones de integración
```

## Limitaciones

- La calibración del SM1 viene de un solo experto; 39 de las 54 etiquetas y 16 de las 33 reglas difusas quedan a
  validar.
- Neo4j Community sin APOC no tiene disparadores: cuando cambia un dato, el motor se vuelve a correr completo.
