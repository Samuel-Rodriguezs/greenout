-- 2048: deslizamento e fusão de peças em grade 4x4.
local M = {}
local N = 4

function M.novo(grade)
  local g = {}
  for r = 1, N do
    g[r] = {}
    for c = 1, N do g[r][c] = grade and grade[r][c] or 0 end
  end
  return { g = g, pontos = 0 }
end

-- desliza e funde uma linha para a esquerda; retorna nova linha e pontos ganhos
function M.deslizar_linha(linha)
  local v = {}
  for _, x in ipairs(linha) do if x ~= 0 then v[#v+1] = x end end
  local res, pts, i = {}, 0, 1
  while i <= #v do
    if v[i + 1] and v[i] == v[i + 1] then
      res[#res+1] = v[i] * 2
      pts = pts + v[i] * 2
      i = i + 2
    else
      res[#res+1] = v[i]
      i = i + 1
    end
  end
  for k = #res + 1, #linha do res[k] = 0 end
  return res, pts
end

local function transpor(g)
  local t = {}
  for r = 1, N do t[r] = {}; for c = 1, N do t[r][c] = g[c][r] end end
  return t
end

local function inverter(g)
  local t = {}
  for r = 1, N do t[r] = {}; for c = 1, N do t[r][c] = g[r][N + 1 - c] end end
  return t
end

-- direcao: "esquerda", "direita", "cima", "baixo". Retorna true se algo mudou.
function M.mover(j, direcao)
  local g = j.g
  if direcao == "direita" then g = inverter(g)
  elseif direcao == "cima" then g = transpor(g)
  elseif direcao == "baixo" then g = inverter(transpor(g))
  elseif direcao ~= "esquerda" then error("direção inválida: " .. tostring(direcao)) end

  local ganho, novo = 0, {}
  for r = 1, N do
    local linha, p = M.deslizar_linha(g[r])
    novo[r] = linha
    ganho = ganho + p
  end

  if direcao == "direita" then novo = inverter(novo)
  elseif direcao == "cima" then novo = transpor(novo)
  elseif direcao == "baixo" then novo = transpor(inverter(novo)) end

  local mudou = false
  for r = 1, N do for c = 1, N do if novo[r][c] ~= j.g[r][c] then mudou = true end end end
  j.g = novo
  j.pontos = j.pontos + ganho
  return mudou
end

function M.vazias(j)
  local l = {}
  for r = 1, N do for c = 1, N do if j.g[r][c] == 0 then l[#l+1] = { r, c } end end end
  return l
end

-- coloca peça (2 ou 4) numa casa vazia escolhida por rand(n)
function M.surgir(j, rand, valor)
  local v = M.vazias(j)
  if #v == 0 then return nil, "sem casas vazias" end
  local p = v[rand(#v)]
  j.g[p[1]][p[2]] = valor or 2
  return p[1], p[2]
end

function M.max(j)
  local m = 0
  for r = 1, N do for c = 1, N do if j.g[r][c] > m then m = j.g[r][c] end end end
  return m
end

function M.fim(j)
  if #M.vazias(j) > 0 then return false end
  for r = 1, N do
    for c = 1, N do
      if c < N and j.g[r][c] == j.g[r][c + 1] then return false end
      if r < N and j.g[r][c] == j.g[r + 1][c] then return false end
    end
  end
  return true
end
return M
