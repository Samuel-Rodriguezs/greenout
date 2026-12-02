-- Conecta 4: tabuleiro 6x7 com gravidade e detecção de quatro em linha.
local M = {}
M.LINHAS, M.COLUNAS = 6, 7

function M.novo()
  local t = {}
  for r = 1, M.LINHAS do
    t[r] = {}
    for c = 1, M.COLUNAS do t[r][c] = false end
  end
  return { t = t, vez = "X", vencedor = nil, jogadas = 0 }
end

-- solta a peça na coluna; retorna a linha onde caiu
function M.jogar(j, col)
  if j.vencedor then return nil, "jogo encerrado" end
  if type(col) ~= "number" or col < 1 or col > M.COLUNAS or col % 1 ~= 0 then
    return nil, "coluna inválida"
  end
  for r = M.LINHAS, 1, -1 do
    if not j.t[r][col] then
      j.t[r][col] = j.vez
      j.jogadas = j.jogadas + 1
      if M.quatro(j, r, col) then j.vencedor = j.vez end
      j.vez = j.vez == "X" and "O" or "X"
      return r
    end
  end
  return nil, "coluna cheia"
end

local DIRS = { {0,1}, {1,0}, {1,1}, {1,-1} }

function M.quatro(j, r, c)
  local p = j.t[r][c]
  if not p then return false end
  for _, d in ipairs(DIRS) do
    local n = 1
    for _, s in ipairs{ 1, -1 } do
      local rr, cc = r + d[1] * s, c + d[2] * s
      while rr >= 1 and rr <= M.LINHAS and cc >= 1 and cc <= M.COLUNAS and j.t[rr][cc] == p do
        n = n + 1
        rr, cc = rr + d[1] * s, cc + d[2] * s
      end
    end
    if n >= 4 then return true end
  end
  return false
end

function M.empate(j) return not j.vencedor and j.jogadas == M.LINHAS * M.COLUNAS end

function M.colunas_livres(j)
  local l = {}
  for c = 1, M.COLUNAS do if not j.t[1][c] then l[#l+1] = c end end
  return l
end

function M.texto(j)
  local out = {}
  for r = 1, M.LINHAS do
    local l = {}
    for c = 1, M.COLUNAS do l[c] = j.t[r][c] or "." end
    out[r] = table.concat(l)
  end
  return table.concat(out, "\n")
end
return M
