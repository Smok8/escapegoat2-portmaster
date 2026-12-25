# Escape Goat 2 — cómo se ha hecho

## Verificación previa (2026-12-25)
- Steam app **255340**, depot Linux **255342** (Windows 255341,
  macOS 255343, Steam Deck 255344), confirmado en SteamDB.
- Motor **FNA/XNA** (tecnologías detectadas en SteamDB), mando completo,
  **solo inglés** (1 idioma: English), 1 GB RAM mín. oficial en la
  ficha de ligeros del 2026-12-23, OpenGL 3.0+ (2.1 con ARB).
- No está en PortMaster oficial: ausente del catálogo local de
  1.606 ports (2026-12-20) y de la lista de ligeros verificada
  el 2026-12-23. Escape Goat 1 tampoco era oficial; es nuestro.

## Técnica v1 (clon de Escape Goat 1 v1.3 probado en RG)
- Ruta: Mono aarch64 de PortMaster (`mono-6.12.0.122-aarch64.squashfs`,
  se descarga solo con red) corriendo el exe .NET de la copia BYOF,
  FNA de la copia, FNA3D/FAudio 26.12 aarch64 (los de Knytt, con
  `__wrap_SDL_*` + `libeg-compat.so` en LD_PRELOAD), theorafile,
  shim SDL2 propio `libeg-sdl2.so` que recorta la ventana al panel
  (`AV2_MAX_WINDOW_W/H` desde DISPLAY), stub `libSDL3.so.0` que imprime
  el error real en el log, stub SteamworksNative propio recompilado
  para EG2 (AppID 255340, idioma english; fuente en `stub/`,
  clang --target=aarch64-linux-gnu -fuse-ld=lld -nostdlib -shared).
  Sin box64 ni Weston: nativo ARM.
- Launcher `EscapeGoat2.sh` adaptado del de EG1: GAMEDIR
  `ports/escapegoat2`, autodetección de exe (EscapeGoat2.exe y
  variantes, luego cualquier *.exe), aviso si faltan datos con el
  comando exacto, dllmaps copiados a FNA.dll.config, `${EXE}.config`
  y Steamworks-CS.dll.config, `steam_appid.txt` 255340,
  FNA3D_FORCE_DRIVER=OpenGL, FNA3D_OPENGL_FORCE_ES3=1,
  FNA_PLATFORM_BACKEND=SDL2, Knulli LIBGL_FB=2 + SDL_VIDEODRIVER=mali.
- Mando: gptk vacío (lección EG1 v1.3, doble entrada en menús),
  gptokeyb solo para Select+Start; intercambio A<->B X<->Y Nintendo
  en SDL_GAMECONTROLLERCONFIG, reversible con conf/no-swap-buttons.
- Cover 640x480 PNG: captura oficial GOG entera con margen sobre
  fondo desenfocado oscuro + logo oficial Double Fine entero arriba;
  screenshot 640x480. En raíz del zip y dentro de escapegoat2/.
  gameinfo.xml apunta a ./escapegoat2/cover.png.
- port.json version 4 (esquema), exp false, runtime Mono declarado,
  reqs vacío. Cero symlinks. COMO-SE-HIZO solo fuera del zip final.

## Sin probar / riesgos
- Primer arranque en RG es la prueba. Riesgos: estructura/nombre
  exacto del depot Linux de su copia, ventana que pida (EG1 pedía
  800x480), versión de FNA de la copia frente a natives 26.12,
  Steamworks distinto, iluminación dinámica pesada a 640x480/1 GB.
- Si cae: pedir log.txt completo de ports/escapegoat2/; el stub SDL3
  debe dejar el mensaje real. No recrear v1.4 de EG1 ni adelantarse
  con v1.1 sin que Smok pruebe y pida.
- ROCKNIX sin probar. Post NO PUBLICAR hasta confirmación en RG.

