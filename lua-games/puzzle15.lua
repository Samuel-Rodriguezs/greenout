-- Quebra-cabeça de 15: movimentos, solucionabilidade e solver A* (distância de Manhattan).
local M = {}
local N = 4

-- estado: lista de 16 números, 0 = vazio
function M.meta()
  local t = {}
  for i = 1, 15 do t[i] = i end
  t[16] = 0
  return t
end

function M.eh_meta(t)
  for i = 1, 15 do if t[i] ~= i then return false end end
  return t[16] == 0
end

local function pos_vazio(t)
  for i = 1, 16 do if t[i] == 0 then return i end end
end

function M.vizinhos(t)
  local v = pos_vazio(t)
  local r, c = (v - 1) // N, (v - 1) % N
  local res = {}
  for _, d in ipairs{ {-1,0}, {1,0}, {0,-1}, {0,1} } do
    local rr, cc = r + d[1], c + d[2]
    if rr >= 0 and rr < N and cc >= 0 and cc < N then
      local n = {}
      for i = 1, 16 do n[i] = t[i] end
      local p = rr * N + cc + 1
      n[v], n[p] = n[p], 0
      res[#res+1] = n
    end
  end
  return res
end

-- Mover a peça de valor `peca` para o vazio, se adjacente
function M.mover(t, peca)
  local v = pos_vazio(t)
  for i = 1, 16 do
    if t[i] == peca and peca ~= 0 then
      local d = math.abs((i - 1) // N - (v - 1) // N) + math.abs((i - 1) % N - (v - 1) % N)
      if d == 1 then t[v], t[i] = peca, 0; return true end
      return nil, "peça não adjacente"
    end
  end
  return nil, "peça inexistente"
end

function M.solucionavel(t)
  local inv = 0
  for i = 1, 16 do
    for k = i + 1, 16 do
      if t[i] ~= 0 and t[k] ~= 0 and t[i] > t[k] then inv = inv + 1 end
    end
  end
  local linha_vazio_de_baixo = N - (pos_vazio(t) - 1) // N  -- 1 = última linha
  if linha_vazio_de_baixo % 2 == 1 then return inv % 2 == 0 end
  return inv % 2 == 1
end

function M.manhattan(t)
  local s = 0
  for i = 1, 16 do
    local v = t[i]
    if v ~= 0 then
      s = s + math.abs((i - 1) // N - (v - 1) // N) + math.abs((i - 1) % N - (v - 1) % N)
    end
  end
  return s
end

local function chave(t) return table.concat(t, ",") end

-- A*: retorna lista de estados do início ao fim, ou nil
function M.resolver(t, limite)
  limite = limite or 200000
  if not M.solucionavel(t) then return nil, "insolúvel" end
  local aberto = { { f = M.manhattan(t), g = 0, t = t, pai = nil } }
  local melhor_g = { [chave(t)] = 0 }
  local expandidos = 0
  while #aberto > 0 do
    -- extrai o menor f (busca linear no mínimo; fila pequena nos testes)
    local mi = 1
    for i = 2, #aberto do
      if aberto[i].f < aberto[mi].f or (aberto[i].f == aberto[mi].f and aberto[i].g > aberto[mi].g) then mi = i end
    end
    local no = table.remove(aberto, mi)
    if M.eh_meta(no.t) then
      local caminho = {}
      while no do table.insert(caminho, 1, no.t); no = no.pai end
      return caminho
    end
    expandidos = expandidos + 1
    if expandidos > limite then return nil, "limite excedido" end
    for _, v in ipairs(M.vizinhos(no.t)) do
      local k, g = chave(v), no.g + 1
      if not melhor_g[k] or g < melhor_g[k] then
        melhor_g[k] = g
        aberto[#aberto+1] = { f = g + M.manhattan(v), g = g, t = v, pai = no }
      end
    end
  end
  return nil, "sem solução"
end
return M
