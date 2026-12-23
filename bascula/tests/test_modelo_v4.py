"""Comprueba bascula_v4.scad: piezas estancas, sin choques, tope de sobrecarga y recorrido de la plataforma.
Necesita openscad en el PATH y: pip install trimesh manifold3d scipy networkx numpy
Uso: python3 tests/test_modelo_v4.py [carpeta_de_mallas_montadas]"""
import itertools, os, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
import trimesh
AQUI = os.path.dirname(os.path.abspath(__file__)); SCAD = os.path.join(AQUI, "..", "bascula_v4.scad")
IMPRESAS = "base carcasa plataforma tapa anillos separador panel cristal brida_pantalla pomo boton".split()
COMPRADAS = "x_celda x_pantalla x_encoder x_mx x_pcb x_esp x_hx x_bateria x_cargador x_interruptor x_zumbador".split()
out = sys.argv[1] if len(sys.argv) > 1 else tempfile.mkdtemp(); os.makedirs(out, exist_ok=True)
def exporta(n):
    f = os.path.join(out, n + ".stl")
    r = subprocess.run(["openscad", "-o", f, "-D", f'pieza="{n}"', "-D", "montada=true", SCAD], capture_output=True, text=True)
    assert r.returncode == 0 and "WARNING" not in r.stderr, (n, r.stderr)
    return n, trimesh.load(f)
with ThreadPoolExecutor(4) as ex: M = dict(ex.map(exporta, IMPRESAS + COMPRADAS))
fallos = 0
def ck(ok, txt):
    global fallos
    if not ok: fallos += 1; print("FALLO:", txt)
for n in IMPRESAS:
    ck(M[n].is_watertight, f"{n} no es estanca")
    k = len(M[n].split(only_watertight=False)); ck(k == (3 if n == "anillos" else 1), f"{n}: {k} cuerpos sueltos")
def vol(a, b): return trimesh.boolean.intersection([a, b], engine="manifold").volume
# ajustes a presión (pivotes de la tapa) y roscas: solape intencionado
permitido = {("plataforma", "tapa"): 60, ("pomo", "x_encoder"): 60}
n = 0
for a, b in itertools.combinations(M, 2):
    n += 1; v = vol(M[a], M[b]); ck(v <= permitido.get((a, b), 0.05), f"{a} choca con {b}: {v:.2f} mm3")
print(n, "parejas comprobadas")
# tope: la parte móvil baja 0,7 mm sin tocar nada y a 0,9 mm SOLO toca el brocal de la carcasa
movil = trimesh.util.concatenate([M["plataforma"]]); fijas = [k for k in M if k not in ("plataforma", "tapa", "anillos", "separador", "x_celda")]
for dz, toca in ((-0.7, set()), (-0.9, {"carcasa"})):
    m = movil.copy(); m.apply_translation([0, 0, dz]); t = {k for k in fijas if vol(m, M[k]) > 0.01}
    ck(t == toca, f"con la plataforma {dz} mm toca {t}, se esperaba {toca}")
for d in ([1.2, 0, 0], [-1.2, 0, 0], [0, 1.2, 0], [0, -1.2, 0]):   # holgura lateral
    m = movil.copy(); m.apply_translation(d); ck(all(vol(m, M[k]) < 0.01 for k in fijas), f"roza al moverse {d}")
print("caja total:", trimesh.util.concatenate([M[k] for k in IMPRESAS]).extents.round(1), "mm")
print(f"{fallos} fallos" if fallos else "MODELO OK"); sys.exit(bool(fallos))
