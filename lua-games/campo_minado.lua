-- Campo minado com abertura recursiva (flood fill) e bandeiras.
local M = {}

-- minas: lista de {linha, coluna}. Determinístico: sem aleatoriedade interna.
function M.novo(linhas, colunas, minas)
  local j = { l = linhas, c = colunas, mina = {}, aberta = {}, bandeira = {}, estado = "jogando", n_minas = #minas }
  for r = 1, linhas do
    j.mina[r], j.aberta[r], j.bandeira[r] = {}, {}, {}
    for c = 1, colunas do j.mina[r][c], j.aberta[r][c], j.bandeira[r][c] = false, false, false end
  end
  for _, m in ipairs(minas) do
    assert(m[1] >= 1 and m[1] <= linhas and m[2] >= 1 and m[2] <= colunas, "mina fora do tabuleiro")
    assert(not j.mina[m[1]][m[2]], "mina repetida")
    j.mina[m[1]][m[2]] = true
  end
  return j
end

-- gera posições de minas com rand(n) injetável, evitando a posição segura
function M.sortear_minas(linhas, colunas, qtd, rand, segura)
  local livres = {}
  for r = 1, linhas do
    for c = 1, colunas do
      if not (segura and segura[1] == r and segura[2] == c) then livres[#livres+1] = { r, c } end
    end
  end
  assert(qtd <= #livres, "minas demais")
  local res = {}
  for _ = 1, qtd do
    local i = rand(#livres)
    res[#res+1] = table.remove(livres, i)
  end
  return res
end

function M.vizinhas(j, r, c)
  local n = 0
  for dr = -1, 1 do
    for dc = -1, 1 do
      local rr, cc = r + dr, c + dc
      if (dr ~= 0 or dc ~= 0) and rr >= 1 and rr <= j.l and cc >= 1 and cc <= j.c and j.mina[rr][cc] then
        n = n + 1
      end
    end
  end
  return n
end

local function verifica_vitoria(j)
  for r = 1, j.l do
    for c = 1, j.c do
      if not j.mina[r][c] and not j.aberta[r][c] then return end
    end
  end
  j.estado = "venceu"
end

function M.abrir(j, r, c)
  if j.estado ~= "jogando" then return nil, "jogo encerrado" end
  if r < 1 or r > j.l or c < 1 or c > j.c then return nil, "posição inválida" end
  if j.aberta[r][c] or j.bandeira[r][c] then return 0 end
  if j.mina[r][c] then
    j.aberta[r][c] = true
    j.estado = "perdeu"
    return 0
  end
  local abertas = 0
  local pilha = { { r, c } }
  while #pilha > 0 do
    local p = table.remove(pilha)
    local pr, pc = p[1], p[2]
    if not j.aberta[pr][pc] and not j.bandeira[pr][pc] then
      j.aberta[pr][pc] = true
      abertas = abertas + 1
      if M.vizinhas(j, pr, pc) == 0 then
        for dr = -1, 1 do
          for dc = -1, 1 do
            local rr, cc = pr + dr, pc + dc
            if rr >= 1 and rr <= j.l and cc >= 1 and cc <= j.c and not j.aberta[rr][cc] then
              pilha[#pilha+1] = { rr, cc }
            end
          end
        end
      end
    end
  end
  verifica_vitoria(j)
  return abertas
end

function M.bandeira(j, r, c)
  if j.aberta[r][c] then return nil, "célula aberta" end
  j.bandeira[r][c] = not j.bandeira[r][c]
  return j.bandeira[r][c]
end

function M.texto(j)
  local out = {}
  for r = 1, j.l do
    local l = {}
    for c = 1, j.c do
      if j.aberta[r][c] then
        if j.mina[r][c] then l[c] = "*"
        else
          local n = M.vizinhas(j, r, c)
          l[c] = n == 0 and " " or tostring(n)
        end
      elseif j.bandeira[r][c] then l[c] = "F"
      else l[c] = "#" end
    end
    out[r] = table.concat(l)
  end
  return table.concat(out, "\n")
end
return M
