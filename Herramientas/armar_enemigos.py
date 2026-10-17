"""Arma las hojas de sprites de los enemigos a partir de tiras generadas con IA
(una tira horizontal por animación, fondo magenta plano) y escribe sus
SpriteFrames (.tres) para Godot.

Pasos:
  1. Fondo magenta -> transparencia con "unmixing" (sin borde rosa).
  2. Separa los frames de cada tira por los huecos entre columnas.
  3. Normaliza el tamaño: cada tira tiene su propia escala (la IA no respeta
     el tamaño entre tiras), así que se usa una altura de referencia por tira.
  4. Reduce con promedio (BOX) al tamaño final, alfa binario, paleta común.
  5. Ubica cada frame con los PIES en el centro-abajo de la celda, así
     flip_h no hace saltar al sprite.

Las animaciones que todavía no tienen tira usan una provisoria (ver ENEMIGOS).
Cuando tengas la tira, agregala a "tiras" y sacala de "provisorias".

Uso (desde la raíz del proyecto):
  python Herramientas/armar_enemigos.py            (todos, incluidos los proyectiles)
  python Herramientas/armar_enemigos.py arquero    (uno solo)
  python Herramientas/armar_enemigos.py flecha     (un proyectil)
"""
from pathlib import Path
import numpy as np
from PIL import Image

RAIZ = Path(__file__).resolve().parent.parent
FUENTES = RAIZ / "Herramientas" / "fuentes"

# -------------------------------------------------------------- enemigos
# Por cada enemigo:
#   tiras:       nombre de animación -> (archivo, fps, loop, altura de referencia)
#                "altura de referencia" = qué frames representan al personaje parado
#                normal, para igualar la escala entre tiras ("mediana" o índices).
#   provisorias: animaciones sin tira propia todavía:
#                "copia:<animación>[:índices]" reusa frames,
#                "caida:<animación>" lo tira de espaldas rotando su primer frame.
#   salidas:     (png, tres, alto del personaje parado en px, uid, colores de paleta)
# Todas usan los mismos nombres de animación que el héroe (así funciona la posesión).
ENEMIGOS = {
    "duende": {
        "tiras": {
            "Idle":    ("tira_idle.png",    6, True,  "mediana"),
            "Correr":  ("tira_correr.png", 10, True,  "mediana"),
            "Ataque":  ("tira_ataque.png",  8, False, [0, 4]),
            "Muerte":  ("tira_muerte.png",  8, False, [0, 1, 2]),
            "Bloqueo": ("tira_bloqueo.png", 10, False, "mediana"),
        },
        "provisorias": {
            "Escudo":        ("copia:Idle",           6, True),
            "Escudo Correr": ("copia:Correr",         10, True),
            "Descanso":      ("copia:Idle",           4, True),
            "Salto":         ("copia:Correr:0,2,4,6", 6, False),
            "Ataque Correr": ("copia:Ataque",         10, False),
        },
        "salidas": [
            ("Sprites/Duende_mundo.png",   "Escenas/Combate/enemigo_sprite_frames.tres", 23, "uid://bodclpoot12vw", 32),
            ("Sprites/Duende_combate.png", "Escenas/Combate/duende_combate_frames.tres", 66, None, 48),
        ],
    },
    "arquero": {
        "tiras": {
            "Idle":    ("arquero_idle.png",     6, True,  "mediana"),
            "Correr":  ("arquero_correr.png",  10, True,  "mediana"),
            "Ataque":  ("arquero_disparo.png",  8, False, [0, 1, 5]),   # los del medio tienen el arco levantado
            "Muerte":  ("arquero_muerte.png",   8, False, [0, 1]),
            "Bloqueo": ("arquero_herido.png",   8, False, [0, 2, 3]),   # el arquero no tiene escudo: reacción al golpe
        },
        "provisorias": {
            "Escudo":        ("copia:Idle",           6, True),
            "Escudo Correr": ("copia:Correr",         10, True),
            "Descanso":      ("copia:Idle",           4, True),
            "Salto":         ("copia:Correr:0,2,4,6", 6, False),
            "Ataque Correr": ("copia:Ataque",         10, False),
        },
        "salidas": [
            # Misma estatura que el héroe y el guerrero (23 px mundo / 66 px combate).
            ("Sprites/Arquero_mundo.png",   "Escenas/Combate/arquero_sprite_frames.tres", 23, None, 32),
            ("Sprites/Arquero_combate.png", "Escenas/Combate/arquero_combate_frames.tres", 66, None, 48),
        ],
    },
}

