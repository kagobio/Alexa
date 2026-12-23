"""Genera modelo_v4.html (visor autónomo) a partir de las mallas montadas que deja tests/test_modelo_v4.py.
Uso: python3 visor/construir.py <carpeta_mallas> <visor_empaquetado.js>
Empaquetar: npm i three@0.170 esbuild && npx esbuild visor/visor.js --bundle --minify --outfile=visor.min.js"""
import base64, json, math, os, sys
import numpy as np, trimesh
A = os.path.dirname(os.path.abspath(__file__)); M, JS = sys.argv[1:3]
# id, nombre, color, rugosidad, desplazamiento al separar, descripción, extras
P = [
("anillos","Anillos guía","#c5281f",.75,(0,0,165),"TPU rojo. Agarran la jarra y sirven de diana: centra el servidor en el anillo grande (120 mm).",{}),
("tapa","Tapa","#f1ece1",.6,(0,0,130),"PETG. Entra a presión con 4 pivotes; se quita para limpiarla y tapa los tornillos M4.",{}),
("plataforma","Plataforma con faldón","#e4dccb",.6,(0,0,95),"PETG, boca abajo y sin soportes. El faldón cubre el brocal, así el agua cae fuera de la caja.",{}),
("separador","Separador","#8a8f96",.5,(0,0,62),"5 mm. Su grosor ajusta el tope de sobrecarga (0,8 mm de recorrido).",{}),
("carcasa","Carcasa","#f4f2ed",.55,(0,0,45),"PETG. El brocal frena el agua y hace de tope: si aprietas de más, la plataforma apoya en él y no en la celda.",{}),
("cristal","Cristal de pantalla","#05070c",.06,(0,-62,128),"Acrílico o PETG transparente de 1 mm, pegado y enrasado con el panel.",{"cc":1}),
("pomo","Pomo","#efb915",.45,(0,-62,140),"Gira para elegir modo o cambiar un valor; pulsa para entrar.",{}),
("boton","Botón","#2a63c9",.45,(0,-62,140),"Iniciar, parar y volver.",{}),
("panel","Panel de mandos","#1c1b1a",.5,(0,-50,103),"Lleva la pantalla, el pomo y el botón: se cablea entero fuera de la caja. Imprímelo el primero, sirve de prueba.",{}),
("brida_pantalla","Brida de la pantalla","#c98a2b",.6,(0,-40,64),"Aprieta el módulo contra el panel con 2 tornillos M2.",{}),
("base","Base","#dedad2",.6,(0,0,0),"PETG. Patas con hueco para tacos de silicona de 12 mm y rendijas de ventilación por debajo.",{}),
("x_celda","Celda de carga","#b9bfc6",.35,(0,0,22),"Barra de 5 kg. Todo el peso pasa por ella.",{"m":.8}),
("x_pantalla","Pantalla 1,9\"","#22384f",.4,(0,-44,80),"170 × 320 px, ST7789. Las cifras miden un 26 % más que en la de 1,47\".",{}),
("x_encoder","Encoder","#2c6e64",.5,(0,-44,80),"KY-040, detrás del pomo.",{}),
("x_mx","Interruptor del botón","#7a4fa0",.5,(0,-44,80),"MX de perfil bajo; el panel tiene 1,5 mm en ese punto, así que encaja con sus pestañas.",{}),
("x_pcb","Placa de conexión","#2f7d44",.6,(0,0,16),"Placa perforada de 5 × 7 cm con 5 conectores JST: ESP32 soldado y cada parte enchufada.",{}),
("x_esp","ESP32","#1b2030",.45,(0,0,30),"Su USB-C sale por la derecha: programar y alimentar.",{}),
("x_hx","HX711","#2f7d44",.6,(0,0,16),"Amplificador de la celda, lejos de la antena Wi-Fi.",{}),
("x_bateria","Batería LiPo","#7d92c4",.5,(0,0,16),"1000 mAh con protección, separada 13 mm del cargador.",{}),
("x_cargador","Cargador + 5 V","#2458a8",.5,(0,0,16),"USB-C de carga por la izquierda.",{}),
("x_interruptor","Interruptor general","#141414",.4,(-34,0,45),"Corta los 5 V hacia el ESP32; la batería se puede cargar apagada.",{}),
("x_zumbador","Zumbador (opcional)","#161616",.5,(0,0,18),"Hueco preparado con salida de sonido por debajo. El firmware todavía no lo usa.",{}),
]
out = []
for i,n,c,r,e,d,x in P:
    m = trimesh.load(os.path.join(M, i+".stl")); assert len(m.vertices) < 65536
    b = lambda a: base64.b64encode(a.tobytes()).decode()
    out.append(dict(id=i,n=n,c=c,r=r,e=e,d=d,v=b(np.round(m.vertices*200).astype("<i2")),i=b(m.faces.astype("<u2")),**x))
zt = 3+4+12.7+5+5+2.4-.6; con = dict(y=-72.5, z=zt+(-72.5+51)*math.tan(math.radians(22)), a=22)
h = open(os.path.join(A,"plantilla.html")).read()
h = h.replace("/*DATOS*/", "window.PIEZAS="+json.dumps(out,ensure_ascii=False)+";window.CONSOLA="+json.dumps(con)).replace("/*VISOR*/", open(JS).read().replace("</script","<\\/script"))
f = os.path.join(A,"..","modelo_v4.html"); open(f,"w").write(h); print(f, len(h)//1024, "KB")
