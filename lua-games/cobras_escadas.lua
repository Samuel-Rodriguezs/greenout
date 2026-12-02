-- Cobras e escadas: tabuleiro de 100 casas, atalhos e vitória exata.
local M = {}

M.ATALHOS = {
  [1] = 38, [4] = 14, [9] = 31, [21] = 42, [28] = 84, [36] = 44, [51] = 67, [71] = 91, [80] = 100, -- escadas
  [16] = 6, [47] = 26, [49] = 11, [56] = 53, [62] = 19, [64] = 60, [87] = 24, [93] = 73, [95] = 75, [98] = 78, -- cobras
}

function M.novo(jogadores, atalhos)
  assert(jogadores >= 1, "jogadores inválidos")
  local pos = {}
  for i = 1, jogadores do pos[i] = 0 end
  return { pos = pos, vez = 1, atalhos = atalhos or M.ATALHOS, vencedor = nil, turnos = 0 }
end

-- joga o dado (1..6). Retorna nova posição, tipo ("normal", "escada", "cobra", "excedeu", "vitoria")
function M.jogar(j, dado)
  if j.vencedor then return nil, "jogo encerrado" end
  if type(dado) ~= "number" or dado < 1 or dado > 6 or dado % 1 ~= 0 then return nil, "dado inválido" end
  local jog = j.vez
  local destino = j.pos[jog] + dado
  local tipo = "normal"
  if destino > 100 then
    destino, tipo = j.pos[jog], "excedeu"   -- precisa de número exato
  else
    local atalho = j.atalhos[destino]
    if atalho then
      tipo = atalho > destino and "escada" or "cobra"
      destino = atalho
    end
    if destino == 100 then tipo = "vitoria"; j.vencedor = jog end
  end
  j.pos[jog] = destino
  j.turnos = j.turnos + 1
  if not j.vencedor then
    -- tirar 6 dá direito a jogar de novo
    if dado ~= 6 then j.vez = jog % #j.pos + 1 end
  end
  return destino, tipo
end

-- valida o tabuleiro: nenhuma casa de atalho é destino de outro atalho e nenhum sai de 100
function M.validar(atalhos)
  for de, para in pairs(atalhos) do
    if de == para or de < 1 or de >= 100 or para < 1 or para > 100 then return false end
    if atalhos[para] then return false end
  end
  return true
end
return M
