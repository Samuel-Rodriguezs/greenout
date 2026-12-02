-- Vinte-e-um (blackjack): baralho, pontuação e jogada do dealer.
local M = {}
local NAIPES = { "P", "C", "E", "O" }
local VALORES = { "A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K" }

function M.baralho()
  local b = {}
  for _, n in ipairs(NAIPES) do
    for _, v in ipairs(VALORES) do b[#b+1] = v .. n end
  end
  return b
end

-- embaralha com gerador injetável (rand(n) -> 1..n) para ser determinístico
function M.embaralhar(b, rand)
  rand = rand or function(n) return math.random(n) end
  for i = #b, 2, -1 do
    local j = rand(i)
    b[i], b[j] = b[j], b[i]
  end
  return b
end

local function valor(carta)
  local v = carta:sub(1, -2)
  if v == "A" then return 11 end
  if v == "J" or v == "Q" or v == "K" then return 10 end
  return tonumber(v)
end

-- Pontuação: ás vale 11, rebaixado para 1 enquanto estourar.
function M.pontos(mao)
  local total, ases = 0, 0
  for _, c in ipairs(mao) do
    total = total + valor(c)
    if c:sub(1, 1) == "A" then ases = ases + 1 end
  end
  while total > 21 and ases > 0 do
    total = total - 10
    ases = ases - 1
  end
  return total
end

function M.blackjack(mao) return #mao == 2 and M.pontos(mao) == 21 end
function M.estourou(mao) return M.pontos(mao) > 21 end

function M.novo(baralho)
  local j = { baralho = baralho, jogador = {}, dealer = {} }
  for _ = 1, 2 do
    j.jogador[#j.jogador+1] = table.remove(j.baralho)
    j.dealer[#j.dealer+1] = table.remove(j.baralho)
  end
  return j
end

function M.pedir(j)
  j.jogador[#j.jogador+1] = table.remove(j.baralho)
  return M.pontos(j.jogador)
end

-- dealer compra até 17 (para em 17 ou mais)
function M.jogar_dealer(j)
  while M.pontos(j.dealer) < 17 do
    j.dealer[#j.dealer+1] = table.remove(j.baralho)
  end
  return M.pontos(j.dealer)
end

function M.resultado(j)
  local a, b = M.pontos(j.jogador), M.pontos(j.dealer)
  if a > 21 then return "dealer" end
  if b > 21 then return "jogador" end
  if M.blackjack(j.jogador) and not M.blackjack(j.dealer) then return "jogador" end
  if M.blackjack(j.dealer) and not M.blackjack(j.jogador) then return "dealer" end
  if a > b then return "jogador" end
  if b > a then return "dealer" end
  return "empate"
end
return M
