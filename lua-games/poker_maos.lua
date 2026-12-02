-- Poker: classificação e comparação de mãos de cinco cartas.
local M = {}
local VAL = { ["2"]=2,["3"]=3,["4"]=4,["5"]=5,["6"]=6,["7"]=7,["8"]=8,["9"]=9,["10"]=10,J=11,Q=12,K=13,A=14 }

M.NOMES = {
  [1] = "carta alta", [2] = "um par", [3] = "dois pares", [4] = "trinca", [5] = "sequência",
  [6] = "flush", [7] = "full house", [8] = "quadra", [9] = "straight flush",
}

local function parse(carta)
  local v, n = carta:sub(1, -2), carta:sub(-1)
  assert(VAL[v] and n:match("^[PCEO]$"), "carta inválida: " .. tostring(carta))
  return VAL[v], n
end

-- Retorna categoria (1..9) e lista de desempate (valores em ordem de importância)
function M.avaliar(mao)
  assert(#mao == 5, "mão deve ter 5 cartas")
  local valores, naipes, cont = {}, {}, {}
  for i, c in ipairs(mao) do
    local v, n = parse(c)
    valores[i] = v
    naipes[n] = true
    cont[v] = (cont[v] or 0) + 1
  end
  table.sort(valores, function(a, b) return a > b end)
  local n_naipes = 0
  for _ in pairs(naipes) do n_naipes = n_naipes + 1 end
  local flush = n_naipes == 1

  -- grupos ordenados por (quantidade desc, valor desc)
  local grupos = {}
  for v, q in pairs(cont) do grupos[#grupos+1] = { v = v, q = q } end
  table.sort(grupos, function(a, b) if a.q ~= b.q then return a.q > b.q end return a.v > b.v end)

  local seq, topo = false, valores[1]
  if #grupos == 5 then
    if valores[1] - valores[5] == 4 then seq = true
    elseif valores[1] == 14 and valores[2] == 5 and valores[5] == 2 then seq, topo = true, 5 end -- roda: A-2-3-4-5
  end

  local desempate = {}
  for _, g in ipairs(grupos) do desempate[#desempate+1] = g.v end
  if seq then desempate = { topo } end

  local cat
  if seq and flush then cat = 9
  elseif grupos[1].q == 4 then cat = 8
  elseif grupos[1].q == 3 and grupos[2].q == 2 then cat = 7
  elseif flush then cat = 6
  elseif seq then cat = 5
  elseif grupos[1].q == 3 then cat = 4
  elseif grupos[1].q == 2 and grupos[2].q == 2 then cat = 3
  elseif grupos[1].q == 2 then cat = 2
  else cat = 1 end
  if flush and not seq then desempate = valores end
  return cat, desempate
end

function M.nome(mao) return M.NOMES[(M.avaliar(mao))] end

-- 1 se a vence, -1 se b vence, 0 empate
function M.comparar(a, b)
  local ca, da = M.avaliar(a)
  local cb, db = M.avaliar(b)
  if ca ~= cb then return ca > cb and 1 or -1 end
  for i = 1, math.max(#da, #db) do
    local x, y = da[i] or 0, db[i] or 0
    if x ~= y then return x > y and 1 or -1 end
  end
  return 0
end
return M
