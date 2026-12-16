# Dibuja la decoración de las catacumbas con la paleta del tileset:
#   Sprites/Plataformero/AntorchaAzul.png  4 cuadros de 16x32 (soporte de hierro + llama azul)
#   Sprites/Plataformero/Sarcofago.png     acostado 32x24 | parado 16x32 (en una hoja de 48x32)
#   Sprites/Plataformero/Telarana.png      hilos colgantes con una arañita, 16x32
#   (las telarañas de rincón ya están en el tileset, celdas (6,17)-(7,17))
# Uso: python Herramientas/armar_decoracion.py
import math
import random
from pathlib import Path
from PIL import Image

RAIZ = Path(__file__).resolve().parent.parent
SALIDA = RAIZ / "Sprites" / "Plataformero"

def c(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)

NEGRO = c("181425")
P_OSC = c("262c46")
P_MED = c("384565")
P_CLA = c("596686")
P_BRI = c("8d9bb8")
HIERRO_O = c("1e2231")
HIERRO = c("293252")
HIERRO_C = c("63606c")
CIAN_O = c("00b5a3")
CIAN = c("0cf7e0")
CIAN_B = c("b8fff6")
AZUL_O = c("16255a")
AZUL = c("2d3a6b")
TELA = c("9491a0")
TELA_O = c("63606c")
HUESO = c("bdbab0")
HUESO_O = c("a5a299")


def px(im, x, y, col):
    if 0 <= x < im.width and 0 <= y < im.height:
        im.putpixel((x, y), col)


def rect(im, x0, y0, x1, y1, col):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            px(im, x, y, col)


# ---------------------------------------------------------------- antorcha
def antorcha():
    hoja = Image.new("RGBA", (64, 32), (0, 0, 0, 0))
    # forma de la llama por cuadro: (alto, inclinación de la punta)
    formas = [(11, 0), (13, 1), (10, -1), (12, 0)]
    for f, (alto, incl) in enumerate(formas):
        im = Image.new("RGBA", (16, 32), (0, 0, 0, 0))
        # placa de pared y brazo
        rect(im, 6, 24, 9, 29, HIERRO_O)
        rect(im, 7, 25, 8, 28, HIERRO)
        px(im, 7, 26, HIERRO_C)
        rect(im, 7, 21, 8, 23, HIERRO_O)
        # cuenco
        rect(im, 4, 18, 11, 18, HIERRO_O)
        rect(im, 4, 19, 11, 20, HIERRO)
        rect(im, 5, 21, 10, 21, HIERRO_O)
        px(im, 5, 19, HIERRO_C); px(im, 6, 19, HIERRO_C)
        # llama: capas de afuera hacia adentro
        base_y = 17
        for capa, (ancho, col) in enumerate([(4, AZUL), (3, CIAN_O), (2, CIAN), (1, CIAN_B)]):
            h = alto - capa * 2
            for i in range(h):
                t = i / max(1, h - 1)
                w = ancho * (1 - t ** 1.6)
                cx = 7.5 + incl * t * t * 1.5
                y = base_y - i
                for x in range(16):
                    if abs(x - cx) <= w:
                        px(im, x, y, col)
        # chispas
        random.seed(f)
        for _ in range(2):
            px(im, random.randint(5, 10), random.randint(2, base_y - alto), CIAN)
        hoja.paste(im, (f * 16, 0), im)
    hoja.save(SALIDA / "AntorchaAzul.png")


# ---------------------------------------------------------------- sarcófagos
def sarcofago_acostado(im, ox, oy):
    # 32x24, apoyado en el borde de abajo
    # cuerpo
    rect(im, ox + 2, oy + 12, ox + 29, oy + 23, NEGRO)
    rect(im, ox + 3, oy + 13, ox + 28, oy + 22, P_MED)
    rect(im, ox + 3, oy + 20, ox + 28, oy + 22, P_OSC)
    # zócalo
    rect(im, ox + 1, oy + 22, ox + 30, oy + 23, NEGRO)
    rect(im, ox + 2, oy + 22, ox + 29, oy + 22, P_OSC)
    # paneles tallados
    for x0 in (5, 13, 21):
        rect(im, ox + x0, oy + 15, ox + x0 + 5, oy + 19, P_OSC)
        rect(im, ox + x0, oy + 15, ox + x0 + 5, oy + 15, NEGRO)
        rect(im, ox + x0 + 1, oy + 19, ox + x0 + 5, oy + 19, P_CLA)
    # calavera tallada en el panel del medio
    rect(im, ox + 14, oy + 16, ox + 17, oy + 17, HUESO_O)
    px(im, ox + 15, oy + 18, HUESO_O); px(im, ox + 16, oy + 18, HUESO_O)
    px(im, ox + 14, oy + 16, NEGRO); px(im, ox + 17, oy + 16, NEGRO)
    # tapa
    rect(im, ox + 0, oy + 8, ox + 31, oy + 12, NEGRO)
    rect(im, ox + 1, oy + 9, ox + 30, oy + 11, P_CLA)
    rect(im, ox + 1, oy + 9, ox + 30, oy + 9, P_BRI)
    rect(im, ox + 4, oy + 6, ox + 27, oy + 8, NEGRO)
    rect(im, ox + 5, oy + 7, ox + 26, oy + 8, P_MED)
    rect(im, ox + 5, oy + 7, ox + 26, oy + 7, P_CLA)
    # grietas y musgo de polvo
    for x, y in [(9, 14), (10, 15), (10, 16), (24, 13), (25, 14)]:
        px(im, ox + x, oy + y, NEGRO)
    for x, y in [(3, 9), (4, 9), (28, 10)]:
        px(im, ox + x, oy + y, P_MED)


