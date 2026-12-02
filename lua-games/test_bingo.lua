local b = require("bingo")
-- LCG determinístico
local function gerador(seed)
  return function(n)
    seed = (seed * 1103515245 + 12345) % 2147483648
    return seed % n + 1
  end
end

assert(b.letra(1) == "B" and b.letra(15) == "B" and b.letra(16) == "I" and b.letra(45) == "N" and b.letra(75) == "O")
assert(not pcall(b.letra, 76))

local card = b.cartela(gerador(1))
assert(card[3][3] == 0 and card.marcadas[3][3])
local vistos = {}
for r = 1, 5 do
  for c = 1, 5 do
    local n = card[r][c]
    if not (r == 3 and c == 3) then
      assert(n >= (c - 1) * 15 + 1 and n <= c * 15, "faixa da coluna")
      assert(not vistos[n]); vistos[n] = true
    end
  end
end
assert(b.bingo(card) == nil and not b.cheia(card))

-- marcar linha 1
for c = 1, 5 do assert(b.marcar(card, card[1][c])) end
assert(b.bingo(card) == "linha")
assert(not b.marcar(card, 76))
assert(not b.marcar(card, 0))

-- coluna e diagonal
local c2 = b.cartela(gerador(2))
for r = 1, 5 do b.marcar(c2, c2[r][2]) end
assert(b.bingo(c2) == "coluna")
local c3 = b.cartela(gerador(3))
for i = 1, 5 do b.marcar(c3, c3[i][6 - i]) end
assert(b.bingo(c3) == "diagonal")

-- globo: sorteia todas as 75 bolas sem repetir
local g = b.globo(gerador(9))
local sai = {}
for _ = 1, 75 do
  local n, letra = b.sortear(g)
  assert(not sai[n] and letra == b.letra(n)); sai[n] = true
end
local r, e = b.sortear(g); assert(r == nil and e == "globo vazio")
assert(#g.saidas == 75)

-- jogar até alguém ter bingo: a cartela fica cheia ao sortear tudo
local c4 = b.cartela(gerador(4))
for _, n in ipairs(g.saidas) do b.marcar(c4, n) end
assert(b.cheia(c4))
print("ok")
