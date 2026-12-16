#!/usr/bin/env python3
"""Opinionated, conservative formatter for BeebAsm source."""

from __future__ import annotations

import argparse
import re
import sys
from collections import defaultdict
from pathlib import Path

_TOKEN_RE = re.compile(
    r'"(?:[^"]|"")*"|\'(?:[^\']|\'\')*\'|&[0-9A-Fa-f]+|%[01]+|'
    r"[A-Za-z_][A-Za-z0-9_$]*|\d+|<<|>>|<=|>=|<>|==|!=|[+\-*/=<>(),:#]|\S"
)
_LABEL_RE = re.compile(r"^\s*\.?([A-Za-z_][A-Za-z0-9_]*)\s*:?\s*$")
_NUMBERED_LABEL_RE = re.compile(r"^([a-z][A-Za-z_]*?)(\d+)$")
_BYTE_DATA_RE = re.compile(
    r"^(\s*)(\.?[A-Za-z_]\w*)?\s*(EQUB|EQUS)\b(.*)$", re.IGNORECASE
)
_NUMBER_RE = re.compile(r"(?:&([0-9A-Fa-f]+)|%([01]+)|(\d+))\Z")
_STRING_RE = re.compile(r'"((?:""|[^"])*)"')

_INSTRUCTIONS_AND_DIRECTIVES = {
    "ADC",
    "AND",
    "ASL",
    "BCC",
    "BCS",
    "BEQ",
    "BIT",
    "BMI",
    "BNE",
    "BPL",
    "BRK",
    "BVC",
    "BVS",
    "CLC",
    "CLD",
    "CLI",
    "CLV",
    "CMP",
    "CPX",
    "CPY",
    "DEC",
    "DEX",
    "DEY",
    "EOR",
    "INC",
    "INX",
    "INY",
    "JMP",
    "JSR",
    "LDA",
    "LDX",
    "LDY",
    "LSR",
    "NOP",
    "ORA",
    "PHA",
    "PHP",
    "PLA",
    "PLP",
    "ROL",
    "ROR",
    "RTI",
    "RTS",
    "SBC",
    "SEC",
    "SED",
    "SEI",
    "STA",
    "STX",
    "STY",
    "TAX",
    "TAY",
    "TSX",
    "TXA",
    "TXS",
    "TYA",
    "ANC",
    "ALR",
    "ARR",
    "AXS",
    "DCP",
    "ISC",
    "LAS",
    "LAX",
    "RLA",
    "RRA",
    "SAX",
    "SHX",
    "SHY",
    "SLO",
    "SRE",
    "TAS",
    "ORG",
    "CLEAR",
    "SAVE",
    "PUTFILE",
    "COPYBLOCK",
    "EQUB",
    "EQUW",
    "EQUD",
    "EQUS",
    "EQUP",
    "EQUF",
    "INCLUDE",
    "INCBIN",
    "LOAD",
    "SKIP",
    "ALIGN",
    "ASSERT",
    "GUARD",
    "MACRO",
    "ENDMACRO",
    "IF",
    "IFDEF",
    "IFNDEF",
    "ELIF",
    "ELSE",
    "ENDIF",
    "FOR",
    "NEXT",
    "WHILE",
    "ENDWHILE",
    "REPEAT",
    "UNTIL",
    "ERROR",
    "PRINT",
    "OPT",
    "CPU",
    "LIBRARY",
}

_BINARY_OPERATORS = {
    "+",
    "-",
    "*",
    "/",
    "=",
    "==",
    "!=",
    "<>",
    "<",
    ">",
    "<=",
    ">=",
    "<<",
    ">>",
    "AND",
    "OR",
    "EOR",
}
_OPEN_BLOCKS = {"MACRO", "IF", "IFDEF", "IFNDEF", "FOR", "WHILE", "REPEAT"}
_CLOSE_BLOCKS = {"ENDMACRO", "ENDIF", "NEXT", "ENDWHILE", "UNTIL"}
_MIDDLE_BLOCKS = {"ELSE", "ELIF"}


def split_comment(line: str) -> tuple[str, str]:
    """Split at the first assembly comment marker outside a quoted string."""
    quote: str | None = None
    index = 0
    while index < len(line):
        char = line[index]
        if quote:
            if char == quote:
                if index + 1 < len(line) and line[index + 1] == quote:
                    index += 2
                    continue
                quote = None
        elif char in "\"'":
            quote = char
        elif char in ";\\":
            return line[:index], line[index:]
        index += 1
    return line, ""


def _tokens(code: str) -> list[re.Match[str]]:
    return list(_TOKEN_RE.finditer(code))


def _can_end_operand(token: re.Match[str]) -> bool:
    value = token.group()
    return (
        value[0] in "\"'&%0123456789"
        or value[0].isalpha()
        or value[0] == "_"
        or value in {")", "]", "*"}
    )


def _can_start_operand(token: re.Match[str]) -> bool:
    value = token.group()
    return (
        value[0] in "\"'&%0123456789"
        or value[0].isalpha()
        or value[0] == "_"
        or value in {"(", "#", "+", "-", "<", ">"}
    )


