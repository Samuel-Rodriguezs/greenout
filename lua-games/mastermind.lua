-- Mastermind: código de N posições com cores 1..K, feedback de pinos e solver.
local M = {}

-- Retorna pretos (posição certa) e brancos (cor certa, posição errada)
function M.avaliar(segredo, palpite)
  assert(#segredo == #palpite, "tamanhos diferentes")
  local pretos, cs, cp = 0, {}, {}
  for i = 1, #segredo do
    if segredo[i] == palpite[i] then
      pretos = pretos + 1
    else
      cs[segredo[i]] = (cs[segredo[i]] or 0) + 1
      cp[palpite[i]] = (cp[palpite[i]] or 0) + 1
    end
  end
  local brancos = 0
  for cor, n in pairs(cp) do brancos = brancos + math.min(n, cs[cor] or 0) end
  return pretos, brancos
end

function M.novo(segredo, cores, max_tentativas)
  for _, v in ipairs(segredo) do assert(v >= 1 and v <= cores, "cor inválida no segredo") end
  return { segredo = segredo, cores = cores, max = max_tentativas or 10, historico = {}, estado = "jogando" }
end

function M.palpitar(j, palpite)
  if j.estado ~= "jogando" then return nil, "jogo encerrado" end
  if #palpite ~= #j.segredo then return nil, "tamanho inválido" end
  for _, v in ipairs(palpite) do
    if type(v) ~= "number" or v < 1 or v > j.cores or v % 1 ~= 0 then return nil, "cor inválida" end
  end
  local p, b = M.avaliar(j.segredo, palpite)
  j.historico[#j.historico+1] = { palpite = palpite, pretos = p, brancos = b }
  if p == #j.segredo then j.estado = "venceu"
  elseif #j.historico >= j.max then j.estado = "perdeu" end
  return p, b
end

-- todos os códigos possíveis
function M.todos(posicoes, cores)
  local res, atual = {}, {}
  local function gerar(i)
    if i > posicoes then
      res[#res+1] = { table.unpack(atual) }
      return
    end
    for c = 1, cores do atual[i] = c; gerar(i + 1) end
  end
  gerar(1)
  return res
end

-- Solver (Knuth simplificado): escolhe o primeiro código consistente com o histórico
function M.resolver(segredo, cores)
  local candidatos = M.todos(#segredo, cores)
  local tentativas = {}
  while #candidatos > 0 do
    local palpite = candidatos[1]
    tentativas[#tentativas+1] = palpite
    local p, b = M.avaliar(segredo, palpite)
    if p == #segredo then return tentativas end
    local novos = {}
    for _, c in ipairs(candidatos) do
      local cp, cb = M.avaliar(c, palpite)
      if cp == p and cb == b then novos[#novos+1] = c end
    end
    candidatos = novos
  end
  return tentativas
end
return M
