"""Reglas consolidadas del PG1 (84 vigentes + suspendidas y retiradas), con el
estado que tienen al iniciar el PG2. Campos: id, submodulo, tipo, saliencia,
estado, fuente, enunciado, implementacion (donde la ejecuta el motor PG2)."""

R = []
def r(id, sm, tipo, sal, estado, fuente, txt, impl):
    R.append(dict(id=id, submodulo=sm, tipo=tipo, saliencia=sal, estado=estado, fuente=fuente, enunciado=txt, implementacion=impl))

# ----------------------------- SM1 ---------------------------------------
r('RC-01','SM1','deterministica',None,'relevada','B2','SI el relato reporta una falla ENTONCES tipo de pedido incidente (provisorio)','dato de carga')
r('RC-02a','SM1','deterministica',None,'relevada','B2; T3','SI el relato pide algo ENTONCES tipo de pedido solicitud','dato de carga')
r('RC-02b','SM1','deterministica',None,'relevada','B2; EX4','SI pregunta si algo es normal ENTONCES tipo de pedido consulta','no cubierta por los casos')
r('RC-03','SM1','heuristica',None,'relevada','T1; B8','SI el sintoma coincide con P-BLOQ ENTONCES hipotesis cuenta bloqueada y consulta en AD','relacion SUGIERE')
r('RC-04a','SM1','deterministica',None,'relevada','T1; B8','SI AD (verificada) muestra la cuenta bloqueada ENTONCES se confirma cuenta bloqueada','CONFIRMA_SI (motor paso 3)')
r('RC-04b','SM1','deterministica',None,'relevada','B8','SI AD muestra contrasena vencida ENTONCES se confirma contrasena olvidada o vencida','no cubierta por los casos')
r('RC-05','SM1','heuristica',None,'relevada','T2','SI la PC anda lenta y le pasa solo a ese usuario ENTONCES hipotesis rendimiento del puesto','relacion SUGIERE; BR-SM1-RENDIMIENTO')
r('RC-06','SM1','heuristica',None,'reemplazada','T2; PA6','SI la PC lleva mas de 5 dias encendida ENTONCES plausibilidad alta de rendimiento','reemplazada por RFC-05 y RFC-06')
r('RC-07','SM1','heuristica',None,'relevada','T2; CL1','SI tras el reinicio sigue sin abrir ENTONCES se descarta rendimiento e instalacion danada','complementa RFC-07')
r('RC-08','SM1','deterministica',None,'relevada','T3','SI pide una impresora publicada ENTONCES solicitud de impresora compartida','no cubierta por los casos')
r('RC-09','SM1','contextual',None,'relevada','T4; EX5','SI buzon lleno en Exchange ENTONCES buzon excedido (no aplica en M365)','no cubierta por los casos')
r('RC-10','SM1','contextual',None,'relevada','B9; EX1; PA2','SI correo sospechoso ENTONCES Seguridad, salvo campana vigente','no cubierta por los casos')
r('RC-11','SM1','heuristica',None,'reemplazada','T5; B1','SI lentitud y alcance oficina ENTONCES sube plausibilidad de vinculo y se propone el ping','reemplazada por RFC-01')
r('RC-12','SM1','deterministica',None,'reemplazada','T5; B12; C9; PA1','SI el ping verificado tiene perdidas constantes ENTONCES se confirma vinculo','reemplazada por RFC-01 + RC-26')
r('RC-13','SM1','heuristica',None,'reemplazada','T5; E-P5; PA1','SI un usuario y el ping trafica ENTONCES queda abierta red del puesto','reemplazada por RFC-03')
r('RC-14','SM1','deterministica',None,'relevada','T6','SI la ruta se corta antes de la carpeta ENTONCES permisos de carpeta y solicitud','CONFIRMA_SI (motor paso 3)')
r('RC-15','SM1','heuristica',None,'relevada','T6; CL2','SI no entra a ninguna carpeta ENTONCES abierta red del puesto','no cubierta por los casos')
r('RC-16','SM1','heuristica',None,'a_validar','B1; C10; E-P5','SI nombra una aplicacion ENTONCES verificacion directa; si no, la pregunta que mas discrimina','relacion DISCRIMINA')
r('RC-17','SM1','deterministica',None,'relevada','B5','SI la evidencia es declarada ENTONCES favorece o descarta pero nunca confirma','motor paso 3 (filtro origen)')
r('RC-18','SM1','heuristica',None,'relevada','C1; C9; PA4','SI cartel de error y el ping a la PC trafica ENTONCES hipotesis sesion colgada y error del sistema','relacion SUGIERE; DESCARTA_SI')
r('RC-19','SM1','deterministica',None,'relevada','B7; EX2','SI el contacto trae varios problemas ENTONCES un ticket por problema','relacion SE_DIVIDE_EN')
r('RC-20','SM1','heuristica',None,'a_validar','B6','SI hay antecedente ENTONCES sube la plausibilidad sin confirmar','no cubierta (sin registro)')
r('RC-21','SM1','heuristica',None,'relevada','B4; CL3','SI hay conectividad confirmada y sintoma derivado ENTONCES no se crea otro ticket','no cubierta por los casos')
r('RC-22','SM1','heuristica',None,'relevada','Grupo; B8; PA5-PA7','SI plausibilidad entre 0,25 y 0,75 ENTONCES seguir verificando','Accion SeguirVerificando (alpha 0,25)')
r('RC-23','SM1','deterministica',None,'relevada','Grupo (PG0)','SI no quedan pruebas y ninguna confirmada ENTONCES clasificacion incompleta','estado del ticket')
r('RC-24','SM1','deterministica',None,'relevada','T1','SI no puede ingresar y no se sabe a que ENTONCES pregunta Q0','no cubierta por los casos')
r('RC-25','SM1','deterministica',None,'relevada','Respuesta a SM3; RE-05','SI el SM4 agrupa reportes de la misma oficina ENTONCES alcance oficina y se reabre la clasificacion','motor paso 2 (REABRE)')
r('RC-26','SM1','deterministica',None,'relevada','D3 y P6 PI1 SM1','SI una hipotesis confirmada con evidencia verificada ENTONCES clasificacion cerrada con su subcategoria','motor paso 3')
r('RC-27','SM1','deterministica',None,'relevada','C1; PA3','SI telefono IP o celular ENTONCES categoria Telefonia','no cubierta por los casos')
r('RC-28','SM1','deterministica',None,'relevada','PA4','SI tras reabrir el error persiste ENTONCES error del sistema; si no vuelve, sesion colgada','CONFIRMA_SI / DESCARTA_SI')
# ----------------------------- SM2 ---------------------------------------
ri = [('RI-01','RB-01'),('RI-02','-'),('RI-03','RB-02'),('RI-04','RB-04'),('RI-05','-'),('RI-06','-'),('RI-07','RB-03'),
      ('RI-08','RB-05'),('RI-09','RB-06'),('RI-10','RB-07'),('RI-11','-'),('RI-12','RB-07')]
