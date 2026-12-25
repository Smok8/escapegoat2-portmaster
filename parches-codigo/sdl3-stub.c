/* Escape Goat v1.1: stub libSDL3.so.0 aarch64, sin libc.
 * El FNA moderno de la copia del usuario usa backend SDL2
 * (FNA_PLATFORM_BACKEND=SDL2, ventana/GL OK en RG), pero el juego
 * llama SDL3 directamente en su catch (SDL_ShowSimpleMessageBox)
 * y eso tapaba la excepcion real con DllNotFoundException: SDL3.
 * Este stub imprime titulo/mensaje en stderr (van al log.txt) y
 * aporta las funciones SDL3 basicas que un juego FNA puede tocar.
 * No inicializa video SDL3: en Knulli/H700 no hay driver SDL3. */
typedef unsigned long size_t;
typedef long ssize_t;
static long sys3(long n,long a,long b,long c){register long x8 asm("x8")=n;register long x0 asm("x0")=a;register long x1 asm("x1")=b;register long x2 asm("x2")=c;asm volatile("svc 0":"+r"(x0):"r"(x8),"r"(x1),"r"(x2):"memory");return x0;}
static long sys6(long n,long a,long b,long c,long d,long e,long f){register long x8 asm("x8")=n;register long x0 asm("x0")=a;register long x1 asm("x1")=b;register long x2 asm("x2")=c;register long x3 asm("x3")=d;register long x4 asm("x4")=e;register long x5 asm("x5")=f;asm volatile("svc 0":"+r"(x0):"r"(x8),"r"(x1),"r"(x2),"r"(x3),"r"(x4),"r"(x5):"memory");return x0;}
#define SYS_write 64
#define SYS_mmap 222
static void wr(const char*s){if(!s)return;size_t n=0;while(s[n])n++;sys3(SYS_write,2,(long)s,(long)n);}
/* bump allocator sobre mmap anonimo: SDL_malloc/SDL_free de SDL3-CS */
static char *arena; static size_t arena_used, arena_size;
void *SDL_malloc(size_t size){
  size=(size+15)&~(size_t)15; if(!size)size=16;
  if(arena_used+size>arena_size){
    size_t want=size>1048576?size:1048576;
    long r=sys6(SYS_mmap,0,(long)want,3,0x22,-1,0);
    if(r<0&&r>-4096)return 0;
    arena=(char*)r; arena_size=want; arena_used=0;
  }
  void*p=arena+arena_used; arena_used+=size; return p;
}
void *SDL_calloc(size_t n,size_t s){size_t t=n*s;char*p=SDL_malloc(t);if(p)for(size_t i=0;i<t;i++)p[i]=0;return p;}
void *SDL_realloc(void*old,size_t size){char*p=SDL_malloc(size);if(p&&old)for(size_t i=0;i<size;i++)p[i]=((char*)old)[i];return p;}
void SDL_free(void*p){(void)p;}
char *SDL_strdup(const char*s){if(!s)return 0;size_t n=0;while(s[n])n++;char*p=SDL_malloc(n+1);if(p){for(size_t i=0;i<=n;i++)p[i]=s[i];}return p;}
int SDL_ShowSimpleMessageBox(unsigned flags,const char*title,const char*message,void*window){
  (void)flags;(void)window;
  wr("\n[escapegoat SDL3 stub] MessageBox: ");wr(title?title:"(sin titulo)");
  wr("\n[escapegoat SDL3 stub] ");wr(message?message:"(sin mensaje)");wr("\n");
  return 1;
}
const char *SDL_GetPlatform(void){return "Linux";}
const char *SDL_GetError(void){return "";}
int SDL_GetVersion(void){return 3004000;}
const char *SDL_GetRevision(void){return "escapegoat-stub";}
int SDL_Init(unsigned f){(void)f;return 1;}
int SDL_InitSubSystem(unsigned f){(void)f;return 1;}
void SDL_QuitSubSystem(unsigned f){(void)f;}
void SDL_Quit(void){}
unsigned SDL_WasInit(unsigned f){(void)f;return 0;}
int SDL_SetHint(const char*a,const char*b){(void)a;(void)b;return 1;}
const char *SDL_GetHint(const char*a){(void)a;return 0;}
int SDL_GetHintBoolean(const char*a,int d){(void)a;return d;}
void SDL_ClearError(void){}
int SDL_SetError(const char*a,...){(void)a;return 0;}
void SDL_Log(const char*a,...){(void)a;}
void SDL_LogError(int c,const char*a,...){(void)c;(void)a;}
void SDL_LogWarn(int c,const char*a,...){(void)c;(void)a;}
void SDL_LogInfo(int c,const char*a,...){(void)c;(void)a;}
unsigned long SDL_GetTicks(void){return 0;}
unsigned long SDL_GetTicksNS(void){return 0;}
void SDL_Delay(unsigned ms){(void)ms;}
int SDL_IsMainThread(void){return 1;}
const char *SDL_GetBasePath(void){return "./";}
const char *SDL_GetPrefPath(const char*a,const char*b){(void)a;(void)b;return "./";}
int SDL_GetNumVideoDrivers(void){return 0;}
const char *SDL_GetVideoDriver(int i){(void)i;return 0;}
const char *SDL_GetCurrentVideoDriver(void){return 0;}
int SDL_GetNumAudioDrivers(void){return 0;}
const char *SDL_GetAudioDriver(int i){(void)i;return 0;}
const char *SDL_GetCurrentAudioDriver(void){return 0;}
void *memset(void*d,int c,size_t n){char*p=d;for(size_t i=0;i<n;i++)p[i]=(char)c;return d;}
size_t strlen(const char*s){size_t n=0;while(s[n])n++;return n;}
