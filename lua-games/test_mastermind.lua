local mm = require("mastermind")
local p, b = mm.avaliar({ 1, 2, 3, 4 }, { 1, 2, 3, 4 }); assert(p == 4 and b == 0)
p, b = mm.avaliar({ 1, 2, 3, 4 }, { 4, 3, 2, 1 }); assert(p == 0 and b == 4)
p, b = mm.avaliar({ 1, 1, 2, 2 }, { 1, 2, 1, 3 }); assert(p == 1 and b == 2)
p, b = mm.avaliar({ 1, 2, 3, 4 }, { 1, 1, 1, 1 }); assert(p == 1 and b == 0)  -- repetidas não contam em dobro
p, b = mm.avaliar({ 5, 5, 1, 2 }, { 1, 5, 5, 5 }); assert(p == 1 and b == 2)
assert(not pcall(mm.avaliar, { 1 }, { 1, 2 }))
assert(not pcall(mm.novo, { 1, 9 }, 6))

local j = mm.novo({ 1, 2, 3, 4 }, 6, 3)
local r, e = mm.palpitar(j, { 1, 2 }); assert(r == nil and e == "tamanho inválido")
r, e = mm.palpitar(j, { 1, 2, 3, 7 }); assert(r == nil and e == "cor inválida")
p, b = mm.palpitar(j, { 2, 1, 3, 5 }); assert(p == 1 and b == 2 and j.estado == "jogando")
mm.palpitar(j, { 1, 1, 1, 1 })
mm.palpitar(j, { 6, 6, 6, 6 })
assert(j.estado == "perdeu" and #j.historico == 3)
r, e = mm.palpitar(j, { 1, 2, 3, 4 }); assert(r == nil and e == "jogo encerrado")

j = mm.novo({ 3, 3, 1 }, 4)
mm.palpitar(j, { 3, 3, 1 })
assert(j.estado == "venceu")

-- enumeração
assert(#mm.todos(4, 6) == 1296)
local t = mm.todos(2, 3)
assert(#t == 9 and t[1][1] == 1 and t[1][2] == 1 and t[9][1] == 3 and t[9][2] == 3)

-- solver encontra o segredo em poucos palpites (4 posições, 6 cores)
for _, seg in ipairs{ { 1, 1, 1, 1 }, { 6, 5, 4, 3 }, { 2, 4, 4, 6 }, { 3, 1, 6, 1 } } do
  local ts = mm.resolver(seg, 6)
  local ult = ts[#ts]
  for i = 1, 4 do assert(ult[i] == seg[i]) end
  assert(#ts <= 8, #ts)
end
print("ok")
