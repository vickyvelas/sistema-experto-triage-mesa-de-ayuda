"""Conocimiento del dominio y casos de prueba del Grupo 7 (PG2).
Los nombres siguen el glosario unificado del PG1."""

SUBMODULOS = [
    ('SM1', 'Interpretacion y clasificacion', 'Fabio Escudero'),
    ('SM2', 'Impacto y urgencia', 'Tomas Mezzabotta'),
    ('SM3', 'Prioridad', 'Matias Fernandez Rossi'),
    ('SM4', 'Derivacion y escalamiento', 'Victoria Velasco Rodriguez'),
]

NIVELES = [('N1', 'Mesa de ayuda', 'confirmado'), ('N2', 'Soporte en sitio', 'a_confirmar'), ('N3', 'Especialistas', 'confirmado')]

# equipo, nivel, estado, medio, evidencias que pide (RD-07)
EQUIPOS = [
    ('Mesa de ayuda', 'N1', 'confirmado', 'atencion remota', []),
    ('Soporte en sitio', 'N2', 'a_confirmar', 'visita al puesto', ['descripcion de la falla fisica']),
    ('Telecomunicaciones', 'N3', 'confirmado', 'mail', ['ping a la puerta de enlace']),
    ('Seguridad Informatica', 'N3', 'confirmado', 'mail', []),
    ('Desarrollo', 'N3', 'confirmado', 'sistema de tickets', ['captura del error']),
]

# clase de evidencia -> equipo que indica (R35) y regla
CLASES_EVIDENCIA = [
    ('de red', 'Telecomunicaciones', 'RD-04', ['quien llama', 'oficina afectada', 'capturas del ping']),
    ('de aplicacion', 'Desarrollo', 'RD-05', ['captura del error', 'hora', 'pasos']),
    ('fisica', 'Soporte en sitio', 'RD-02', ['descripcion de la falla fisica']),
    ('de cuenta', 'Mesa de ayuda', 'RD-01', []),
]

CATEGORIAS = ['Acceso y Cuentas', 'Hardware y Puesto', 'Software y Herramientas de Oficina',
              'Impresion y Digitalizacion', 'Conectividad y Red', 'Seguridad', 'Aplicaciones corporativas', 'Telefonia']

# subcategoria, categoria, resuelve_en_n1 (RD-01), equipo si solicitud (RD-11)
SUBCATEGORIAS = [
    ('Cuenta bloqueada', 'Acceso y Cuentas', True, None),
    ('Contrasena olvidada o vencida', 'Acceso y Cuentas', True, None),
    ('Permisos de carpeta', 'Acceso y Cuentas', False, 'Seguridad Informatica'),
    ('Rendimiento del puesto', 'Hardware y Puesto', True, None),
    ('Equipo que no enciende', 'Hardware y Puesto', False, None),
    ('Instalacion danada de la aplicacion', 'Software y Herramientas de Oficina', False, None),
    ('Vinculo de la oficina', 'Conectividad y Red', False, None),
    ('Falla de red del puesto', 'Conectividad y Red', False, None),
    ('Aplicacion o sesion colgada', 'Aplicaciones corporativas', True, None),
    ('Error del sistema corporativo', 'Aplicaciones corporativas', False, None),
]

# hipotesis -> subcategoria que define (R22)
HIPOTESIS = [
    ('Cuenta bloqueada', 'Cuenta bloqueada'),
    ('Rendimiento del puesto', 'Rendimiento del puesto'),
    ('Instalacion danada de la aplicacion', 'Instalacion danada de la aplicacion'),
    ('Vinculo de la oficina degradado', 'Vinculo de la oficina'),
    ('Falla de red del puesto', 'Falla de red del puesto'),
    ('Aplicacion o sesion colgada', 'Aplicacion o sesion colgada'),
    ('Error del sistema corporativo', 'Error del sistema corporativo'),
    ('Falta de permisos en la carpeta', 'Permisos de carpeta'),
    ('Falla de hardware del equipo', 'Equipo que no enciende'),
]