for i, rb in ri:
    if rb == '-':
        r(i,'SM2','heuristica (difusa)',None,'pendiente','PG1','Regla de impacto con interrupcion o alternativa en el antecedente','pendiente: la PI3 de SM2 deja interrupcion y alternativa para una ampliacion')
    else:
        r(i,'SM2','heuristica (difusa)',None,'reemplazada','PG1','Regla de impacto del PG1 (trapecios)', f'reemplazada por {rb} (gaussianas, PI3)')
for i in range(1, 9):
    r(f'RU-{i:02d}','SM2','heuristica (difusa)',None,'relevada' if i in (1,2,4,5,7,8) else 'a_validar','PG1','Regla de urgencia (ver ReglaDifusa)','BR-SM2-URGENCIA')
r('RS-01','SM2','deterministica',None,'relevada','Devolucion PI1 SM2; PG1','SI no se registra la alternativa ENTONCES desconocida: se evalua con los dos extremos y marca de supuesto','escenarios peor/mejor en VALOR_DE')
r('RS-02','SM2','deterministica',None,'relevada','E-P9','SI el puesto es clave segun el padron ENTONCES dependencia 9 o 10','dato del padron (Puesto.dependencia)')
r('RS-04','SM2','contextual',None,'a_validar','E-P8','SI la fecha coincide con un evento del calendario ENTONCES momento critico','motor paso 1 (OCURRE_EN)')
r('RS-05','SM2','deterministica',None,'relevada','PG0; PI1 SM2','SI falta un dato de entrada ENTONCES el SM2 no evalua','motor paso 4 (base completa)')
# ----------------------------- SM3 ---------------------------------------
r('RP-M','SM3','documental y empirica',90,'relevada','ITIL 4; E-P4','SI impacto i Y urgencia u ENTONCES prioridad base de la celda (i, u)','motor paso 5 (CeldaMatriz)')
r('RP-01','SM3','deterministica',40,'relevada','E-P9; C6; D1','SI puesto clave Y falla total Y sin alternativa ENTONCES minimo P1','motor paso 5')
r('RP-02','SM3','deterministica',40,'relevada','E-P8; C5; S4; D1','SI ventanilla Y falla total Y sin respaldo ENTONCES minimo P2','motor paso 5')
r('RP-03','SM3','deterministica',30,'relevada','E-P10; S1; D2','SI gerente o presidente ENTONCES marca atencion inmediata sin cambiar la prioridad','motor paso 5')
r('RP-04','SM3','deterministica',40,'relevada','E-P8; C4; C5; S2','SI servicio critico Y momento critico Y falla total Y sin alternativa ENTONCES minimo P2','motor paso 5')
r('RP-05','SM3','heuristica',80,'a_validar','Catedra; Grupo','SI vencimiento comprobable cercano Y sin alternativa ENTONCES sube un nivel','condicion difusa BR-SM3-VENCIMIENTO (RFV-01 a RFV-05)')
r('RP-06','SM3','deterministica',60,'relevada','E-P9; C6; S3','SI respaldo configurado ENTONCES maximo P3','motor paso 5')
r('RP-07','SM3','deterministica',60,'relevada','E-P4; B2; D7','SI solicitud o consulta ENTONCES P4','motor paso 5')
r('RP-08','SM3','deterministica',30,'relevada','Caso real 3; B5','SI dice que es urgente ENTONCES solo traza','no cubierta por los casos')
r('RP-09','SM3','deterministica',50,'relevada','PG0; H1','SI minimo y maximo se contradicen ENTONCES minimo provisorio y marca de conflicto','motor paso 5')
r('RP-10','SM3','deterministica',None,'relevada','H2; S2','Momento, dependencia o alternativa solo pueden ser minimo o maximo','restriccion de diseno')
r('RP-11','SM3','deterministica',10,'relevada','H5','SI una regla se dispara sin cambiar la prioridad ENTONCES se registra sin efecto','DISPARO {efecto: sin efecto}')
r('RP-12','SM3','heuristica (difusa)',90,'a_validar','PI1 SM3','SI las dos prioridades con mas grado difieren en menos de 0,15 ENTONCES la mas urgente y marca de frontera','motor paso 5')
r('RP-13','SM3','deterministica',30,'relevada','RC-23','SI clasificacion incompleta ENTONCES marca provisional','motor paso 5')
r('RP-14','SM3','deterministica',100,'relevada','B5; S5','SI el puesto declarado no coincide con el padron ENTONCES vale el padron y queda en la traza','motor paso 5')
r('RP-15','SM3','deterministica y empirica',10,'relevada','S6; D6','SI el SM4 agrupa reportes ENTONCES la prioridad se mantiene','motor paso 5')
r('RP-16','SM3','deterministica',10,'relevada','H4; D5; S4','Mapa de la alternativa a tipo; si es desconocida, extremos, la mas urgente provisoria y revision','motor paso 6')
r('RP-17','SM3','empirica',10,'a_validar','E-P4; C2; D3','Tiempo de referencia por prioridad (parametros de prueba)','propiedad Prioridad.tiempo_referencia')
r('RP-18','SM3','deterministica',80,'a_validar','Correccion de la catedra a la PI3 de SM3 (PG2)','SI la demora de la alternativa es desconocida ENTONCES la subida por vencimiento no se aplica sola: se informa el intervalo y marca de supuesto','motor paso 5 (nueva en PG2)')
# ----------------------------- SM4 ---------------------------------------
r('RE-01','SM4','deterministica',100,'relevada','Entrevista PG0','SI prioridad P1 ENTONCES escalar al especialista y avisar al coordinador sin esperar el checklist','motor paso 7')
r('RE-02','SM4','heuristica (difusa)',95,'a_validar','Entrevista PG0; caso limite','SI en N1 sin causa Y urgencia de escalamiento >= alpha ENTONCES escalar al especialista (y coordinador con 0,75)','motor paso 7; condicion difusa BR-SM4-ESCALAMIENTO')
r('RE-03','SM4','heuristica',85,'a_validar','PI1 SM4','SI 2 o mas reasignaciones ENTONCES escalar al coordinador','motor paso 7')
r('RE-04','SM4','deterministica',90,'suspendida','PG1','SI supera el tiempo de referencia ENTONCES escalar al coordinador','suspendida: tiempos sin relevar')
r('RE-05','SM4','contextual',80,'relevada','PI1 SM4; S6; PA7','SI reportes del mismo sintoma en la misma oficina con pertenencia a oficina >= 0,5 ENTONCES incidente masivo y aviso al SM1','motor paso 2')
r('RD-01','SM4','deterministica y empirica',60,'relevada','E-P11; C1; T1-T4','SI la causa se resuelve en la llamada ENTONCES queda en N1','motor paso 8')
r('RD-02','SM4','deterministica',50,'suspendida','PG1','SI evidencia fisica ENTONCES N2 Soporte en sitio','suspendida: equipo sin confirmar -> RD-12')
r('RD-04','SM4','deterministica y empirica',50,'relevada','Caso real 1; T5; PA1','SI evidencia de red verificada ENTONCES N3 Telecomunicaciones con capturas','motor paso 8 (INDICA)')
r('RD-05','SM4','deterministica y empirica',50,'relevada','Caso real 2; C1; C9; PA4','SI la red responde y el error interno persiste ENTONCES N3 Desarrollo','motor paso 8 (INDICA)')
r('RD-07','SM4','deterministica',70,'a_validar','PI1 SM4; PI3 SM1 f.4','SI hay que derivar Y faltan evidencias o la plausibilidad no es alta Y no es P1 ENTONCES vuelve al operador','motor paso 8')
r('RD-09','SM4','contextual',55,'relevada','PI1 SM4; B9; PA2','SI sospecha de seguridad sin campana ENTONCES N3 Seguridad Informatica','no cubierta por los casos')
r('RD-10','SM4','deterministica',50,'suspendida','PG1','SI un servicio central no responde ENTONCES Servidores e Infraestructura','suspendida: sector sin relevar')
r('RD-11','SM4','deterministica y empirica',50,'relevada','T6; C1','SI solicitud de permisos de carpeta ENTONCES Seguridad Informatica','motor paso 8 (ES_ATENDIDA_POR)')
r('RD-12','SM4','deterministica',10,'a_validar','Correccion PG0','SI ninguna regla de derivacion aplica ENTONCES en revision y al coordinador','motor paso 8')
r('RD-13','SM4','deterministica',50,'relevada','C1; PA3','SI categoria Telefonia ENTONCES Telecomunicaciones','no cubierta por los casos')

REGLAS = R