def _binary_operator_indexes(tokens: list[re.Match[str]]) -> set[int]:
    result: set[int] = set()
    for index, token in enumerate(tokens):
        value = token.group()
        if value.upper() not in _BINARY_OPERATORS:
            continue
        if index == 0 or index + 1 == len(tokens):
            continue
        previous = tokens[index - 1]
        following = tokens[index + 1]
        if not _can_end_operand(previous) or not _can_start_operand(following):
            continue
        if value in {"<", ">"} and previous.group() in {"#", "(", ",", ":"}:
            continue
        result.add(index)
    return result


def _format_code(code: str) -> str:
    tokens = _tokens(code)
    if not tokens:
        return ""
    binary = _binary_operator_indexes(tokens)
    output = ""
    previous_index: int | None = None
    previous_token: re.Match[str] | None = None

    for index, token in enumerate(tokens):
        if previous_token is None:
            gap = code[: token.start()]
        else:
            gap = code[previous_token.end() : token.start()]

        if token.group() == ",":
            output = output.rstrip()
        elif (
            previous_token
            and previous_token.group() == ","
            or index in binary
            or (previous_index is not None and previous_index in binary)
        ):
            output = output.rstrip() + " "
        else:
            output += gap

        output += token.group()
        previous_index = index
        previous_token = token

    return output.strip()


def _split_operands(text: str) -> list[str]:
    operands: list[str] = []
    start = 0
    depth = 0
    quote: str | None = None
    index = 0
    while index < len(text):
        char = text[index]
        if quote:
            if char == quote:
                if index + 1 < len(text) and text[index + 1] == quote:
                    index += 2
                    continue
                quote = None
        elif char in "\"'":
            quote = char
        elif char in "([":
            depth += 1
        elif char in ")]":
            depth = max(0, depth - 1)
        elif char == "," and depth == 0:
            operands.append(text[start:index].strip())
            start = index + 1
        index += 1
    operands.append(text[start:].strip())
    return operands


def _byte_value(operand: str) -> int | None:
    match = _NUMBER_RE.fullmatch(operand.strip())
    if not match:
        return None
    if match.group(1):
        return int(match.group(1), 16)
    if match.group(2):
        return int(match.group(2), 2)
    return int(match.group(3), 10)


def _format_byte_data(code: str) -> str:
    match = _BYTE_DATA_RE.match(code)
    if not match:
        return code
    indentation, label, directive, operand_text = match.groups()
    operands = _split_operands(operand_text)
    if not operand_text.strip() or not operands:
        return code

    formatted: list[str] = []
    string_run: list[str] = []

    def flush_string_run() -> None:
        if string_run:
            value = "".join(string_run).replace('"', '""')
            formatted.append('"' + value + '"')
            string_run.clear()

    if directive.upper() == "EQUB":
        for operand in operands:
            value = _byte_value(operand)
            if value is not None and 0 <= value <= 0xFF:
                formatted.append(f"&{value:02X}")
                continue

            string_match = _STRING_RE.fullmatch(operand)
            if string_match:
                value = string_match.group(1).replace('""', '"')
                if value and all(ord(char) <= 0xFF for char in value):
                    formatted.extend(f"&{ord(char):02X}" for char in value)
                    continue
            formatted.append(operand)
    else:
        for operand in operands:
            value = _byte_value(operand)
            if value is not None and 0 <= value <= 0xFF:
                if 0x20 <= value <= 0x7E:
                    string_run.append(chr(value))
                else:
                    flush_string_run()
                    formatted.append(f"&{value:02X}")
                continue

            string_match = _STRING_RE.fullmatch(operand)
            if string_match:
                value = string_match.group(1).replace('""', '"')
                if all(ord(char) <= 0xFF for char in value):
                    string_run.append(value)
                    continue

            flush_string_run()
            formatted.append(operand)
        flush_string_run()

    prefix = indentation + (label + " " if label else "")
    return prefix + directive + " " + ", ".join(formatted)


def _label_declaration(code: str) -> str | None:
    match = _LABEL_RE.fullmatch(code)
    if not match:
        return None
    label = match.group(1)
    if (
        not code.strip().startswith(".")
        and label.upper() in _INSTRUCTIONS_AND_DIRECTIVES
    ):
        return None
    return label


def _replace_symbols(code: str, replacements: dict[str, str]) -> str:
    if not replacements:
        return code
    output: list[str] = []
    index = 0
    while index < len(code):
        char = code[index]
        if char in "\"'":
            quote = char
            start = index
            index += 1
            while index < len(code):
                if code[index] == quote:
                    if index + 1 < len(code) and code[index + 1] == quote:
                        index += 2
                        continue
                    index += 1
                    break
                index += 1
            output.append(code[start:index])
            continue

        dot = (
            char == "."
            and index + 1 < len(code)
            and (code[index + 1].isalpha() or code[index + 1] == "_")
        )
        token_start = index + 1 if dot else index
        token_match = re.match(r"[A-Za-z_][A-Za-z0-9_]*", code[token_start:])
        if token_match:
            name = token_match.group()
            if index == 0 or not (code[index - 1].isalnum() or code[index - 1] == "_"):
                output.append("." if dot else "")
                output.append(replacements.get(name, name))
                index = token_start + len(name)
                continue
        output.append(char)
        index += 1
    return "".join(output)


