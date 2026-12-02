local s = require("sudoku")
local puzzle = "530070000600195000098000060800060003400803001700020006060000280000419005000080079"
local g = assert(s.parse(puzzle))
assert(g[1][1] == 5 and g[1][3] == 0)
assert(s.valido(g) and not s.completo(g))
assert(s.pode(g, 1, 3, 4) and not s.pode(g, 1, 3, 5) and not s.pode(g, 1, 3, 8))
assert(s.contar_solucoes(g) == 1)
assert(s.resolver(g))
assert(s.completo(g))
assert(s.texto(g):sub(1, 9) == "534678912")
assert(s.texto(g):match("287419635\n345286179$"))

-- entradas inválidas
local r, e = s.parse("123"); assert(r == nil and e == "tamanho inválido")
r, e = s.parse(("x"):rep(81)); assert(r == nil and e == "caractere inválido")
-- aceita '.' e quebras de linha
g = assert(s.parse(puzzle:gsub("0", "."):gsub("(%d%d%d%d%d%d%d%d%d)", "%1\n")))
assert(g[1][3] == 0)

-- conflito
g = assert(s.parse(puzzle))
g[1][3] = 5
assert(not s.valido(g))
g[1][3] = 0

-- sem solução: célula sem candidatos
g = assert(s.parse(("0"):rep(81)))
g[1] = { 0, 1, 2, 3, 4, 5, 6, 7, 8 }
g[2][1] = 9
assert(not s.resolver(g))

-- tabuleiro vazio tem múltiplas soluções e é resolvível
g = assert(s.parse(("0"):rep(81)))
assert(s.contar_solucoes(g, 2) == 2)
assert(s.resolver(g) and s.completo(g))
print("ok")
