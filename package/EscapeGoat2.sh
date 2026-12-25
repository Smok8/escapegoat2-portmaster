#!/bin/bash
# Escape Goat 2 - PortMaster BYOF v1.7 experimental
# FNA/Mono aarch64 como Escape Goat 1 v1.4 (probado RG40XX H/Knulli):
# exe .NET de tu copia Steam (depot Linux 255342), runtime Mono de
# PortMaster, FNA3D/FAudio/theorafile aarch64, stub SteamworksNative
# propio (AppID 255340, english) y stub SDL3 que imprime el error real.
# Shim SDL2 recorta ventana al panel. gptk vacio: mando nativo FNA,
# gptokeyb solo para Select+Start. Botones Nintendo A<->B X<->Y,
# revertible con conf/no-swap-buttons. Solo ingles (sin espanol).
XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
if [ -d "/opt/system/Tools/PortMaster/" ]; then controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then controlfolder="$XDG_DATA_HOME/PortMaster"
else controlfolder="/roms/ports/PortMaster"; fi
source $controlfolder/control.txt
[ -f "$controlfolder/tasksetter" ] && source $controlfolder/tasksetter
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls
GAMEDIR=/$directory/ports/escapegoat2
mkdir -p "$GAMEDIR/conf" "$GAMEDIR/gamedata" "$GAMEDIR/savedata"
# v1.4: v1.1 metio una copia del shim como libs/libSDL2-2.0.so.0.
# FNA3D la cargaba como si fuera el SDL2 real del firmware y el shim
# se reenviaba a si mismo: cuelgue antes de crear ventana (log v1.2,
# shim "0 simbolos sin resolver" y sin SDL_CreateWindow). Un parche
# zip no puede borrar archivos al descomprimir encima, asi que el
# launcher lo borra aqui. Sin ese archivo, FNA3D usa el SDL2 real
# mali del firmware como en v1, que arrancaba.
if [ -f "$GAMEDIR/libs/libSDL2-2.0.so.0" ]; then rm -f "$GAMEDIR/libs/libSDL2-2.0.so.0"; echo "v1.4: borrado libs/libSDL2-2.0.so.0 (shim de v1.1 que colgaba el arranque)"; fi
cd "$GAMEDIR/gamedata"
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1
echo "=== Escape Goat 2 v1.7 BYOF ==="
ls -la "$GAMEDIR/gamedata/libaarch64" "$GAMEDIR/gamedata/lib64" 2>/dev/null | head -40
find "$GAMEDIR/savedata" -maxdepth 3 -type f 2>/dev/null | head -40
echo "CFW_NAME=$CFW_NAME directory=$directory DISPLAY=${DISPLAY_WIDTH}x${DISPLAY_HEIGHT}"
ls -la "$GAMEDIR/gamedata" | head -40
EXE=""
for c in EscapeGoat2.exe Escape_Goat_2.exe "Escape Goat 2.exe" EscapeGoat.exe *.exe; do [ -f "$c" ] && EXE="$c" && break; done
if [ -z "$EXE" ]; then
  echo "FALTAN DATOS: baja el depot Linux con download_depot 255340 255342 y copia TODO su contenido suelto en ports/escapegoat2/gamedata/."
  pm_message "Faltan datos: download_depot 255340 255342 y copia todo a ports/escapegoat2/gamedata/"
  sleep 5; pm_finish; exit 1
fi
echo "EXE=$EXE"
monodir="$HOME/mono"
monofile="$controlfolder/libs/mono-6.12.0.122-aarch64.squashfs"
if [ ! -f "$monofile" ]; then
  if [ ! -f "$controlfolder/harbourmaster" ]; then pm_message "This port requires the latest PortMaster"; sleep 5; exit 1; fi
  $ESUDO $controlfolder/harbourmaster --quiet --no-check runtime_check "mono-6.12.0.122-aarch64.squashfs"