def renumber_local_symbols(lines: list[str]) -> list[str]:
    """Renumber lower-case local labels with numeric suffixes in source order."""
    declarations: dict[str, list[str]] = defaultdict(list)

    for line in lines:
        code, _ = split_comment(line)
        label = _label_declaration(code.strip())
        numbered = _NUMBERED_LABEL_RE.fullmatch(label or "")
        if numbered:
            prefix, _ = numbered.groups()
            group = declarations[prefix]
            if label not in group:
                group.append(label)

    replacements: dict[str, str] = {}
    for prefix, names in declarations.items():
        if len(names) != len(set(names)):
            continue
        replacements.update(
            {name: f"{prefix}{(index + 1) * 10}" for index, name in enumerate(names)}
        )

    result: list[str] = []
    for line in lines:
        code, comment = split_comment(line)
        result.append(_replace_symbols(code, replacements) + comment)
    return result


def _block_keyword(code: str) -> str:
    match = re.match(r"\s*([A-Za-z_][A-Za-z0-9_]*)", code)
    return match.group(1).upper() if match else ""


def _brace_counts(code: str) -> tuple[int, int]:
    opens = closes = 0
    quote: str | None = None
    index = 0
    while index < len(code):
        char = code[index]
        if quote:
            if char == quote:
                if index + 1 < len(code) and code[index + 1] == quote:
                    index += 2
                    continue
                quote = None
        elif char in "\"'":
            quote = char
        elif char == "{":
            opens += 1
        elif char == "}":
            closes += 1
        index += 1
    return opens, closes


def beautify(source: str) -> str:
    """Format source while preserving strings, comments and assembler meaning."""
    had_final_newline = source.endswith(("\n", "\r"))
    lines = source.splitlines()
    lines = renumber_local_symbols(lines)

    formatted: list[tuple[str, str, bool]] = []
    depth = 0
    for raw_line in lines:
        code, comment = split_comment(raw_line)
        stripped = code.strip()
        if not stripped:
            if comment:
                formatted.append((" " * (4 * depth), comment.strip(), False))
            else:
                formatted.append(("", "", False))
            continue

        code = _format_code(_format_byte_data(code))
        keyword = _block_keyword(code)
        closing_directive = keyword in _CLOSE_BLOCKS
        middle_directive = keyword in _MIDDLE_BLOCKS
        starts_closing_brace = code.startswith("}")
        if closing_directive or starts_closing_brace:
            depth = max(0, depth - 1)

        label = _label_declaration(code)
        if code in {"{", "}"} or label:
            indent = 4 * depth
        elif middle_directive:
            indent = 4 * max(1, depth - 1)
        elif keyword in _OPEN_BLOCKS or keyword in _CLOSE_BLOCKS:
            indent = 4 * depth
        else:
            indent = 4 * max(1, depth)
        formatted.append((" " * indent + code, comment.strip(), bool(comment)))

        if keyword in _OPEN_BLOCKS:
            depth += 1
        elif middle_directive:
            continue
        else:
            opens, closes = _brace_counts(code)
            if starts_closing_brace:
                closes = max(0, closes - 1)
            depth = max(0, depth + opens - closes)

    # Align consecutive trailing comments after the code has been formatted.
    index = 0
    while index < len(formatted):
        if not formatted[index][2]:
            index += 1
            continue
        end = index
        while end < len(formatted) and formatted[end][2]:
            end += 1
        column = max(len(formatted[row][0]) for row in range(index, end))
        for row in range(index, end):
            code, comment, _ = formatted[row]
            formatted[row] = (code.ljust(column), comment, True)
        index = end

    output_lines = [
        code + (" " + comment if has_trailing else comment)
        for code, comment, has_trailing in formatted
    ]
    result = "\n".join(output_lines)
    return result + ("\n" if had_final_newline else "")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "files", nargs="+", help="BeebAsm source file(s), or - for stdin"
    )
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument(
        "-w", "--write", action="store_true", help="rewrite input file(s)"
    )
    mode.add_argument(
        "--check", action="store_true", help="fail if any file needs formatting"
    )
    args = parser.parse_args(argv)

    if "-" in args.files and (len(args.files) != 1 or args.write or args.check):
        parser.error("stdin can only be used alone, without --write or --check")
    if len(args.files) > 1 and not (args.write or args.check):
        parser.error("multiple files require --write or --check")

    changed = False
    for filename in args.files:
        if filename == "-":
            print(beautify(sys.stdin.read()), end="")
            continue
        path = Path(filename)
        original = path.read_text()
        result = beautify(original)
        if result == original:
            continue
        changed = True
        if args.check:
            print(f"Would reformat: {path}", file=sys.stderr)
        elif args.write:
            path.write_text(result)
        else:
            print(result, end="")
    return 1 if args.check and changed else 0


if __name__ == "__main__":
    raise SystemExit(main())