SINTOMAS = [
    ('Anda lento o no tiene conexion', ['Vinculo de la oficina degradado', 'Falla de red del puesto', 'Rendimiento del puesto', 'Error del sistema corporativo'], 'RC-11'),
    ('No puede iniciar sesion', ['Cuenta bloqueada'], 'RC-03'),
    ('Cartel de error en un sistema corporativo', ['Aplicacion o sesion colgada', 'Error del sistema corporativo'], 'RC-18'),
    ('No puede abrir una carpeta compartida', ['Falta de permisos en la carpeta', 'Falla de red del puesto'], 'RC-14'),
    ('Equipo fuera de servicio', ['Falla de hardware del equipo'], 'Grupo'),
    ('PC lenta o aplicacion que no abre', ['Rendimiento del puesto', 'Instalacion danada de la aplicacion'], 'RC-05'),
]

# verificacion, clase de evidencia que produce, criterios crisp: (resultado, efecto, hipotesis, regla)
VERIFICACIONES = [
    ('Ping a la puerta de enlace', 'de red', [], 'perdida_ping'),   # la lee la logica difusa (RFC-01..04)
    ('Ping a la PC', 'de red', [('trafica', 'DESCARTA', 'Falla de red del puesto', 'RC-18')], None),
    ('Consulta en AD', 'de cuenta', [('cuenta bloqueada', 'CONFIRMA', 'Cuenta bloqueada', 'RC-04a')], None),
    ('Revision remota de la PC', 'fisica', [], 'dias_encendida'),
    ('Cerrar sesion y reabrir la aplicacion', 'de aplicacion',
        [('el error persiste', 'CONFIRMA', 'Error del sistema corporativo', 'RC-28'),
         ('el error persiste', 'DESCARTA', 'Aplicacion o sesion colgada', 'RC-28'),
         ('el error no vuelve', 'CONFIRMA', 'Aplicacion o sesion colgada', 'RC-28')], None),
    ('Captura del error', 'de aplicacion', [], None),
    ('Recorrido de la ruta', 'de cuenta',
        [('corte antes de la carpeta', 'CONFIRMA', 'Falta de permisos en la carpeta', 'RC-14')], None),
    ('Prueba de encendido', 'fisica',
        [('no enciende', 'CONFIRMA', 'Falla de hardware del equipo', 'Grupo (a validar)')], None),
]

# servicio, criticidad, estado del valor
SERVICIOS = [
    ('Facturacion', 10, 'relevada'),
    ('Liquidacion de sueldos', 9, 'relevada'),
    ('Red e internet de la oficina', 6, 'a_validar'),
    ('Sistema comercial', 7, 'a_validar'),
    ('Inicio de sesion de Windows', 7, 'a_validar'),
    ('Digitalizacion de expedientes', 5, 'a_validar'),
    ('Carpetas compartidas', 4, 'a_validar'),
]

# puesto, tipo, dependencia, piso
PUESTOS = [
    ('Escaneo central de expedientes', 'clave', 9, 'P1'),
    ('Despacho de emergencias', 'clave', 10, 'P1'),
    ('Ventanilla de atencion comercial', 'ventanilla', 6, 'P2'),
    ('Administrativo', 'general', 3, None),
]

OFICINAS = [
    ('Oficina Lavalle', 'interior', 10, '10.20.5.0/24'),
    ('Oficina Godoy Cruz', 'interior', 10, '10.20.8.0/24'),
    ('Sede central - Facturacion', 'central', 25, '10.10.2.0/24'),
    ('Sede central - Digitalizacion', 'central', 12, '10.10.4.0/24'),
]

EVENTOS_CALENDARIO = [('Cierre de facturacion mensual', '2026-10-30', 9, 'a_validar')]

