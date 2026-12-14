"""Motor Mamdani de referencia del Grupo 7 (PG2).

Componente externo en Python. Lee la misma definicion que se carga en Neo4j
(difuso_def.py) y se usa para verificar que las consultas Cypher devuelven los
mismos grados y centroides. AND = MIN, OR = MAX, NOT = 1 - mu, implicacion MIN,
agregacion MAX, desborrosificacion por centroide discreto.
"""
import math
from difuso_def import VARIABLES, BASES

VAR = {v['nombre']: v for v in VARIABLES}


def mu(etq, x):
    _, f, p, *_ = etq
    if f == 'trapecio':
        a, b, c, d = p
        if x < a or x > d:
            return 0.0
        if b <= x <= c:
            return 1.0
        if x < b:
            return (x - a) / (b - a)
        return (d - x) / (d - c)
    c, s = p
    if f == 'hombro_izq' and x <= c:
        return 1.0
    if f == 'hombro_der' and x >= c:
        return 1.0
    return math.exp(-((x - c) ** 2) / (2 * s * s))


def etiqueta(var, nombre):
    for e in VAR[var]['etiquetas']:
        if e[0] == nombre:
            return e
    raise KeyError((var, nombre))


def fuzificar(var, x):
    return {e[0]: mu(e, x) for e in VAR[var]['etiquetas']}


def inferir(base_id, entradas):
    base = next(b for b in BASES if b['id'] == base_id)
    activ = {}
    for r in base['reglas']:
        w = 0.0
        for cl in r['clausulas']:
            wc = 1.0
            for (v, e, neg) in cl:
                m = mu(etiqueta(v, e), entradas[v])
                wc = min(wc, 1 - m if neg else m)
            w = max(w, wc)
        activ[r['id']] = w
    vo = VAR[base['salida']]
    n = vo.get('puntos', 1001)
    num = den = 0.0
    for i in range(n):
        y = vo['min'] + i * (vo['max'] - vo['min']) / (n - 1)
        agg = 0.0
        for r in base['reglas']:
            agg = max(agg, min(activ[r['id']], mu(etiqueta(base['salida'], r['concluye']), y)))
        num += y * agg
        den += agg
    y = num / den if den else None
    return y, activ


if __name__ == '__main__':
    casos = [
        ('BR-SM1-VINCULO', dict(perdida_ping=12, proporcion_afectados=0.4), 'PI3 SM1 EJ-1: 0,807'),
        ('BR-SM1-VINCULO', dict(perdida_ping=8, proporcion_afectados=0.1), 'PI3 SM1 EJ-2: 0,478'),
        ('BR-SM1-RENDIMIENTO', dict(dias_encendida=4, proporcion_afectados=0.1), 'PI3 SM1 EJ-3: 0,566'),
        ('BR-SM2-IMPACTO', dict(criticidad_servicio=9, usuarios_afectados=1), 'PI3 SM2 CU1: 46,9'),
        ('BR-SM2-IMPACTO', dict(criticidad_servicio=4, usuarios_afectados=5), 'PI3 SM2 Caso B: 33,1'),
        ('BR-SM2-IMPACTO', dict(criticidad_servicio=9, usuarios_afectados=12), 'PI3 SM2: 68,7'),
        ('BR-SM2-IMPACTO', dict(criticidad_servicio=3, usuarios_afectados=55), 'PI3 SM2: 50,4'),
        ('BR-SM3-VENCIMIENTO', dict(vencimiento_min=60, demora_alt_min=180), 'PI3 SM3: 72'),
        ('BR-SM3-VENCIMIENTO', dict(vencimiento_min=119, demora_alt_min=240), 'PI3 SM3: 53'),
        ('BR-SM3-VENCIMIENTO', dict(vencimiento_min=121, demora_alt_min=240), 'PI3 SM3: 52'),
        ('BR-SM3-VENCIMIENTO', dict(vencimiento_min=60, demora_alt_min=45), 'PI3 SM3: 19'),
        ('BR-SM4-ESCALAMIENTO', dict(tiempo_n1=35, reportes_similares=1), 'PI3 SM4: 50,0'),
        ('BR-SM4-ESCALAMIENTO', dict(tiempo_n1=33, reportes_similares=1), 'PI3 SM4: 42,6'),
        ('BR-SM4-ESCALAMIENTO', dict(tiempo_n1=35, reportes_similares=3), 'PI3 SM4: 66,1'),
        ('BR-SM4-ESCALAMIENTO', dict(tiempo_n1=10, reportes_similares=5), 'PI3 SM4: 82,0'),
        ('BR-SM2-URGENCIA', dict(momento_operativo=1, alternativa=0.1, dependencia_puesto=9, interrupcion=0.9), 'PG1 CT2: 71'),
    ]
    for b, e, ref in casos:
        y, a = inferir(b, e)
        print(f'{b:22s} {str(e):60s} -> {y:8.3f}   ({ref})')
