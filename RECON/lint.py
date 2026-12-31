"""Check TWterm source names and comments independently of the DOS build."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1] / "src"
BASIC = "TWTERM50 TWFEATS TWEXTRA TWMACRO TWSCREEN MAPER PLAYVOC WILLS SETUP INSTALL"
ASM = "DOSMEM EVGDATA FPRINT GPOINT PIXADR RUCKUS SVAL VMODE"
PLACEHOLDER = re.compile(
    r"P[0-9A-F]{5}|NAMEVALUESTRINGBUFFER|\b[CV][0-9]+[%$!#&]"
    r"|\b[CVUPLX][0-9A-F]*[0-9][0-9A-F]*N[A-Z0-9]*\b"
    r"|\b(?:FIGREP|PTRADE)\d+\b", re.I
)
OFFSET = re.compile(r"\b[DL][0-9A-F]{4}\b", re.I)
TELL = re.compile(
    r"\b[0-9a-f]{1,4}:[0-9a-f]{1,4}\b|\bwas\s+\w+|original|match|byte"
    r"|exact|reconstruct|decomp|preserve|intentional|do not|rule\s+\d"
    r"|note:|\(sic\)|\bIDA\b|Ghidra|Capstone|[`\u2190-\u21ff\u2014]", re.I
)


def check(path):
    basic = path.suffix == ".BAS"
    lines = path.read_text(encoding="utf-8" if basic else "cp437").split("\n")
    errors = []
    long = comments = 0
    for i, line in enumerate(lines, 1):
        # Quotes in BASIC menu DATA may include apostrophes in unquoted names.
        data = basic and re.match(r"^(?:\w+: )?DATA ", line)
        if data:
            code, comment = line.split("DATA ", 1)[0], ""
        elif basic:
            code, _, comment = re.sub(r'"[^"]*"', "", line).partition("'")
        else:
            code, _, comment = re.sub(r"'[^']*'", "", line).partition(";")
        if PLACEHOLDER.search(code) or (not basic and OFFSET.search(code)):
            errors.append((i, "placeholder"))
        if TELL.search(comment):
            errors.append((i, "comment"))
        if comment:
            comments += 1
        if basic and re.match(r"^(SUB|FUNCTION) ", line):
            if i == 1 or not lines[i-2].startswith("' ") or len(lines[i-2]) > 70:
                errors.append((i, "routine heading"))
        if len(line.expandtabs()) > 79:
            long += 1
            if not data and not (basic and re.search(r'"[^"]{75,}"', line)):
                errors.append((i, "width"))
    for number, what in errors:
        print(f"{path.name}:{number} {what}")
    print(f"{path.name:14} {comments:3} comments  {long:2} long lines")
    return len(errors)


if __name__ == "__main__":
    files = [ROOT / (name + ".BAS") for name in BASIC.split()]
    files.extend(ROOT / "asm" / (name + ".ASM") for name in ASM.split())
    files.append(ROOT / "asm" / "EVGFX.INC")
    total = sum(map(check, files))
    print(f"{len(files)} files, {total} violations")
    sys.exit(bool(total))
