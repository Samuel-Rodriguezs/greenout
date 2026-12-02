local v = require("jogo_velha")
local j = v.novo()
assert(v.jogar(j, 5) and j.vez == "O")
local r, e = v.jogar(j, 5); assert(r == nil and e == "casa ocupada")
r, e = v.jogar(j, 10); assert(r == nil and e == "posição inválida")
v.jogar(j, 1); v.jogar(j, 2); v.jogar(j, 3); v.jogar(j, 8)
-- vitória por coluna
j = v.novo()
for _, p in ipairs{1, 2, 4, 3, 7} do v.jogar(j, p) end
assert(v.vencedor(j) == "X")
r, e = v.jogar(j, 9); assert(r == nil and e == "jogo encerrado")
assert(v.texto(j) == "XOO\nX..\nX..")
-- IA bloqueia
j = v.novo()
for _, p in ipairs{1, 5, 2} do v.jogar(j, p) end
assert(v.melhor_jogada(j) == 3)
-- IA vence quando pode
j = v.novo()
for _, p in ipairs{1, 4, 2, 5} do v.jogar(j, p) end
assert(v.melhor_jogada(j) == 3)
-- IA contra IA sempre empata
j = v.novo()
while not v.vencedor(j) and not v.cheio(j) do v.jogar(j, v.melhor_jogada(j)) end
assert(v.vencedor(j) == nil and v.cheio(j))
print("ok")
