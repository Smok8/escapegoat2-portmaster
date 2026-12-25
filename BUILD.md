# BUILD — Escape Goat 2 PortMaster

- Launcher `package/EscapeGoat2.sh`: Mono aarch64 de PortMaster
  (runtime mono-6.12.0.122-aarch64.squashfs) + FNA de la copia BYOF +
  natives FNA3D/FAudio 26.12 aarch64 en `package/escapegoat2/libs/`.
- Parcheador: `stub/eg2-patch-rgba64.c`, clang target aarch64,
  sysroot jammy, GLIBC max 2.34. Busca patron unico del switch
  SurfaceFormat en el exe del usuario y cambia Rgba64 (ldc.i4.s 11)
  a Color (ldc.i4.0+nop), 2 bytes, backup/restauracion en launcher.
- Stubs propios: `stub/sdl3-stub.c`, `stub/steamworksnative-stub.c`
  (clang+lld, -Wl,-z,now, auditoria de indefinidos).
- Shim SDL2 `libeg-sdl2.so`: recorta ventana 800x480 al panel,
  patron Axiom Verge 2 / Escape Goat 1.
- Empaquetado: zip desde `package/`, cero symlinks, cover/screenshot
  PNG 640x480 en raiz y dentro de `escapegoat2/`, gameinfo.xml apunta
  a `./escapegoat2/cover.png`, port.json version 4 exp false.
  COMO-SE-HIZO.md nunca dentro del zip jugable.
