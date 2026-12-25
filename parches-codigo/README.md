# Parches y codigo propio — Escape Goat 2

No hay parche upstream: juego comercial cerrado. El codigo nuestro es:

- `eg2-patch-rgba64.c`: parcheador aarch64 que en runtime cambia
  2 bytes del exe de la copia del usuario (SurfaceFormat.Rgba64 ->
  Color en el switch de CreateRenderTarget), patron unico verificado
  en la copia de Smok, backup y restauracion en el launcher.
  Causa: Rgba64/RGBA16 no es color-renderable en GLES3/Mali-G31.
- `sdl3-stub.c`: stub libSDL3 que imprime el error real en el log.
- `steamworksnative-stub.c`: stub SteamworksNative (logros/cloud off).
- Launcher `../package/EscapeGoat2.sh` y shim SDL2 (binario en el zip
  jugable; fuente patron AV2/Escape Goat 1) completan el port.

Verificacion: parcheador probado sobre copia local del exe de Smok,
patron x1, segunda pasada ya-parcheado, cmp exactamente 2 bytes.
Los archivos subidos por Smok NO van en este pack.
