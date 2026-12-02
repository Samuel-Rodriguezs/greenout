local v = require("vinte_e_um")
local b = v.baralho()
assert(#b == 52)
local vistos = {}
for _, c in ipairs(b) do assert(not vistos[c]); vistos[c] = true end

assert(v.pontos{"AP", "KC"} == 21)
assert(v.pontos{"AP", "AC"} == 12)
assert(v.pontos{"AP", "AC", "9E"} == 21)
assert(v.pontos{"KP", "QC", "5E"} == 25)
assert(v.pontos{"AP", "9C", "5E"} == 15)
assert(v.blackjack{"AP", "10C"} and not v.blackjack{"5P", "6C", "10E"})
assert(v.estourou{"KP", "QC", "2E"})

-- embaralhar determinístico: rand sempre 1 gera permutação fixa e mantém as cartas
local b2 = v.embaralhar(v.baralho(), function() return 1 end)
assert(#b2 == 52 and b2[1] ~= "AP")
local s = {}
for _, c in ipairs(b2) do s[c] = true end
for _, c in ipairs(b) do assert(s[c]) end

-- partida montada (cartas saem do fim do baralho)
-- ordem de saque: jogador, dealer, jogador, dealer
local j = v.novo{ "5P", "4P", "6P", "10C", "8E", "9O", "7P" }
-- fim: 7P -> jogador, 9O -> dealer, 8E -> jogador, 10C -> dealer
assert(j.jogador[1] == "7P" and j.jogador[2] == "8E")
assert(j.dealer[1] == "9O" and j.dealer[2] == "10C")
assert(v.pontos(j.jogador) == 15)
assert(v.pedir(j) == 21)        -- 6P
assert(v.jogar_dealer(j) == 19) -- dealer para em 19
assert(v.resultado(j) == "jogador")

-- dealer compra até 17+
j = v.novo{ "9P", "5C", "2E", "10P", "6O", "10E", "7P" }
-- jogador 7P,6O  dealer 10E,10P
assert(v.pontos(j.dealer) == 20)
assert(v.jogar_dealer(j) == 20 and #j.dealer == 2)
assert(v.resultado(j) == "dealer")
v.pedir(j) -- 2E
assert(v.pontos(j.jogador) == 15)
v.pedir(j) -- 5C
assert(v.pontos(j.jogador) == 20)
assert(v.resultado(j) == "empate")
v.pedir(j) -- 9P
assert(v.estourou(j.jogador) and v.resultado(j) == "dealer")

-- blackjack vence 21 em 3 cartas
j = { jogador = {"AP", "KC"}, dealer = {"5P", "6C", "10E"}, baralho = {} }
assert(v.resultado(j) == "jogador")
j.dealer = {"7P", "7C", "7E"}
assert(v.pontos(j.dealer) == 21 and v.resultado(j) == "jogador")
print("ok")
