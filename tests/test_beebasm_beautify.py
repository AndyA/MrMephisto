import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

from bin.beebasm_beautify import beautify

SCRIPT = Path(__file__).resolve().parents[1] / "bin" / "beebasm_beautify.py"


class BeautifierTests(unittest.TestCase):
    def test_formats_spacing_and_aligns_consecutive_trailing_comments(self):
        source = ".demo\n LDA #&01 ; one\n ADC #&02 ; longer\n"
        expected = (
            ".demo\n"
            "    LDA #&01 ; one\n"
            "    ADC #&02 ; longer\n"
        )
        self.assertEqual(beautify(source), expected)

    def test_renumbers_out_of_order_local_symbols_and_references(self):
        source = ".routine\n.loop2\n BNE loop2\n.loop1\n BNE loop1\n"
        expected = (
            ".routine\n"
            ".loop10\n"
            "    BNE loop10\n"
            ".loop20\n"
            "    BNE loop20\n"
        )
        self.assertEqual(beautify(source), expected)

    def test_renumbers_labels_with_digits_in_their_prefix(self):
        source = (
            '.r32btosr1\n BCC r32btosr2 ; r32btosr1\n'
            '.r32btosr2\n BNE r32btosr1\n'
            '.r16btosr5\n EQUS "r32btosr1"\n'
        )
        expected = (
            '.r32btosr10\n    BCC r32btosr20 ; r32btosr1\n'
            '.r32btosr20\n    BNE r32btosr10\n'
            '.r16btosr10\n    EQUS "r32btosr1"\n'
        )
        self.assertEqual(beautify(source), expected)
        self.assertEqual(beautify(expected), expected)

    def test_equb_keeps_hex_bytes_and_preserves_directive(self):
        source = 'EQUB &41, &42, &22, &43, &1B ; "preview"\n'
        expected = '    EQUB &41, &42, &22, &43, &1B ; "preview"\n'
        self.assertEqual(beautify(source), expected)

    def test_data_directives_preserve_literal_bases_and_expressions(self):
        source = (
            "EQUB 1,%001010,&0a,value,1+2,&100\n"
            'EQUS &41,%01000010,067,&0a,0,"text",value,1+2,&100\n'
            "data EQUW 256,%0001,&abCD,value+2\n"
            "EQUD 65536,%1010,&abcdef,value+4\n"
        )
        expected = (
            "    EQUB 1, %001010, &0a, value, 1 + 2, &100\n"
            '    EQUS &41, %01000010, 067, &0a, 0, "text", value, 1 + 2, &100\n'
            "    data EQUW 256, %0001, &abCD, value + 2\n"
            "    EQUD 65536, %1010, &abcdef, value + 4\n"
        )
        self.assertEqual(beautify(source), expected)
        self.assertEqual(beautify(expected), expected)

    def test_equb_strings_become_hex_bytes_without_splitting_line(self):
        source = 'data EQUB &11, "Escape", 0 ; message\nEQUS &43, &1B\n'
        expected = (
            "    data EQUB &11, &45, &73, &63, &61, &70, &65, 0 ; message\n"
            "    EQUS &43, &1B\n"
        )
        self.assertEqual(beautify(source), expected)

    def test_equs_merges_strings_without_changing_numeric_operands(self):
        source = 'EQUS "A", "B", &41, "C", "D", &1b, value\n'
        expected = '    EQUS "AB", &41, "CD", &1b, value\n'
        self.assertEqual(beautify(source), expected)
        self.assertEqual(beautify(expected), expected)

    def test_preserves_unary_operators_and_quoted_comments(self):
        source = 'LDA #<start+width*2-&03 ; value+1\nEQUS "a;b"\n'
        expected = (
            "    LDA #<start + width * 2 - &03 ; value+1\n"
            '    EQUS "a;b"\n'
        )
        self.assertEqual(beautify(source), expected)

    def test_indents_brace_blocks_and_is_idempotent(self):
        source = "{\nEQUB &41\n}\n"
        formatted = "{\n    EQUB &41\n}\n"
        self.assertEqual(beautify(source), formatted)
        self.assertEqual(beautify(formatted), formatted)

    def test_indents_compile_time_blocks_and_formats_location_assignment(self):
        source = "*=&1900\nMACRO FOO, X\nIF X\nEQUB &41\nELSE\nEQUB &42\nENDIF\nENDMACRO\n"
        expected = (
            "    * = &1900\n"
            "MACRO FOO, X\n"
            "    IF X\n"
            "        EQUB &41\n"
            "    ELSE\n"
            "        EQUB &42\n"
            "    ENDIF\n"
            "ENDMACRO\n"
        )
        self.assertEqual(beautify(source), expected)

    def test_single_line_loop_does_not_indent_following_labels(self):
        source = 'FOR unused_key, 1, 14: HBS ": NEXT": NEXT\n.routine\nRTS\n'
        expected = (
            'FOR unused_key, 1, 14: HBS ": NEXT": NEXT\n'
            ".routine\n"
            "    RTS\n"
        )
        self.assertEqual(beautify(source), expected)
        self.assertEqual(beautify(expected), expected)

    def test_inline_block_directives_update_nested_indentation(self):
        source = (
            'MACRO TEST\nFOR outer, 1, 2\n'
            'FOR inner, 1, 2: EQUS "x:y": NEXT ; loop\n'
            'EQUS "NEXT: FOR"\n'
            'FOR third, 1, 2: FOR fourth, 1, 2\n'
            'EQUB third\nNEXT: NEXT\nEQUB 0\nNEXT\nENDMACRO\n.after\n'
        )
        expected = (
            'MACRO TEST\n    FOR outer, 1, 2\n'
            '        FOR inner, 1, 2: EQUS "x:y": NEXT ; loop\n'
            '        EQUS "NEXT: FOR"\n'
            '        FOR third, 1, 2: FOR fourth, 1, 2\n'
            '                EQUB third\n            NEXT: NEXT\n'
            '        EQUB 0\n    NEXT\nENDMACRO\n.after\n'
        )
        self.assertEqual(beautify(source), expected)
        self.assertEqual(beautify(expected), expected)

    def test_commented_inline_closer_does_not_close_loop(self):
        source = "FOR i, 1, 2 ; : NEXT\n.loop\nNEXT\n.after\n"
        expected = "FOR i, 1, 2 ; : NEXT\n    .loop\nNEXT\n.after\n"
        self.assertEqual(beautify(source), expected)

    def test_inline_if_and_loop_after_another_statement(self):
        source = (
            "IF 1: EQUB 1: ENDIF\n"
            "EQUB 0: FOR i, 1, 2\n"
            "EQUB i\nNEXT\n.after\n"
        )
        expected = (
            "IF 1: EQUB 1: ENDIF\n"
            "    EQUB 0: FOR i, 1, 2\n"
            "    EQUB i\nNEXT\n.after\n"
        )
        self.assertEqual(beautify(source), expected)
        self.assertEqual(beautify(expected), expected)

    def test_renumbering_continues_across_named_helper_entries(self):
        source = (
            ".routine\n.loop2\n    BNE loop2\n"
            ".helper\n    RTS\n"
            ".loop1\n    BNE loop1\n"
        )
        expected = (
            ".routine\n.loop10\n    BNE loop10\n"
            ".helper\n    RTS\n"
            ".loop20\n    BNE loop20\n"
        )
        self.assertEqual(beautify(source), expected)

    def test_check_and_write_cli_modes(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "source.asm"
            path.write_text("RTS\n")
            check = subprocess.run(
                [sys.executable, str(SCRIPT), "--check", str(path)],
                capture_output=True,
                text=True,
                check=False,
            )
            self.assertEqual(check.returncode, 1)
            self.assertIn("Would reformat:", check.stderr)

            write = subprocess.run(
                [sys.executable, str(SCRIPT), "--write", str(path)],
                capture_output=True,
                text=True,
                check=False,
            )
            self.assertEqual(write.returncode, 0, write.stderr)
            self.assertEqual(path.read_text(), "    RTS\n")

            check = subprocess.run(
                [sys.executable, str(SCRIPT), "--check", str(path)],
                capture_output=True,
                text=True,
                check=False,
            )
            self.assertEqual(check.returncode, 0, check.stderr)


if __name__ == "__main__":
    unittest.main()