## v1.1 (2026-12-25, tras prueba RG de Smok)
- Log v1 limpio: datos completos (Content, Squared.Render,
  Illuminant, bin.aarch64+libaarch64 de la copia), ventana
  800x480->640x480 por shim, sin errores FNA/Steam, exit 0.
  Smok: arranca pero faltan cosas graficas. Descarta datos,
  Steamworks y crash; apunta a capas de iluminacion/efectos
  Squared+Illuminant perdidas con FNA3D 26.12 contra FNA viejo
  de la copia, sin error en log.
- Arreglo: ruta nativa aarch64 de la propia copia por defecto
  (natives emparejados con su FNA), shim SDL2 como
  libSDL2-2.0.so.0 delante en LD_LIBRARY_PATH, fallback Mono
  v1 si sale con error, conf/mono fuerza Mono. Config
  ~/.config bind a savedata y volcado config/libaarch64 en log.
- Sin confirmar hasta prueba RG de Smok.

## v1.2 (2026-12-25, tras cuelgue v1.1 en RG)
- Log v1.1: ruta nativa mkbundle murio exit 1 "mscorlib.dll was not
  found /usr/local/lib/mono/4.5" porque el launcher aparta
  System/mscorlib a conf/dll-backup (patron EG1) antes de lanzarla.
  Ademas gptokeyb murio "undefined symbol SDL_getenv": LD_PRELOAD
  libeg-compat lo contaminaba, sin Select+Start para salir del
  fallback Mono, que quedo colgado sin ventana en el log.
- v1.2: Mono por defecto como v1 (arrancaba) pero FNA3D/FAudio de
  la propia copia libaarch64 via staging /tmp symlinks (su SDL3 y
  Steamworks reales fuera), reintento 26.12 si sale con error,
  conf/old-natives fuerza 26.12. gptokeyb con entorno limpio.
  Ruta nativa solo opt-in conf/native, restaurando dlls de sistema
  y MONO_PATH, timeout 120s. Sin confirmar hasta RG.

## v1.3 (2026-12-25, tras no arrancar v1.2 en RG)
- Log v1.2: gptokeyb ya limpio y corriendo, natives de la copia
  elegidos, pero sin SDL_CreateWindow y sin exit: cuelgue antes de
  ventana. Comparacion: v1 shim "1117 simbolos sin resolver" y
  ventana 800x480->640x480; v1.1/v1.2 shim "0 simbolos".
- Causa: v1.1 metio libs/libSDL2-2.0.so.0, copia byte a byte del
  shim libeg-sdl2.so (md5 identico verificado). FNA3D lo carga por
  LD_LIBRARY_PATH como SDL2 real; el shim se reenvia a si mismo.
  El parche v1.1->v1.2 era solo EscapeGoat2.sh (verificado unzip -l:
  1 archivo) y un parche overlay no puede borrar el archivo veneno,
  asi que v1.2 heredo el cuelgue. Error nuestro, reconocido.
- v1.3: launcher borra libs/libSDL2-2.0.so.0 si existe, paquete ya
  sin el. Mono por defecto, natives de la copia con vigilancia:
  si en 40s no hay SDL_CreateWindow en log, mata y cae a 26.12 v1;
  si hay ventana, espera sin limite. Parche v1.2->v1.3 con
  EscapeGoat2.sh + escapegoat2/README.md + escapegoat2/port.json.
  Rollback a v1 = script v1 + borrado del veneno.

## v1.4/v1.5 (2026-12-25, tres intentos en RG)
- Log v1.4: intento1 natives copia+SDL3 real crasheo antes de
  ventana, NullReference en BastilleGame.Dispose/Finalize, exit 255
  (SDL3 real sin driver fbdev en Knulli, error original tapado).
  Intento2 26.12 ES3=0 y intento3 ES3=1: ventana 800x480->640x480,
  menus/musica bien, en juego faltan fondo y cabra, solo luces.
  Settings.json real: HDR:false ya, LightingDetail 50,
  WorldDetail 100, Resolution null Mode 1. O sea HDR no era la
  palanca. Dependencias libaarch64 no salieron en log (readelf
  sin salida en la RG).
