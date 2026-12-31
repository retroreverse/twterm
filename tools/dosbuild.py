"""Prepare a DOS work disk and run BUILD.BAT for TWterm 5.5."""
import argparse
from pathlib import Path
import shutil
import sys

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "tools"))
import build
import bc
import qb45

DOS = ROOT / "work" / "dosbuild"
KIT = ROOT / "toolchain"
SRC = ROOT / "src"


def prepare():
    if DOS.exists():
        shutil.rmtree(DOS)
    DOS.mkdir(parents=True)
    shutil.copyfile(ROOT / "BUILD.BAT", DOS / "BUILD.BAT")
    for path in [*SRC.glob("*.BAS"), *(SRC / "asm").glob("*.*")]:
        text = path.read_text(encoding="cp437" if path.parent.name == "asm" else "utf-8")
        (DOS / path.name).write_bytes(text.replace("\n", "\r\n").encode("cp437"))
    for name in ("BC.EXE", "LINK.EXE", "LIB.EXE", "QB.LIB", "BCOM45.LIB"):
        shutil.copyfile(KIT / "qb45" / name, DOS / name)
    qb45.patch_library(DOS / "BCOM45.LIB", DOS / "BCOLOR.LIB")
    for name in ("bc30/BIN/TASM.EXE", "bin/LZEXE.EXE", "qbser/QBSER.OBJ"):
        shutil.copyfile(KIT / name, DOS / Path(name).name)
    print("DOS files in", DOS)


def build_all():
    """Run BUILD.BAT ALL under DOSBox Staging and verify all three executables."""
    prepare()
    bc.run(str(DOS), ["call BUILD.BAT ALL"], timeout=1800)
    target = DOS / "PACKED"
    target.mkdir(exist_ok=True)
    for exe in ("TWTERM", "SETUP", "INSTALL"):
        shutil.copyfile(DOS / (exe + ".EXE"), target / (exe + ".EXE"))
    for name, (size, digest) in build.WANT.items():
        data = (target / name).read_bytes()
        if len(data) != size or build.sha(data) != digest:
            sys.exit("Unexpected DOS build of " + name)
    print("Verified all three sizes and SHA-256 hashes in", target)


if __name__ == "__main__":
    steps = {"prepare": prepare, "all": build_all}
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("step", choices=steps)
    steps[parser.parse_args().step]()
