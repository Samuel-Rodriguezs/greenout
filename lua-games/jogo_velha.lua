-- Jogo da velha com IA minimax.
local M = {}
local LINHAS = {{1,2,3},{4,5,6},{7,8,9},{1,4,7},{2,5,8},{3,6,9},{1,5,9},{3,5,7}}

function M.novo() return { casas = {}, vez = "X" } end

function M.vencedor(j)
  for _, l in ipairs(LINHAS) do
    local a = j.casas[l[1]]
    if a and a == j.casas[l[2]] and a == j.casas[l[3]] then return a end
  end
  return nil
end

function M.cheio(j)
  for i = 1, 9 do if not j.casas[i] then return false end end
  return true
end

function M.jogar(j, pos)
  if type(pos) ~= "number" or pos < 1 or pos > 9 or pos % 1 ~= 0 then return nil, "posição inválida" end
  if j.casas[pos] then return nil, "casa ocupada" end
  if M.vencedor(j) then return nil, "jogo encerrado" end
  j.casas[pos] = j.vez
  j.vez = j.vez == "X" and "O" or "X"
  return true
end

local function minimax(j, eu)
  local v = M.vencedor(j)
  if v then return v == eu and 1 or -1 end
  if M.cheio(j) then return 0 end
  local melhor = nil
  local minha = j.vez == eu
  for i = 1, 9 do
    if not j.casas[i] then
      j.casas[i] = j.vez
      local ant = j.vez
      j.vez = ant == "X" and "O" or "X"
      local s = minimax(j, eu)
      j.vez = ant
      j.casas[i] = nil
      if melhor == nil or (minha and s > melhor) or (not minha and s < melhor) then melhor = s end
    end
  end
  return melhor
end

function M.melhor_jogada(j)
  local eu, melhor, pos = j.vez, -2, nil
  for i = 1, 9 do
    if not j.casas[i] then
      j.casas[i] = eu
      j.vez = eu == "X" and "O" or "X"
      local s = minimax(j, eu)
      j.vez = eu
      j.casas[i] = nil
      if s > melhor then melhor, pos = s, i end
    end
  end
  return pos
end

function M.texto(j)
  local l = {}
  for r = 0, 2 do
    local c = {}
    for k = 1, 3 do c[k] = j.casas[r*3+k] or "." end
    l[#l+1] = table.concat(c)
  end
  return table.concat(l, "\n")
end
return M