- v1.5: parchea Settings.json (backup .v14bak) HDR=false,
  WorldDetail=50, LightingDetail=50; tres intentos 26.12:
  1 ES3=1 detalle baja, 2 +Depth24Stencil8 explicito,
  3 ES3=0+MojoShader glsl120. Timeout 180s cada uno,
  Select+Start pasa al siguiente. Sin confirmar hasta RG.
  Si nada: sospecha MRT/HalfVector4 de Illuminant en Mali-G31
  GLES o mismatch backbuffer 800x480 vs panel 640x480; siguiente
  seria parche dll/FNA o ruta nativa mkbundle bien hecha.

## v1.5 resultado RG (2026-12-25, log-e33e2740.txt)
- Intento1 ES3=1 detalle mundo 50: ventana 800x480->640x480,
  menus/musica bien, in-game sin fondo/cabra, exit 0 limpio.
  Intento2 +Depth24Stencil8: igual visual, exit 137 Select+Start.
  Intento3 ES3=0+glsl120: NO valido como prueba visual, crasheo
  en LoadContent/SpriteBatch, MojoShader glsl120 contra contexto
  GLES 320 es (gl_TexCoord/gl_Color no declaradas), CrashLog
  9:12/9:13/9:15. ES3=0 a secas ya se probo en v1.4 intento2.
- Settings.json volcado: HDR false, World/Lighting 50, Brightness 8,
  Mutators PitchBlack/GoatInvisible false. Descarta HDR, detalle,
  stencil ventana, mutadores, datos, audio, arranque.
- Siguiente via mayor, no otro intento a ciegas: inspeccionar IL
  de EscapeGoat2.exe + Squared.Render.dll + Illuminant.dll +
  FNA.dll (pedidos a Smok, ~1,3 MB, no copia entera) y listado
  Content nombres/tamanos, para ver formatos render target
  (HalfVector4/HdrBlendable/MRT), efectos y texturas DXT.
  Alternativas: shim LD_PRELOAD interceptando FNA3D_CreateTexture2D/
  SetRenderTargets/SetViewport logueando formato/tamano, parche
  dll/FNA, ruta nativa mkbundle con SDL3 fbdev propio.
  Opciones Smok: seguir trabajo mayor, aparcar, CTR siguiente.


## v1.6 (2026-12-25, inspeccion IL de la copia de Smok)
- Smok subio EscapeGoat2.exe + Squared.Render.dll + Illuminant.dll
  + FNA.dll (~1,3 MB) y captura del depot. Solo inspeccion local,
  no redistribuidos ni metidos en zip. FNA.dll asamblea 26.12.0.0,
  igual que natives empaquetados: no era desajuste de versiones.
- IL CreateRenderTarget(bool,bool,tipo): switch tipo->SurfaceFormat
  0=Color, 1=Color, 2=Rgba64 (ldc.i4.s 11), 3=Bgr565, 4=Color;
  depth Depth24Stencil8 si needsDepthStencil. Callers en Create:
  AO tipo3 Bgr565; Background/ForegroundLighting tipo2 Rgba64;
  LightmapScratch HDR tipo2 Rgba64 / sin HDR tipo1 Color;
  BackgroundLayer tipo0 Color; ForegroundLayer/Doodads tipo1 Color;
  Final tipo4 Color. Squared.Render no crea RT (Push/Pop/For),
  Illuminant tampoco: dibuja luces con stencil/scissor sobre los RT
  del exe. Sin MRT ni HalfVector4/HdrBlendable en el juego.
- Causa: Rgba64=RGBA16_UNORM no es color-renderable en GLES3 core
  (requiere EXT_texture_norm16; Mali-G31/Knulli no lo da en fbdev).
  FBO de iluminacion incompleto/negro sin error FNA; al componer
  capa x luz = negro, luces aditivas visibles. Encaja foto, menus
  bien (no usan lighting RT), HDR off no bastaba (lighting RT sigue
  Rgba64 aunque LightmapScratch pase a Color).
