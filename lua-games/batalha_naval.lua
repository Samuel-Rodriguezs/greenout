-- Batalha naval: posicionamento de navios e tiros em tabuleiro NxN.
local M = {}

function M.novo(tam)
  tam = tam or 10
  return { tam = tam, navios = {}, grade = {}, tiros = {} }
end

local function chave(l, c) return l .. "," .. c end

-- orientacao: "h" ou "v"; (l, c) é a ponta superior/esquerda
function M.posicionar(t, l, c, tamanho, orientacao)
  if tamanho < 1 then return nil, "tamanho inválido" end
  if orientacao ~= "h" and orientacao ~= "v" then return nil, "orientação inválida" end
  local celulas = {}
  for i = 0, tamanho - 1 do
    local ll = orientacao == "v" and l + i or l
    local cc = orientacao == "h" and c + i or c
    if ll < 1 or cc < 1 or ll > t.tam or cc > t.tam then return nil, "fora do tabuleiro" end
    if t.grade[chave(ll, cc)] then return nil, "sobreposição" end
    celulas[#celulas+1] = chave(ll, cc)
  end
  local navio = { celulas = celulas, atingidas = 0 }
  t.navios[#t.navios+1] = navio
  for _, k in ipairs(celulas) do t.grade[k] = navio end
  return navio
end

-- Retorna "agua", "acertou" ou "afundou" (ou nil + motivo)
function M.atirar(t, l, c)
  if l < 1 or c < 1 or l > t.tam or c > t.tam then return nil, "fora do tabuleiro" end
  local k = chave(l, c)
  if t.tiros[k] then return nil, "tiro repetido" end
  local navio = t.grade[k]
  t.tiros[k] = navio and "acerto" or "agua"
  if not navio then return "agua" end
  navio.atingidas = navio.atingidas + 1
  if navio.atingidas == #navio.celulas then return "afundou" end
  return "acertou"
end

function M.restantes(t)
  local n = 0
  for _, nav in ipairs(t.navios) do
    if nav.atingidas < #nav.celulas then n = n + 1 end
  end
  return n
end

function M.fim(t) return #t.navios > 0 and M.restantes(t) == 0 end

function M.texto(t, revelar)
  local linhas = {}
  for l = 1, t.tam do
    local r = {}
    for c = 1, t.tam do
      local k = chave(l, c)
      local s = t.tiros[k]
      if s == "acerto" then r[c] = "X"
      elseif s == "agua" then r[c] = "o"
      elseif revelar and t.grade[k] then r[c] = "#"
      else r[c] = "." end
    end
    linhas[l] = table.concat(r)
  end
  return table.concat(linhas, "\n")
end
return M
