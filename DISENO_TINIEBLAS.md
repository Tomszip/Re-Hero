# Señor de las Tinieblas — diseño cerrado con Thomas (2026-12-18)

Jefe final, hecho de oscuridad pura. Toma las formas de los cuerpos que **el jugador poseyó alguna vez**
(`EstadoJuego.cuerpos_poseidos`). Código: `Escenas/Combate/Tinieblas/jefe_tinieblas.gd` (kit `"tinieblas"`).
Los números están como constantes arriba del script.

## Escala con la corrupción

N = `EstadoJuego.corrupcion()`, la cantidad de tipos de cuerpo distintos que poseyó (0 a 4 en la Necrópolis).

- Vida: 900 + 150·N (900 a 1500).
- Daño base: 15 + N (15 a 19).
- Formas: el **Caballero corrupto** siempre, más una por cada cuerpo poseído (zombi, esqueleto, guerrero, araña).

## Formas y pasivas

Cada forma usa el kit del cuerpo (`kits_combate.gd`) y su pasiva **solo mientras está en esa forma**
(guerrero: coraza e inmunidades; esqueleto: inmune a veneno y sangrado). Una pasiva a la vez, también en frenesí.
Los enfriamientos de cada forma siguen corriendo aunque esté en otra.

Las curas por porcentaje de los kits le rinden la cuarta parte (el Mordisco cura 3,75% en vez de 15%), porque
se pensaron para cuerpos de ~100 de vida.

## Puntos por turno

4 en la primera fase y 6 en frenesí. Encadena acciones hasta gastarlos (los que sobran no se guardan).

- 3 puntos: lo que aturde (Barrido de Escudo, Embestida, Escudazo) y el rombo de su forma.
- 2 puntos: lo que hace algo más que pegar (Estocada, Zarpazo, Mordisco, Telaraña, Espadas Cruzadas, mejoras,
  guardias y curaciones).
- 1 punto: lo que solo pega (básico, Golpe Ráfaga, Doble Tajo, Colmillos).

## Enfriamientos

Los del kit +10 s (normales), +12 s (defensivas: guardia, esquiva, curación, Muro de Hierro, Espadas Cruzadas)
y +16 s (aturden). Después de aturdirte tiene que pasar un turno suyo completo antes de otro aturdimiento.

## Cambio de forma

- Primera fase: elige forma solo al **empezar** su turno (puede quedarse con la que tenía) y la mantiene todo el turno.
- Frenesí: también puede cambiar entre acciones si le quedan puntos. Cambiar no gasta puntos pero necesita al
  menos 1. Se transforma y actúa más rápido (animaciones x1,3, pausas a la mitad).

## Rombo de cada forma (3 puntos, como mucho uno cada 2 turnos suyos)

Si no elegís a tiempo, pasa lo de "Si fallás".

| Forma | Evento | Opciones | Si fallás |
|---|---|---|---|
| Caballero | Se arrodilla a rezar | Interrumpir (le pegás un básico) · Recuperarte (te curás 15%) · Preparar ataque (próximo golpe crítico) | Se cura 20% |
| Guerrero | Levanta el Muro de Hierro | Romper la guardia (sin muro y Vulnerable) · Rodearlo (tu próximo golpe ignora el muro) | Muro 3 turnos |
| Zombi | Se lanza a morderte | Esquivar · Empujarlo (Débil 2 turnos) | Mordisco que lo cura el doble y te hace sangrar |
| Esqueleto | Cruza las espadas | Fintar (pierde el contraataque y queda Expuesto) · Esperar (se le pasa el Frenesí) | Contraataques críticos |
| Araña | Te escupe la telaraña | Cortarla · Saltar (esquivás y tu próximo golpe es crítico) | Veneno 5, Vulnerable y Anclado |

## Reclamo del Alma y finales

A la mitad de su vida termina la primera fase (no baja de ahí hasta que te juzga) y sale una sola vez:
"EL SEÑOR DE LAS TINIEBLAS SE ALZA, EL ABISMO SE CIERNE SOBRE TI".

- 0 cuerpos: "Imponerte" → frenesí → si lo vencés, **final bueno**.
- 4 o más cuerpos: "Devorarlo" → frenesí → si lo vencés, **final malo**.
- 1 a 3 cuerpos: el combate termina. "El señor no te considera digno de retarlo":
  - Volver y poseer más: volvés a la última lámpara y la pelea empieza de cero la próxima vez.
  - Tomar la corona de Malakor: final **Falso Héroe**.

Los finales se muestran en `Escenas/Menus/PantallaFinal.tscn` (textos provisorios en `pantalla_final.gd`).

## En el mapa

En el fondo de la sala 13, donde todo se vuelve oscuro, hay un espejo suspendido en el vacío. Con I se rompe,
sale la sombra del Señor y toma la forma del caballero corrupto, y empieza el combate. El fondo del combate es
oscuridad morada (`Sprites/Combate/TinieblasBG.png`).

## Probarlo

Trucos (F10): "Señor de las Tinieblas: cuerpos poseídos" 0 / 2 / 4 elige el camino, y "Pelear" contra
"Señor de las Tinieblas" arranca el combate sin ir hasta la sala 13.
