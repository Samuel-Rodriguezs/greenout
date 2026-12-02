-- Bingo: cartelas 5x5 (colunas B-I-N-G-O, centro livre) e globo de bolas.
local M = {}
local LETRAS = { "B", "I", "N", "G", "O" }

-- rand(n) -> 1..n injetável
local function sortear_unicos(faixa_ini, faixa_fim, qtd, rand)
  local pool = {}
  for v = faixa_ini, faixa_fim do pool[#pool+1] = v end
  local res = {}
  for i = 1, qtd do res[i] = table.remove(pool, rand(#pool)) end
  return res
end

-- Coluna c tem números em [(c-1)*15+1, c*15]. Retorna cartela[linha][coluna]; centro = 0 (livre)
function M.cartela(rand)
  local cols = {}
  for c = 1, 5 do
    local qtd = c == 3 and 4 or 5
    cols[c] = sortear_unicos((c - 1) * 15 + 1, c * 15, qtd, rand)
  end
  local card = { marcadas = {} }
  for r = 1, 5 do
    card[r] = {}
    card.marcadas[r] = {}
    for c = 1, 5 do
      if c == 3 and r == 3 then
        card[r][c] = 0
        card.marcadas[r][c] = true
      else
        local idx = (c == 3 and r > 3) and r - 1 or r
        card[r][c] = cols[c][idx]
        card.marcadas[r][c] = false
      end
    end
  end
  return card
end

function M.letra(n)
  assert(n >= 1 and n <= 75, "bola inválida")
  return LETRAS[(n - 1) // 15 + 1]
end

function M.globo(rand)
  local pool = {}
  for i = 1, 75 do pool[i] = i end
  return { pool = pool, rand = rand, saidas = {} }
end

function M.sortear(globo)
  if #globo.pool == 0 then return nil, "globo vazio" end
  local n = table.remove(globo.pool, globo.rand(#globo.pool))
  globo.saidas[#globo.saidas+1] = n
  return n, M.letra(n)
end

function M.marcar(card, n)
  for r = 1, 5 do
    for c = 1, 5 do
      if card[r][c] == n and n ~= 0 then card.marcadas[r][c] = true; return true end
    end
  end
  return false
end

-- Retorna "linha", "coluna", "diagonal" ou nil
function M.bingo(card)
  local m = card.marcadas
  for r = 1, 5 do
    if m[r][1] and m[r][2] and m[r][3] and m[r][4] and m[r][5] then return "linha" end
  end
  for c = 1, 5 do
    if m[1][c] and m[2][c] and m[3][c] and m[4][c] and m[5][c] then return "coluna" end
  end
  if m[1][1] and m[2][2] and m[3][3] and m[4][4] and m[5][5] then return "diagonal" end
  if m[1][5] and m[2][4] and m[3][3] and m[4][2] and m[5][1] then return "diagonal" end
  return nil
end

function M.cheia(card)
  for r = 1, 5 do for c = 1, 5 do if not card.marcadas[r][c] then return false end end end
  return true
end
return M
