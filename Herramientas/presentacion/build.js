// Presentación de Re:Hero (equipo STTF). Estética del juego: catacumba oscura, pergamino con borde de cuero,
// títulos rojo/dorado y el rombo dorado del menú principal como motivo.
const pptxgen = require("pptxgenjs");
const path = require("path");
const { applyTheme } = require(process.env.SKILL_DIR + "/scripts/apply_theme.js");

const IMG = path.join(__dirname, "img") + "/";
const OUT = process.argv[2];

const THEME = {
  name: "Re:Hero",
  headFontFace: "Bookman Old Style",
  bodyFontFace: "Calibri",
  colors: {
    dk1: "16111C", lt1: "EBD9B0", dk2: "3B2A1C", lt2: "F7ECD2",
    accent1: "8E1F1C", accent2: "C9A969", accent3: "5E3020", accent4: "5FE3D0", accent5: "8A6620", accent6: "2A1D0C",
    hlink: "C9A969", folHlink: "8A6620",
  },
};

const pres = new pptxgen();
pres.layout = "LAYOUT_16x9"; // 10 x 5.625
pres.title = "Re:Hero — Equipo STTF";
pres.author = "Equipo STTF";
pres.theme = { headFontFace: THEME.headFontFace, bodyFontFace: THEME.bodyFontFace };
const C = pres.SchemeColor;

// ---------- layouts ----------
pres.defineSlideMaster({
  title: "OSCURO_TITULO",
  background: { color: THEME.colors.dk1 },
  objects: [
    { placeholder: { options: { name: "title", type: "title", x: 0.5, y: 0.28, w: 9, h: 0.7, fontFace: THEME.headFontFace, fontSize: 30, bold: true, color: C.accent2, valign: "middle", margin: 0 }, text: "" } },
  ],
});
pres.defineSlideMaster({ title: "OSCURO_VACIO", background: { color: THEME.colors.dk1 }, objects: [] });

// ---------- piezas ----------
function rombo(slide, x, y, s, color) {
  slide.addShape(pres.shapes.DIAMOND, { x, y, w: s, h: s, fill: { color: color || C.accent2 }, line: { color: C.accent6, width: 0.75 }, objectName: "Rombo" });
}
function pergamino(slide, x, y, w, h, nombre) {
  // tapa de cuero + hoja de pergamino, como los menús del juego
  slide.addShape(pres.shapes.RECTANGLE, { x, y, w, h, fill: { color: C.accent3 }, line: { color: C.accent6, width: 1.5 }, objectName: nombre + " tapa",
    shadow: { type: "outer", color: "000000", opacity: 0.45, blur: 6, offset: 3, angle: 90 } });
  slide.addShape(pres.shapes.RECTANGLE, { x: x + 0.07, y: y + 0.07, w: w - 0.14, h: h - 0.14, fill: { color: C.background1 }, line: { color: "B79A6A", width: 1 }, objectName: nombre + " hoja" });
}
function foto(slide, file, x, y, w, h, nombre) {
  slide.addShape(pres.shapes.RECTANGLE, { x: x - 0.05, y: y - 0.05, w: w + 0.1, h: h + 0.1, fill: { color: C.accent6 }, line: { color: C.accent2, width: 1 }, objectName: nombre + " marco" });
  slide.addImage({ path: IMG + file, x, y, w, h, objectName: nombre, sizing: { type: "cover", w, h } });
}
function sprite(slide, file, x, y, h, ratio, nombre) {
  slide.addImage({ path: IMG + file, x, y, w: h * ratio, h, objectName: nombre });
}
const ratios = {}; // ancho/alto de los sprites
const { imageSize } = (() => {
  const fs = require("fs");
  return { imageSize: (f) => { const b = fs.readFileSync(IMG + f); return { w: b.readUInt32BE(16), h: b.readUInt32BE(20) }; } };
})();
function r(f) { if (!ratios[f]) { const s = imageSize(f); ratios[f] = s.w / s.h; } return ratios[f]; }

