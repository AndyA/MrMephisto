# BeebAsm source beautifier

[`bin/beebasm_beautify.py`](bin/beebasm_beautify.py) is a dependency-free
Python formatter for BeebAsm source. It applies the conventions below while
leaving quoted strings and comments out of code-token formatting. It does not
invoke BeebAsm or validate that the input assembles.

## Usage

```sh
python3 bin/beebasm_beautify.py source.asm
python3 bin/beebasm_beautify.py --write source.asm
python3 bin/beebasm_beautify.py --check source.asm
```

By default, formatted output for a changed file is written to stdout.
`--write` modifies the input file in place. `--check` does not write and exits
with status 1 if formatting changes are needed. Multiple files can be given
with `--write` or `--check`. A single `-` reads source from stdin and writes
formatted output to stdout.

## Formatting

- Uses four-space indentation for statements and nested blocks. Labels and
  block delimiters align with their enclosing level.
- Adds spaces around recognized binary arithmetic, comparison, shift, and
  bitwise operators. Unary operators stay attached to their operands.
- Places one space after commas.
- Consecutive lines with trailing comments align their comment markers to the
  longest code line in that run. Comment markers inside quoted strings are
  not treated as comments. Both `;` and `\` comment markers are recognized.
- Indents brace blocks and BeebAsm compile-time blocks such as `MACRO`, `IF`,
  `FOR`, `WHILE`, and `REPEAT`.

## Numbered labels

Lowercase-prefixed labels ending in decimal digits are renumbered in source
order for each prefix across the file, using increments of ten. For example,
`.psd1` and `.psd2` become `.psd10` and `.psd20`. References to renamed labels
are updated outside strings and comments. Out-of-order suffixes are reordered
to match declaration order. Prefixes may contain digits, as in `.r32btosr1`;
the final run of digits is the suffix. The extra gaps make it easier to insert
labels.

## String and byte constants

The source's choice of `EQUB` or `EQUS` is preserved, and data lines are never
split. Numeric literals in `EQUB`, `EQUW`, and `EQUD` retain their original
base and spelling. Quoted strings in `EQUB` are rendered as two-digit,
uppercase hexadecimal bytes. For `EQUS`, printable byte literals and quoted
strings are combined into string constants wherever possible; embedded double
quotes use BeebAsm's doubled-quote form. Decimal, `&`-hex, and `%`-binary byte
literals are recognized. Non-literal expressions and numeric values outside
the byte range are left unchanged.
