-- Gomoku: cinco em linha em tabuleiro NxN (padrão 15).
local M = {}

function M.novo(tam)
  tam = tam or 15
  local t = {}
  for r = 1, tam do t[r] = {}; for c = 1, tam do t[r][c] = false end end
  return { tam = tam, t = t, vez = "X", vencedor = nil, jogadas = 0 }
end

local DIRS = { {0,1}, {1,0}, {1,1}, {1,-1} }

local function cinco(j, r, c)
  local p = j.t[r][c]
  for _, d in ipairs(DIRS) do
    local n = 1
    for _, s in ipairs{ 1, -1 } do
      local rr, cc = r + d[1] * s, c + d[2] * s
      while rr >= 1 and rr <= j.tam and cc >= 1 and cc <= j.tam and j.t[rr][cc] == p do
        n = n + 1
        rr, cc = rr + d[1] * s, cc + d[2] * s
      end
    end
    if n >= 5 then return true end
  end
  return false
end

function M.jogar(j, r, c)
  if j.vencedor then return nil, "jogo encerrado" end
  if type(r) ~= "number" or type(c) ~= "number" or r < 1 or c < 1 or r > j.tam or c > j.tam then
    return nil, "posição inválida"
  end
  if j.t[r][c] then return nil, "casa ocupada" end
  j.t[r][c] = j.vez
  j.jogadas = j.jogadas + 1
  if cinco(j, r, c) then j.vencedor = j.vez end
  j.vez = j.vez == "X" and "O" or "X"
  return true
end

function M.empate(j) return not j.vencedor and j.jogadas == j.tam * j.tam end

-- maior sequência contínua de uma cor em torno de (r, c) caso jogasse ali
local function potencial(j, r, c, cor)
  local melhor = 0
  for _, d in ipairs(DIRS) do
    local n = 1
    for _, s in ipairs{ 1, -1 } do
      local rr, cc = r + d[1] * s, c + d[2] * s
      while rr >= 1 and rr <= j.tam and cc >= 1 and cc <= j.tam and j.t[rr][cc] == cor do
        n = n + 1
        rr, cc = rr + d[1] * s, cc + d[2] * s
      end
    end
    if n > melhor then melhor = n end
  end
  return melhor
end

-- Sugestão simples: vence se puder, bloqueia, senão maximiza a sequência
function M.sugerir(j)
  local eu = j.vez
  local op = eu == "X" and "O" or "X"
  local melhor, pos, centro = -1, nil, (j.tam + 1) / 2
  local desempate = math.huge
  for r = 1, j.tam do
    for c = 1, j.tam do
      if not j.t[r][c] then
        local a, b = potencial(j, r, c, eu), potencial(j, r, c, op)
        local score = (a >= 5 and 1000) or (b >= 5 and 500) or (a * 10 + b * 9)
        local dist = math.abs(r - centro) + math.abs(c - centro)
        if score > melhor or (score == melhor and dist < desempate) then
          melhor, pos, desempate = score, { r, c }, dist
        end
      end
    end
  end
  return pos and pos[1], pos and pos[2]
end
return M