PRIORIDADES = [('P1', 1, 'menos de 15 min'), ('P2', 2, 'menos de 1 h'), ('P3', 3, '4 a 8 h'), ('P4', 4, 'segun agenda')]

MATRIZ = {  # impacto x urgencia -> prioridad (ITIL 4, confirmada por el experto)
    ('CRITICO', 'ALTA'): 'P1', ('CRITICO', 'MEDIA'): 'P1', ('CRITICO', 'BAJA'): 'P2',
    ('ALTO', 'ALTA'): 'P1', ('ALTO', 'MEDIA'): 'P2', ('ALTO', 'BAJA'): 'P3',
    ('MEDIO', 'ALTA'): 'P2', ('MEDIO', 'MEDIA'): 'P3', ('MEDIO', 'BAJA'): 'P4',
    ('BAJO', 'ALTA'): 'P3', ('BAJO', 'MEDIA'): 'P4', ('BAJO', 'BAJA'): 'P4',
}

MARCAS = ['atencion inmediata', 'frontera', 'provisional', 'conflicto', 'supuesto', 'frontera de vencimiento']

# ---------------------------------------------------------------------------
# Casos de prueba (instancias). alternativa: (valor | None, demora_min | None)
# evidencias: (id, verificacion, origen, resultado, valor_num, descripcion)
# ---------------------------------------------------------------------------
def T(**k):
    base = dict(canal='llamada', cargo=None, puesto_declarado=None, puesto='Administrativo', pc=None,
                oficina=None, servicio=None, usuarios_afectados=1, interrupcion=0.9, alternativa=(0.1, None),
                vencimiento=None, tiempo_en_N1=5, reasignaciones=0, evidencias=[], tipo_pedido='incidente',
                fecha='2026-10-20T10:00:00')
    base.update(k)
    return base

