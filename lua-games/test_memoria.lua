local m = require("memoria")
assert(not pcall(m.novo, {}))
-- rand = 1 inverte deterministicamente: A A B B -> permutação conhecida
local j = m.novo({ "A", "B" }, function() return 1 end)
assert(#j.cartas == 4)
-- ordem inicial A,A,B,B; i=4 troca com 1 -> B,A,B,A ; i=3 troca com 1 -> B,A,B,A ; i=2 troca com 1 -> A,B,B,A
assert(table.concat(j.cartas) == "ABBA")

assert(m.virar(j, 1) == "primeira")
local r, e = m.virar(j, 1); assert(r == nil and e == "carta já virada")
r, e = m.virar(j, 9); assert(r == nil and e == "carta inválida")
local res, a, b = m.virar(j, 2)
assert(res == "erro" and a == "A" and b == "B" and j.vez == 2)

m.virar(j, 2)
assert(m.virar(j, 3) == "par" and j.pontos[2] == 1 and j.vez == 2)
r, e = m.virar(j, 3); assert(r == nil and e == "carta já encontrada")
assert(not m.fim(j) and m.vencedor(j) == nil)
m.virar(j, 1)
assert(m.virar(j, 4) == "par" and j.pontos[2] == 2)
assert(m.fim(j) and m.vencedor(j) == 2)
assert(j.jogadas == 3)

-- vitória de um jogador
j = m.novo({ "X" }, function() return 1 end)
m.virar(j, 1); m.virar(j, 2)
assert(m.vencedor(j) == 1)
print("ok")
