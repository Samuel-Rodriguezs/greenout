local rv = require("reversi")
local j = rv.novo()
local p = rv.placar(j)
assert(p.P == 2 and p.B == 2)
local ms = rv.jogadas_validas(j)
assert(#ms == 4)
local r, e = rv.jogar(j, 1, 1); assert(r == nil and e == "jogada inválida")
r, e = rv.jogar(j, 4, 4); assert(r == nil)  -- ocupada
assert(rv.jogar(j, 3, 4) == 1)
p = rv.placar(j)
assert(p.P == 4 and p.B == 1)
assert(j.vez == "B")
assert(j.t[4][4] == "P" and j.t[3][4] == "P")
assert(not rv.fim(j) and rv.vencedor(j) == nil)

-- passe automático: B não tem jogada, vez permanece com P
j = { t = {}, vez = "P" }
for a = 1, 8 do j.t[a] = {}; for b = 1, 8 do j.t[a][b] = false end end
j.t[1][1] = "P"; j.t[1][2] = "B"
assert(rv.jogar(j, 1, 3) == 1)
assert(j.t[1][2] == "P")
assert(j.vez == "P")  -- oponente sem jogadas
assert(rv.fim(j))
assert(rv.vencedor(j) == "P")

-- partida completa jogando sempre a primeira jogada válida termina
j = rv.novo()
local lances = 0
while not rv.fim(j) do
  local v = rv.jogadas_validas(j)
  assert(#v > 0)
  assert(rv.jogar(j, v[1][1], v[1][2]))
  lances = lances + 1
end
local f = rv.placar(j)
assert(lances == f.P + f.B - 4)
assert(rv.vencedor(j) ~= nil)
print("ok")