CASOS = [
    T(id='T5', caso='CI-1 Oficina lenta (ticket real T5)', relato='El sistema anda muy lento, se traba y el internet esta igual. Les pasa a todos.',
      sintoma='Anda lento o no tiene conexion', oficina='Oficina Lavalle', pc='PC-LAV-03', servicio='Red e internet de la oficina',
      usuarios_afectados=10, interrupcion=0.7, alternativa=(0.1, None), tiempo_en_N1=15, fecha='2026-10-20T09:40:00',
      evidencias=[('EV-T5-1', None, 'declarada', 'les pasa a todos', None, 'Respuesta a Q1: les pasa a todos en la oficina'),
                  ('EV-T5-2', 'Ping a la puerta de enlace', 'verificada', None, 12, 'Ping -n 100 a la puerta de enlace: 12 % de perdida')]),
    T(id='T5-B', caso='CI-1 reporte similar', relato='No me carga nada, anda lentisimo.', sintoma='Anda lento o no tiene conexion',
      oficina='Oficina Lavalle', pc='PC-LAV-07', fecha='2026-10-20T09:46:00', servicio='Red e internet de la oficina', usuarios_afectados=10, interrupcion=0.7),
    T(id='T5-C', caso='CI-1 reporte similar', relato='Se corta el sistema a cada rato.', sintoma='Anda lento o no tiene conexion',
      oficina='Oficina Lavalle', pc='PC-LAV-01', fecha='2026-10-20T09:51:00', servicio='Red e internet de la oficina', usuarios_afectados=10, interrupcion=0.7),
    T(id='T5-D', caso='CI-1 reporte similar', relato='No tengo internet.', sintoma='Anda lento o no tiene conexion',
      oficina='Oficina Lavalle', pc='PC-LAV-09', fecha='2026-10-20T10:02:00', servicio='Red e internet de la oficina', usuarios_afectados=10, interrupcion=0.7),
    T(id='CT2', caso='CI-2 Puesto clave sin servicio (CT2)', relato='La estacion de escaneo central no anda y esta frenado todo el sector.',
      sintoma='Equipo fuera de servicio', oficina='Sede central - Digitalizacion', pc='PC-DIG-01', puesto='Escaneo central de expedientes',
      servicio='Digitalizacion de expedientes', usuarios_afectados=1, interrupcion=0.9, alternativa=(0.1, 240), tiempo_en_N1=3,
      fecha='2026-10-21T11:00:00'),
    T(id='CT2-X', caso='PT-08 Puesto clave con alternativa desconocida', relato='La estacion de escaneo central no anda.',
      sintoma='Equipo fuera de servicio', oficina='Sede central - Digitalizacion', pc='PC-DIG-02', puesto='Escaneo central de expedientes',
      servicio='Digitalizacion de expedientes', usuarios_afectados=1, interrupcion=0.9, alternativa=(None, None), tiempo_en_N1=3,
      fecha='2026-10-22T11:00:00'),
    T(id='CT5', caso='CI-3 Error HTTP 500 en el cierre (CT5)', relato='La facturacion da error 500 al cerrar el mes.', cargo='Gerente',
      sintoma='Cartel de error en un sistema corporativo', oficina='Sede central - Facturacion', pc='PC-FAC-12', servicio='Facturacion',
      usuarios_afectados=12, interrupcion=0.9, alternativa=(0.1, None), tiempo_en_N1=10, fecha='2026-10-30T16:20:00',
      evidencias=[('EV-CT5-1', 'Ping a la PC', 'verificada', 'trafica', 0, 'Ping a la PC: trafica sin perdidas'),
                  ('EV-CT5-2', 'Cerrar sesion y reabrir la aplicacion', 'verificada', 'el error persiste', None, 'Se cerro la sesion y se reabrio: el error persiste'),
                  ('EV-CT5-3', 'Captura del error', 'verificada', 'HTTP 500', None, 'Captura del error HTTP 500 al confirmar el cierre')]),
    T(id='T1', caso='PT-03 Cuenta bloqueada (T1)', relato='No puedo ingresar al sistema, se me bloqueo la cuenta.', puesto_declarado='Ventanilla de atencion comercial',
      sintoma='No puede iniciar sesion', oficina='Oficina Godoy Cruz', pc='PC-GC-04', servicio='Inicio de sesion de Windows',
      usuarios_afectados=1, interrupcion=0.9, alternativa=(0.1, None), tiempo_en_N1=4, fecha='2026-10-20T08:15:00',
      evidencias=[('EV-T1-1', 'Consulta en AD', 'verificada', 'cuenta bloqueada', None, 'AD: cuenta bloqueada por intentos fallidos')]),
    T(id='EJ2', caso='PT-04 Ping dudoso con un solo usuario', relato='No tengo conexion, a veces vuelve.', sintoma='Anda lento o no tiene conexion',
      oficina='Oficina Godoy Cruz', pc='PC-GC-08', servicio='Red e internet de la oficina', usuarios_afectados=1, interrupcion=0.7,
      alternativa=(0.1, None), tiempo_en_N1=12, fecha='2026-10-23T12:00:00',
      evidencias=[('EV-EJ2-1', 'Ping a la puerta de enlace', 'verificada', None, 8, 'Ping -n 100 a la puerta de enlace: 8 % de perdida')]),
    T(id='EJ3', caso='PT-05 PC lenta con 4 dias encendida', relato='La PC anda lenta y el Excel no abre.', sintoma='PC lenta o aplicacion que no abre',
      oficina='Oficina Godoy Cruz', pc='PC-GC-02', servicio='Sistema comercial', usuarios_afectados=1, interrupcion=0.5,
      alternativa=(0.5, 45), tiempo_en_N1=8, fecha='2026-10-23T15:00:00',
      evidencias=[('EV-EJ3-1', 'Revision remota de la PC', 'verificada', None, 4, 'Script de dias encendida: 4 dias')]),
    T(id='TK007', caso='PT-06 Caso limite: 35 minutos en N1', relato='El sistema comercial no responde.', sintoma='Cartel de error en un sistema corporativo',
      oficina='Oficina Godoy Cruz', pc='PC-GC-05', servicio='Sistema comercial', usuarios_afectados=1, interrupcion=0.9,
      alternativa=(0.5, 45), tiempo_en_N1=35, fecha='2026-10-24T09:00:00'),
    T(id='TK033', caso='PT-07 Contraste: 33 minutos en N1', relato='El sistema comercial no responde.', sintoma='Cartel de error en un sistema corporativo',
      oficina='Oficina Godoy Cruz', pc='PC-GC-06', servicio='Sistema comercial', usuarios_afectados=1, interrupcion=0.9,
      alternativa=(0.5, 45), tiempo_en_N1=33, fecha='2026-10-24T11:00:00'),
    T(id='V060', caso='PT-09 Vencimiento en 60 min sin alternativa', relato='Tengo que presentar un tramite que vence en una hora y no anda el sistema.',
      sintoma='Cartel de error en un sistema corporativo', oficina='Oficina Godoy Cruz', pc='PC-GC-10', servicio='Sistema comercial',
      usuarios_afectados=1, interrupcion=0.9, alternativa=(0.1, 180), vencimiento=(60, True), fecha='2026-10-26T12:00:00'),
    T(id='V119', caso='PT-10 Vencimiento en 119 min', relato='Vence un tramite en dos horas.', sintoma='Cartel de error en un sistema corporativo',
      oficina='Oficina Godoy Cruz', pc='PC-GC-11', servicio='Sistema comercial', usuarios_afectados=1, interrupcion=0.9,
      alternativa=(0.1, 240), vencimiento=(119, True), fecha='2026-10-28T09:00:00'),
    T(id='V121', caso='PT-11 Vencimiento en 121 min', relato='Vence un tramite en dos horas.', sintoma='Cartel de error en un sistema corporativo',
      oficina='Oficina Godoy Cruz', pc='PC-GC-12', servicio='Sistema comercial', usuarios_afectados=1, interrupcion=0.9,
      alternativa=(0.1, 240), vencimiento=(121, True), fecha='2026-10-28T13:00:00'),
    T(id='VDES', caso='PT-12 Vencimiento con demora desconocida', relato='Vence un tramite en una hora; no se si me pueden pasar a otra PC.',
      sintoma='Cartel de error en un sistema corporativo', oficina='Oficina Godoy Cruz', pc='PC-GC-13', servicio='Sistema comercial',
      usuarios_afectados=1, interrupcion=0.9, alternativa=(None, None), vencimiento=(60, True), fecha='2026-10-29T10:00:00'),
    T(id='T6', caso='PT-13 Permisos de carpeta (T6)', relato='No tengo permisos para abrir una carpeta que me compartieron.', tipo_pedido='solicitud',
      sintoma='No puede abrir una carpeta compartida', oficina='Oficina Godoy Cruz', pc='PC-GC-03', servicio='Carpetas compartidas',
      alternativa=(0.9, 0), fecha='2026-10-20T11:30:00',
      evidencias=[('EV-T6-1', 'Recorrido de la ruta', 'verificada', 'corte antes de la carpeta', None, 'La ruta se corta en \\\\srv\\compartido\\area antes de la carpeta')]),
    T(id='HW1', caso='PT-14 Evidencia fisica sin equipo confirmado', relato='La PC no prende.', sintoma='Equipo fuera de servicio',
      oficina='Oficina Godoy Cruz', pc='PC-GC-14', servicio='Sistema comercial', usuarios_afectados=1, interrupcion=0.9,
      alternativa=(0.9, 10), fecha='2026-10-27T10:00:00',
      evidencias=[('EV-HW1-1', 'Prueba de encendido', 'verificada', 'no enciende', None, 'Prueba de encendido remota y con el usuario: no enciende')]),
]
