"""Casos de prueba automaticos del PG2 (Grupo 7). Carga la base desde cero, ejecuta el
motor, compara la salida esperada con la obtenida y verifica Cypher contra Python.
Uso: python3 pruebas.py  (requiere Neo4j en bolt://localhost:7687)"""
import json, time, re, glob, sys, os
from neo4j import GraphDatabase
import motor_difuso as py

URI, AUTH = os.environ.get('NEO4J_URI', 'bolt://localhost:7687'), (os.environ.get('NEO4J_USER', 'neo4j'), os.environ.get('NEO4J_PASS', 'grupo7pg2'))
DIR = os.path.dirname(os.path.abspath(__file__))
SCRIPTS = next(p for p in [os.path.join(DIR, 'scripts'), os.path.join(DIR, '..', 'scripts')] if os.path.isdir(p))
drv = GraphDatabase.driver(URI, auth=AUTH, notifications_min_severity='OFF')


def stmts(path):
    txt = open(path, encoding='utf-8').read()
    txt = '\n'.join(l for l in txt.split('\n') if not l.strip().startswith('//'))
    return [x.strip() for x in re.split(r';\s*\n', txt) if x.strip()]


def q(cy, **p):
    with drv.session() as s:
        return [dict(r) for r in s.run(cy, p)]


def ticket(tid):
    return q("""MATCH (t:Ticket {id:$id})
      OPTIONAL MATCH (t)-[d:DISPARO]->(r:Regla)
      OPTIONAL MATCH (t)-[eh:EVALUA_HIPOTESIS]->(h:Hipotesis) WHERE eh.plausibilidad IS NOT NULL
      OPTIONAL MATCH (t)-[ue:RESULTADO {base:'BR-SM4-ESCALAMIENTO'}]->()
      OPTIONAL MATCH (t)-[aj:RESULTADO {base:'BR-SM3-VENCIMIENTO'}]->()
      OPTIONAL MATCH (t)-[:FORMA_PARTE_DE]->(im:IncidenteMasivo)<-[:FORMA_PARTE_DE]-(o:Ticket)
      RETURN t{.*} AS t, collect(DISTINCT r.id + ':' + d.efecto) AS traza, collect(DISTINCT eh.plausibilidad) AS plaus,
             collect(DISTINCT ue.valor) AS ue, collect(DISTINCT aj.valor) AS aj, count(DISTINCT o) AS agrupados,
             exists { (t)-[:HABILITA]->(:Accion {nombre:'AvisarCoordinador'}) } AS aviso_coord""", id=tid)[0]


def has(traza, prefix):
    return any(x.startswith(prefix) for x in traza)


PRUEBAS = []
def prueba(pid, grupo, nombre, entrada, esperado, check):
    PRUEBAS.append(dict(id=pid, grupo=grupo, nombre=nombre, entrada=entrada, esperado=esperado, check=check))

prueba('PT-01', 'Positivo (integracion)', 'Oficina lenta: 4 reportes y ping con 12 % de perdida (T5)',
       'T5 + T5-B, T5-C, T5-D en Oficina Lavalle (10 puestos); ping -n 100 = 12 %; servicio criticidad 6',
       'Incidente masivo de 4 tickets; vinculo confirmado con plausibilidad 0,807; P3; derivado a N3 Telecomunicaciones',
       lambda: (lambda r: (r['agrupados'] == 3 and abs(r['plaus'][0] - 0.807) < 0.001 and r['t']['prioridad_final'] == 'P3'
                           and r['t']['equipo_destino'] == 'Telecomunicaciones',
                           f"agrupados {r['agrupados']+1}; plausibilidad {r['plaus'][0]:.3f}; {r['t']['prioridad_final']}; {r['t']['estado_atencion']} a {r['t']['equipo_destino']}"))(ticket('T5')))
prueba('PT-02', 'Positivo (crisp)', 'Puesto clave sin servicio (CT2)',
       'Escaneo central (dependencia 9), 1 usuario, interrupcion 0,9, sin alternativa',
       'Matriz P3; RP-01 fija minimo P1; RE-01 escala y avisa al coordinador',
       lambda: (lambda r: (r['t']['prioridad_base'] == 'P3' and r['t']['prioridad_final'] == 'P1' and has(r['traza'], 'RP-01:minimo P1') and has(r['traza'], 'RE-01'),
                           f"base {r['t']['prioridad_base']} -> final {r['t']['prioridad_final']}; impacto {r['t']['impacto']:.1f}, urgencia {r['t']['urgencia']:.1f}; {r['t']['estado_atencion']}"))(ticket('CT2')))
