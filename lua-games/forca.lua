-- Jogo da forca com normalização de acentos básicos.
local M = {}

local ACENTOS = {
  ["á"]="a",["à"]="a",["â"]="a",["ã"]="a",["ä"]="a",["é"]="e",["è"]="e",["ê"]="e",
  ["í"]="i",["ì"]="i",["ó"]="o",["ò"]="o",["ô"]="o",["õ"]="o",["ú"]="u",["ù"]="u",
  ["ü"]="u",["ç"]="c",
  ["Á"]="a",["À"]="a",["Â"]="a",["Ã"]="a",["É"]="e",["Ê"]="e",["Í"]="i",
  ["Ó"]="o",["Ô"]="o",["Õ"]="o",["Ú"]="u",["Ü"]="u",["Ç"]="c",
}

local function normalizar(s)
  s = s:lower()
  for k, v in pairs(ACENTOS) do s = s:gsub(k, v) end
  return s
end
M.normalizar = normalizar

function M.novo(palavra, max_erros)
  assert(type(palavra) == "string" and palavra ~= "", "palavra inválida")
  return {
    palavra = palavra, chave = normalizar(palavra),
    tentativas = {}, erros = 0, max_erros = max_erros or 6,
  }
end

-- Retorna "acerto", "erro" ou nil + motivo
function M.chutar(j, letra)
  if M.estado(j) ~= "jogando" then return nil, "jogo encerrado" end
  if type(letra) ~= "string" or #normalizar(letra) ~= 1 or not normalizar(letra):match("%a") then
    return nil, "letra inválida"
  end
  letra = normalizar(letra)
  if j.tentativas[letra] then return nil, "letra repetida" end
  j.tentativas[letra] = true
  if j.chave:find(letra, 1, true) then return "acerto" end
  j.erros = j.erros + 1
  return "erro"
end

-- Máscara com a palavra original: letras não descobertas viram "_"
function M.mascara(j)
  local out, i = {}, 1
  while i <= #j.palavra do
    local byte = j.palavra:byte(i)
    local n = byte >= 240 and 4 or byte >= 224 and 3 or byte >= 192 and 2 or 1
    local ch = j.palavra:sub(i, i + n - 1)
    local nch = normalizar(ch)
    if not nch:match("%a") or j.tentativas[nch] then out[#out+1] = ch else out[#out+1] = "_" end
    i = i + n
  end
  return table.concat(out, " ")
end

function M.estado(j)
  if j.erros >= j.max_erros then return "perdeu" end
  for l in j.chave:gmatch("%a") do
    if not j.tentativas[l] then return "jogando" end
  end
  return "ganhou"
end
return M
