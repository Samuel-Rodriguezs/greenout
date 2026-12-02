local d = require("damas")
local function vazio(vez)
  local j = { t = {}, vez = vez }
  for r = 1, 8 do j.t[r] = {}; for c = 1, 8 do j.t[r][c] = false end end
  return j
end

local j = d.novo()
local n = d.contar(j)
assert(n.b == 12 and n.p == 12)
assert(#d.movimentos(j) == 7)
local r, e = d.mover(j, 6, 1, 4, 1); assert(r == nil and e == "movimento inválido")
assert(d.mover(j, 6, 1, 5, 2) and j.vez == "p")
assert(j.t[5][2] == "b" and j.t[6][1] == false)

-- captura obrigatória
j = vazio("b")
j.t[6][3] = "b"; j.t[5][4] = "p"; j.t[8][1] = "p"; j.t[7][6] = "b"
local ms = d.movimentos(j)
assert(#ms == 1 and ms[1].captura[1] == 5)
r, e = d.mover(j, 7, 6, 6, 5); assert(r == nil)
local ok, cap = d.mover(j, 6, 3, 4, 5); assert(ok and cap)
assert(j.t[5][4] == false and j.t[4][5] == "b")
assert(d.contar(j).p == 1)

-- promoção
j = vazio("b")
j.t[2][3] = "b"; j.t[8][1] = "p"
assert(d.mover(j, 2, 3, 1, 2))
assert(j.t[1][2] == "B")
j.vez = "b"
assert(#d.movimentos_peca(j, 1, 2) == 2)
assert(d.vencedor(j) == nil)
j.t[8][1] = false
assert(d.vencedor(j) == "b")
print("ok")
