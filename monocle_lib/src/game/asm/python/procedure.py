import re
from dataclasses import dataclass
import grammar
from lark import LarkError, ParseTree

SYMBOL = r"[A-Za-z_.$?@][A-Za-z0-9_.$?@]*"

PROC_RE = re.compile(
    rf"^[^\S;]*(?P<name>{SYMBOL})\s+PROC\b",
    re.IGNORECASE,
)

ENDP_RE = re.compile(
    rf"^[^\S;]*(?P<name>{SYMBOL})\s+ENDP\b",
    re.IGNORECASE,
)


@dataclass
# instruction or jump label
class X86Statement:
    raw: str
    line_number: int
    tree: ParseTree  # created from uppercase string


@dataclass
class Procedure:
    name: str
    start_line: int
    end_line: int
    body: list[X86Statement]


def find_procedures(source: str) -> list[Procedure]:
    lines = source.splitlines()
    procs = []
    cur_proc: Procedure = None

    for i, line in enumerate(lines, start=1):
        stripped = line.split(';', maxsplit=1)[0].strip()
        if len(stripped) == 0:
            continue
        proc_match = PROC_RE.match(line)
        endp_match = ENDP_RE.match(line)

        if proc_match:
            if cur_proc is not None:
                raise SyntaxError(f"Line {i}: nested PROC")
            cur_proc = Procedure(
                name=proc_match.group("name"),
                start_line=i,
                end_line=i,
                body=[],
            )
        elif endp_match:
            if cur_proc is None:
                raise SyntaxError(f"Line {i}: ENDP without PROC")
            if cur_proc.name.upper() != endp_match.group("name").upper():
                raise SyntaxError(f"Line {i}: ENDP for different function than PROC")
            cur_proc.end_line = i
            procs.append(cur_proc)
            cur_proc = None
        elif cur_proc is not None:
            cur_proc.body.append(X86Statement(raw=line, line_number=i, tree=None))

    return procs


# populate the tree
def parse_procedure(proc: Procedure, print_each_line: bool) -> list[ParseTree]:
    for part in proc.body:
        try:
            part.tree = grammar.parser.parse(part.raw.upper())
            if print_each_line:
                print(f"Tree for line '{part.raw}':")
                print(part.tree.pretty())
        except LarkError as ex:
            raise SyntaxError(
                f"Error on line {part.line_number}: with content '{part.raw}': {str(ex)}") from ex
