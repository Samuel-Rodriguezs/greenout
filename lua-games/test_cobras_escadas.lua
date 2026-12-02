local ce = require("cobras_escadas")
assert(ce.validar(ce.ATALHOS))
assert(not ce.validar({ [5] = 5 }))
assert(not ce.validar({ [5] = 10, [10] = 20 }))
assert(not ce.validar({ [100] = 3 }))
assert(not pcall(ce.novo, 0))

local j = ce.novo(2)
local r, e = ce.jogar(j, 7); assert(r == nil and e == "dado inválido")
-- 1 cai na escada 1 -> 38
local pos, tipo = ce.jogar(j, 1)
assert(pos == 38 and tipo == "escada" and j.vez == 2)
-- jogador 2 cai em 3 -> normal
pos, tipo = ce.jogar(j, 3)
assert(pos == 3 and tipo == "normal" and j.vez == 1)
-- jogador 1: 38 + 5 = 43 normal
assert(ce.jogar(j, 5) == 43)
-- jogador 2: 3 + 1 = 4 -> escada para 14? atalho [4]=14
pos, tipo = ce.jogar(j, 1)
assert(pos == 14 and tipo == "escada")

-- cobra e 6 joga de novo
local c = ce.novo(2, { [8] = 2 })
c.pos[1] = 2
pos, tipo = ce.jogar(c, 6)
assert(pos == 2 and tipo == "cobra" and c.vez == 1)
pos, tipo = ce.jogar(c, 1)
assert(pos == 3 and c.vez == 2)

-- excesso: precisa de número exato
local f = ce.novo(1, {})
f.pos[1] = 98
pos, tipo = ce.jogar(f, 5)
assert(pos == 98 and tipo == "excedeu")
pos, tipo = ce.jogar(f, 2)
assert(pos == 100 and tipo == "vitoria" and f.vencedor == 1)
r, e = ce.jogar(f, 1); assert(r == nil and e == "jogo encerrado")

-- escada que leva ao 100 vence
local g = ce.novo(2)
g.pos[1] = 77
pos, tipo = ce.jogar(g, 3)  -- 80 -> 100
assert(pos == 100 and tipo == "vitoria" and g.vencedor == 1)

-- partida completa com dado cíclico termina
local h = ce.novo(3)
local dado = 0
while not h.vencedor and h.turnos < 5000 do
  dado = dado % 6 + 1
  assert(ce.jogar(h, (dado * 5) % 6 + 1))
end
assert(h.vencedor ~= nil)
print("ok")
