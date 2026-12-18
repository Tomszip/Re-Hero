# Vista previa aproximada de un .pptx (sin PowerPoint ni LibreOffice): rectángulos, rombos,
# imágenes (con recorte srcRect) y texto con ajuste de línea. Sirve para revisar desbordes.
import sys, io
from pptx import Presentation
from pptx.util import Emu
from pptx.enum.shapes import MSO_SHAPE_TYPE
from PIL import Image, ImageDraw, ImageFont

ESC = 128  # px por pulgada
TEMA = {"dk1": "16111C", "lt1": "EBD9B0", "dk2": "3B2A1C", "lt2": "F7ECD2", "accent1": "8E1F1C", "accent2": "C9A969",
        "accent3": "5E3020", "accent4": "5FE3D0", "accent5": "8A6620", "accent6": "2A1D0C", "tx1": "16111C", "tx2": "3B2A1C",
        "bg1": "EBD9B0", "bg2": "F7ECD2"}
NS = {"a": "http://schemas.openxmlformats.org/drawingml/2006/main"}

def px(v): return int(Emu(v).inches * ESC)

def color_de(el):
    if el is None: return None
    s = el.find(".//a:srgbClr", NS)
    if s is not None: return "#" + s.get("val")
    s = el.find(".//a:schemeClr", NS)
    if s is not None: return "#" + TEMA.get(s.get("val"), "FF00FF")
    return None

def fuente(nombre, tam, negrita, italica):
    base = "C:/Windows/Fonts/"
    if nombre and "Bookman" in nombre:
        f = "georgiab.ttf" if negrita else "georgia.ttf"   # Bookman no está instalada: Georgia se le parece en ancho
    else:
        f = {(0, 0): "calibri.ttf", (1, 0): "calibrib.ttf", (0, 1): "calibrii.ttf", (1, 1): "calibriz.ttf"}[(int(negrita), int(italica))]
    return ImageFont.truetype(base + f, max(6, int(tam * ESC / 72)))