# ------------------------------------------------------------- proyectiles
# Sin pies: cada frame se centra en su celda y se escala por el LARGO.
# nombre: (tira, fps, [(png, tres, largo en px)])
PROYECTILES = {
    "flecha": ("arquero_flecha.png", 12, [
        ("Sprites/Flecha_mundo.png",   "Escenas/Combate/flecha_mundo_frames.tres", 14),
        ("Sprites/Flecha_combate.png", "Escenas/Combate/flecha_combate_frames.tres", 38),
    ]),
}

# ------------------------------------------------------------ fondo magenta
def quitar_magenta(P):
    """P: RGB float. Devuelve RGBA float NO premultiplicado, alfa 0..1."""
    borde = np.concatenate([P[0], P[-1], P[:, 0], P[:, -1]])
    K = np.median(borde, axis=0)
    magenta = np.minimum(P[..., 0], P[..., 2]) - P[..., 1]
    m_fondo = min(K[0], K[2]) - K[1]
    a = np.clip((m_fondo - magenta) / (m_fondo - 40.0), 0, 1)
    rgb = (P - (1 - a)[..., None] * K) / np.maximum(a, 1e-3)[..., None]
    return np.dstack([np.clip(rgb, 0, 255), a])

def separar_frames(R, min_ancho=3):
    col = (R[..., 3] > 0.5).any(0)
    frames, s = [], None
    for i, v in enumerate(list(col) + [False]):
        if v and s is None: s = i
        if not v and s is not None:
            if i - s > min_ancho: frames.append((s, i))
            s = None
    # Pedacitos sueltos (líneas de movimiento, chispas) se pegan al frame más cercano.
    tipico = max(b - a for a, b in frames)       # el frame más ancho (puede haber muchos pedacitos)
    i = 0
    while i < len(frames) and len(frames) > 1:
        a, b = frames[i]
        if b - a < tipico * 0.4:
            izq = a - frames[i - 1][1] if i > 0 else 1 << 30
            der = frames[i + 1][0] - b if i + 1 < len(frames) else 1 << 30
            j = i - 1 if izq <= der else i + 1
            frames[j] = (min(frames[j][0], a), max(frames[j][1], b))
            frames.pop(i)
        else:
            i += 1
    out = []
    for x0, x1 in frames:
        filas = np.nonzero((R[:, x0:x1, 3] > 0.5).any(1))[0]
        y0, y1 = filas[0], filas[-1] + 1
        m = 4
        out.append(R[max(0, y0 - m):y1 + m, max(0, x0 - m):x1 + m].copy())
    return out

def alto(R):
    return int((R[..., 3] > 0.5).any(1).sum())

def ancla_pies(R):
    """x de los pies (mediana de las últimas filas opacas)."""
    a = R[..., 3] > 0.5
    filas = np.nonzero(a.any(1))[0]
    abajo = a[max(0, filas[-1] - int(len(filas) * 0.06)):filas[-1] + 1]
    return float(np.median(np.nonzero(abajo)[1]))

# ------------------------------------------------------- utilidades
def _a_imagen(R):
    premul = R[..., :3] * R[..., 3:4]
    return [Image.fromarray(np.ascontiguousarray(premul[..., i]).astype(np.float32), 'F') for i in range(3)] + \
           [Image.fromarray(np.ascontiguousarray(R[..., 3]).astype(np.float32), 'F')]

def _de_imagen(canales):
    arr = np.dstack([np.array(c) for c in canales])
    a = arr[..., 3]
    rgb = arr[..., :3] / np.maximum(a, 1e-3)[..., None]
    return np.dstack([np.clip(rgb, 0, 255), np.clip(a, 0, 1)])

