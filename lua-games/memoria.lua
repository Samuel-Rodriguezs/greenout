-- Jogo da memória: pares de cartas viradas, dois jogadores alternando.
local M = {}

-- simbolos: lista de símbolos; cada um gera duas cartas. rand opcional para embaralhar.
function M.novo(simbolos, rand)
  rand = rand or function(n) return math.random(n) end
  assert(#simbolos > 0, "sem símbolos")
  local cartas = {}
  for _, s in ipairs(simbolos) do
    cartas[#cartas+1] = s
    cartas[#cartas+1] = s
  end
  for i = #cartas, 2, -1 do
    local j = rand(i)
    cartas[i], cartas[j] = cartas[j], cartas[i]
  end
  local achadas = {}
  for i = 1, #cartas do achadas[i] = false end
  return {
    cartas = cartas, achadas = achadas, virada = nil,
    vez = 1, pontos = { 0, 0 }, jogadas = 0,
  }
end

-- vira uma carta. Retorna "primeira", "par" ou "erro" (ou nil, motivo).
function M.virar(j, i)
  if type(i) ~= "number" or i < 1 or i > #j.cartas or i % 1 ~= 0 then return nil, "carta inválida" end
  if j.achadas[i] then return nil, "carta já encontrada" end
  if j.virada == i then return nil, "carta já virada" end
  if not j.virada then
    j.virada = i
    return "primeira"
  end
  local a = j.virada
  j.virada = nil
  j.jogadas = j.jogadas + 1
  if j.cartas[a] == j.cartas[i] then
    j.achadas[a], j.achadas[i] = true, true
    j.pontos[j.vez] = j.pontos[j.vez] + 1
    return "par", j.cartas[i]
  end
  j.vez = j.vez == 1 and 2 or 1
  return "erro", j.cartas[a], j.cartas[i]
end

function M.fim(j)
  for i = 1, #j.cartas do if not j.achadas[i] then return false end end
  return true
end

function M.vencedor(j)
  if not M.fim(j) then return nil end
  if j.pontos[1] == j.pontos[2] then return 0 end
  return j.pontos[1] > j.pontos[2] and 1 or 2
end
return M