prueba('PT-03', 'Positivo (cruzado)', 'Error HTTP 500 en el cierre, usuario gerente (CT5)',
       'Facturacion (10), 12 usuarios, fecha de cierre (calendario), error que persiste al reabrir',
       'P1; RP-04 sin efecto; marca de atencion inmediata; escalado y derivado a Desarrollo',
       lambda: (lambda r: (r['t']['prioridad_final'] == 'P1' and 'atencion inmediata' in r['t']['marcas'] and r['t']['equipo_destino'] == 'Desarrollo'
                           and has(r['traza'], 'RP-04:sin efecto'),
                           f"{r['t']['prioridad_final']}; marcas {r['t']['marcas']}; {r['t']['estado_atencion']} a {r['t']['equipo_destino']}"))(ticket('CT5')))
prueba('PT-04', 'Negativo (derivacion)', 'Cuenta bloqueada con puesto declarado distinto del padron (T1)',
       'AD verificada: cuenta bloqueada; declara ventanilla, el padron dice administrativo',
       'Queda en N1 (RD-01); RP-14 usa el padron y no dispara el minimo P2 de ventanilla',
       lambda: (lambda r: (r['t']['estado_atencion'].startswith('en N1') and has(r['traza'], 'RP-14') and not has(r['traza'], 'RP-02'),
                           f"{r['t']['subcategoria']}; {r['t']['prioridad_final']}; {r['t']['estado_atencion']}"))(ticket('T1')))
prueba('PT-05', 'Difuso (SM1)', 'Ping dudoso con un solo usuario (EJ-2)',
       'ping 8 %, 1 de 10 puestos',
       'Plausibilidad 0,478 (media): no se confirma ni se deriva; vuelve al operador (RD-07)',
       lambda: (lambda r: (abs(r['plaus'][0] - 0.478) < 0.001 and r['t']['estado_atencion'] == 'vuelve al operador',
                           f"plausibilidad {r['plaus'][0]:.3f}; {r['t']['estado_clasificacion']}; {r['t']['estado_atencion']}"))(ticket('EJ2')))
prueba('PT-06', 'Difuso (SM1)', 'PC lenta con 4 dias encendida (EJ-3)',
       '4 dias encendida, 1 usuario', 'Plausibilidad 0,566 (media): se propone reiniciar sin cerrar la clasificacion',
       lambda: (lambda r: (abs(r['plaus'][0] - 0.566) < 0.001 and r['t']['estado_clasificacion'] == 'en_curso',
                           f"plausibilidad {r['plaus'][0]:.3f}; {r['t']['estado_clasificacion']}; RC-22 {'si' if has(r['traza'], 'RC-22') else 'no'}"))(ticket('EJ3')))
prueba('PT-07', 'Limite (SM4)', 'Caso limite: 35 minutos en N1 sin causa (ticket_007)',
       'tiempo_n1 = 35, 1 reporte', 'Urgencia de escalamiento 50,0: escala al especialista; no avisa al coordinador (0,50 < 0,75)',
       lambda: (lambda r: (abs(r['ue'][0] - 50.0) < 0.05 and r['t']['estado_atencion'] == 'escalado' and not r['aviso_coord'],
                           f"urgencia {r['ue'][0]:.1f}; {r['t']['estado_atencion']}; aviso al coordinador: {'si' if r['aviso_coord'] else 'no'}"))(ticket('TK007')))
prueba('PT-08', 'Limite (SM4)', 'Contraste: 33 minutos en N1',
       'tiempo_n1 = 33, 1 reporte', 'Urgencia 42,6: sigue en N1, cerca del umbral',
       lambda: (lambda r: (abs(r['ue'][0] - 42.66) < 0.1 and not r['t']['estado_atencion'].startswith('escalado'),
                           f"urgencia {r['ue'][0]:.1f}; {r['t']['estado_atencion']}"))(ticket('TK033')))
prueba('PT-09', 'Dato desconocido (SM2-SM3)', 'Puesto clave con alternativa desconocida (CT2-X)',
       'mismo CT2 sin respuesta sobre la alternativa', 'RS-01: escenarios 0,1 y 0,9 dan P1 y P4; queda P1 provisoria con supuesto y revision (RP-16)',
       lambda: (lambda r: (r['t']['prioridad_final'] == 'P1' and r['t']['prioridad_provisoria'] and 'supuesto' in r['t']['marcas'],
                           f"{r['t']['prioridad_final']} provisoria={r['t']['prioridad_provisoria']}; marcas {r['t']['marcas']}"))(ticket('CT2-X')))
