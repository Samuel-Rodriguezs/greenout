local m = require("mancala")
local j = m.novo()
local total = 0
for _, n in ipairs(j.c) do total = total + n end
assert(total == 48)

-- cova 3 do jogador 1 termina na loja (4 sementes: 4,5,6,loja) -> joga de novo
local ok, de_novo = m.jogar(j, 3)
assert(ok and de_novo and j.vez == 1 and j.c[7] == 1)
assert(j.c[3] == 0 and j.c[4] == 5 and j.c[6] == 5)
local r, e = m.jogar(j, 3); assert(r == nil and e == "cova vazia")
r, e = m.jogar(j, 7); assert(r == nil and e == "cova inválida")

-- cova 1: 4 sementes caem em 2,3,4,5 -> passa a vez
ok, de_novo = m.jogar(j, 1)
assert(ok and not de_novo and j.vez == 2)
assert(j.c[3] == 1 and j.c[5] == 6)
-- jogador 2 pula a loja do 1: cova 6 do 2 (idx 13) 4 sementes: 14, 1, 2, 3 (pulou 7 só se passar)
ok = m.jogar(j, 6)
assert(ok and j.c[14] == 1 and j.vez == 1)

-- captura: última semente cai em cova vazia própria (2), oposta (12) tem 6
j = m.novo()
j.c = { 1,0,0,0,0,2, 0, 1,0,0,0,6,0, 0 }
ok = m.jogar(j, 1)
assert(ok and j.c[7] == 7 and j.c[12] == 0 and j.c[2] == 0 and j.vez == 2)

-- fim de jogo: lado do jogador 1 esvazia, o outro lado vai para sua loja
j = m.novo()
j.c = { 0,0,0,0,0,1, 10, 2,0,0,0,0,3, 7 }
ok = m.jogar(j, 6)  -- cai na loja 7 -> esvazia lado 1
assert(ok and j.fim)
local a, b = m.placar(j)
assert(a == 11 and b == 12)
assert(m.vencedor(j) == 2)
r, e = m.jogar(j, 1); assert(r == nil and e == "jogo encerrado")
print("ok")
