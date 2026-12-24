/* What living_tb.sv and sound_wires_tb.sv hold the hardware to. */
#include "a2fpga_effects.ipp"

#ifdef __cplusplus              /* Verilator builds it as C++ */
extern "C" {
void far_put(int what, int at, int value);
void far_live(void);
int far_cell(int at);
void far_sound(int osc, int out);
void far_wires(int on);
int far_aim(int at);
}
#endif

static uint8_t cells[LIVE_W * LIVE_H];
static struct living live;
static struct wires wires;

void
far_put(int what, int at, int value)
{
	switch (what) {
	case 0: live.mat[at] = value; break;
	case 1: live.react[at] = value; break;
	case 2: live.emit[at] = value; break;
	case 3: live.edge = value; break;
	case 4: live.aim[at] = value; break;
	case 5: cells[at] = value; break;
	case 6: live.cells = cells; live.rnd = 0x9E3779B97F4A7C15ull; break;
	case 7: wires.table[at] = value; break;
	}
}

void far_live(void) { living_frame(&live); }
int far_cell(int at) { return cells[at]; }
void far_sound(int osc, int out) { wires_sound(&wires, osc, out); }
void far_wires(int on) { wires_frame(&wires, on); }
int far_aim(int at) { return wires.aim[at]; }
