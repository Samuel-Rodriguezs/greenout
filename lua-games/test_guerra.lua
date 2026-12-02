local g = require("guerra")
assert(g.forca("AP") == 14 and g.forca("10C") == 10 and g.forca("2E") == 2)
assert(not pcall(g.forca, "ZP"))
assert(not pcall(g.novo, { "2P", "3P", "4P" }))

-- distribuição alternada
local j = g.novo{ "2P", "3P", "4P", "5P" }
assert(#j.a == 2 and #j.b == 2 and j.a[1] == "2P" and j.b[1] == "3P")

-- rodada simples: B vence com 3 > 2 e recolhe as duas cartas
assert(g.rodada(j) == "b")
assert(#j.a == 1 and #j.b == 3)
assert(j.b[1] == "5P")
assert(j.b[#j.b - 1] == "2P" and j.b[#j.b] == "3P")

-- guerra: empate 5 x 5, cartas viradas 6 e 7; disputa 9 vs 8 -> A vence tudo
j = g.novo{ "5P", "5C", "6P", "7P", "9P", "8P" }
assert(g.rodada(j) == "a")
assert(#j.a == 6 and #j.b == 0)
assert(g.rodada(j) == "fim")
assert(g.jogar(j) == "a")

-- guerra sem cartas suficientes: quem tem cartas leva tudo
j = g.novo{ "5P", "5C" }
assert(g.rodada(j) == "b" and #j.b == 2 and #j.a == 0)
assert(g.jogar(j) == "b")

-- partida completa conserva as cartas e termina
local b = {}
for _, v in ipairs{ "2","3","4","5","6","7","8","9","10","J","Q","K","A" } do
  for _, n in ipairs{ "P","C","E","O" } do b[#b+1] = v .. n end
end
-- embaralho determinístico simples (LCG)
local seed = 7
for i = #b, 2, -1 do
  seed = (seed * 1103515245 + 12345) % 2147483648
  local k = seed % i + 1
  b[i], b[k] = b[k], b[i]
end
j = g.novo(b)
local res = g.jogar(j, 5000)
assert(res == "a" or res == "b" or res == "empate")
assert(#j.a + #j.b == 52)
print("ok")
