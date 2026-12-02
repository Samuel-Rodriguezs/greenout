local c4 = require("conecta4")
local j = c4.novo()
assert(c4.jogar(j, 4) == 6)
assert(c4.jogar(j, 4) == 5 and j.t[5][4] == "O")
local r, e = c4.jogar(j, 8); assert(r == nil and e == "coluna inválida")
r, e = c4.jogar(j, 0); assert(r == nil)

-- vitória vertical
j = c4.novo()
for _, col in ipairs{ 1, 2, 1, 2, 1, 2, 1 } do c4.jogar(j, col) end
assert(j.vencedor == "X")
r, e = c4.jogar(j, 3); assert(r == nil and e == "jogo encerrado")

-- vitória horizontal
j = c4.novo()
for _, col in ipairs{ 1, 1, 2, 2, 3, 3, 4 } do c4.jogar(j, col) end
assert(j.vencedor == "X")

-- vitória diagonal
j = c4.novo()
for _, col in ipairs{ 1, 2, 2, 3, 3, 4, 3, 4, 4, 1, 4 } do c4.jogar(j, col) end
assert(j.vencedor == "X", c4.texto(j))

-- coluna cheia (X O X O X O sem vitória)
j = c4.novo()
for _ = 1, 6 do c4.jogar(j, 1) end
r, e = c4.jogar(j, 1); assert(r == nil and e == "coluna cheia")
local livres = c4.colunas_livres(j)
assert(#livres == 6 and livres[1] == 2)
assert(c4.texto(j):sub(1, 7) == "O......")
assert(not c4.empate(j))
print("ok")
