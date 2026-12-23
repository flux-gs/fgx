import re,sys
"""Approximate 65816 code bytes per ENT-delimited function in an fcc .s file."""
MIMM={'LDA','ADC','AND','ORA','EOR','CMP','BIT','SBC'}; XIMM={'LDX','LDY','CPX','CPY'}
def size(op,arg,m,x):
    op=op.upper()
    if op.startswith('B') and op not in ('BIT','BRK','BRL') : return 2
    if op in ('BRL','PER','MVN','MVP','PEA'): return 3
    if op in ('JSL','JML'): return 4
    if op in ('PEI','COP','BRK','REP','SEP'): return 2
    if not arg: return 1
    if op.endswith('L') and op[:-1] in ('LDA','STA','ADC','AND','ORA','EOR','CMP','SBC'): return 4
    if arg.startswith('#'):
        if op in MIMM: return 2 if m else 3
        if op in XIMM: return 2 if x else 3
        return 2
    if re.match(r'^\[|^\(|.*,S',arg): return 2
    a=arg.split(',')[0].lstrip('<>|!')
    if arg.startswith('>'): return 4
    if arg.startswith('<'): return 2
    if re.match(r'^\$[0-9A-Fa-f]{1,2}$',a): return 2
    if re.match(r'^\$[0-9A-Fa-f]{5,6}$',a): return 4
    return 3
OPS=set('ADC AND ASL BCC BCS BEQ BIT BMI BNE BPL BRA BRK BRL BVC BVS CLC CLD CLI CLV CMP COP CPX CPY DEC DEX DEY EOR INC INX INY JML JMP JSL JSR LDA LDX LDY LSR MVN MVP NOP ORA PEA PEI PER PHA PHB PHD PHK PHP PHX PHY PLA PLB PLD PLP PLX PLY REP ROL ROR RTI RTL RTS SBC SEC SED SEI SEP STA STP STX STY STZ TAX TAY TCD TCS TDC TRB TSB TSC TSX TXA TXS TXY TYA TYX WAI WDM XBA XCE LDAL STAL ADCL ANDL ORAL EORL CMPL SBCL'.split())
fn=None; sizes={}; m=x=0
for line in open(sys.argv[1]):
    line=line.split(';')[0].rstrip()
    if not line.strip(): continue
    parts=line.split()
    if not line[0].isspace():
        if len(parts)>1 and parts[1]=='ENT': fn=parts[0]; sizes.setdefault(fn,0); continue
        parts=parts[1:]
    if not parts: continue
    op=parts[0]; arg=parts[1] if len(parts)>1 else ''
    U=op.upper()
    if U=='MX': v=arg.lstrip('%'); m,x=int(v[0]),int(v[1]); continue
    if U in ('REP','SEP'):
        val=int(arg.lstrip('#').replace('$','0x'),16) if arg.startswith('#$') else int(arg.lstrip('#'),0)
        if val&0x20: m= 1 if U=='SEP' else 0
        if val&0x10: x= 1 if U=='SEP' else 0
    if fn is None: continue
    if U in OPS: sizes[fn]+=size(U,arg,m,x)
    elif U=='DA': sizes[fn]+=2*len(arg.split(','))
    elif U=='DFB': sizes[fn]+=len(arg.split(','))
    elif U=='ADRL': sizes[fn]+=4*len(arg.split(','))
tot=sum(sizes.values())
for k,v in sorted(sizes.items(),key=lambda a:-a[1]): print(f"{k:16s}{v:7d}")
print("total",tot)