def caida(base, ancla):
    """Provisoria de Muerte: el personaje cae de espaldas (hacia la derecha,
    porque mira a la izquierda) rotando alrededor del talón de atrás."""
    h, w = base.shape[:2]
    pad = max(h, w)
    lienzo = np.zeros((h + 2 * pad, w + 2 * pad, 4))
    lienzo[pad:pad + h, pad:pad + w] = base
    pivote = (pad + ancla + w * 0.15, pad + h - 1)
    frames = []
    for angulo, oscurecer in [(0, 0), (-20, 0), (-45, 0.05), (-75, 0.15), (-90, 0.25)]:
        R = _de_imagen([c.rotate(angulo, resample=Image.BICUBIC, center=pivote) for c in _a_imagen(lienzo)])
        R[..., :3] *= (1 - oscurecer)
        ys, xs = np.nonzero(R[..., 3] > 0.5)
        frames.append((R[ys.min():ys.max() + 1, xs.min():xs.max() + 1], pivote[0] - xs.min()))
    return frames

# ------------------------------------------------------------- reducción
def reducir(R, escala):
    h, w = R.shape[:2]
    nw, nh = max(1, round(w * escala)), max(1, round(h * escala))
    canales = [c.resize((nw, nh), Image.BOX) for c in _a_imagen(R)]
    out = _de_imagen(canales)
    opaco = out[..., 3] >= 0.5
    p = np.pad(opaco, 1)
    vecinos = p[:-2, 1:-1].astype(int) + p[2:, 1:-1] + p[1:-1, :-2] + p[1:-1, 2:]
    opaco &= vecinos > 0                                # sin píxeles sueltos
    return out[..., :3].astype(np.uint8), opaco

def armar(enemigo):
    cfg = ENEMIGOS[enemigo]
    print(f"== {enemigo}")
    # 1. frames limpios a resolución original, con su escala normalizada
    anims = {}       # nombre -> (lista de (R, ancla_x), fps, loop, factor de escala)
    for nombre, (archivo, fps, loop, ref) in cfg["tiras"].items():
        P = np.array(Image.open(FUENTES / archivo).convert('RGB')).astype(float)
        frames = separar_frames(quitar_magenta(P))
        altos = [alto(R) for R in frames]
        h_ref = float(np.median(altos)) if ref == "mediana" else float(np.mean([altos[i] for i in ref]))
        anims[nombre] = ([(R, ancla_pies(R)) for R in frames], fps, loop, 1.0 / h_ref)
        print(f"{nombre}: {len(frames)} frames, alto de referencia {h_ref:.0f}px")

    for nombre, (gen, fps, loop) in cfg["provisorias"].items():
        partes = gen.split(":")
        origen, _, _, f = anims[partes[1]]
        if partes[0] == "caida":
            sel = caida(*origen[0])
        else:
            sel = origen if len(partes) < 3 else [origen[int(i)] for i in partes[2].split(",")]
        anims[nombre] = (sel, fps, loop, f)

    orden = list(cfg["tiras"]) + list(cfg["provisorias"])
    for png, tres, alto_final, uid, n_colores in cfg["salidas"]:
        reducidos = {}
        for nombre in orden:
            frames, _, _, f = anims[nombre]
            escala = alto_final * f
            reducidos[nombre] = [(reducir(R, escala), ancla * escala) for R, ancla in frames]

        muestras = np.concatenate([rgb[op] for fr in reducidos.values() for (rgb, op), _ in fr])
        pal_img = Image.fromarray(muestras.reshape(1, -1, 3)).quantize(n_colores, method=Image.Quantize.MEDIANCUT)
        paleta = np.array(pal_img.getpalette()[:n_colores * 3]).reshape(-1, 3)

        sprites = {}
        for nombre, fr in reducidos.items():
            lista = []
            for (rgb, op), ancla in fr:
                d = ((rgb[..., None, :].astype(int) - paleta[None, None]) ** 2).sum(-1)
                # los efectos claros (tajo, brillo de ojos) conservan su color original
                claro = rgb.max(-1) > 190
                rgb = np.where(claro[..., None], rgb, paleta[d.argmin(-1)]).astype(np.uint8)
                rgba = np.zeros(rgb.shape[:2] + (4,), np.uint8)
                rgba[op, :3] = rgb[op]; rgba[op, 3] = 255
                ys, xs = np.nonzero(op)
                lista.append((rgba[ys.min():ys.max() + 1, xs.min():xs.max() + 1], ancla - xs.min()))
            sprites[nombre] = lista

        todos = [s for l in sprites.values() for s in l]
        izq = max(a for _, a in todos)
        der = max(r.shape[1] - a for r, a in todos)
        cw = int(2 * np.ceil(max(izq, der))) + 2
        ch = max(r.shape[0] for r, _ in todos) + 2
        ncols = max(len(l) for l in sprites.values())
        hoja = Image.new('RGBA', (cw * ncols, ch * len(orden)), (0, 0, 0, 0))
        regiones = {}
        for fila, nombre in enumerate(orden):
            for col, (rgba, ancla) in enumerate(sprites[nombre]):
                ox = col * cw + round(cw / 2 - ancla)
                oy = fila * ch + ch - 1 - rgba.shape[0]
                hoja.alpha_composite(Image.fromarray(rgba, 'RGBA'), (ox, oy))
                regiones[(nombre, col)] = (col * cw, fila * ch)
        hoja.save(RAIZ / png)
        escribir_tres(RAIZ / tres, png, orden, sprites, anims, regiones, cw, ch, uid)
        print(f"{png}: celda {cw}x{ch} (el offset de los pies lo calcula el juego solo)")

