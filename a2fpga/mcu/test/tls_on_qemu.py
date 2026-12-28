#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""tls_on_qemu.py [-n] host[/path] ... -- TLS as the BL616 will have it, against real servers.

It wants CROSS_COMPILE (as bl616/Makefile does), qemu-system-riscv32 and a bundle of roots,
$ROOTS or /etc/ssl/cert.pem.  -n asks for a name that the server has not.  It says how many
instructions a handshake takes, of which the BL616 does some 245 million a second, the longest
that it kept the main loop waiting, and what it used of its memory.
"""
import base64, concurrent.futures, glob, os, re, subprocess, sys, tempfile, time

HERE = os.path.dirname(os.path.abspath(__file__))
MCU = os.path.dirname(HERE)
CROSS = os.environ["CROSS_COMPILE"]
LD = """OUTPUT_ARCH(riscv) ENTRY(_start)
SECTIONS { . = 0x80000000; .text : { *(.start) *(.text*) *(.rodata*) *(.srodata*) }
 .data : { *(.data*) __global_pointer$ = . + 0x800; *(.sdata*) }
 .bss : { *(.sbss*) *(.bss*) *(COMMON) . = ALIGN(16); stack_lo = .; . += 0x10000; stack_hi = .; } end = .; _end = .; }
"""
FLAGS = ["-march=rv32imafc_zicsr_zifencei", "-mabi=ilp32f", "-Os", "-fno-jump-tables", "-fno-common", "-fno-builtin",
    "-fshort-enums", "-ffunction-sections", "-fdata-sections", "-w", "-DMBEDTLS_MEMORY_DEBUG", '-DMBEDTLS_CONFIG_FILE="tls_config.h"',
    *("-I%s/%s" % (MCU, d) for d in ("core", "monocypher", "mbedtls/include", "mbedtls/library"))]
wrong = sys.argv[1:2] == ["-n"]
d = tempfile.mkdtemp()
pem = open(os.environ.get("ROOTS", "/etc/ssl/cert.pem")).read()
der = b"".join(base64.b64decode(c) for c in re.findall("-----BEGIN CERTIFICATE-----(.*?)-----END", pem, re.S))
open(d + "/roots.h", "w").write("static const uint8_t rootder[] = {%s};" % ",".join(map(str, der)))
open(d + "/ld", "w").write(LD)
src = glob.glob(MCU + "/mbedtls/library/*.c") + [MCU + "/" + f for f in ("core/tls.c", "bl616/co.c", "bl616/co.S", "test/tls_qemu.S")]
pool = concurrent.futures.ThreadPoolExecutor(8)


def cc(f):
    o = "%s/%s.o" % (d, os.path.basename(f))
    subprocess.run([CROSS + "gcc", *FLAGS, "-c", f, "-o", o], check=True)
    return o


objects = list(pool.map(cc, src))


def run(i, url):
    host, _, path = url.partition("/")
    elf = "%s/%d.elf" % (d, i)
    subprocess.run([CROSS + "gcc", *FLAGS, "-I" + d, '-DHOST="%s"' % ("wrong.test" if wrong else host), '-DPATH="/%s"' % path, "-DFLAGS=0",
        "-DNOW=%du" % time.time(), "-DSEED=%du" % (time.time_ns() % 4294967291 | 1), HERE + "/tls_qemu.c", *objects, "-nostartfiles",
        "-Wl,--gc-sections", "-T", d + "/ld", "-specs=nano.specs", "-specs=nosys.specs", "-o", elf], check=True, capture_output=True)
    try:
        r = subprocess.run(["qemu-system-riscv32", "-M", "virt", "-m", "32", "-bios", "none", "-display", "none", "-monitor", "none",
            "-icount", "shift=0,sleep=off", "-serial", "tcp:%s:443" % host, "-semihosting-config", "enable=on,target=native",
            "-kernel", elf], capture_output=True, timeout=45, text=True, errors="replace")
        return "== %s\n%s" % (url, (r.stdout + r.stderr).strip())
    except subprocess.TimeoutExpired as e:
        return "== %s\nBAD: no end\n%s" % (url, e.stderr)


for r in pool.map(run, range(99), sys.argv[1 + wrong:]):
    print(r)
