local gm = require("gomoku")
local j = gm.novo(9)
assert(gm.jogar(j, 5, 5))
local r, e = gm.jogar(j, 5, 5); assert(r == nil and e == "casa ocupada")
r, e = gm.jogar(j, 0, 3); assert(r == nil and e == "posição inválida")
r, e = gm.jogar(j, 10, 3); assert(r == nil and e == "posição inválida")

-- horizontal
j = gm.novo(9)
for c = 1, 4 do gm.jogar(j, 1, c); gm.jogar(j, 2, c) end
assert(j.vencedor == nil)
gm.jogar(j, 1, 5)
assert(j.vencedor == "X")
r, e = gm.jogar(j, 9, 9); assert(r == nil and e == "jogo encerrado")

-- diagonal contrária
j = gm.novo(9)
local seq = { { 1, 5 }, { 1, 1 }, { 2, 4 }, { 1, 2 }, { 3, 3 }, { 1, 3 }, { 4, 2 }, { 1, 4 } }
for _, p in ipairs(seq) do gm.jogar(j, p[1], p[2]) end
assert(j.vencedor == nil)
gm.jogar(j, 5, 1)
assert(j.vencedor == "X")

-- 4 em linha não vence
j = gm.novo(9)
for c = 1, 4 do gm.jogar(j, 1, c); gm.jogar(j, 3, c) end
assert(j.vencedor == nil and not gm.empate(j))

-- sugestão: vence quando pode, senão bloqueia
j = gm.novo(9)
for c = 1, 4 do gm.jogar(j, 1, c); gm.jogar(j, 3, c) end
local sr, sc = gm.sugerir(j)   -- vez de X: completa 1,5
assert(sr == 1 and sc == 5)
gm.jogar(j, 9, 9)              -- X joga fora; vez de O
sr, sc = gm.sugerir(j)
assert(sr == 3 and sc == 5)    -- O completa a sua linha
-- bloqueio: X tem 5,1..5,4 e O precisa bloquear em 5,5
j = gm.novo(9)
for _, p in ipairs{ { 5, 1 }, { 1, 1 }, { 5, 2 }, { 1, 3 }, { 5, 3 }, { 1, 5 }, { 5, 4 } } do gm.jogar(j, p[1], p[2]) end
sr, sc = gm.sugerir(j)
assert(sr == 5 and sc == 5)

-- tabuleiro pequeno cheio sem vitória: empate
j = gm.novo(2)
for _, p in ipairs{ { 1, 1 }, { 1, 2 }, { 2, 1 }, { 2, 2 } } do gm.jogar(j, p[1], p[2]) end
assert(gm.empate(j))
print("ok")
