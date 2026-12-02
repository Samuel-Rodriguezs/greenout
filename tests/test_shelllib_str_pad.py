import subprocess
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parent.parent / "shell-lib" / "str_pad.sh"


def executar(args, entrada=""):
    return subprocess.run(["sh", str(SCRIPT), *args], input=entrada,
                          capture_output=True, text=True)


# (argumentos, entrada padrao, saida esperada ou None, codigo de saida)
CASOS = [
    (['esq', '7', '3', '0'], '', '007\n', 0),
    (['dir', 'ab', '5', '.'], '', 'ab...\n', 0),
    (['centro', 'ab', '6', '*'], '', '**ab**\n', 0),
    (['centro', 'ab', '5', '*'], '', '*ab**\n', 0),
    (['esq', 'abc', '2'], '', 'abc\n', 0),
    (['dir', 'a', '3'], '', 'a  \n', 0),
    (['esq', 'a', 'x'], '', None, 1),
    (['meio', 'a', '3'], '', None, 1),
    (['esq', 'a', '3', 'ab'], '', None, 1),
    (['esq'], '', None, 2),
]


class TestStrPad(unittest.TestCase):
    def test_casos(self):
        for args, entrada, saida, codigo in CASOS:
            with self.subTest(args=args, entrada=entrada):
                r = executar(args, entrada)
                self.assertEqual(r.returncode, codigo, r.stderr)
                if saida is not None:
                    self.assertEqual(r.stdout, saida)

    def test_uso_incorreto_escreve_em_stderr(self):
        for args, entrada, saida, codigo in CASOS:
            if codigo == 2:
                r = executar(args, entrada)
                self.assertEqual(r.stdout, "")
                self.assertNotEqual(r.stderr, "")

    def test_sem_bashismos(self):
        bruto = SCRIPT.read_text()
        self.assertTrue(bruto.startswith("#!/bin/sh\n"))
        texto = "\n".join(l for l in bruto.splitlines() if not l.startswith("#"))
        for proibido in ("[[", "echo -e"):
            self.assertNotIn(proibido, texto)
        palavras = texto.replace(";", " ").split()
        for proibido in ("local", "declare", "source", "function", "typeset"):
            self.assertNotIn(proibido, palavras)


if __name__ == "__main__":
    unittest.main()
