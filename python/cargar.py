"""Ejecuta archivos .cypher contra Neo4j, sentencia por sentencia (Grupo 7, PG2).
Uso: python3 cargar.py ../scripts/0[0-6]_*.cypher
Conexion: variables NEO4J_URI, NEO4J_USER, NEO4J_PASS (por omision bolt://localhost:7687, neo4j, grupo7pg2)."""
import os, re, sys, time
from neo4j import GraphDatabase

URI = os.environ.get('NEO4J_URI', 'bolt://localhost:7687')
AUTH = (os.environ.get('NEO4J_USER', 'neo4j'), os.environ.get('NEO4J_PASS', 'grupo7pg2'))


def sentencias(path):
    txt = open(path, encoding='utf-8').read()
    txt = '\n'.join(l for l in txt.split('\n') if not l.strip().startswith('//') and not l.strip().startswith(':'))
    return [x.strip() for x in re.split(r';\s*\n', txt) if x.strip()]


if __name__ == '__main__':
    drv = GraphDatabase.driver(URI, auth=AUTH, notifications_min_severity='OFF')
    with drv.session() as s:
        for f in sys.argv[1:]:
            t0 = time.time(); n = 0
            for st in sentencias(f):
                try:
                    s.run(st, ticket='T5').consume(); n += 1
                except Exception as e:
                    print('Error en', f, ':', st[:300], '\n', e); sys.exit(1)
            print(f'{f}: {n} sentencias en {time.time() - t0:.2f} s')
