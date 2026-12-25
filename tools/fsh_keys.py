#!/usr/bin/env python3
"""fsh_keys -- fsh(1)'s editor against zsh's: the same keys to both, each on a terminal
of its own, and after each step the two screens and cursors are compared.

zsh is set up as oh-my-zsh sets it up for what fsh has: emacs keys, words of letters
and digits, Up and Down by what is typed.  Run tools/fsh_test.py first: it builds
build/host/fsh.

  fsh_keys.py [-v] [text ...]    only the cases whose names contain one of the texts
"""
import fcntl
import os
import pathlib
import pty
import re
import select
import shutil
import signal
import struct
import sys
import tempfile
import termios
import time
from concurrent.futures import ThreadPoolExecutor

ROOT = pathlib.Path(__file__).resolve().parent.parent
FSH = ROOT / "build/host/fsh"
ROWS, COLS = 24, 80
HIST = ["make smoke", "ls /data/shows", "git status", "make gate", "git log --oneline",
        "echo Hello World", "for i in a b; do echo $i; done", "git push origin main", "ls"]

ZSHRC = r"""
bindkey -e
PROMPT='%~%# '
WORDCHARS=''
HISTFILE=$HOME/.hist HISTSIZE=100 SAVEHIST=100
setopt hist_ignore_dups hist_ignore_space nonomatch inc_append_history
unsetopt prompt_sp prompt_cr flowcontrol
autoload -U up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search; zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search; bindkey '^[[B' down-line-or-beginning-search
bindkey '^[[H' beginning-of-line; bindkey '^[[F' end-of-line; bindkey '^[[3~' delete-char
bindkey '^[[1;3C' forward-word; bindkey '^[[1;3D' backward-word
fpath=(/usr/share/zsh/5.9/functions $fpath)
if [[ -n $COMP ]]; then autoload -U compinit; compinit -u -D
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
fi
"""


