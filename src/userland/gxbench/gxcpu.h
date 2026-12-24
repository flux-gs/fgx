/* gxcpu.h -- the synthetic recompiled-68000 workload (gxcpu.c). */
#define RAMSZ	16384		/* the guest's RAM window, a power of two */

extern unsigned char gx_ram[RAMSZ];
extern unsigned char *g_ram;
extern int gx_asm;

void gx_init(unsigned char *ram);
void gx_unit(void);
#ifdef HOST
unsigned int gx_sum(void);
#else
unsigned long gx_sum(void);
extern unsigned long g_insn, g_acyc, g_vbls;
#endif