// ================= 1. Portada =================
pres.addSection({ title: "Presentación" });
{
  const s = pres.addSlide({ masterName: "OSCURO_VACIO", sectionTitle: "Presentación" });
  s.addImage({ path: IMG + "portada_bg.jpg", x: 0, y: 0, w: 10, h: 5.625, sizing: { type: "cover", w: 10, h: 5.625 }, objectName: "Fondo" });
  s.addShape(pres.shapes.RECTANGLE, { x: 0, y: 0, w: 10, h: 5.625, fill: { color: THEME.colors.dk1, transparency: 22 }, line: { type: "none" }, objectName: "Velo" });
  const tw = 6.2, th = tw / r("t_rehero.png");
  s.addImage({ path: IMG + "t_rehero.png", x: (10 - tw) / 2, y: 1.25, w: tw, h: th, objectName: "Título Re:Hero", altText: "Re:Hero" });
  rombo(s, 4.88, 0.82, 0.24);
  s.addText("Un caballero, una necrópolis y los cuerpos de sus enemigos", { x: 0.5, y: 2.85, w: 9, h: 0.45, align: "center", fontSize: 18, italic: true, color: C.background2, isTextBox: true, objectName: "Bajada" });
  s.addText("Plataformero 2D · Combate por turnos · Posesión de cuerpos", { x: 0.5, y: 3.3, w: 9, h: 0.35, align: "center", fontSize: 13, color: C.accent2, isTextBox: true, objectName: "Género" });
  s.addImage({ path: IMG + "logo.png", x: 0.45, y: 4.35, w: 0.95, h: 0.95 * 0.92, objectName: "Logo STTF", sizing: { type: "cover", w: 0.95, h: 0.87 } });
  s.addText([
    { text: "Equipo STTF", options: { bold: true, color: C.background1, breakLine: true } },
    { text: "Sofía Acosta · Thomas Fernandez · Fabrizio Lasas · Tomás Lucero", options: { color: C.background2, breakLine: true } },
    { text: "Desarrollo de Videojuegos · 2026 · Godot 4.7", options: { color: C.accent2 } },
  ], { x: 1.55, y: 4.3, w: 7.5, h: 0.95, fontSize: 12, valign: "middle", margin: 0, isTextBox: true, objectName: "Equipo" });
  s.addNotes("Presentamos Re:Hero, el trabajo final del equipo STTF. Es un plataformero 2D en pixel art con combate por turnos, donde el héroe puede poseer los cuerpos de los enemigos que derrota.");
}

// ================= 2. La historia =================
{
  const s = pres.addSlide({ masterName: "OSCURO_TITULO", sectionTitle: "Presentación" });
  s.addText("La historia", { placeholder: "title" });
  const fotos = ["hist2.jpg", "hist3.jpg", "hist4.jpg", "hist5.jpg", "hist6.jpg"];
  const w = 1.66, h = w * 0.56, gap = 0.17, x0 = (10 - (5 * w + 4 * gap)) / 2;
  fotos.forEach((f, i) => foto(s, f, x0 + i * (w + gap), 1.25, w, h, "Escena " + (i + 1)));
  pergamino(s, 0.5, 2.55, 9, 2.6, "Relato");
  s.addText([
    { text: "Un caballero parte del castillo en busca de gloria. En su primera noche en el bosque, un duende lo embosca y lo mata mientras duerme.", options: { breakLine: true } },
    { text: " ", options: { fontSize: 6, breakLine: true } },
    { text: "Pero su alma no se apaga: renace como leyenda y descubre que puede ", options: {} },
    { text: "quedarse con el cuerpo de quien derrota", options: { bold: true, color: C.accent1 } },
    { text: ". Así empieza su descenso a la Necrópolis.", options: {} },
  ], { x: 0.85, y: 2.8, w: 8.3, h: 2.1, fontSize: 18, color: C.text2, valign: "middle", margin: 0, isTextBox: true, objectName: "Relato texto" });
  s.addNotes("La introducción del juego cuenta esto con cinco ilustraciones y narración: la partida del héroe, la primera noche, la emboscada, su muerte y el nacimiento de la leyenda.");
}