class Screen:
    """As much of a VT100 as the two write."""

    def __init__(self):
        self.s = [[" "] * COLS for _ in range(ROWS)]
        self.r = self.c = 0
        self.wrap = False
        self.buf = ""

    def lf(self):
        if self.r == ROWS - 1:
            self.s.pop(0)
            self.s.append([" "] * COLS)
        else:
            self.r += 1

    def feed(self, data):
        self.buf += data.decode("latin1")
        while self.buf:
            m = re.match(r"\x1b\[([?>]?[\d;]*)([@-~])|\x1b[()][0-9A-B]|\x1b[=>78]", self.buf)
            if m:
                self.buf = self.buf[m.end():]
                if m[2]:
                    self.csi(m[1], m[2])
                continue
            if self.buf[0] == "\x1b":
                if len(self.buf) < 12:
                    return
                self.buf = self.buf[1:]
                continue
            ch, self.buf = self.buf[0], self.buf[1:]
            if ch == "\r":
                self.c, self.wrap = 0, False
            elif ch == "\n":
                self.lf()
                self.wrap = False
            elif ch == "\b":
                self.c, self.wrap = max(0, self.c - 1), False
            elif ch == "\t":
                self.c = min(COLS - 1, self.c // 8 * 8 + 8)
            elif ch >= " ":
                if self.wrap:
                    self.c = 0
                    self.lf()
                self.s[self.r][self.c] = ch
                self.wrap = self.c == COLS - 1
                self.c = min(COLS - 1, self.c + 1)

    def csi(self, p, c):
        if p[:1] in ("?", ">"):
            return
        a = [int(x) if x else 0 for x in p.split(";")]
        n = a[0] or 1
        self.wrap = self.wrap and c == "m"
        if c == "A":
            self.r = max(0, self.r - n)
        elif c == "B":
            self.r = min(ROWS - 1, self.r + n)
        elif c == "C":
            self.c = min(COLS - 1, self.c + n)
        elif c == "D":
            self.c = max(0, self.c - n)
        elif c in "Hf":
            self.r, self.c = min(ROWS, n) - 1, min(COLS, (a + [1])[1] or 1) - 1
        elif c == "K":
            lo, hi = (self.c, COLS) if a[0] == 0 else (0, self.c + 1) if a[0] == 1 else (0, COLS)
            self.s[self.r][lo:hi] = [" "] * (hi - lo)
        elif c == "J":
            if a[0] == 0:
                self.s[self.r][self.c:] = [" "] * (COLS - self.c)
                for r in range(self.r + 1, ROWS):
                    self.s[r] = [" "] * COLS
            else:
                self.s = [[" "] * COLS for _ in range(ROWS)]
        elif c == "P":
            row = self.s[self.r]
            del row[self.c:self.c + n]
            row += [" "] * (COLS - len(row))
        elif c == "@":
            row = self.s[self.r]
            row[self.c:self.c] = [" "] * n
            del row[COLS:]

    def show(self):
        t = ["".join(r).rstrip() for r in self.s]
        while t and not t[-1]:
            t.pop()
        t = [re.sub(r"\b(zsh|fsh):", "sh:", x) for x in t]
        t = [re.sub(r"^(\[\d\]) \d+( \d+)*$", r"\1 PID", x) for x in t]
        return t, (self.r, 0 if self.wrap else self.c, self.wrap)


class Shell:
    def __init__(self, argv, home, comp):
        self.scr = Screen()
        self.pid, self.fd = pty.fork()
        if self.pid == 0:
            os.chdir(home)
            env = {"TERM": "vt100", "HOME": home, "ZDOTDIR": home, "PATH": "/bin:/usr/bin",
                   "PROMPT": "%~%# ", "HISTFILE": home + "/.hist", "PWD": home,
                   "ASAN_OPTIONS": "detect_leaks=0"}
            if comp:
                env["COMP"] = "1"
            os.execve(argv[0], argv, env)
        fcntl.ioctl(self.fd, termios.TIOCSWINSZ, struct.pack("HHHH", ROWS, COLS, 0, 0))

    def read(self, quiet, most=5):
        end = time.time() + most
        while time.time() < end and select.select([self.fd], [], [], quiet)[0]:
            try:
                d = os.read(self.fd, 65536)
            except OSError:
                return
            if not d:
                return
            self.scr.feed(d)

    def close(self):
        try:
            os.kill(self.pid, signal.SIGKILL)
        except ProcessLookupError:
            pass
        try:
            os.waitpid(self.pid, 0)
        except ChildProcessError:
            pass
        os.close(self.fd)


def home():
    d = pathlib.Path(tempfile.mkdtemp(prefix="fshk")).resolve()
    (d / ".zshrc").write_text(ZSHRC)
    (d / ".hist").write_text("\n".join(HIST) + "\n")
    for n in ("alpha.txt", "alpine", "beta one", "Gamma", "zed"):
        (d / n).write_text("")
    (d / "sub").mkdir()
    for n in ("s1", "s2", "deep"):
        (d / "sub" / n).write_text("")
    return d


UP, DOWN, LEFT, RIGHT = "\x1b[A", "\x1b[B", "\x1b[D", "\x1b[C"
HOME, END, DEL = "\x1b[H", "\x1b[F", "\x1b[3~"
R, G = "\x12", "\x07"
LONG = "echo " + " ".join(f"word{i}" for i in range(20))

# name: the keys, one string a step.  A step that begins with ~ is not compared.
CASES = {
    "type": ["echo hi", "\r", "echo a b", LEFT, LEFT, "X", "\x7f", DEL, "\r"],
    "ends": ["abc def", HOME, "x", END, "y", "\x01", "\x06", "\x06", "\x02", "z", "\x05", "\r"],
    "edge": [LEFT, RIGHT, "\x7f", DEL, "\x0b", "\x15", "\x19", "a", RIGHT],
    "kill": ["one two three", "\x17", "\x17", "\x19", "\x19", HOME, "\x0b", "\x19", "\x15", "\x19"],
    "killmid": ["one two three", "\x1bb", "\x0b", "\x01", "\x19", "\x1bb", "\x1bd", "\x1bd", "\x19"],
    "words": ["ab/cd-ef gh_i  jk.l", "\x1bb", "\x1bb", "\x1bb", "\x1bb", "\x1bf", "\x1bf", "\x17", "\x1bd"],
    "transpose": ["abc", "\x14", LEFT, LEFT, "\x14", "\x14", HOME, "\x14"],
    "wrap": [LONG, "x", "\x7f", HOME, "Z", END, LEFT, "\x1bb", "Q", "\x15", "a"],
    "wrapedge": ["x" * 76, "1", "2", "3", "4", "\x7f", "\x7f", "\x7f", LEFT, RIGHT, "ab", HOME, "Y", END],
    "wrapkill": [LONG, HOME, "\x1bf", "\x0b", "\x19", "\x15", "\x19", "\r"],
    "wrapend": ["x" * 78, "\r", "echo " + "y" * 72, "z", "\r"],
    "up": [UP, UP, UP, DOWN, DOWN, DOWN, DOWN],
    "uptyped": ["git", UP, UP, UP, UP, DOWN, DOWN, DOWN, DOWN],
    "upedit": [UP, UP, "X", UP, "\x15", "m", UP, UP, UP],
    "upctrl": ["zz", "\x10", "\x10", "\x0e", "\x0e", "\x0e"],
    "upmid": ["make", LEFT, LEFT, UP, UP, UP, DOWN],
    "search": [R, "m", "a", R, R, "q", "\x7f", "\x7f", "\x7f", "\x7f", "\x7f", "\x7f"],
    "searchrun": [R, "Hel", "\r", R, "\r"],
    "searchabort": ["abc", R, "git", G, "d", R, "git", "\x03", "e"],
    "searchedit": [R, "shows", LEFT, "X", END, "Y", "\r"],
    "searchhome": [R, "log", "\x01", "echo ", "\r"],
    "searchcase": [R, "hello", G, R, "Hello", G, R, "HELLO", G, R, "world", "\x7f", "\x7f"],
    "searchagain": [R, "git", R, R, R, R, "\x7f", "\x7f", "\x7f", "\x7f", "\x7f"],
    "searchlast": [R, "gate", G, R, R, R, G],
    "searchanchor": [R, "^g", "i", R, R, R, "\x7f"],
    "searchtyped": ["make x", R, "ma", R, G],
    "searchnone": [R, "zzz", "z", R, "\x7f", "\x7f", "\x7f", "\x7f", "l"],
    "searchlong": [R, "for i", LEFT, "\x15", LONG, "\r", R, "word7", R, G],
    "searchup": [R, "git", UP, UP],
    "abort": ["abc", "\x03", "echo $?", "\r", "a b c", LEFT, LEFT, "\x03", "\x07"],
    "clear": ["echo a", "\r", "abc", LEFT, "\x0c", "x"],
    "more": ["for i in 1 2", "\r", "do echo $i", "\r", "done", "\r", UP, "X", DOWN, DOWN, UP, HOME, "\x03"],
    "nested": ["for i in 1 2", "\r", "do if true", "\r", "then while false", "\r", "do (echo a", "\r", "echo 'b", "\r",
               "'); done; else echo a |", "\r", "cat; fi", "\r", "done", "\r"],
    "searchdown": [R, "gate", DOWN, DOWN, DOWN, UP],
    "quote": ["echo 'a", "\r", "b'", "\r"],
    "pipe": ["echo a |", "\r", "cat", "\r", "true &&", "\r", "echo b", "\r"],
    "moreabort": ["if true", "\r", "\x03", "echo ok", "\r"],
    "syntax": ["echo a; )", "\r", "echo $?", "\r"],
    "lastword": ["echo ", "\x1b.", "\x1b.", "\x1b.", " x"],
    "history": ["echo one", "\r", " echo hidden", "\r", "echo one", "\r", UP, UP, "\x15", "history | tail -2", "\r"],
    "literal": ["a", "\x16\x01", "b", LEFT, LEFT, "\x7f"],
    "status": ["false", "\r", "echo $?", "\r", "nosuch", "\r"],
    "cd": ["cd sub", "\r", "cd /usr/bin", "\r", "cd -", "\r", "cd", "\r"],
    "alias": ["alias e='echo x'", "\r", "e y", "\r", "alias e", "\r", "unalias e", "\r", "e", "\r"],
    "scroll": ["for i in {1..30}; do echo $i; done", "\r", LONG, HOME, "x", "\r"],
    "reads": ["read x", "\r", "typed", "\r", "echo [$x]", "\r"],
    "tabfile": ["ls al", "\t", "\t", "p", "\t", "\r"],
    "tabone": ["cat ze", "\t", "x", "\x15", "cat su", "\t", "\t", "s", "\t"],
    "tabdir": ["ls sub/", "\t", "d", "\t", "\r"],
    "tabnone": ["ls qq", "\t", "x"],
    "tabspace": ["ls be", "\t", "\r"],
    "tabquote": ["ls 'be", "\t", "\r"],
    "tabcase": ["ls ga", "\t", "\r"],
    "tabmid": ["ls ze foo", LEFT, LEFT, LEFT, LEFT, "\t", "x"],
    "tabhome": ["ls ~/su", "\t", "\t"],
    "tabcom": ["whoa", "\t", "\r"],
    "tabredir": ["cat <ze", "\t", "\x15", "echo a >ze", "\t"],
    "tabempty": ["cd sub", "\r", "ls ", "\t", "de", "\t"],
    "jobstop": ["sleep 5", "\r", "\x1a", "jobs", "\r", "bg", "\r", "jobs", "\r", "fg", "\r", "\x03", "jobs", "\r"],
    "jobbg": ["sleep 0.1 &", "\r", "@0.3", "\r", "sleep 5 & sleep 6 &", "\r", "jobs", "\r", "kill %1", "\r", "@0.2", "\r",
              "kill %+", "\r", "@0.2", "\r"],
    "jobblock": ["for i in 1 2; do sleep 0.6; echo d$i; done", "\r", "\x1a", "echo x", "\r", "fg", "\r", "@1.6", "jobs", "\r"],
    "jobblockbg": ["for i in 1 2; do sleep 0.5; echo d$i; done", "\r", "\x1a", "bg", "\r", "@1.4", "\r"],
    "jobblocktwice": ["for i in 1 2 3; do sleep 0.6; echo d$i; done", "\r", "\x1a", "fg", "\r", "@0.6", "\x1a", "jobs", "\r", "fg", "\r", "@1.8"],
    "jobblockif": ["if true; then sleep 0.8; echo in; fi", "\r", "\x1a", "echo prompt", "\r", "fg", "\r", "@1", "\r"],
    "jobblockpin": ["echo a | { read x; sleep 0.8; echo $x; }", "\r", "\x1a", "fg", "\r", "@1", "\r"],
    "jobwhile": ["while true; do sleep 1; done", "\r", "\x03", "echo $?", "\r", "while true; do :; done", "\r", "\x03", "echo $?", "\r"],
    "jobpipe": ["sleep 5 | cat", "\r", "\x1a", "jobs", "\r", "fg", "\r", "\x03", "echo $?", "\r"],
    "jobsub": ["(sleep 5; echo no)", "\r", "\x1a", "fg", "\r", "\x03", "echo $?", "\r"],
    "jobcat": ["cat", "\r", "ab", "\r", "\x1a", "fg", "\r", "cd", "\r", "\x04", "echo $?", "\r"],
    "jobpiped": ["echo a | while read x; do sleep 5; echo no; done", "\r", "\x03", "echo $?", "\r"],
    "jobkilled": ["sh -c 'kill -9 $$'", "\r", "echo $?", "\r", "sh -c 'kill -15 $$'", "\r"],
    "jobname": ["sleep 5 &", "\r", "sleep 6 &", "\r", "fg %1", "\r", "\x03", "fg %7", "\r", "kill %2", "\r"],
    "jobexit": ["sleep 5", "\r", "\x1a", "exit", "\r", "echo hi", "\r", "\x04", "jobs", "\r"],
    "jobnone": ["fg", "\r", "bg", "\r", "jobs", "\r", "kill %3", "\r", "wait", "\r"],
    "jobwait": ["sleep 0.4 &", "\r", "wait", "\r", "@0.5", "sh -c 'exit 3' &", "\r", "@0.2", "wait", "\r"],
    "jobread": ["read x", "\r", "\x03", "echo $?", "\r"],
    "jobgroup": ["true && sleep 5; echo after", "\r", "\x1a", "fg", "\r", "\x03"],
    "jobstatus": ["sh -c 'exit 2' &", "\r", "@0.2", "\r", "false &", "\r", "@0.2", "\r"],
    "jobsubst": ["echo $(sleep 5; echo x)", "\r", "\x03", "echo $?", "\r"],
    "jobquit": ["sleep 5", "\r", "\x1c", "echo $?", "\r"],
    "bottom": ["for i in {1..30}; do echo $i; done", "\r", R, "make", R, G, LONG, R, "gi", G],
}


def play(name, keys, verbose):
    out = []
    dirs = [home(), home()]
    comp = name.startswith("tab")
    sh = [Shell(["/bin/zsh", "-d", "-i"], str(dirs[0]), comp), Shell([str(FSH), "-i"], str(dirs[1]), 0)]
    try:
        for s in sh:
            s.read(1.5 if comp else 0.4)
        for k, step in enumerate([""] + keys):
            skip = step.startswith("~")
            for s in sh:
                if step and step[0] != "@":
                    try:
                        os.write(s.fd, step.lstrip("~").encode("latin1"))
                    except OSError:
                        s.scr.feed(b"\r\n(it is gone)")
            if step[:1] == "@":
                time.sleep(float(step[1:]))
            for s in sh:
                s.read(0.6 if comp and "\t" in step else 0.25 if "\r" in step else 0.12)
            (a, ca), (b, cb) = [s.scr.show() for s in sh]
            a = [x.replace(str(dirs[0]), "HOME") for x in a]
            b = [x.replace(str(dirs[1]), "HOME") for x in b]
            if skip:
                continue
            if comp and ("" in (("".join(x[ca[0] + 1:])) for x in (a, b))):
                a, b = a[:ca[0] + 1], b[:cb[0] + 1]     # a list of names, which one still shows
            if name.startswith("job"):
                # zsh is not of one mind about a newline after ^C and ^Z.
                a, b = [re.sub(r"\( (.*); \)", r"(\1)", re.sub(r"(\^[CZ])\n?", r"\1\n", "\n".join(x))).split("\n")
                        for x in (a, b)]
                a = [x.replace("zsh: ", "sh: ") for x in a]
                if "block" in name:     # it says that twice
                    a, b = [[y for y in x if not re.match(r"\[1\]  \+ suspended", y)] for x in (a, b)]
                ca, cb = ca[1:], cb[1:]
                if "$?" in step:
                    ca = cb
                if a[-1] == b[-1] == "~%":
                    ca = cb
            if a != b or ca != cb:
                out.append(f"--- {name}, step {k} {step!r}")
                for t, s, c in (("zsh", a, ca), ("fsh", b, cb)):
                    out.append(f" {t} {c}")
                    out += [f"   |{x}" for x in s[-9:]]
                break
        else:
            if verbose:
                out.append(f"ok  {name}")
            return True, out
        return False, out
    finally:
        for s in sh:
            s.close()
        for d in dirs:
            shutil.rmtree(d, ignore_errors=True)


def main():
    args = [a for a in sys.argv[1:] if a != "-v"]
    names = [n for n in CASES if not args or any(a in n for a in args)]
    with ThreadPoolExecutor(6) as ex:
        res = list(ex.map(lambda n: play(n, CASES[n], "-v" in sys.argv), names))
    for ok, out in res:
        if out:
            print("\n".join(out))
    good = sum(ok for ok, _ in res)
    print(f"{good} of {len(res)} alike")
    return good != len(res)


if __name__ == "__main__":
    sys.exit(main())