def dibujar(prs, idx, salida):
    s = prs.slides[idx]
    W, H = px(prs.slide_width), px(prs.slide_height)
    im = Image.new("RGB", (W, H), "#16111C")
    d = ImageDraw.Draw(im)
    avisos = []
    for sh in s.shapes:
        x, y, w, h = px(sh.left or 0), px(sh.top or 0), px(sh.width or 0), px(sh.height or 0)
        if sh.shape_type == MSO_SHAPE_TYPE.PICTURE:
            img = Image.open(io.BytesIO(sh.image.blob)).convert("RGBA")
            sr = sh._element.find(".//a:srcRect", NS)
            if sr is not None:
                l, t, r, b = [int(sr.get(k, 0)) / 100000 for k in ("l", "t", "r", "b")]
                img = img.crop((int(img.width * l), int(img.height * t), int(img.width * (1 - r)), int(img.height * (1 - b))))
            img = img.resize((max(1, w), max(1, h)), Image.NEAREST)
            im.paste(img, (x, y), img)
            continue
        sp = sh._element.find(".//{http://schemas.openxmlformats.org/presentationml/2006/main}spPr")
        if sp is not None:
            fill = sp.find("a:solidFill", NS)
            col = color_de(fill)
            alpha = fill.find(".//a:alpha", NS) if fill is not None else None
            ln = sp.find("a:ln", NS)
            lcol = color_de(ln.find("a:solidFill", NS)) if ln is not None else None
            geom = sp.find("a:prstGeom", NS)
            g = geom.get("prst") if geom is not None else "rect"
            if col:
                if alpha is not None:
                    capa = Image.new("RGBA", (W, H), (0, 0, 0, 0))
                    cd = ImageDraw.Draw(capa)
                    a = int(int(alpha.get("val")) / 100000 * 255)
                    rgb = tuple(int(col[i:i + 2], 16) for i in (1, 3, 5))
                    cd.rectangle([x, y, x + w, y + h], fill=rgb + (a,))
                    im.paste(Image.alpha_composite(im.convert("RGBA"), capa).convert("RGB"))
                    d = ImageDraw.Draw(im)
                elif g == "diamond":
                    d.polygon([(x + w / 2, y), (x + w, y + h / 2), (x + w / 2, y + h), (x, y + h / 2)], fill=col, outline=lcol)
                else:
                    d.rectangle([x, y, x + w, y + h], fill=col, outline=lcol)
        if sh.has_text_frame and sh.text_frame.text.strip():
            tf = sh.text_frame
            bp = sh._element.find(".//a:bodyPr", NS)
            mar = 0 if (bp is not None and bp.get("lIns") == "0") else int(0.1 * ESC)
            anchor = bp.get("anchor") if bp is not None else "t"
            lineas = []
            for p in tf.paragraphs:
                algn = p._p.find("a:pPr", NS)
                alin = algn.get("algn") if algn is not None else None
                bullet = algn is not None and algn.find("a:buChar", NS) is not None or (algn is not None and algn.find("a:buAutoNum", NS) is not None)
                piezas = []
                for r in p.runs:
                    rp = r._r.find("a:rPr", NS)
                    tam = int(rp.get("sz")) / 100 if rp is not None and rp.get("sz") else 18
                    neg = rp is not None and rp.get("b") == "1"
                    ita = rp is not None and rp.get("i") == "1"
                    lat = rp.find("a:latin", NS) if rp is not None else None
                    fn = lat.get("typeface") if lat is not None else None
                    col = color_de(rp.find("a:solidFill", NS)) if rp is not None else None
                    piezas.append((r.text, fuente(fn, tam, neg, ita), col or "#000000", tam))
                # ajuste de línea palabra por palabra
                ancho = w - 2 * mar - (int(0.2 * ESC) if bullet else 0)
                fila, ax, alto_f = [], 0, 0
                filas = []
                for texto, f, col, tam in piezas:
                    for i, pal in enumerate(texto.split(" ")):
                        t = (pal + " ")
                        tw = d.textlength(t, font=f)
                        if ax + tw > ancho + d.textlength(" ", font=f) and fila:
                            filas.append((fila, alto_f)); fila, ax, alto_f = [], 0, 0
                        fila.append((t, f, col)); ax += tw; alto_f = max(alto_f, tam * 1.2 * ESC / 72)
                if fila: filas.append((fila, alto_f))
                for k, fl in enumerate(filas):
                    lineas.append((fl, alin, bullet and k == 0, bullet))
            total = sum(fl[0][1] for fl in lineas)
            if total > h + 2:
                avisos.append(f"DESBORDE '{sh.name}': {total:.0f}px > {h}px  «{tf.text[:40]}»")
            cy = y + (h - total) / 2 if anchor == "ctr" else (y + h - total if anchor == "b" else y)
            for (fl, alto_f), alin, punto, bullet in lineas:
                largo = sum(d.textlength(t, font=f) for t, f, c in fl)
                ix = x + mar + (int(0.2 * ESC) if bullet else 0)
                if alin == "ctr": ix = x + (w - largo) / 2
                elif alin == "r": ix = x + w - mar - largo
                if punto: d.text((x + mar, cy), "•", font=fl[0][1], fill=fl[0][2])
                for t, f, c in fl:
                    d.text((ix, cy), t, font=f, fill=c); ix += d.textlength(t, font=f)
                cy += alto_f
        if x + w > W + 1 or y + h > H + 1:
            avisos.append(f"FUERA '{sh.name}'")
    im.save(salida)
    return avisos

prs = Presentation(sys.argv[1])
for i in range(len(prs.slides)):
    for a in dibujar(prs, i, f"{sys.argv[2]}-{i + 1}.png"):
        print(f"diapo {i + 1}: {a}")
print("listo", len(prs.slides))
