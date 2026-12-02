local p = require("puzzle15")
local t = p.meta()
assert(p.eh_meta(t) and p.manhattan(t) == 0 and p.solucionavel(t))
assert(#p.vizinhos(t) == 2)

-- mover
local r, e = p.mover(t, 1); assert(r == nil and e == "peça não adjacente")
r, e = p.mover(t, 99); assert(r == nil and e == "peça inexistente")
assert(p.mover(t, 15) and t[15] == 0 and t[16] == 15)
assert(not p.eh_meta(t) and p.manhattan(t) == 1)
assert(#p.vizinhos(t) == 3)
assert(p.mover(t, 15) and p.eh_meta(t))

-- solucionabilidade (caso clássico 14-15 trocados é insolúvel)
local ruim = p.meta()
ruim[14], ruim[15] = 15, 14
assert(not p.solucionavel(ruim))
local r2, e2 = p.resolver(ruim); assert(r2 == nil and e2 == "insolúvel")

-- embaralhar com movimentos legais mantém solucionável e o solver acha caminho
local s = p.meta()
for _, peca in ipairs{ 15, 14, 10, 9, 13, 14, 10 } do
  p.mover(s, peca)   -- movimentos não adjacentes são ignorados
end
assert(p.solucionavel(s))
local caminho = assert(p.resolver(s))
assert(p.eh_meta(caminho[#caminho]))
assert(#caminho - 1 >= p.manhattan(s))
-- cada passo é um vizinho do anterior
for i = 2, #caminho do
  local achou = false
  for _, v in ipairs(p.vizinhos(caminho[i - 1])) do
    if table.concat(v, ",") == table.concat(caminho[i], ",") then achou = true end
  end
  assert(achou)
end

-- estado já resolvido: caminho de 1 nó
assert(#p.resolver(p.meta()) == 1)
print("ok")
