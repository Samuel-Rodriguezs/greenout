import subprocess
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parent.parent / "shell-lib" / "data_diff_dias.sh"


def executar(args, entrada=""):
    return subprocess.run(["sh", str(SCRIPT), *args], input=entrada,
                          capture_output=True, text=True)


# (argumentos, entrada padrao, saida esperada ou None, codigo de saida)
CASOS = [
    (['2024-01-01', '2024-01-02'], '', '1\n', 0),
    (['2024-01-01', '2024-12-31'], '', '365\n', 0),
    (['2023-01-01', '2024-01-01'], '', '365\n', 0),
    (['2024-01-01', '2025-01-01'], '', '366\n', 0),
    (['2024-03-01', '2024-02-01'], '', '-29\n', 0),
    (['2024-05-05', '2024-05-05'], '', '0\n', 0),
    (['1900-01-01', '2000-01-01'], '', '36524\n', 0),
    (['2024-02-30', '2024-03-01'], '', None, 1),
    (['2024-01-01'], '', None, 2),
]


class TestDataDiffDias(unittest.TestCase):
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
