import re
import sys
from pathlib import Path

DEPTH = 32

R_FUNCT = {"add": 0x20, "sub": 0x22, "and": 0x24, "or": 0x25, "slt": 0x2A, "nor": 0x27}
OPCODE = {"lw": 35, "sw": 43, "beq": 4, "j": 2}

REG_NAMES = {"zero": 0, "at": 1, "gp": 28, "sp": 29, "fp": 30, "ra": 31}
REG_NAMES.update({f"v{i}": 2 + i for i in range(2)})
REG_NAMES.update({f"a{i}": 4 + i for i in range(4)})
REG_NAMES.update({f"t{i}": 8 + i for i in range(8)})
REG_NAMES.update({f"s{i}": 16 + i for i in range(8)})
REG_NAMES.update({"t8": 24, "t9": 25, "k0": 26, "k1": 27})


def reg(token):
    t = token.strip().lstrip("$").lower()
    if t.isdigit() and 0 <= int(t) <= 31:
        return int(t)
    if t in REG_NAMES:
        return REG_NAMES[t]
    raise ValueError(f"registro invalido: {token}")


def num(token):
    return int(token.strip(), 0)


def imm16(value):
    if not -32768 <= value <= 65535:
        raise ValueError(f"inmediato fuera de rango: {value}")
    return value & 0xFFFF


def parse(lines):
    labels, program = {}, []
    for n, raw in enumerate(lines, 1):
        line = raw.split("#")[0].split("//")[0].strip()
        while ":" in line:
            label, line = line.split(":", 1)
            labels[label.strip()] = len(program)
            line = line.strip()
        if line:
            program.append((n, line))
    return labels, program


def encode(index, line, labels):
    parts = line.replace(",", " ").split(None, 1)
    mnem = parts[0].lower()
    args = parts[1] if len(parts) > 1 else ""

    if mnem == "nop":
        return 0

    if mnem in R_FUNCT:
        rd, rs, rt = [reg(x) for x in args.replace(",", " ").split()]
        return (rs << 21) | (rt << 16) | (rd << 11) | R_FUNCT[mnem]

    if mnem in ("lw", "sw"):
        m = re.fullmatch(r"\s*(\S+?)\s*,?\s*(-?\w+)?\s*\(\s*(\S+?)\s*\)\s*", args)
        if not m:
            raise ValueError(f"formato esperado: {mnem} $rt, offset($rs)")
        rt = reg(m.group(1))
        offset = num(m.group(2)) if m.group(2) else 0
        rs = reg(m.group(3))
        return (OPCODE[mnem] << 26) | (rs << 21) | (rt << 16) | imm16(offset)

    if mnem == "beq":
        rs, rt, target = [x for x in args.replace(",", " ").split()]
        if target in labels:
            offset = labels[target] - (index + 1)
        else:
            offset = num(target)
        return (OPCODE["beq"] << 26) | (reg(rs) << 21) | (reg(rt) << 16) | imm16(offset)

    if mnem == "j":
        target = args.strip()
        addr = labels[target] if target in labels else num(target) >> 2
        return (OPCODE["j"] << 26) | (addr & 0x3FFFFFF)

    raise ValueError(f"instruccion no soportada: {mnem}")


def assemble(lines):
    labels, program = parse(lines)
    words = []
    for index, (n, line) in enumerate(program):
        try:
            words.append(encode(index, line, labels))
        except (ValueError, KeyError) as e:
            raise SystemExit(f"linea {n}: {line!r} -> {e}")
    return words


def main():
    if len(sys.argv) < 2:
        raise SystemExit("uso: python asm2bin.py programa.asm [salida] [--hex]")
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    use_hex = "--hex" in sys.argv
    src = Path(args[0])
    out = Path(args[1]) if len(args) > 1 else Path("mem/instruction_memory.txt")

    words = assemble(src.read_text(encoding="utf-8").splitlines())
    if len(words) > DEPTH:
        print(f"aviso: {len(words)} instrucciones, la memoria solo tiene {DEPTH}")
    words += [0] * (DEPTH - len(words))

    fmt = "{:08x}" if use_hex else "{:032b}"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text("\n".join(fmt.format(w) for w in words) + "\n")
    print(f"{out} generado")


if __name__ == "__main__":
    main()
