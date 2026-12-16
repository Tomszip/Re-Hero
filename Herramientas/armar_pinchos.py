"""Hoja de los pinchos retráctiles (4 cuadros de 16x16, una baldosa de ancho):
0 guardados (sólo la placa con agujeros), 1 asoman (aviso), 2 a medio salir, 3 afuera.
Mismo estilo que los pinchos del tileset: agujas finas grises con la punta manchada de sangre.
Uso: python Herramientas/armar_pinchos.py  -> Sprites/Plataformero/Pinchos.png"""
from PIL import Image
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
PLACA, PLACA_LUZ, AGUJERO, BORDE = (46, 44, 58), (78, 76, 92), (14, 12, 20), (20, 18, 26)
CLARO, OSCURO, SANGRE = (200, 200, 208), (128, 128, 140), (122, 18, 18)
AGUJAS = [(1, 11), (3, 13), (4, 9), (6, 12), (8, 13), (10, 10), (11, 12), (13, 13), (14, 9)]   # (x, alto)
SALIDA = [0.0, 0.22, 0.6, 1.0]

hoja = Image.new("RGBA", (16 * len(SALIDA), 16), (0, 0, 0, 0))
p = hoja.load()
for f, k in enumerate(SALIDA):
    ox = f * 16
    # agujas (por detrás de la placa): crecen desde la placa hacia arriba
    for i, (x, alto) in enumerate(AGUJAS):
        h = round(alto * k)
        for dy in range(h):
            y = 12 - dy
            p[ox + x, y] = (CLARO if i % 2 == 0 else OSCURO) + (255,)
        if h >= 3:
            p[ox + x, 12 - h + 1] = (SANGRE if i % 3 != 1 else CLARO) + (255,)
    # placa de piedra de 3 px con los agujeros por donde salen
    for x in range(16):
        p[ox + x, 13] = PLACA_LUZ + (255,)
        p[ox + x, 14] = PLACA + (255,)
        p[ox + x, 15] = BORDE + (255,)
    for x, _ in AGUJAS:
        p[ox + x, 13] = AGUJERO + (255,)
hoja.save(RAIZ / "Sprites/Plataformero/Pinchos.png")
print("Sprites/Plataformero/Pinchos.png")
