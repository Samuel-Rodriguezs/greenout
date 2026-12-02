-- Reversi (Othello) 8x8.
local M = {}
local DIRS = { {-1,-1},{-1,0},{-1,1},{0,-1},{0,1},{1,-1},{1,0},{1,1} }

function M.novo()
  local t = {}
  for r = 1, 8 do t[r] = {}; for c = 1, 8 do t[r][c] = false end end
  t[4][4], t[5][5] = "B", "B"
  t[4][5], t[5][4] = "P", "P"
  return { t = t, vez = "P" }
end

local function outro(x) return x == "P" and "B" or "P" end

-- peças que seriam viradas ao jogar em (r, c)
local function viradas(j, r, c, cor)
  local res = {}
  if r < 1 or r > 8 or c < 1 or c > 8 or j.t[r][c] then return res end
  for _, d in ipairs(DIRS) do
    local linha = {}
    local rr, cc = r + d[1], c + d[2]
    while rr >= 1 and rr <= 8 and cc >= 1 and cc <= 8 and j.t[rr][cc] == outro(cor) do
      linha[#linha+1] = { rr, cc }
      rr, cc = rr + d[1], cc + d[2]
    end
    if #linha > 0 and rr >= 1 and rr <= 8 and cc >= 1 and cc <= 8 and j.t[rr][cc] == cor then
      for _, p in ipairs(linha) do res[#res+1] = p end
    end
  end
  return res
end

function M.jogadas_validas(j, cor)
  cor = cor or j.vez
  local l = {}
  for r = 1, 8 do for c = 1, 8 do
    if #viradas(j, r, c, cor) > 0 then l[#l+1] = { r, c } end
  end end
  return l
end

-- joga; passa a vez automaticamente se o oponente não tiver jogadas
function M.jogar(j, r, c)
  local v = viradas(j, r, c, j.vez)
  if #v == 0 then return nil, "jogada inválida" end
  j.t[r][c] = j.vez
  for _, p in ipairs(v) do j.t[p[1]][p[2]] = j.vez end
  local prox = outro(j.vez)
  if #M.jogadas_validas(j, prox) > 0 then
    j.vez = prox
  end
  return #v
end

function M.placar(j)
  local n = { P = 0, B = 0 }
  for r = 1, 8 do for c = 1, 8 do
    local x = j.t[r][c]
    if x then n[x] = n[x] + 1 end
  end end
  return n
end

function M.fim(j)
  return #M.jogadas_validas(j, "P") == 0 and #M.jogadas_validas(j, "B") == 0
end

function M.vencedor(j)
  if not M.fim(j) then return nil end
  local n = M.placar(j)
  if n.P == n.B then return "empate" end
  return n.P > n.B and "P" or "B"
end
return M
