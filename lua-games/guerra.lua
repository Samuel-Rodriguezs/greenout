-- Guerra: jogo de cartas para dois jogadores, com "guerra" em caso de empate.
local M = {}

local ORDEM = { ["2"]=2,["3"]=3,["4"]=4,["5"]=5,["6"]=6,["7"]=7,["8"]=8,["9"]=9,["10"]=10,J=11,Q=12,K=13,A=14 }

function M.forca(carta)
  local v = ORDEM[carta:sub(1, -2)]
  assert(v, "carta inválida: " .. tostring(carta))
  return v
end

-- baralho: lista de cartas já embaralhada (números pares). Divide em duas mãos.
function M.novo(baralho)
  assert(#baralho % 2 == 0, "baralho deve ter número par de cartas")
  local j = { a = {}, b = {}, rodadas = 0 }
  for i, c in ipairs(baralho) do
    M.forca(c)
    local mao = i % 2 == 1 and j.a or j.b
    mao[#mao+1] = c
  end
  return j
end

local function puxar(mao) return table.remove(mao, 1) end

-- vencedor da mesa recolhe as cartas (a primeira de A e B, depois o resto) no fim da mão
local function recolher(mao, cartas)
  for _, c in ipairs(cartas) do mao[#mao+1] = c end
end

-- joga uma rodada. Retorna "a", "b" ou "fim" (quando alguém não tem cartas).
function M.rodada(j)
  if #j.a == 0 or #j.b == 0 then return "fim" end
  j.rodadas = j.rodadas + 1
  local mesa = {}
  while true do
    local ca, cb = puxar(j.a), puxar(j.b)
    mesa[#mesa+1] = ca
    mesa[#mesa+1] = cb
    local fa, fb = M.forca(ca), M.forca(cb)
    if fa > fb then recolher(j.a, mesa); return "a" end
    if fb > fa then recolher(j.b, mesa); return "b" end
    -- guerra: cada um coloca uma carta virada (se tiver) e disputa a seguinte
    if #j.a < 2 then recolher(j.b, mesa); recolher(j.b, j.a); j.a = {}; return "b" end
    if #j.b < 2 then recolher(j.a, mesa); recolher(j.a, j.b); j.b = {}; return "a" end
    mesa[#mesa+1] = puxar(j.a)
    mesa[#mesa+1] = puxar(j.b)
  end
end

-- joga até acabar ou atingir limite de rodadas. Retorna "a", "b" ou "empate"
function M.jogar(j, limite)
  limite = limite or 10000
  while #j.a > 0 and #j.b > 0 and j.rodadas < limite do M.rodada(j) end
  if #j.b == 0 and #j.a > 0 then return "a" end
  if #j.a == 0 and #j.b > 0 then return "b" end
  return "empate"
end
return M