def sarcofago_parado(im, ox, oy):
    # 16x32, apoyado en el borde de abajo, forma de ataúd con figura tallada
    perfil = {}  # fila -> (x0, x1)
    for y in range(32):
        if y < 3:
            a = 3 + y
            perfil[y] = (8 - a // 1 + 2, 7 + a // 1 - 2)
        elif y < 9:
            perfil[y] = (2, 13)
        else:
            t = (y - 9) / 22
            m = int(round(t * 2.5))
            perfil[y] = (2 + m, 13 - m)
    for y, (x0, x1) in perfil.items():
        rect(im, ox + x0, oy + y, ox + x1, oy + y, NEGRO)
        if 0 < y < 31:
            rect(im, ox + x0 + 1, oy + y, ox + x1 - 1, oy + y, P_MED)
            px(im, ox + x0 + 1, oy + y, P_CLA)
            px(im, ox + x1 - 1, oy + y, P_OSC)
    # figura: cabeza, brazos cruzados
    rect(im, ox + 6, oy + 3, ox + 9, oy + 7, P_CLA)
    px(im, ox + 6, oy + 5, NEGRO); px(im, ox + 9, oy + 5, NEGRO)
    rect(im, ox + 7, oy + 8, ox + 8, oy + 9, P_OSC)
    for y in range(11, 15):
        px(im, ox + 4 + (y - 11), oy + y, P_BRI)
        px(im, ox + 11 - (y - 11), oy + y, P_BRI)
    rect(im, ox + 7, oy + 15, ox + 8, oy + 27, P_OSC)
    rect(im, ox + 5, oy + 28, ox + 10, oy + 29, P_OSC)
    # grietas
    for x, y in [(11, 19), (10, 20), (10, 21), (4, 24), (5, 25)]:
        px(im, ox + x, oy + y, NEGRO)


def sarcofagos():
    hoja = Image.new("RGBA", (48, 32), (0, 0, 0, 0))
    sarcofago_acostado(hoja, 0, 8)
    sarcofago_parado(hoja, 32, 0)
    hoja.save(SALIDA / "Sarcofago.png")


# ---------------------------------------------------------------- telarañas
def linea(im, x0, y0, x1, y1, col):
    n = int(max(abs(x1 - x0), abs(y1 - y0))) + 1
    for i in range(n):
        t = i / max(1, n - 1)
        px(im, int(round(x0 + (x1 - x0) * t)), int(round(y0 + (y1 - y0) * t)), col)


def telarana_colgante(im, ox, oy):
    # hilos que cuelgan del techo con una telita enredada y una arañita
    linea(im, ox + 4, oy, ox + 4, oy + 18, TELA_O)
    linea(im, ox + 9, oy, ox + 10, oy + 26, TELA)
    linea(im, ox + 13, oy, ox + 12, oy + 12, TELA_O)
    linea(im, ox + 4, oy + 6, ox + 9, oy + 9, TELA)
    linea(im, ox + 9, oy + 9, ox + 13, oy + 6, TELA)
    linea(im, ox + 4, oy + 12, ox + 10, oy + 15, TELA_O)
    linea(im, ox + 10, oy + 15, ox + 12, oy + 11, TELA_O)
    # arañita
    CUERPO = c("5b2c34")
    rect(im, ox + 9, oy + 27, ox + 11, oy + 29, CUERPO)
    px(im, ox + 10, oy + 27, c("96583d"))
    px(im, ox + 10, oy + 30, CUERPO)
    for x, y in [(8, 26), (12, 26), (7, 28), (13, 28), (8, 30), (12, 30)]:
        px(im, ox + x, oy + y, P_CLA)
    px(im, ox + 9, oy + 28, CIAN); px(im, ox + 11, oy + 28, CIAN)


def telaranas():
    hoja = Image.new("RGBA", (16, 32), (0, 0, 0, 0))
    telarana_colgante(hoja, 0, 0)
    hoja.save(SALIDA / "Telarana.png")


if __name__ == "__main__":
    antorcha()
    sarcofagos()
    telaranas()
    print("listo")
