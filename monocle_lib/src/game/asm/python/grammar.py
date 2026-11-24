from lark import Lark

MASM_GRAMMAR = r"""
?start: jump_label | instruction

jump_label: IDENT ":"

COMMENT: /;[^\r\n]*/

instruction: jump_instruction | (IDENT operand_list?)

// 1 or two operands
operand_list: operand ("," operand)*

operand: memory
       | x87_register
       | group
       | IDENT
       | NUMBER

// e.g. DWORD PTR DS:[ECX*4+8]
memory: size_directive* _DATA_SEGMENT* "[" (IDENT | expression) "]"

!size_directive: SIZE_TYPE "PTR"i

SIZE_TYPE.2: "BYTE"i
           | "WORD"i
           | "DWORD"i
           | "QWORD"i
           | "XMMWORD"i

_DATA_SEGMENT: "DS:"i

// easier to explicitly lay out the jump instructions
!jump_instruction: JUMP_TYPE ("SHORT"i | "NEAR"i | "FAR"i)? IDENT

// JMP, JB, JAE, etc. longest is JECXZ
?JUMP_TYPE.2: /[jJ][a-zA-Z]{,5}/

?group: "(" expression ")"

expression: sum | product

!sum.2: expression_part ("+" | "-") expression_part

!product: expression_part "*" expression_part

// things that can actually go into a sum/product expression
?expression_part: IDENT | NUMBER | group | expression

// e.g. 'ST(3)' or just 'ST'
x87_register: "ST"i ("(" NUMBER* ")")*

// registers, jump labels, instruction mnemonics
IDENT: /[A-Za-z_.$?@][A-Za-z0-9_.$?@]*/

NUMBER: /(?:[0-9][0-9A-Fa-f]*[hH]|[0-9]+)/

%import common.WS_INLINE
%ignore WS_INLINE
%ignore COMMENT
"""

parser = Lark(MASM_GRAMMAR, parser="lalr")
