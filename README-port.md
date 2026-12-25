# Escape Goat 2 — PortMaster BYOF v1.7 final

Puzle-plataformas de MagicalTimeBean (2014): más de 100 salas en la
Fortaleza de Toragos, diez zonas, iluminación dinámica y tu ratón
familiar inmortal para llegar a interruptores y distraer enemigos.
**Solo en inglés**: el juego no trae español. Mando completo.

Confirmado en RG40XX H/Knulli el 2026-12-25: menú e in-game se ven,
música bien. ROCKNIX sin probar.

## Instalación (BYOF: necesitas tu copia)

1. Pon `escapegoat2-v1.7.zip` en la carpeta `autoinstall` de PortMaster
   y deja que se instale.
2. En tu PC, abre la consola de Steam (Win+R → `steam://open/console`)
   y ejecuta exactamente:

       download_depot 255340 255342

   Es el depot **Linux** de Escape Goat 2 (app 255340). Necesitas tener
   el juego comprado en tu cuenta.
3. Copia **todo el contenido suelto** de la carpeta que descarga Steam
   dentro de `ports/escapegoat2/gamedata/` en la SD, sin carpeta extra:
   ahí deben quedar el `.exe` del juego y sus datos, directamente.
4. Primer arranque con red: PortMaster descarga solo el runtime Mono
   si aún no lo tienes.

## Controles

Mando nativo del juego, botones según etiquetas Nintendo de la RG:

- Cruceta / stick izquierdo: moverse
- **A**: saltar / confirmar
- **B**: ratón compañero / volver
- **X**: usar sombrero/objeto cuando lo tengas
- **R2/RT**: embestida/cabezazo
- **Start**: menú/pausa
- **Select+Start**: salir al menú de PortMaster

Si prefieres el layout sin intercambiar A↔B y X↔Y, crea un archivo
vacío `ports/escapegoat2/conf/no-swap-buttons`.

## Técnica, en corto

Mono/FNA aarch64 nativo como Escape Goat 1, sin emulación ni Weston.
La iluminación del juego pedía render targets Rgba64, que la Mali
no puede dibujar en GLES y salían negros; el launcher parchea 2 bytes
del exe de **tu** copia en runtime (Rgba64→Color, con copia de
seguridad y restauración al salir; `conf/no-rgba64-patch` lo desactiva).

Si algo falla, pasa el `log.txt` completo de `ports/escapegoat2/`
diciendo consola y firmware.
