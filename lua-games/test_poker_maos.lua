local p = require("poker_maos")
local function nome(...) return p.nome{ ... } end
assert(nome("2P", "5C", "9E", "JO", "KP") == "carta alta")
assert(nome("2P", "2C", "9E", "JO", "KP") == "um par")
assert(nome("2P", "2C", "9E", "9O", "KP") == "dois pares")
assert(nome("2P", "2C", "2E", "9O", "KP") == "trinca")
assert(nome("5P", "6C", "7E", "8O", "9P") == "sequência")
assert(nome("AP", "2C", "3E", "4O", "5P") == "sequência")
assert(nome("10P", "JC", "QE", "KO", "AP") == "sequência")
assert(nome("2P", "5P", "9P", "JP", "KP") == "flush")
assert(nome("3P", "3C", "3E", "9O", "9P") == "full house")
assert(nome("3P", "3C", "3E", "3O", "9P") == "quadra")
assert(nome("5P", "6P", "7P", "8P", "9P") == "straight flush")
assert(not pcall(p.avaliar, { "2P" }))
assert(not pcall(p.avaliar, { "2P", "3P", "4P", "5P", "1X" }))

local cat, d = p.avaliar{ "AP", "2C", "3E", "4O", "5P" }
assert(cat == 5 and d[1] == 5)  -- roda: ás vale 1

-- comparações
assert(p.comparar({ "2P", "2C", "9E", "JO", "KP" }, { "AP", "5C", "9E", "JO", "KP" }) == 1)
assert(p.comparar({ "3P", "3C", "3E", "9O", "9P" }, { "3P", "3C", "3E", "3O", "9P" }) == -1)
-- mesmo par: desempata pelos kickers
assert(p.comparar({ "9P", "9C", "AE", "JO", "2P" }, { "9E", "9O", "KE", "JC", "2C" }) == 1)
-- sequência: a maior vence; roda perde de 2-6
assert(p.comparar({ "AP", "2C", "3E", "4O", "5P" }, { "2P", "3C", "4E", "5O", "6P" }) == -1)
-- empate total (naipes diferentes)
assert(p.comparar({ "9P", "9C", "AE", "JO", "2P" }, { "9E", "9O", "AC", "JE", "2C" }) == 0)
-- full house: compara a trinca primeiro
assert(p.comparar({ "4P", "4C", "4E", "2O", "2P" }, { "3P", "3C", "3E", "KO", "KP" }) == 1)
-- dois pares: par maior, depois menor, depois kicker
assert(p.comparar({ "KP", "KC", "2E", "2O", "5P" }, { "QP", "QC", "JE", "JO", "AP" }) == 1)
-- flush: carta a carta
assert(p.comparar({ "AP", "9P", "7P", "4P", "2P" }, { "AC", "9C", "7C", "4C", "3C" }) == -1)
print("ok")
