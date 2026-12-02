-- Sudoku: parser, validação e solver por backtracking.
local M = {}

-- Aceita string de 81 caracteres ('0' ou '.' = vazio)
function M.parse(s)
  s = s:gsub("%s", "")
  if #s ~= 81 then return nil, "tamanho inválido" end
  local g = {}
  for r = 1, 9 do
    g[r] = {}
    for c = 1, 9 do
      local ch = s:sub((r - 1) * 9 + c, (r - 1) * 9 + c)
      if ch == "." then ch = "0" end
      if not ch:match("%d") then return nil, "caractere inválido" end
      g[r][c] = tonumber(ch)
    end
  end
  return g
end

function M.texto(g)
  local l = {}
  for r = 1, 9 do
    local x = {}
    for c = 1, 9 do x[c] = g[r][c] == 0 and "." or tostring(g[r][c]) end
    l[r] = table.concat(x)
  end
  return table.concat(l, "\n")
end

-- valor v pode ser colocado em (r, c)?
function M.pode(g, r, c, v)
  for i = 1, 9 do
    if g[r][i] == v or g[i][c] == v then return false end
  end
  local br, bc = (r - 1) // 3 * 3, (c - 1) // 3 * 3
  for i = 1, 3 do
    for k = 1, 3 do
      if g[br + i][bc + k] == v then return false end
    end
  end
  return true
end

-- o tabuleiro atual não tem conflitos?
function M.valido(g)
  for r = 1, 9 do
    for c = 1, 9 do
      local v = g[r][c]
      if v ~= 0 then
        g[r][c] = 0
        local ok = M.pode(g, r, c, v)
        g[r][c] = v
        if not ok then return false end
      end
    end
  end
  return true
end

function M.completo(g)
  for r = 1, 9 do for c = 1, 9 do if g[r][c] == 0 then return false end end end
  return M.valido(g)
end

-- resolve in-place; escolhe a célula com menos candidatos (MRV)
function M.resolver(g)
  local br, bc, melhor
  for r = 1, 9 do
    for c = 1, 9 do
      if g[r][c] == 0 then
        local cand = {}
        for v = 1, 9 do if M.pode(g, r, c, v) then cand[#cand+1] = v end end
        if #cand == 0 then return false end
        if not melhor or #cand < #melhor then br, bc, melhor = r, c, cand end
      end
    end
  end
  if not melhor then return true end
  for _, v in ipairs(melhor) do
    g[br][bc] = v
    if M.resolver(g) then return true end
  end
  g[br][bc] = 0
  return false
end

-- conta soluções até limite
function M.contar_solucoes(g, limite)
  limite = limite or 2
  local br, bc, melhor
  for r = 1, 9 do
    for c = 1, 9 do
      if g[r][c] == 0 then
        local cand = {}
        for v = 1, 9 do if M.pode(g, r, c, v) then cand[#cand+1] = v end end
        if not melhor or #cand < #melhor then br, bc, melhor = r, c, cand end
      end
    end
  end
  if not melhor then return 1 end
  local n = 0
  for _, v in ipairs(melhor) do
    g[br][bc] = v
    n = n + M.contar_solucoes(g, limite - n)
    if n >= limite then break end
  end
  g[br][bc] = 0
  return n
end
return M
