-- Damas 8x8 (captura simples obrigatória, promoção a dama).
-- Peças: "b"/"B" (brancas, sobem para linha 1), "p"/"P" (pretas, descem para linha 8).
local M = {}

function M.novo()
  local t = {}
  for r = 1, 8 do
    t[r] = {}
    for c = 1, 8 do
      local p = nil
      if (r + c) % 2 == 1 then
        if r <= 3 then p = "p" elseif r >= 6 then p = "b" end
      end
      t[r][c] = p or false
    end
  end
  return { t = t, vez = "b" }
end

local function dono(p) return p and p:lower() or nil end

local function dentro(r, c) return r >= 1 and r <= 8 and c >= 1 and c <= 8 end

local function dirs(p)
  if p == "B" or p == "P" then return {{-1,-1},{-1,1},{1,-1},{1,1}} end
  if p == "b" then return {{-1,-1},{-1,1}} end
  return {{1,-1},{1,1}}
end

-- movimentos de uma peça: {r, c, r2, c2, captura = {rc, cc}}
function M.movimentos_peca(j, r, c)
  local p = j.t[r][c]
  local res = {}
  if not p then return res end
  for _, d in ipairs(dirs(p)) do
    local r1, c1 = r + d[1], c + d[2]
    if dentro(r1, c1) then
      local q = j.t[r1][c1]
      if not q then
        res[#res+1] = { r, c, r1, c1 }
      elseif dono(q) ~= dono(p) then
        local r2, c2 = r1 + d[1], c1 + d[2]
        if dentro(r2, c2) and not j.t[r2][c2] then
          res[#res+1] = { r, c, r2, c2, captura = { r1, c1 } }
        end
      end
    end
  end
  return res
end

function M.movimentos(j)
  local todos, caps = {}, {}
  for r = 1, 8 do
    for c = 1, 8 do
      local p = j.t[r][c]
      if p and dono(p) == j.vez then
        for _, m in ipairs(M.movimentos_peca(j, r, c)) do
          todos[#todos+1] = m
          if m.captura then caps[#caps+1] = m end
        end
      end
    end
  end
  if #caps > 0 then return caps end
  return todos
end

function M.mover(j, r, c, r2, c2)
  for _, m in ipairs(M.movimentos(j)) do
    if m[1] == r and m[2] == c and m[3] == r2 and m[4] == c2 then
      local p = j.t[r][c]
      j.t[r][c] = false
      j.t[r2][c2] = p
      if m.captura then j.t[m.captura[1]][m.captura[2]] = false end
      if p == "b" and r2 == 1 then j.t[r2][c2] = "B" end
      if p == "p" and r2 == 8 then j.t[r2][c2] = "P" end
      j.vez = j.vez == "b" and "p" or "b"
      return true, m.captura ~= nil
    end
  end
  return nil, "movimento inválido"
end

function M.contar(j)
  local n = { b = 0, p = 0 }
  for r = 1, 8 do for c = 1, 8 do
    local p = j.t[r][c]
    if p then n[dono(p)] = n[dono(p)] + 1 end
  end end
  return n
end

function M.vencedor(j)
  local n = M.contar(j)
  if n.b == 0 then return "p" end
  if n.p == 0 then return "b" end
  if #M.movimentos(j) == 0 then return j.vez == "b" and "p" or "b" end
  return nil
end
return M
