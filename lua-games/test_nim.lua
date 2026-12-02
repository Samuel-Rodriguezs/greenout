local nim = require("nim")
assert(not pcall(nim.novo, {}))
assert(not pcall(nim.novo, { -1 }))
assert(nim.nim_soma{ 3, 4, 5 } == 2)
assert(nim.nim_soma{ 1, 2, 3 } == 0)

local j = nim.novo{ 3, 4, 5 }
assert(nim.total(j) == 12)
local r, e = nim.jogar(j, 4, 1); assert(r == nil and e == "pilha inválida")
r, e = nim.jogar(j, 1, 4); assert(r == nil and e == "quantidade inválida")
r, e = nim.jogar(j, 1, 0); assert(r == nil and e == "quantidade inválida")
-- melhor jogada leva a nim-soma 0
local p, q = nim.melhor_jogada(j)
assert(p == 1 and q == 2)  -- 3^2=1 -> tira 2 da pilha 1
nim.jogar(j, p, q)
assert(nim.nim_soma(j.pilhas) == 0 and j.vez == 2)

-- IA contra IA a partir de posição vencedora: quem começa vence (modo normal)
j = nim.novo{ 3, 4, 5 }
while not j.vencedor do nim.jogar(j, nim.melhor_jogada(j)) end
assert(j.vencedor == 1)
r, e = nim.jogar(j, 1, 1); assert(r == nil and e == "jogo encerrado")

-- posição perdedora para quem começa: segundo jogador vence
j = nim.novo{ 1, 2, 3 }
while not j.vencedor do nim.jogar(j, nim.melhor_jogada(j)) end
assert(j.vencedor == 2)

-- misère: quem retira o último perde
j = nim.novo({ 1 }, true)
nim.jogar(j, 1, 1)
assert(j.vencedor == 2)
j = nim.novo({ 3, 4, 5 }, true)
while not j.vencedor do nim.jogar(j, nim.melhor_jogada(j)) end
assert(j.vencedor == 1)
print("ok")