def escribir_tres(ruta, png, orden, sprites, anims, regiones, cw, ch, uid):
    subs, bloques = [], []
    for nombre in orden:
        _, fps, loop, _ = anims[nombre]
        ids = []
        for col in range(len(sprites[nombre])):
            x, y = regiones[(nombre, col)]
            sid = f"Atlas_{nombre.replace(' ', '_')}_{col}"
            subs.append(f'[sub_resource type="AtlasTexture" id="{sid}"]\natlas = ExtResource("1_hoja")\nregion = Rect2({x}, {y}, {cw}, {ch})\n')
            ids.append(sid)
        frames = ", ".join('{\n"duration": 1.0,\n"texture": SubResource("%s")\n}' % i for i in ids)
        bloques.append('{\n"frames": [%s],\n"loop": %s,\n"name": &"%s",\n"speed": %.1f\n}' % (frames, "true" if loop else "false", nombre, fps))
    cab = '[gd_resource type="SpriteFrames" format=3%s]\n\n' % (f' uid="{uid}"' if uid else "")
    cab += f'[ext_resource type="Texture2D" path="res://{png}" id="1_hoja"]\n\n'
    ruta.write_text(cab + "\n".join(subs) + "\n[resource]\nanimations = [" + ", ".join(bloques) + "]\n", encoding="utf-8", newline="\n")

def armar_proyectil(nombre):
    archivo, fps, salidas = PROYECTILES[nombre]
    print(f"== {nombre}")
    P = np.array(Image.open(FUENTES / archivo).convert('RGB')).astype(float)
    frames = separar_frames(quitar_magenta(P))
    largo_ref = float(np.median([(R[..., 3] > 0.5).any(0).sum() for R in frames]))
    print(f"Volar: {len(frames)} frames, largo de referencia {largo_ref:.0f}px")
    for png, tres, largo in salidas:
        escala = largo / largo_ref
        sprites = []
        for R in frames:
            rgb, op = reducir(R, escala)
            rgba = np.zeros(rgb.shape[:2] + (4,), np.uint8)
            rgba[op, :3] = rgb[op]; rgba[op, 3] = 255
            ys, xs = np.nonzero(op)
            sprites.append(rgba[ys.min():ys.max() + 1, xs.min():xs.max() + 1])
        cw = max(r.shape[1] for r in sprites) + 2
        ch = max(r.shape[0] for r in sprites) + 2
        hoja = Image.new('RGBA', (cw * len(sprites), ch), (0, 0, 0, 0))
        regiones = {}
        for col, rgba in enumerate(sprites):
            hoja.alpha_composite(Image.fromarray(rgba, 'RGBA'),
                                 (col * cw + (cw - rgba.shape[1]) // 2, (ch - rgba.shape[0]) // 2))
            regiones[("Volar", col)] = (col * cw, 0)
        hoja.save(RAIZ / png)
        anims = {"Volar": (None, fps, True, None)}
        escribir_tres(RAIZ / tres, png, ["Volar"], {"Volar": sprites}, anims, regiones, cw, ch, None)
        print(f"{png}: celda {cw}x{ch}")

if __name__ == "__main__":
    import sys
    for nombre in (sys.argv[1:] or list(ENEMIGOS) + list(PROYECTILES)):
        if nombre in PROYECTILES:
            armar_proyectil(nombre)
        else:
            armar(nombre)
