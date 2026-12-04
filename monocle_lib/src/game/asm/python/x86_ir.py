from dataclasses import dataclass
from lark import ParseTree, Token
from enum import IntEnum, auto
import procedure


REGISTER_NAMES = {
    "EAX", "EBX", "ECX", "EDX",
    "ESI", "EDI", "EBP", "ESP",
    "AX", "BX", "CX", "DX",
    "SI", "DI", "BP", "SP",
    "AL", "AH", "BL", "BH",
    "CL", "CH", "DL", "DH",
    "CS", "DS", "ES", "FS", "GS", "SS",
} | {f"XMM{i}" for i in range(8)}

# pulled from http://www.unixwiz.net/techtips/x86-jumps.html
JUMP_MNEMONICS = {
    "JO", "JNO", "JS", "JNS",
    "JE", "JZ", "JNE", "JNZ",
    "JB", "JNB", "JAE", "JNAE", "JC", "JNC",
    "JA", "JNA", "JBE", "JNBE",
    "JL", "JNL", "JGE", "JNGE",
    "JG", "JNG", "JNL", "JNLE",
    "JP", "JPE", "JNP", "JPO",
    "JCXZ", "JECXZ",
}


class Operand(IntEnum):
    REG = auto(),
    MEM = auto(),
    IMM = auto(),
    SYMBOL = auto(),
    x87 = auto()


# read/write
class Access(IntEnum):
    R = auto()
    W = auto()
    RW = auto()
    NONE = auto()


class OperandDesc:
    allowed: set[Operand]
    access: Access


class InstructionDesc:
    operands: list[OperandDesc]
    reads: set[str]
    writes: set[str]
    x87_pop: int | None = None
    x87_push: int | None = None


JUMP_DESC = InstructionDesc(
    operands=[OperandDesc(allowed={Operand.SYMBOL}, access=Access.NONE)],
    reads=set(),
    writes=set(),
)

allowed_instructions = {
    "ADD"
}


@dataclass
class Register:
    name: str


@dataclass
class X87Register:
    index: int


@dataclass
class Immediate:
    val: int


@dataclass
class BinaryExpr:
    op: str
    left: "Expr"
    right: "Expr"


Expr = Register | Immediate | BinaryExpr


@dataclass
class Memory:
    size: str | None
    address: Expr


@dataclass
class JmpLabel:
    name: str


@dataclass
class Instruction:
    mnemonic: str
    operands: list[Memory | Register | Immediate | X87Register | JmpLabel]
    qualifier: str | None = None  # short/near/far


@dataclass
class Statement:
    line: int
    content: Instruction | JmpLabel


class IrGeneratorError(Exception):
    pass


SubTree = list[Token | ParseTree]


# create an instance for a whole procedure, then feed one tree at a time to convert_tree_to_ir
class ProcIrGenerator:
    def __init__(self):
        self.jump_labels = set()
        self._cur_statement: procedure.X86Statement = None

    def _create_err(self, err_str: str) -> IrGeneratorError:
        return IrGeneratorError(f"Error on line {self._cur_statement} '{self._cur_statement.raw}': {err_str}")

    def resolve_number(self, s: str) -> int:
        if s[-1] == "H":
            return int(s[:-1], 16)
        return int(s)

    def resolve_expression(self, tree: ParseTree) -> Expr:
        pass

    def resolve_ident(self, s: str):
        if s in REGISTER_NAMES:
            return Register(s)
        if s in self.jump_labels:
            return JmpLabel(s)
        raise self._create_err(f"unrecognized identifier '{s}'")

    def resolve_x87_reg(self, token: Token) -> X87Register:
        pass

    def resolve_instruction(self, parts: SubTree) -> Instruction:
        pass

    def convert_statement_to_ir(self, statement: procedure.X86Statement) -> Statement:
        self._cur_statement = statement
        tree = statement.tree
        if tree.data == "instruction":
            return self.resolve_instruction(tree.children)
        elif tree.data == "jump_label":
            pass
        else:
            raise self._create_err(f"unsupported token '{str(tree.data)}'")