// ================= 3. Cómo se juega =================
{
  const s = pres.addSlide({ masterName: "OSCURO_TITULO", sectionTitle: "Presentación" });
  s.addText("Cómo se juega", { placeholder: "title" });
  const cols = [
    ["pantalla1.png", "Explorá", "Recorré las catacumbas pantalla por pantalla: llaves, cofres, palancas, trampas y esquirlas."],
    ["combate_arana.png", "Peleá", "Al tocar un enemigo empieza un combate por turnos con ritmo: encadená habilidades antes de que se acabe el tiempo."],
    ["poseer.png", "Poseé", "Si ganás, podés quedarte con su cuerpo y seguir con su aspecto y sus habilidades."],
  ];
  const w = 2.83, gap = 0.25, x0 = 0.5;
  cols.forEach(([img, tit, txt], i) => {
    const x = x0 + i * (w + gap);
    pergamino(s, x, 1.2, w, 3.95, tit);
    s.addImage({ path: IMG + img, x: x + 0.16, y: 1.36, w: w - 0.32, h: (w - 0.32) * 0.5625, objectName: tit + " captura", sizing: { type: "cover", w: w - 0.32, h: (w - 0.32) * 0.5625 } });
    rombo(s, x + 0.18, 2.94, 0.2, C.accent1);
    s.addText(tit, { x: x + 0.46, y: 2.86, w: w - 0.6, h: 0.36, fontFace: THEME.headFontFace, fontSize: 18, bold: true, color: C.accent1, margin: 0, valign: "middle", isTextBox: true, objectName: tit + " título" });
    s.addText(txt, { x: x + 0.18, y: 3.3, w: w - 0.36, h: 1.7, fontSize: 14, color: C.text2, valign: "top", margin: 0, isTextBox: true, objectName: tit + " texto" });
  });
  s.addNotes("El bucle del juego son tres verbos: explorar, pelear y poseer. Cada cuerpo tiene su propio kit de habilidades, así que poseer cambia la forma de jugar.");
}

// ================= 4. La Necrópolis en números =================
{
  const s = pres.addSlide({ masterName: "OSCURO_TITULO", sectionTitle: "Presentación" });
  s.addText("La Necrópolis en números", { placeholder: "title" });
  const D = JSON.parse(require("fs").readFileSync(path.join(__dirname, "datos.json"), "utf8"));
  const miles = (n) => (Math.round(n / 100) * 100).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ".");
  const datos = [[String(D.pantallas), "pantallas conectadas"], ["6 + 2", "enemigos y jefes"], [miles(D.lineas), "líneas de código"], [String(D.pruebas), "pruebas automáticas"]];
  const w = 2.07, gap = 0.24;
  datos.forEach(([n, t], i) => {
    const x = 0.5 + i * (w + gap);
    pergamino(s, x, 1.2, w, 1.45, "Dato " + (i + 1));
    s.addText(n, { x, y: 1.3, w, h: 0.75, align: "center", fontFace: THEME.headFontFace, fontSize: 34, bold: true, color: C.accent1, margin: 0, valign: "middle", isTextBox: true, objectName: "Dato número " + (i + 1) });
    s.addText(t, { x, y: 2.05, w, h: 0.45, align: "center", fontSize: 13, color: C.text2, margin: 0, valign: "top", isTextBox: true, objectName: "Dato texto " + (i + 1) });
  });
  // tres capturas de la Necrópolis
  const caps = [["cap_a.png", "Catacumbas"], ["cap_b.png", "Escaleras y trampas"], ["cap_c.png", "Combate por turnos"]];
  const cw = 2.83, ch = cw * 0.5625, cg = 0.255;
  caps.forEach(([f, t], i) => {
    const x = 0.5 + i * (cw + cg);
    foto(s, f, x, 2.95, cw, ch, t);
    s.addText(t, { x, y: 2.95 + ch + 0.1, w: cw, h: 0.3, align: "center", fontSize: 12, italic: true, color: C.accent2, margin: 0, isTextBox: true, objectName: t + " pie" });
  });
  s.addNotes(`Algunos números: ${D.pantallas} pantallas, seis tipos de enemigo más dos jefes (Malakor y el Señor de las Tinieblas), unas ${miles(D.lineas)} líneas de GDScript y ${D.pruebas} pruebas automáticas que corren en cada cambio.`);
}

