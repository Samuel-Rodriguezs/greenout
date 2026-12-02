-- Nim: pilhas de palitos; quem retira o último vence (modo normal) ou perde (misère).
local M = {}

function M.novo(pilhas, misere)
  assert(#pilhas > 0, "sem pilhas")
  local p = {}
  for i, n in ipairs(pilhas) do
    assert(type(n) == "number" and n >= 0 and n % 1 == 0, "pilha inválida")
    p[i] = n
  end
  return { pilhas = p, vez = 1, misere = misere or false, vencedor = nil }
end

function M.total(j)
  local t = 0
  for _, n in ipairs(j.pilhas) do t = t + n end
  return t
end

function M.nim_soma(pilhas)
  local x = 0
  for _, n in ipairs(pilhas) do x = x ~ n end
  return x
end

function M.jogar(j, pilha, qtd)
  if j.vencedor then return nil, "jogo encerrado" end
  if not j.pilhas[pilha] then return nil, "pilha inválida" end
  if type(qtd) ~= "number" or qtd < 1 or qtd % 1 ~= 0 or qtd > j.pilhas[pilha] then
    return nil, "quantidade inválida"
  end
  j.pilhas[pilha] = j.pilhas[pilha] - qtd
  if M.total(j) == 0 then
    local quem = j.vez
    j.vencedor = j.misere and (quem == 1 and 2 or 1) or quem
  end
  j.vez = j.vez == 1 and 2 or 1
  return true
end

-- Melhor jogada: retorna pilha, quantidade (estratégia da nim-soma)
function M.melhor_jogada(j)
  local ps = j.pilhas
  local grandes, n_grandes = 0, 0
  for _, n in ipairs(ps) do if n > 1 then n_grandes = n_grandes + 1; grandes = grandes + 1 end end
  if j.misere and n_grandes <= 1 then
    -- fim de jogo da misère: deixar número ímpar de pilhas de 1
    local unidades = 0
    for _, n in ipairs(ps) do if n == 1 then unidades = unidades + 1 end end
    for i, n in ipairs(ps) do
      if n > 1 then
        -- reduz a pilha grande a 0 ou 1 para deixar ímpar de unidades
        return i, (unidades % 2 == 0) and n - 1 or n
      end
    end
    for i, n in ipairs(ps) do if n == 1 then return i, 1 end end
  end
  local x = M.nim_soma(ps)
  if x ~= 0 then
    for i, n in ipairs(ps) do
      local alvo = n ~ x
      if alvo < n then return i, n - alvo end
    end
  end
  -- posição perdedora: tira 1 de qualquer pilha não vazia
  for i, n in ipairs(ps) do if n > 0 then return i, 1 end end
end
return M
