# 🐐✨ Escape Goat 2 para PortMaster

![Portada de Escape Goat 2](screenshots/cover.png)

La cabra vuelve, y esta vez la cárcel es enorme: la **Fortaleza de Toragos**, más de 100 salas repartidas en diez zonas, cada una con su propia luz, su ambiente y su mecanismo esperando a que lo desmontes a cabezazos. A tu lado, el **ratón familiar inmortal** para interruptores imposibles, y **sombreros** con poderes que cambian cómo afrontas cada sala. La gran novedad de la secuela es la **iluminación dinámica**: la luz se mueve, tiñe las capas del escenario y convierte cada sala en una pequeña escena de teatro.

Port no oficial **v1.7 BYOF** para consolas con PortMaster (Knulli / ROCKNIX): **el zip no trae el juego**, necesitas tu copia de Steam. Solo en inglés, como el original.

## 🖼️ Capturas en partida

|  |  |  |
| :---: | :---: | :---: |
| <a href="screenshots/screenshot-1.png"><img src="screenshots/screenshot-1.png" width="260" alt="Sala morada con antorchas, ratón y cabra"></a><br>La fortaleza por dentro | <a href="screenshots/screenshot-2.png"><img src="screenshots/screenshot-2.png" width="260" alt="Sala oscura con mecanismos e iluminación"></a><br>Mecanismos e iluminación | <a href="screenshots/screenshot-3.png"><img src="screenshots/screenshot-3.png" width="260" alt="Biblioteca con enemigos, fuego y barreras eléctricas"></a><br>Biblioteca en llamas |

Capturas del juego original vía la ficha de Steam de Escape Goat 2; la portada de arriba es el artwork del paquete y la captura del paquete va en `screenshots/screenshot-paquete.png`. No son capturas del port en consola.

## ✨ Qué trae

- 🏰 **Más de 100 salas** en diez zonas, con paredes destructibles y móviles
- 💡 **Iluminación dinámica completa** en la RG: fondo, capas y cabra en su sitio
- 🎮 **Mando completo**, probado en RG40XX H/Knulli, con A/B y X/Y según las etiquetas Nintendo de la RG
- ✅ **BYOF:** aporta tu copia de Steam (app 255340, depot Linux 255342); sin datos del juego en el zip ni en este repo
- ⚠️ **Solo en inglés**: el juego no trae español; hay poco texto y se juega sin problema
- 🔧 Técnica: tu copia Linux es FNA/.NET, así que corre nativo con **Mono aarch64** de PortMaster, el `FNA.dll` de tu copia y librerías ARM (FNA3D/FAudio/theorafile), más un shim SDL2 propio que recorta la ventana al panel 640×480. Sin box64 ni Weston: sin emular CPU

## 📥 Instalación

1. Descarga `escapegoat2-v1.7.zip` de la [release v1.7](https://github.com/Smok8/escapegoat2-portmaster/releases/tag/v1.7), cópialo a `ports/autoinstall` de la SD, abre PortMaster y se instala solo.
2. En tu PC pulsa Win+R y escribe `steam://open/console`.
3. En la consola de Steam escribe `download_depot 255340 255342`.
4. Abre `Steam\\steamapps\\content\\app_255340\\depot_255342\\` y copia **todo el contenido suelto** a `ports/escapegoat2/gamedata/` (que queden dentro el `.exe` del juego y su carpeta `Content/`).
5. Primer arranque con red: PortMaster descarga el runtime Mono si falta.

## 🎮 Controles

- **Cruceta / stick izquierdo:** moverse
- **A:** saltar / confirmar
- **B:** ratón compañero / volver
- **X:** usar sombrero / objeto
- **R2/RT:** embestida / cabezazo
- **Start:** menú / pausa
- **Select + Start:** salir del juego

Mando nativo, con A/B y X/Y según las etiquetas Nintendo de la RG. Si prefieres el mapeo sin intercambiar, crea el archivo vacío `ports/escapegoat2/conf/no-swap-buttons`.

## 📚 Cómo se ha hecho

- [COMO-SE-HIZO.md](COMO-SE-HIZO.md) — Mono/FNA nativo, el truco de la iluminación (parche Rgba64→Color de 2 bytes en runtime sobre tu copia, con backup y restauración), stubs SDL3 y SteamworksNative, y pruebas v1→v1.7
- [BUILD.md](BUILD.md) — resumen de build y empaquetado
- [ESTADO.md](ESTADO.md) — estado, hashes y qué queda sin probar
- [README-port.md](README-port.md) — readme del paquete tal cual va en el zip
- [docs/post-telegram.md](docs/post-telegram.md) — post del canal
- `parches-codigo/` y `stub/` — fuentes del parcheador Rgba64 y de los stubs propios
- `package/` — lanzador y metadatos, sin binarios ni datos del juego

## ⚠️ Limitaciones honestas

- ROCKNIX sin probar todavía; confirmado solo en RG40XX H/Knulli.
- Solo en inglés: el juego no trae español.
- Los logros y el guardado en la nube de Steam quedan desactivados; la partida se guarda en la consola.
- Sin los datos BYOF no arranca, y el log dice qué falta.
- Si falla, pasa `ports/escapegoat2/log.txt` completo, con consola y firmware.

## 📄 Licencias

Juego y assets de MagicalTimeBean: nunca en el zip ni en este repo, BYOF con tu copia de Steam. Librerías FNA/FNA3D/FAudio/theorafile y Mono con sus licencias en `package/escapegoat2/licences/`. Port no oficial, sin afiliación con MagicalTimeBean ni Double Fine.

Steam: https://store.steampowered.com/app/255340/Escape_Goat_2/?l=spanish

SHA-256 de `escapegoat2-v1.7.zip` (release): `4ca7e6ba564ec040cc7b94f59f0bd62adc7f4b0443746fac08ee62cb63269151`