// ================= 5. El equipo =================
pres.addSection({ title: "El equipo" });
{
  const s = pres.addSlide({ masterName: "OSCURO_TITULO", sectionTitle: "El equipo" });
  s.addText("Cómo nos dividimos", { placeholder: "title" });
  const areas = [
    ["Arte y sonido", "Todo lo que se ve y se escucha", ["Sofía Acosta", "Fabrizio Lasas"], "p_esqueleto.png"],
    ["Programación", "Lógica, estructura y sistemas", ["Thomas Fernandez", "Tomás Lucero"], "p_guerrero.png"],
  ];
  areas.forEach(([tit, sub, gente, img], i) => {
    const x = 0.5 + i * 4.62, w = 4.38;
    pergamino(s, x, 1.2, w, 3.95, tit);
    const sh = 0.9;
    sprite(s, img, x + w - 0.3 - sh * r(img), 1.32, sh, r(img), tit + " sprite");
    s.addText(tit, { x: x + 0.3, y: 1.35, w: 2.9, h: 0.45, fontFace: THEME.headFontFace, fontSize: 22, bold: true, color: C.accent1, margin: 0, valign: "middle", isTextBox: true, objectName: tit + " título" });
    s.addText(sub, { x: x + 0.3, y: 1.8, w: 2.9, h: 0.5, fontSize: 14, italic: true, color: C.text2, margin: 0, valign: "top", isTextBox: true, objectName: tit + " bajada" });
    gente.forEach((nombre, j) => {
      const y = 2.6 + j * 1.2;
      s.addShape(pres.shapes.RECTANGLE, { x: x + 0.3, y, w: w - 0.6, h: 0.95, fill: { color: "E0C996" }, line: { color: "B79A6A", width: 1 }, objectName: nombre + " fila" });
      rombo(s, x + 0.55, y + 0.36, 0.23, C.accent5);
      s.addText(nombre, { x: x + 0.98, y, w: w - 1.4, h: 0.95, fontFace: THEME.headFontFace, fontSize: 20, bold: true, color: C.text2, margin: 0, valign: "middle", isTextBox: true, objectName: nombre });
    });
  });
  s.addNotes("Nos dividimos en dos áreas. Sofía y Fabrizio hicieron todo lo visual y lo sonoro, en partes iguales. Thomas y Tomás hicieron toda la programación, también en partes iguales.");
}

// ================= 6 y 7. Detalle por área =================
function detalle(titulo, personas, notas) {
  const s = pres.addSlide({ masterName: "OSCURO_TITULO", sectionTitle: "El equipo" });
  s.addText(titulo, { placeholder: "title" });
  personas.forEach(([nombre, rol, puntos, img], i) => {
    const x = 0.5 + i * 4.62, w = 4.38;
    pergamino(s, x, 1.2, w, 3.95, nombre);
    const sh = 0.78;
    sprite(s, img, x + w - 0.3 - sh * r(img), 1.33, sh, r(img), nombre + " sprite");
    s.addText(nombre, { x: x + 0.3, y: 1.35, w: 2.9, h: 0.4, fontFace: THEME.headFontFace, fontSize: 20, bold: true, color: C.accent1, margin: 0, valign: "middle", isTextBox: true, objectName: nombre });
    s.addText(rol, { x: x + 0.3, y: 1.75, w: 2.9, h: 0.32, fontSize: 13, italic: true, color: C.accent5, margin: 0, valign: "middle", isTextBox: true, objectName: nombre + " rol" });
    s.addText(puntos.map((p, k) => ({ text: p, options: { bullet: { indent: 14 }, breakLine: k < puntos.length - 1 } })), {
      x: x + 0.3, y: 2.3, w: w - 0.55, h: 2.7, fontSize: 15, color: C.text2, valign: "top", margin: 0, paraSpaceAfter: 9, isTextBox: true, objectName: nombre + " aportes" });
  });
  s.addNotes(notas);
}
detalle("Arte y sonido", [
  ["Sofía Acosta", "Personajes y animación", [
    "El caballero y todas sus animaciones",
    "Enemigos de las catacumbas: duendes, zombi, esqueleto, guerrero y araña",
    "Cada uno en dos versiones: mapa y combate",
    "Malakor y el Señor de las Tinieblas con sus formas corruptas",
    "Slix, el herrero e íconos de habilidades y objetos",
  ], "p_zombi.png"],
  ["Fabrizio Lasas", "Mundo, interfaz y sonido", [
    "Tileset de la Necrópolis, decoración y trampas",
    "Fondos de combate y la sala de Malakor",
    "Introducción: ilustraciones, logo STTF y narración",
    "Interfaz: carteles, menús de pergamino y tipografías",
    "Música de combate y de jefes, y efectos de sonido",
  ], "p_herrero.png"],
], "Sofía se encargó de los personajes y sus animaciones; Fabrizio del mundo, la interfaz y todo el sonido.");
detalle("Programación", [
  ["Thomas Fernandez", "Mapa, combate y jefes", [
    "Esquema de la Necrópolis y sus salas",
    "Combate por turnos con ritmo: ventana, combos, Inspiración y eventos",
    "Habilidades de cada cuerpo y el enemigo que decide solo",
    "Malakor, la escalera infinita y el abismo",
    "Corrupción del alma, estadísticas y equilibrio",
  ], "p_malakor.png"],
  ["Tomás Lucero", "Plataformero y sistemas", [
    "Caballero: movimiento, salto, escudo, curación y escaleras",
    "Enemigos del mapa y posesión de cuerpos",
    "Lámparas, herrero, Slix, inventario y efectos de estado",
    "Menús, pausa, opciones y partidas guardadas",
    "Trampas, introducción, tutorial, pruebas y exportación",
  ], "p_heroe.png"],
], "Thomas armó el mapa, el sistema de combate y los jefes; Tomás el plataformero, la posesión en el mundo y los sistemas de progreso, menús y guardado.");