fi
$ESUDO mkdir -p "$monodir"; $ESUDO umount "$monofile" 2>/dev/null || true; $ESUDO mount "$monofile" "$monodir"
for _n in "Escape Goat 2" "EscapeGoat2" "escapegoat2" "Escape Goat" "EscapeGoat"; do bind_directories "$HOME/.local/share/$_n" "$GAMEDIR/savedata" 2>/dev/null || true; bind_directories "$HOME/.config/$_n" "$GAMEDIR/savedata" 2>/dev/null || true; done
mkdir -p "$GAMEDIR/conf/dll-backup"
for f in System*.dll mscorlib.dll Mono.*.dll I18N*.dll; do [ -f "$f" ] && mv -f "$f" "$GAMEDIR/conf/dll-backup/" 2>/dev/null; done
# dllmaps: FNA de tu copia + SDL2 shim + FNA3D/FAudio aarch64
cp -f "$GAMEDIR/dlls/FNA.dll.config" "$GAMEDIR/gamedata/FNA.dll.config" 2>/dev/null || true
cp -f "$GAMEDIR/libs/EscapeGoat2.exe.config" "$GAMEDIR/gamedata/${EXE}.config" 2>/dev/null || true
cp -f "$GAMEDIR/libs/EscapeGoat2.exe.config" "$GAMEDIR/gamedata/Steamworks-CS.dll.config" 2>/dev/null || true
[ -f steam_appid.txt ] || echo "255340" > steam_appid.txt 2>/dev/null || true
export MONO_PATH="$GAMEDIR/dlls"
export LD_LIBRARY_PATH="$GAMEDIR/libs:$monodir/lib:$LD_LIBRARY_PATH"
export LD_PRELOAD="$GAMEDIR/libs/libeg-compat.so${LD_PRELOAD:+:$LD_PRELOAD}"
export PATH="$monodir/bin:$PATH"
export FNA3D_FORCE_DRIVER=OpenGL FNA3D_OPENGL_FORCE_ES3=1 FNA_PLATFORM_BACKEND=SDL2
SDL_GAMECONTROLLERCONFIG="${SDL_GAMECONTROLLERCONFIG:-$sdl_controllerconfig}"
if [ -n "$SDL_GAMECONTROLLERCONFIG" ] && [ ! -f "$GAMEDIR/conf/no-swap-buttons" ]; then
  SDL_GAMECONTROLLERCONFIG=$(printf '%s\n' "$SDL_GAMECONTROLLERCONFIG" | awk -F, 'BEGIN{OFS=","} {a=b=x=y=""; for(i=1;i<=NF;i++){if($i~/^a:/)a=substr($i,3); else if($i~/^b:/)b=substr($i,3); else if($i~/^x:/)x=substr($i,3); else if($i~/^y:/)y=substr($i,3)} if(a!=""&&b!="")for(i=1;i<=NF;i++){if($i~/^a:/)$i="a:"b; else if($i~/^b:/)$i="b:"a} if(x!=""&&y!="")for(i=1;i<=NF;i++){if($i~/^x:/)$i="x:"y; else if($i~/^y:/)$i="y:"x} print}')
  echo "Botones cara intercambiados A<->B X<->Y (Nintendo RG)"
fi
export SDL_GAMECONTROLLERCONFIG
export SteamAppId=255340 SteamGameId=255340
export AV2_MAX_WINDOW_W="${DISPLAY_WIDTH:-640}" AV2_MAX_WINDOW_H="${DISPLAY_HEIGHT:-480}"
if [ "$CFW_NAME" = "knulli" ]; then export LIBGL_FB=2 SDL_VIDEODRIVER=mali; fi
echo "MONO_PATH=$MONO_PATH SDL_VIDEODRIVER=$SDL_VIDEODRIVER MAX=${AV2_MAX_WINDOW_W}x${AV2_MAX_WINDOW_H}"
LD_PRELOAD= LD_LIBRARY_PATH= $GPTOKEYB "mono" -c "$GAMEDIR/escapegoat2.gptk" &
echo "gptokeyb lanzado con entorno limpio (Select+Start salir)"
# v1.2: Mono por defecto (v1 arrancaba) pero con FNA3D/FAudio de la
# propia copia (libaarch64, emparejados con su FNA.dll) en vez de los
# 26.12 de v1, sospechosos de perder capas Squared/Illuminant.
# Staging en /tmp con symlinks solo a esos dos: su libSDL3 y su
# SteamworksNative reales quedan fuera (shim SDL2 + stubs mandan).
# conf/old-natives vuelve a los 26.12; conf/native prueba la ruta
# nativa mkbundle restaurando antes sus dlls de sistema.
STAGE=/tmp/eg2-natives; mkdir -p "$STAGE"
USE_COPY_NATIVES=0
if [ ! -f "$GAMEDIR/conf/old-natives" ] && [ -f "$GAMEDIR/gamedata/libaarch64/libFNA3D.so.0" ]; then
  ln -sf "$GAMEDIR/gamedata/libaarch64/libFNA3D.so.0" "$STAGE/libFNA3D.so.0"
  ln -sf "$GAMEDIR/gamedata/libaarch64/libFAudio.so.0" "$STAGE/libFAudio.so.0"
  USE_COPY_NATIVES=1
