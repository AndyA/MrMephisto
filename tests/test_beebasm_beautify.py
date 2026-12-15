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

    def test_stringifies_printable_equb_runs_and_escapes_quotes(self):
        source = 'EQUB &41, &42, &22, &43, &1B ; "preview"\n'
        expected = '    EQUB "AB""C", &1B ; "preview"\n'
        self.assertEqual(beautify(source), expected)

    def test_preserves_unary_operators_and_quoted_comments(self):
        source = 'LDA #<start+width*2-&03 ; value+1\nEQUS "a;b"\n'
        expected = (
            "    LDA #<start + width * 2 - &03 ; value+1\n"
            '    EQUS "a;b"\n'
        )
        self.assertEqual(beautify(source), expected)

    def test_indents_brace_blocks_and_is_idempotent(self):
        source = "{\nEQUB &41\n}\n"
        formatted = "{\n    EQUB \"A\"\n}\n"
        self.assertEqual(beautify(source), formatted)
        self.assertEqual(beautify(formatted), formatted)

    def test_indents_compile_time_blocks_and_formats_location_assignment(self):
        source = "*=&1900\nMACRO FOO, X\nIF X\nEQUB &41\nELSE\nEQUB &42\nENDIF\nENDMACRO\n"
        expected = (
            "    * = &1900\n"
            "MACRO FOO, X\n"
            "    IF X\n"
            "        EQUB \"A\"\n"
            "    ELSE\n"
            "        EQUB \"B\"\n"
            "    ENDIF\n"
            "ENDMACRO\n"
        )
        self.assertEqual(beautify(source), expected)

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
