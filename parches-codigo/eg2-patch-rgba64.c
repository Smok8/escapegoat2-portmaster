/* eg2-patch-rgba64: parche de 2 bytes en el EscapeGoat2.exe de la
 * copia BYOF del usuario, en runtime y con backup del launcher.
 *
 * CreateRenderTarget tipo 2 = SurfaceFormat.Rgba64 (11), usado por
 * Background/ForegroundLightingRenderTarget. Rgba64 = RGBA16_UNORM,
 * no color-renderable en GLES3 core sin EXT_texture_norm16
 * (Mali-G31/Knulli fbdev): FBO de iluminacion negro sin error.
 * Cambia ldc.i4.s 11 (1f 0b) por ldc.i4.0+nop (16 00) solo dentro
 * del switch completo y unico verificado por inspeccion IL.
 *
 * v1.6 hacia esto con perl y en la RG el log dijo "patron no
 * encontrado": perl no esta (o no esta en PATH) en Knulli y el
 * stderr iba a /dev/null, asi que el parche nunca se aplico.
 * Este binario aarch64 propio no depende de perl/python.
 *
 * Salida: 0 parcheado, 2 ya parcheado, 3 patron no encontrado,
 * 4 patron multiple (no toca nada), 1 error de E/S o uso.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static const unsigned char PAT[] = {
    0x45,0x05,0x00,0x00,0x00, 0x0b,0x00,0x00,0x00,
    0x07,0x00,0x00,0x00, 0x02,0x00,0x00,0x00,
    0x13,0x00,0x00,0x00, 0x0f,0x00,0x00,0x00,
    0x2b,0x15, 0x1f,0x0b
};
static const unsigned char PAT_PATCHED[] = {
    0x45,0x05,0x00,0x00,0x00, 0x0b,0x00,0x00,0x00,
    0x07,0x00,0x00,0x00, 0x02,0x00,0x00,0x00,
    0x13,0x00,0x00,0x00, 0x0f,0x00,0x00,0x00,
    0x2b,0x15, 0x16,0x00
};

static long find_all(const unsigned char *buf, long len,
                     const unsigned char *pat, long plen, long *first)
{
    long count = 0, i;
    *first = -1;
    for (i = 0; i + plen <= len; i++) {
        if (memcmp(buf + i, pat, plen) == 0) {
            if (*first < 0) *first = i;
            count++;
        }
    }
    return count;
}

int main(int argc, char **argv)
{
    FILE *f;
    long len, first, count, first_p, count_p;
    unsigned char *buf;

    if (argc != 2) {
        fprintf(stderr, "uso: %s EscapeGoat2.exe\n", argv[0]);
        return 1;
    }
    f = fopen(argv[1], "rb+");
    if (!f) { perror("eg2-patch: fopen"); return 1; }
    if (fseek(f, 0, SEEK_END) != 0) { perror("eg2-patch: fseek"); fclose(f); return 1; }
    len = ftell(f);
    if (len <= 0) { fprintf(stderr, "eg2-patch: tamano %ld\n", len); fclose(f); return 1; }
    rewind(f);
    buf = malloc(len);
    if (!buf) { fclose(f); return 1; }
    if (fread(buf, 1, len, f) != (size_t)len) {
        perror("eg2-patch: fread"); free(buf); fclose(f); return 1;
    }
    printf("eg2-patch: %s %ld bytes\n", argv[1], len);

    count = find_all(buf, len, PAT, sizeof(PAT), &first);
    count_p = find_all(buf, len, PAT_PATCHED, sizeof(PAT_PATCHED), &first_p);
    printf("eg2-patch: patron Rgba64 x%ld (offset %ld), ya-parcheado x%ld (offset %ld)\n",
           count, first, count_p, first_p);

    if (count == 0 && count_p == 1) {
        printf("eg2-patch: ya estaba parcheado, sin tocar\n");
        free(buf); fclose(f); return 2;
    }
    if (count == 0) {
        printf("eg2-patch: patron NO encontrado, sin tocar\n");
        free(buf); fclose(f); return 3;
    }
    if (count != 1) {
        printf("eg2-patch: patron multiple, sin tocar por seguridad\n");
        free(buf); fclose(f); return 4;
    }
    /* ultimos 2 bytes del patron: 1f 0b -> 16 00 */
    if (fseek(f, first + (long)sizeof(PAT) - 2, SEEK_SET) != 0 ||
        fputc(0x16, f) == EOF || fputc(0x00, f) == EOF ||
        fflush(f) != 0) {
        perror("eg2-patch: escritura"); free(buf); fclose(f); return 1;
    }
    printf("eg2-patch: parche Rgba64->Color aplicado en offset 0x%lx (2 bytes)\n",
           first + (long)sizeof(PAT) - 2);
    free(buf); fclose(f);
    return 0;
}