fi
echo "Natives FNA3D/FAudio: $([ $USE_COPY_NATIVES = 1 ] && echo 'de tu copia libaarch64' || echo '26.12 empaquetados')"
NATIVE=""
for c in EscapeGoat2.bin.aarch64 *.bin.aarch64; do [ -f "$c" ] && NATIVE="$c" && break; done
RC=1
if [ -n "$NATIVE" ] && [ -f "$GAMEDIR/conf/native" ]; then
  # mkbundle necesita mscorlib/System junto al binario: v1 los aparto
  for f in "$GAMEDIR"/conf/dll-backup/*.dll; do [ -f "$f" ] && cp -f "$f" "$GAMEDIR/gamedata/"; done
  chmod +x "$NATIVE" 2>/dev/null || true
  echo "Ruta nativa opt-in conf/native: $NATIVE"
  pm_platform_helper "$GAMEDIR/gamedata/$NATIVE"
  MONO_PATH="$GAMEDIR/gamedata:$monodir/lib/mono/4.5:$GAMEDIR/dlls" LD_LIBRARY_PATH="$STAGE:$GAMEDIR/libs:$GAMEDIR/gamedata/libaarch64:$LD_LIBRARY_PATH" $TASKSET timeout -k 5 120 "./$NATIVE"
  RC=$?; echo "Ruta nativa exit code: $RC"
  for f in System*.dll mscorlib.dll Mono.*.dll I18N*.dll; do [ -f "$f" ] && mv -f "$f" "$GAMEDIR/conf/dll-backup/" 2>/dev/null; done
fi
if [ "$RC" != "0" ]; then
  echo "Ruta Mono v1.7: natives 26.12 ES3=1 + parche Rgba64->Color"
  pm_platform_helper "$monodir/bin/mono"
  # v1.6, causa encontrada inspeccionando el IL de la copia de
  # Smok (solo local, no redistribuido): CreateRenderTarget tipo 2
  # = SurfaceFormat.Rgba64 (11), y ese tipo lo usan
  # Background/ForegroundLightingRenderTarget y LightmapScratch con
  # HDR. Rgba64 = RGBA16_UNORM, no color-renderable en GLES3 core
  # (Mali-G31 sin EXT_texture_norm16): FBO incompleto/negro sin
  # error, luces visibles pero fondo y cabra negros al componer.
  # FNA.dll de la copia es 26.12, igual que los natives empaquetados:
  # no era desajuste de versiones. Parche de 2 bytes en el exe de TU
  # copia, en runtime y con backup: ldc.i4.s 11 -> ldc.i4.0+nop en
  # ese switch, patron unico verificado en su exe. Se restaura al
  # salir. conf/no-rgba64-patch lo desactiva.
  SETTINGS="$GAMEDIR/savedata/Settings.json"
  if [ -f "$SETTINGS" ]; then
    [ -f "$SETTINGS.v14bak" ] || cp -f "$SETTINGS" "$SETTINGS.v14bak"
    sed -i 's/"HDR":true/"HDR":false/g; s/"WorldDetailPercentage":[0-9]*/"WorldDetailPercentage":100/g; s/"LightingDetailPercentage":[0-9]*/"LightingDetailPercentage":50/g' "$SETTINGS"
    echo "v1.7: Settings.json HDR=false WorldDetail=100 LightingDetail=50"
    grep -o '"GraphicsSettings":{[^}]*}' "$SETTINGS" || true
  fi
  PATCHED=0
  if [ ! -f "$GAMEDIR/conf/no-rgba64-patch" ]; then
    cp -f "$EXE" "$GAMEDIR/conf/EscapeGoat2.exe.eg2orig"
    # v1.7: v1.6 hacia el parche con perl y el log de Smok dijo
    # "patron no encontrado": perl no esta en Knulli (o no en PATH)
    # y el stderr iba a /dev/null, asi que NUNCA se aplico y la
    # hipotesis Rgba64 sigue sin probar en RG. Ahora parcheador
    # aarch64 propio (stub/eg2-patch-rgba64.c), entorno limpio,
    # salida y codigo de salida siempre al log.
    echo "v1.7: perl=$(command -v perl || echo ausente) python3=$(command -v python3 || echo ausente)"
    chmod +x "$GAMEDIR/libs/eg2-patch-rgba64" 2>/dev/null || true
    LD_PRELOAD= LD_LIBRARY_PATH= "$GAMEDIR/libs/eg2-patch-rgba64" "$EXE"
    PRC=$?
    echo "v1.7: eg2-patch-rgba64 exit=$PRC (0=parcheado 2=ya estaba 3=no encontrado 4=multiple 1=error)"
    if [ "$PRC" = "0" ] || [ "$PRC" = "2" ]; then
      PATCHED=1; echo "v1.7: parche Rgba64->Color ACTIVO en $EXE (backup en conf/EscapeGoat2.exe.eg2orig)"
    else
      echo "v1.7: parche NO aplicado (exit=$PRC), restaurando original"
      cp -f "$GAMEDIR/conf/EscapeGoat2.exe.eg2orig" "$EXE"
    fi
  else
    echo "v1.7: conf/no-rgba64-patch presente, sin parche"
  fi
  FNA3D_OPENGL_FORCE_ES3=1 $TASKSET mono "$EXE"; RC=$?
  echo "mono exit $RC"
  if [ "$PATCHED" = "1" ] && [ -f "$GAMEDIR/conf/EscapeGoat2.exe.eg2orig" ]; then
    cp -f "$GAMEDIR/conf/EscapeGoat2.exe.eg2orig" "$EXE"
    echo "v1.7: exe original restaurado desde backup"
  fi
fi
echo "Escape Goat 2 exit code: $RC"
find "$GAMEDIR/savedata" -maxdepth 3 -type f 2>/dev/null | head -40
for f in "$GAMEDIR"/savedata/*.xml "$GAMEDIR"/savedata/*.ini "$GAMEDIR"/savedata/*.txt "$GAMEDIR"/savedata/*.json; do [ -f "$f" ] && echo "--- $f" && head -60 "$f"; done
$ESUDO umount "$monodir" 2>/dev/null || true
pm_finish