// ================= 8. ¡Juguemos! =================
pres.addSection({ title: "Cierre" });
{
  const s = pres.addSlide({ masterName: "OSCURO_VACIO", sectionTitle: "Cierre" });
  s.addImage({ path: IMG + "fondo_combate.png", x: 0, y: 0, w: 10, h: 5.625, sizing: { type: "cover", w: 10, h: 5.625 }, objectName: "Fondo" });
  s.addShape(pres.shapes.RECTANGLE, { x: 0, y: 0, w: 10, h: 5.625, fill: { color: THEME.colors.dk1, transparency: 25 }, line: { type: "none" }, objectName: "Velo" });
  const tw = 4.6, th = tw / r("t_juguemos.png");
  s.addImage({ path: IMG + "t_juguemos.png", x: (10 - tw) / 2, y: 0.45, w: tw, h: th, objectName: "Título Juguemos", altText: "¡Juguemos!" });
  // controles para arrancar a jugar
  pergamino(s, 1.0, 2.15, 8.0, 2.35, "Controles");
  const ctr = [[["A", "D"], "Moverse"], [["Espacio"], "Saltar"], [["J"], "Atacar"], [["L"], "Cubrirse"],
               [["K"], "Curarse"], [["I"], "Interactuar"], [["Clic"], "Habilidades en combate"], [["Esc"], "Pausa"]];
  ctr.forEach(([teclas, accion], i) => {
    const col = i % 2, fil = Math.floor(i / 2);
    const x = 1.4 + col * 3.85, y = 2.35 + fil * 0.5;
    let tx = x;
    teclas.forEach((t) => {
      const tw = t.length > 1 ? 0.25 + t.length * 0.09 : 0.38;
      s.addShape(pres.shapes.RECTANGLE, { x: tx, y, w: tw, h: 0.36, fill: { color: C.accent3 }, line: { color: C.accent2, width: 1.25 }, objectName: "Tecla " + t });
      s.addText(t, { x: tx, y, w: tw, h: 0.36, align: "center", valign: "middle", fontSize: 12, bold: true, color: C.background1, margin: 0, isTextBox: true, objectName: "Tecla " + t + " texto" });
      tx += tw + 0.08;
    });
    s.addText(accion, { x: x + 1.15, y, w: 2.5, h: 0.36, valign: "middle", fontSize: 15, color: C.text2, margin: 0, isTextBox: true, objectName: accion });
  });
  rombo(s, 4.89, 4.68, 0.2);
  s.addText("PULSÁ CUALQUIER TECLA", { x: 2.5, y: 4.95, w: 5, h: 0.35, align: "center", fontSize: 14, bold: true, charSpacing: 3, color: C.background1, margin: 0, isTextBox: true, objectName: "Pulsá" });
  s.addNotes("Y ahora, a jugar. Abrimos el juego desde el menú principal.");
}

(async () => {
  await pres.writeFile({ fileName: OUT });
  await applyTheme(OUT, THEME);
  console.log("ok", OUT);
})();