prueba('PT-10', 'Difuso (SM3)', 'Vencimiento en 60 min sin alternativa (180 min de demora)',
       'vencimiento 60, demora 180, verificado', 'Ajuste 72: sube un nivel (P3 -> P2)',
       lambda: (lambda r: (abs(r['aj'][0] - 72.03) < 0.1 and r['t']['prioridad_base'] == 'P3' and r['t']['prioridad_final'] == 'P2',
                           f"ajuste {r['aj'][0]:.1f}; {r['t']['prioridad_base']} -> {r['t']['prioridad_final']}"))(ticket('V060')))
prueba('PT-11', 'Limite (SM3)', 'Vencimiento en 119 min', 'vencimiento 119, demora 240',
       'Ajuste ~53: no sube, marca de frontera (el crisp RP-05 subia)',
       lambda: (lambda r: (40 <= r['aj'][0] < 60 and r['t']['prioridad_final'] == 'P3' and 'frontera de vencimiento' in r['t']['marcas'],
                           f"ajuste {r['aj'][0]:.1f}; {r['t']['prioridad_final']}; marcas {r['t']['marcas']}"))(ticket('V119')))
prueba('PT-12', 'Limite (SM3)', 'Vencimiento en 121 min', 'vencimiento 121, demora 240',
       'Ajuste ~52: mismo tratamiento que 119 min (el crisp no subia)',
       lambda: (lambda r: (40 <= r['aj'][0] < 60 and r['t']['prioridad_final'] == 'P3' and 'frontera de vencimiento' in r['t']['marcas'],
                           f"ajuste {r['aj'][0]:.1f}; {r['t']['prioridad_final']}; marcas {r['t']['marcas']}"))(ticket('V121')))
prueba('PT-13', 'Dato desconocido (SM3)', 'Vencimiento en 60 min con demora desconocida (correccion de la catedra)',
       'vencimiento 60; el usuario no sabe la demora ni si hay alternativa',
       'La demora no se toma como 240: intervalo de ajuste con los extremos, no sube sola (RP-18), supuesto y revision',
       lambda: (lambda r: (len(r['aj']) == 2 and min(r['aj']) < 40 and max(r['aj']) >= 60 and r['t']['prioridad_final'] == 'P3' and has(r['traza'], 'RP-18'),
                           f"ajuste en [{min(r['aj']):.1f}; {max(r['aj']):.1f}]; {r['t']['prioridad_final']} provisoria={r['t']['prioridad_provisoria']}; marcas {r['t']['marcas']}"))(ticket('VDES')))
prueba('PT-14', 'Negativo (solicitud)', 'Permisos de carpeta (T6)', 'recorrido de la ruta verificado',
       'Solicitud, P4 (RP-07), derivada a Seguridad Informatica (RD-11)',
       lambda: (lambda r: (r['t']['prioridad_final'] == 'P4' and r['t']['equipo_destino'] == 'Seguridad Informatica',
                           f"{r['t']['tipo_pedido']}; {r['t']['prioridad_final']}; {r['t']['equipo_destino']}"))(ticket('T6')))
prueba('PT-15', 'Negativo (sin destino)', 'Evidencia fisica con el equipo de N2 sin confirmar', 'prueba de encendido: no enciende',
       'RD-02 esta suspendida: queda en revision del coordinador (RD-12), sin area por defecto',
       lambda: (lambda r: (r['t']['estado_atencion'].startswith('en revision') and has(r['traza'], 'RD-12'),
                           f"{r['t']['subcategoria']}; {r['t']['estado_atencion']}"))(ticket('HW1')))
prueba('PT-16', 'Limite (SM3)', 'Frontera de la matriz (RP-12) con impacto entre BAJO y MEDIO', 'EJ2: impacto 29,5; urgencia 50',
       'Grados de P3 y P4 a menos de 0,15: se toma P3 (la mas urgente) con marca de frontera',
       lambda: (lambda r: (r['t']['prioridad_final'] == 'P3' and 'frontera' in r['t']['marcas'],
                           f"impacto {r['t']['impacto']:.1f}; {r['t']['prioridad_final']}; marcas {r['t']['marcas']}"))(ticket('EJ2')))