- Parche v1.6: launcher, en runtime sobre el exe de la copia de
  Smok, patron unico verificado (switch completo, 1 ocurrencia
  offset 0x694a en su exe) ldc.i4.s 11 -> ldc.i4.0+nop, 2 bytes,
  backup conf/EscapeGoat2.exe.eg2orig y restauracion al salir,
  conf/no-rgba64-patch opt-out. Probado en copia local: cmp 2 bytes.
  Un solo lanzamiento Mono 26.12 ES3=1, Settings HDR=false
  World=100 Lighting=50. Sin confirmar hasta RG de Smok.

## v1.6 resultado RG + v1.7 (2026-12-25, log-7c1b8eb2.txt)
- Log v1.6: ventana 800x480->640x480, exit 0, menus/musica bien,
  in-game igual de negro. Linea clave: "v1.6: patron Rgba64 no
  encontrado en EscapeGoat2.exe, sin parche". O sea el parche
  NUNCA se aplico en la RG y la hipotesis Rgba64 sigue SIN probar;
  no es que no bastara. En host el mismo perl sobre el exe subido
  por Smok da patron unico offset 0x694a y cmp 2 bytes: el
  patron existe. Causa probable: perl ausente/no en PATH en
  Knulli y stderr a /dev/null convertia cualquier fallo en
  "patron no encontrado". Error nuestro de diagnostico.
- v1.7: parcheador aarch64 propio stub/eg2-patch-rgba64.c
  (clang target aarch64 sysroot jammy, GLIBC max 2.34), busca
  patron unico, distingue ya-parcheado/no-encontrado/multiple,
  loguea offset y exit code, launcher con entorno limpio y
  loguea perl/python3 presentes o ausentes. Probado en host
  compilando la misma fuente x86 sobre copia local del exe:
  patron x1 offset 26954, parche en 26981, segunda pasada
  ya-parcheado exit 2, cmp exactamente 2 bytes. Sin archivos
  de Smok en ningun zip. Sin confirmar hasta RG.

## v1.7 resultado RG — FINAL publicable (2026-12-25, log-782545d0.txt)
- Log: perl=ausente (confirma causa v1.6), eg2-patch patron x1 offset
  26954, parche aplicado 0x6965, exit=0, ACTIVO con backup.
  Ventana 800x480->640x480 fullscreen, shim 1117 simbolos.
  Settings en ese log: HDR=false World=100 Lighting=50; Smok
  despues reactivo todo lo desactivado y siguio viendose.
- Fotos Smok: menu completo (titulo, Play/Custom Levels/Settings/
  Credits/Quit, altar con vela) e in-game completo (escenario,
  plataformas, iluminacion y cabra abajo a la izquierda). En el
  menu tambien faltaba algo antes que ahora se ve.
- Cierre: v1.7 final publicable, solo metadatos/docs sobre el zip
  probado (codigo/launcher/binarios identicos), post SE PUEDE
  PUBLICAR, pack git escapegoat2-pack-git.zip. ROCKNIX sin probar.
  Solo ingles. 

## Publicación v1.7 (2026-12-25)

Zip completo `escapegoat2-v1.7.zip` publicado en el canal y en la release de este repo. SHA-256 del zip del canal: `bbcff6a6b7fdfa97aa43547a8d8056ee2961ef4434bcafc82fdae1e984e2347e` · MD5 `1f90ad1428191c7c903a2ffa4bb9770c`. En la copia de la release se sanea el `porter` de `port.json` y las menciones internas a Smok, así que su hash difiere; el contenido del port es el mismo. Confirmado en RG40XX H/Knulli (menú e in-game completos, iluminación dinámica y música); ROCKNIX sin probar. Solo en inglés.
