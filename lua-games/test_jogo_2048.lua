local j2 = require("jogo_2048")
local function eq(a, b)
  assert(#a == #b)
  for i = 1, #a do assert(a[i] == b[i], table.concat(a, ",")) end
end

local l, p = j2.deslizar_linha{ 2, 2, 2, 2 }
eq(l, { 4, 4, 0, 0 }); assert(p == 8)
l, p = j2.deslizar_linha{ 0, 2, 0, 2 }
eq(l, { 4, 0, 0, 0 }); assert(p == 4)
l, p = j2.deslizar_linha{ 2, 2, 4, 0 }
eq(l, { 4, 4, 0, 0 })
l, p = j2.deslizar_linha{ 4, 2, 2, 0 }
eq(l, { 4, 4, 0, 0 })
l, p = j2.deslizar_linha{ 2, 4, 8, 16 }
eq(l, { 2, 4, 8, 16 }); assert(p == 0)

local j = j2.novo{ { 2, 0, 0, 2 }, { 0, 4, 0, 0 }, { 0, 0, 0, 0 }, { 2, 0, 0, 0 } }
assert(j2.mover(j, "esquerda"))
eq(j.g[1], { 4, 0, 0, 0 }); eq(j.g[2], { 4, 0, 0, 0 }); eq(j.g[4], { 2, 0, 0, 0 })
assert(j.pontos == 4)
assert(j2.mover(j, "cima"))
eq({ j.g[1][1], j.g[2][1], j.g[3][1], j.g[4][1] }, { 8, 2, 0, 0 })
assert(j.pontos == 12)
assert(not j2.mover(j, "esquerda"))  -- nada muda
assert(j2.mover(j, "direita"))
assert(j.g[1][4] == 8 and j.g[2][4] == 2)
assert(j2.mover(j, "baixo"))
eq({ j.g[1][4], j.g[2][4], j.g[3][4], j.g[4][4] }, { 0, 0, 8, 2 })
assert(not pcall(j2.mover, j, "diagonal"))
assert(j2.max(j) == 8)

-- surgir
local linha, col = j2.surgir(j, function(n) return 1 end, 4)
assert(linha == 1 and col == 1 and j.g[1][1] == 4)

-- fim de jogo
local cheio = j2.novo{ { 2, 4, 2, 4 }, { 4, 2, 4, 2 }, { 2, 4, 2, 4 }, { 4, 2, 4, 2 } }
assert(j2.fim(cheio))
assert(select(2, j2.surgir(cheio, function() return 1 end)) == "sem casas vazias")
cheio.g[4][4] = 2; cheio.g[4][3] = 2
assert(not j2.fim(cheio))
print("ok")
