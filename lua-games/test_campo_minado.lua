local cm = require("campo_minado")
assert(not pcall(cm.novo, 2, 2, { { 3, 1 } }))
assert(not pcall(cm.novo, 2, 2, { { 1, 1 }, { 1, 1 } }))

local j = cm.novo(3, 3, { { 1, 1 } })
assert(cm.vizinhas(j, 2, 2) == 1 and cm.vizinhas(j, 3, 3) == 0 and cm.vizinhas(j, 1, 2) == 1)
assert(cm.texto(j) == "###\n###\n###")
-- flood fill a partir do canto oposto abre tudo menos a mina
assert(cm.abrir(j, 3, 3) == 8)
assert(j.estado == "venceu")
assert(cm.texto(j) == "#1 \n11 \n   ")
local r, e = cm.abrir(j, 1, 1); assert(r == nil and e == "jogo encerrado")

-- bandeira protege a célula e abre parcialmente
j = cm.novo(3, 4, { { 1, 1 }, { 3, 4 } })
assert(cm.bandeira(j, 1, 1) == true)
assert(cm.abrir(j, 1, 1) == 0 and j.estado == "jogando")
assert(cm.texto(j):sub(1, 4) == "F###")
assert(cm.bandeira(j, 1, 1) == false)
assert(cm.abrir(j, 2, 3) == 1)   -- número, não expande
assert(cm.abrir(j, 2, 3) == 0)   -- já aberta
r, e = cm.bandeira(j, 2, 3); assert(r == nil and e == "célula aberta")
r, e = cm.abrir(j, 9, 9); assert(r == nil and e == "posição inválida")
-- pisar na mina perde
cm.abrir(j, 3, 4)
assert(j.estado == "perdeu")
assert(cm.texto(j):sub(-1) == "*")

-- sorteio determinístico com rand fixo
local m = cm.sortear_minas(2, 2, 2, function() return 1 end, { 1, 1 })
assert(#m == 2 and m[1][1] == 1 and m[1][2] == 2 and m[2][1] == 2 and m[2][2] == 1)
assert(not pcall(cm.sortear_minas, 2, 2, 4, function() return 1 end, { 1, 1 }))
print("ok")
