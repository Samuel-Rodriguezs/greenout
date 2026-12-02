import subprocess
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parent.parent / "shell-lib" / "val_ipv4.sh"


def executar(args, entrada=""):
    return subprocess.run(["sh", str(SCRIPT), *args], input=entrada,
                          capture_output=True, text=True)


# (argumentos, entrada padrao, saida esperada ou None, codigo de saida)
CASOS = [
    (['192.168.0.1'], '', '', 0),
    (['0.0.0.0'], '', '', 0),
    (['255.255.255.255'], '', '', 0),
    (['256.1.1.1'], '', '', 1),
    (['1.2.3'], '', '', 1),
    (['1.2.3.4.5'], '', '', 1),
    (['01.2.3.4'], '', '', 1),
    (['1.2.3.'], '', '', 1),
    (['.1.2.3'], '', '', 1),
    (['1..2.3'], '', '', 1),
    (['a.b.c.d'], '', '', 1),
    ([''], '', '', 1),
    (['1.2.3.4444'], '', '', 1),
    ([], '', None, 2),
]


class TestValIpv4(unittest.TestCase):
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
