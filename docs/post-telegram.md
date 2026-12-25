# ✅ SE PUEDE PUBLICAR — Escape Goat 2 v1.7 (2026-12-25)

Captura: captura-escape-goat-2.png (adjuntar al publicar).

---

🐐✨ **Escape Goat 2** ✨🐐

![Escape Goat 2](captura-escape-goat-2.png)

🏰 La cabra vuelve, y esta vez la cárcel es enorme: la **Fortaleza
de Toragos**, más de 100 salas repartidas en diez zonas, cada una
con su propia luz, su ambiente y su mecanismo esperando a que lo
desmontes a cabezazos. 🕯️

🐁 A tu lado, como siempre, el **ratón familiar inmortal**: lo mandas
a interruptores imposibles, lo sacrificas sin remordimientos (vuelve,
tranquilo) y es la llave de los puzles que la cabra sola no puede
resolver. 🎩 Y por el camino, **sombreros** con poderes que cambian
cómo afrontas cada sala: teletransporte, intercambio con el ratón
y más sorpresas que mejor descubrir jugando.

💡 La gran novedad de la secuela es la **iluminación dinámica**: la
luz se mueve, tiñe las capas del escenario y convierte cada sala
en una pequeña escena de teatro. En la RG se ve preciosa, menú e
in-game completos, confirmado en RG40XX H/Knulli. 🎉

✅ Mando completo, probado en RG40XX H/Knulli
✅ Iluminación dinámica completa, fondo y cabra en su sitio
📦 Port BYOF: necesitas tu copia de Steam
⚠️ Solo en inglés (el juego no trae español)

🏷️ **¡Está en oferta en Steam!** Rebajas de invierno hasta el
**4 de enero de 2027**: **-80 %**, de 9,99 € a **1,99 €** en
Steam España. Si aún no lo tienes, es el momento de hacerte con
tu copia para el port. 🐐💸

🛒 Steam:
https://store.steampowered.com/app/255340/Escape_Goat_2/?l=spanish

**📥 Instalación**

1. Pon `escapegoat2-v1.7.zip` en `autoinstall/` y abre PortMaster.
2. En tu PC pulsa Win+R y escribe `steam://open/console`.
3. En la consola de Steam escribe:
   `download_depot 255340 255342`
4. Abre `Steam\steamapps\content\app_255340\depot_255342\`
   y copia **todo el contenido suelto** a
   `ports/escapegoat2/gamedata/` (que queden dentro el `.exe` del
   juego y su carpeta `Content/`).
5. Primer arranque con red: PortMaster descarga el runtime Mono
   si falta.

🎮 **Controles**

- 🕹️ Cruceta / stick izquierdo — moverse
- **A** — saltar / confirmar
- **B** — ratón compañero / volver
- **X** — usar sombrero / objeto
- **R2/RT** — embestida / cabezazo
- **Start** — menú / pausa
- **Select+Start** — salir del juego

Mando nativo, con A/B y X/Y según las etiquetas Nintendo de la RG.
Si prefieres el mapeo sin intercambiar, crea el archivo vacío
`ports/escapegoat2/conf/no-swap-buttons`.

⚠️ **Aviso honesto:** ROCKNIX sin probar todavía. Los logros y el
guardado en la nube de Steam quedan desactivados; la partida se
guarda en la consola. Y recuerda, solo en inglés: hay poco texto
y se juega sin problema, pero que conste.

🔧 **Técnica:** tu copia Linux es FNA/.NET, así que corre nativo
con **Mono aarch64** de PortMaster, el `FNA.dll` de tu copia y
librerías ARM (FNA3D/FAudio/theorafile), más un shim SDL2 propio
que recorta la ventana al panel 640×480. Sin box64 ni Weston:
sin emular CPU. 🐁 El truco de este port: la iluminación pedía
un formato de superficie (Rgba64) que la Mali no sabe dibujar y
las capas salían negras, luces flotando sobre la nada. El port
parchea dos bytes en tu copia al arrancar, lo restaura al salir,
y la fortaleza se enciende entera. 🏰💡

Steam: https://store.steampowered.com/app/255340/Escape_Goat_2/?l=spanish

`escapegoat2-v1.7.zip` SHA-256:
`bbcff6a6b7fdfa97aa43547a8d8056ee2961ef4434bcafc82fdae1e984e2347e`
