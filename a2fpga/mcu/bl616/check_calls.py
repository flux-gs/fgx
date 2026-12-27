#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""check_calls.py OBJDUMP ELF -- who may write the flash and set up pins, and that
replace() stays in RAM.

The flash holds the board's only USB programmer, so the SDK's erase and write may be
named by three functions and no others; and only the link's two pins and the four of
JTAG are ours.  And replace() erases the flash that this
program runs from: whatever it calls, however far down, has to be in RAM or in the
chip's ROM, and must not look at the flash for a constant.
"""
import re
import subprocess
import sys

WRITERS = {
    "bflb_flash_erase": {"flash_erase", "replace"},
    "bflb_flash_write": {"flash_write", "replace"},
    "bflb_gpio_init": {"bflb_gpio_uart_init", "pins"},
    "bflb_gpio_uart_init": {"uart_start", "main"},
}
# What is under those two: named only by one another.
BELOW = re.compile(r"^bflb_(sflash_(.*erase|program|write_enable|qspi_enable|write_reg)|xip_sflash_(erase|write)_need_lock)$")
SDK = re.compile(r"^(bflb_(flash|sflash|xip_sflash|sf_ctrl|sf_cfg)_\w+|flash_\w+)$")


def ram(at):
    return 0x62FC0000 <= at < 0x63028000


def flash(at):
    return 0xA0000000 <= at < 0xA1000000


def check(dis):
    functions, where, name = {}, {}, None
    for line in dis.splitlines():
        m = re.match(r"^([0-9a-f]+) <(.+)>:$", line)
        if m:
            name = m.group(2)
            functions[name], where[name] = [], int(m.group(1), 16)
        elif name and len(code := line.split("\t", 2)) == 3:
            functions[name].append((int(code[0].strip(" :"), 16), code[2].replace("\t", " ")))
    bad = []

    def names(line):
        return {n.split("+")[0] for n in re.findall(r"<([^>]+)>", line)}

    for f, code in functions.items():
        for _, line in code:
            for n in names(line) - {f}:
                if n in WRITERS and f not in WRITERS[n]:
                    bad.append(f"{f} uses {n}")
                if BELOW.match(n) and not SDK.match(f):
                    bad.append(f"{f} uses {n}")
        # The eFuses' controller is at 0x20056800, the copy of them before it.  Nobody is to
        # have an address of the first, and nobody stores to the second.
        upper = {}
        for _, line in code:
            m = re.match(r"lui (\w+),0x2005([67])\b", line)
            if m:
                upper[m.group(1)] = 0x20050000 + (int(m.group(2)) << 12)
                if m.group(2) == "7":
                    bad.append(f"{f} has the eFuses' controller: {line}")
                continue
            m = re.match(r"(s[bhw]|c\.sw) \w+,(-?\d+)\((\w+)\)", line)
            if m and m.group(3) in upper:
                bad.append(f"{f} stores to the eFuses' copy: {line}")
            m = re.match(r"(addi|ori) (\w+),(\w+),(-?\d+)", line)
            if m and m.group(3) in upper:
                at = upper[m.group(3)] + int(m.group(4))
                upper[m.group(2)] = upper[m.group(3)]
                if at >= 0x20056200:
                    bad.append(f"{f} has the eFuses' controller: {line}")
                continue
            m = re.match(r"\w[\w.]* (\w+),", line)
            if m and not re.match(r"(s[bhw]|c\.sw|b\w+) ", line):
                upper.pop(m.group(1), None)
    for n in WRITERS:
        if n not in functions:
            bad.append(f"no {n}: is this our program?")

    todo, seen = ["replace", "lost"], set()
    while todo:
        f = todo.pop()
        if f in seen:
            continue
        seen.add(f)
        if f not in functions:
            bad.append(f"replace() needs {f}, which is nowhere")
            continue
        if not ram(where[f]):
            bad.append(f"replace() needs {f}, which is in the flash")
        upper = {}
        for pc, line in functions[f]:
            # an address that is not near begins with one of these two
            m = re.match(r"(lui|auipc) (\w+),0x([0-9a-f]+)", line)
            if m:
                at = (int(m.group(3), 16) << 12) + (pc if m.group(1) == "auipc" else 0) & 0xFFFFFFFF
                upper[m.group(2)] = at
                # the one jump into the new program
                if flash(at) and not (f == "replace" and at == 0xA0000000):
                    bad.append(f"{f} looks at the flash: {line}")
            m = re.match(r"(jal|j|call|tail|b\w+) .*<([^>+]+)(\+0x[0-9a-f]+)?>", line)
            if m and m.group(2) != f:
                todo.append(m.group(2))
            # a far call, whose auipc has been looked at: auipc ra; jalr n(ra) # <it>
            m = re.match(r"(?:jalr|jr) -?\d+\(\w+\) # \w+ <([^>+]+)>", line)
            if m:
                todo.append(m.group(1))
                continue
            m = re.match(r"(?:jalr|jr) (?:-?\d+\()?(\w+)", line)
            if m and line != "jr ra":
                at = upper.get(m.group(1), 0)
                if not (0x90000000 <= at < 0x90020000 or (f == "replace" and at == 0xA0000000)):
                    bad.append(f"{f} jumps nobody knows where: {line}")
    return bad, seen


def main():
    dis = subprocess.run([sys.argv[1], "-d", sys.argv[2]], check=True, capture_output=True, text=True).stdout
    bad, seen = check(dis)
    # A check that cannot fail is none: spoil the listing, and it has to say so.
    spoiled = (
        re.sub(r"(<main>:\n[^\n]*\n)", r"\1a0000000:\t0000\tjal\t62fc0000 <bflb_flash_erase>\n", dis, count=1),
        re.sub(r"(<replace>:\n[^\n]*\n)", r"\g<1>62fc0000:\t0000\tjal\ta0001234 <main>\n", dis, count=1),
        re.sub(r"(<main>:\n[^\n]*\n)", r"\1a0000000:\t0000\tlui\ta4,0x20057\n", dis, count=1),
        re.sub(r"(<main>:\n[^\n]*\n)", r"\1a0000000:\t0000\tlui\ta4,0x20056\na0000004:\t0000\tsw\ta5,24(a4)\n", dis, count=1),
        re.sub(r"(<bflb_sflash_erase>:\n[^\n]*\n)", r"\g<1>62fc0000:\t0000\tlui\ta5,0xa0012\n", dis, count=1),
    )
    for s in spoiled:
        if s == dis or len(check(s)[0]) <= len(bad):
            sys.exit("REFUSED: check_calls.py does not see what it should")
    if bad:
        sys.exit("REFUSED:\n  " + "\n  ".join(sorted(set(bad))))
    print(f"replace() and the {len(seen) - 1} functions under it are in RAM; nobody else writes the flash, or sets up a pin, or has the eFuses' controller")


main()
