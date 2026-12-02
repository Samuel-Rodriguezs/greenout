import subprocess
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parent.parent / "shell-lib" / "data_dias_mes.sh"


def executar(args, entrada=""):
    return subprocess.run(["sh", str(SCRIPT), *args], input=entrada,
                          capture_output=True, text=True)


# (argumentos, entrada padrao, saida esperada ou None, codigo de saida)
CASOS = [
    (['2024', '2'], '', '29\n', 0),
    (['2023', '2'], '', '28\n', 0),
    (['2023', '04'], '', '30\n', 0),
    (['2023', '1'], '', '31\n', 0),
    (['2023', '09'], '', '30\n', 0),
    (['2023', '12'], '', '31\n', 0),
    (['1900', '2'], '', '28\n', 0),
    (['2023', '13'], '', None, 2),
    (['2023', '0'], '', None, 2),
    (['x', '1'], '', None, 2),
    (['2023'], '', None, 2),
]


class TestDataDiasMes(unittest.TestCase):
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