prueba('PT-17', 'Negativo (agrupacion)', 'Reportes agrupados no se derivan por separado', 'T5-B, T5-C, T5-D',
       'Estado agrupado; RE-02 sin efecto; prioridad P3 sin cambios (RP-15)',
       lambda: (lambda rs: (all(r['t']['estado_atencion'] == 'agrupado' and r['t']['prioridad_final'] == 'P3' and not r['aviso_coord'] for r in rs),
                            '; '.join(f"{r['t']['id']}: {r['t']['estado_atencion']}, {r['t']['prioridad_final']}" for r in rs)))([ticket(x) for x in ('T5-B', 'T5-C', 'T5-D')]))


def verificar_python():
    """Compara cada RESULTADO calculado en Cypher con el motor de referencia en Python."""
    filas = q("""MATCH (t:Ticket)-[res:RESULTADO]->(:VariableDifusa)
                 MATCH (t)-[val:VALOR_DE]->(v:VariableDifusa)<-[:ENTRADA]-(:BaseReglas {id: res.base})
                 WHERE val.escenario = res.escenario OR (val.escenario = 'base' AND NOT exists { (t)-[:VALOR_DE {escenario: res.escenario}]->(v) })
                 RETURN t.id AS t, res.base AS base, res.escenario AS esc, res.valor AS cy, collect([v.nombre, val.valor]) AS entradas""")
    out = []
    for f in filas:
        y, _ = py.inferir(f['base'], {k: v for k, v in f['entradas']})
        out.append(dict(ticket=f['t'], base=f['base'], escenario=f['esc'], cypher=f['cy'], python=y, dif=abs(f['cy'] - y)))
    return out


if __name__ == '__main__':
    t0 = time.time()
    n = 0
    with drv.session() as s:
        for f in sorted(glob.glob(os.path.join(SCRIPTS, '0[0-6]_*.cypher'))):
            for st in stmts(f):
                s.run(st).consume(); n += 1
    carga = time.time() - t0
    res = []
    for p in PRUEBAS:
        ok, obtenido = p['check']()
        res.append(dict(id=p['id'], grupo=p['grupo'], nombre=p['nombre'], entrada=p['entrada'], esperado=p['esperado'], obtenido=obtenido, estado='Pasado' if ok else 'Fallido'))
    ver = verificar_python()
    maxdif = max(v['dif'] for v in ver)
    cont = q("MATCH (n) RETURN count(n) AS nodos") [0]['nodos']
    rels = q("MATCH ()-[r]->() RETURN count(r) AS r")[0]['r']
    # metricas
    tq = []
    C = {c['id']: c for c in json.load(open(os.path.join(DIR, 'consultas.json'), encoding='utf-8'))}
    for cid in ['Q1', 'Q2', 'Q3', 'Q8']:
        t1 = time.time(); q(C[cid]['cypher'].rstrip(';'), ticket='T5'); tq.append((cid, time.time() - t1))
    trazables = q("""MATCH (t:Ticket) WHERE t.estado_atencion <> 'agrupado'
                     RETURN count(t) AS total, sum(CASE WHEN exists { (t)-[:DISPARO]->(:Regla) } AND t.prioridad_final IS NOT NULL THEN 1 ELSE 0 END) AS con_traza""")[0]
    grados = q("""MATCH ()-[a:ACTIVA]->() RETURN count(a) AS n, sum(CASE WHEN a.grado >= 0 AND a.grado <= 1 THEN 1 ELSE 0 END) AS ok""")[0]
    reglas = q("""MATCH (r:Regla) RETURN r.estado AS estado, count(*) AS n ORDER BY n DESC""")
    out = dict(sentencias=n, carga_s=carga, nodos=cont, relaciones=rels, pruebas=res, verificacion=ver, max_dif=maxdif,
               tiempos=tq, trazabilidad=trazables, grados=grados, reglas=reglas)
    json.dump(out, open(os.path.join(DIR, 'resultados_pruebas.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1, default=str)
    for r in res:
        print(f"{r['id']} {r['estado']:8s} {r['nombre']}\n      {r['obtenido']}")
    print(f"Pasadas {sum(r['estado']=='Pasado' for r in res)}/{len(res)} | Cypher vs Python: {len(ver)} salidas, diferencia maxima {maxdif:.2e}")
    print(f"Carga: {n} sentencias en {carga:.1f} s | {cont} nodos, {rels} relaciones | consultas: {tq}")
    print(trazables, grados, reglas)
