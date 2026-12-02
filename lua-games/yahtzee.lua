-- Yahtzee (general): pontuação de combinações com cinco dados.
local M = {}

local function contagem(d)
  local c = { 0, 0, 0, 0, 0, 0 }
  for _, v in ipairs(d) do
    assert(v >= 1 and v <= 6 and v % 1 == 0, "dado inválido")
    c[v] = c[v] + 1
  end
  return c
end

local function soma(d)
  local s = 0
  for _, v in ipairs(d) do s = s + v end
  return s
end

local function max_igual(c)
  local m = 0
  for _, n in ipairs(c) do if n > m then m = n end end
  return m
end

local function sequencia(c, tam)
  local seq, melhor = 0, 0
  for i = 1, 6 do
    if c[i] > 0 then seq = seq + 1; if seq > melhor then melhor = seq end else seq = 0 end
  end
  return melhor >= tam
end

local NUMEROS = { uns = 1, dois = 2, tres = 3, quatros = 4, cincos = 5, seis = 6 }

M.categorias = {
  "uns", "dois", "tres", "quatros", "cincos", "seis",
  "trinca", "quadra", "full_house", "seq_pequena", "seq_grande", "yahtzee", "chance",
}

function M.pontuar(d, cat)
  assert(#d == 5, "são necessários 5 dados")
  local c = contagem(d)
  if NUMEROS[cat] then return c[NUMEROS[cat]] * NUMEROS[cat] end
  if cat == "trinca" then return max_igual(c) >= 3 and soma(d) or 0 end
  if cat == "quadra" then return max_igual(c) >= 4 and soma(d) or 0 end
  if cat == "full_house" then
    local tem3, tem2 = false, false
    for _, n in ipairs(c) do
      if n == 3 then tem3 = true elseif n == 2 then tem2 = true end
    end
    return (tem3 and tem2) and 25 or 0
  end
  if cat == "seq_pequena" then return sequencia(c, 4) and 30 or 0 end
  if cat == "seq_grande" then return sequencia(c, 5) and 40 or 0 end
  if cat == "yahtzee" then return max_igual(c) == 5 and 50 or 0 end
  if cat == "chance" then return soma(d) end
  error("categoria inválida: " .. tostring(cat))
end

function M.melhor_categoria(d, usadas)
  usadas = usadas or {}
  local melhor, pts = nil, -1
  for _, cat in ipairs(M.categorias) do
    if not usadas[cat] then
      local p = M.pontuar(d, cat)
      if p > pts then melhor, pts = cat, p end
    end
  end
  return melhor, pts
end

-- Ficha de pontuação
function M.nova_ficha() return { pontos = {} } end

function M.registrar(f, d, cat)
  if f.pontos[cat] ~= nil then return nil, "categoria já usada" end
  f.pontos[cat] = M.pontuar(d, cat)
  return f.pontos[cat]
end

function M.total(f)
  local t, superior = 0, 0
  for cat, p in pairs(f.pontos) do
    t = t + p
    if NUMEROS[cat] then superior = superior + p end
  end
  if superior >= 63 then t = t + 35 end
  return t
end
return M
