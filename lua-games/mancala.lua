-- Mancala (Kalah): 6 covas por jogador, 4 sementes cada, loja de cada lado.
-- Índices: 1..6 jogador 1, 7 loja do 1, 8..13 jogador 2, 14 loja do 2.
local M = {}

function M.novo()
  local c = {}
  for i = 1, 14 do c[i] = 4 end
  c[7], c[14] = 0, 0
  return { c = c, vez = 1, fim = false }
end

local function loja(jogador) return jogador == 1 and 7 or 14 end
local function minha(jogador, i)
  if jogador == 1 then return i >= 1 and i <= 6 end
  return i >= 8 and i <= 13
end

-- cova: 1..6 relativo ao jogador da vez. Retorna true, jogou_de_novo
function M.jogar(j, cova)
  if j.fim then return nil, "jogo encerrado" end
  if type(cova) ~= "number" or cova < 1 or cova > 6 or cova % 1 ~= 0 then return nil, "cova inválida" end
  local jog = j.vez
  local idx = (jog == 1 and 0 or 7) + cova
  local n = j.c[idx]
  if n == 0 then return nil, "cova vazia" end
  j.c[idx] = 0
  local pular = loja(jog == 1 and 2 or 1)
  local pos = idx
  while n > 0 do
    pos = pos % 14 + 1
    if pos ~= pular then
      j.c[pos] = j.c[pos] + 1
      n = n - 1
    end
  end
  local de_novo = false
  if pos == loja(jog) then
    de_novo = true
  elseif minha(jog, pos) and j.c[pos] == 1 then
    local oposta = 14 - pos
    if j.c[oposta] > 0 then
      j.c[loja(jog)] = j.c[loja(jog)] + j.c[oposta] + 1
      j.c[oposta], j.c[pos] = 0, 0
    end
  end
  -- fim: um lado sem sementes
  local s1, s2 = 0, 0
  for i = 1, 6 do s1 = s1 + j.c[i]; s2 = s2 + j.c[i + 7] end
  if s1 == 0 or s2 == 0 then
    j.c[7] = j.c[7] + s1
    j.c[14] = j.c[14] + s2
    for i = 1, 6 do j.c[i], j.c[i + 7] = 0, 0 end
    j.fim = true
    return true, false
  end
  if not de_novo then j.vez = jog == 1 and 2 or 1 end
  return true, de_novo
end

function M.placar(j) return j.c[7], j.c[14] end

function M.vencedor(j)
  if not j.fim then return nil end
  local a, b = M.placar(j)
  if a == b then return 0 end
  return a > b and 1 or 2
end
return M
