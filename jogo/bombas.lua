-- Implementacao Fase 3 · Lua: laços (for / while) e listas  (docs/licoes/fase03.md, passos 3 e 4)
--
-- Informacoes:
-- jogo/bombas.lua — as cápsulas de anticorpos.
-- O defensor solta uma cápsula, ela espera o pavio (config.PAVIO_BOMBA) e libera anticorpos em cruz.
-- As cápsulas ativas ficam numa LISTA (tabela com índices 1, 2, 3...).

local config = require("jogo.config")
local mapa = require("jogo.mapa")

local bombas = {}

-- TODO 3.5 — Cria uma cápsula na célula (c, l) com o alcance do defensor.
-- O tempo começa com o pavio e vai descendo até 0.
function bombas.nova(c, l, alcance)
    return { c = c, l = l, alcance = alcance, tempo = config.PAVIO_BOMBA }
end

-- TODO 3.6 — Desconta dt do tempo de cada cápsula. As que chegarem a 0 explodem:
-- saem da lista e voltam numa lista nova, "explodiram".
-- Cuidado: tirar itens de uma lista enquanto a percorre pula elementos. Por isso o laço
-- anda de TRÁS PARA FRENTE (for i = #lista, 1, -1) e usa table.remove(lista, i).
-- Como ele anda ao contrário, cada cápsula que explode entra no começo de "explodiram"
-- (table.insert(explodiram, 1, b)), e assim a ordem original fica preservada.
function bombas.atualizar(lista, dt)
    local explodiram = {}
    for i = #lista, 1, -1 do
        local b = lista[i]
        b.tempo = b.tempo - dt
        if b.tempo <= 0 then
            table.remove(lista, i)
            table.insert(explodiram, 1, b)
        end
    end
    return explodiram
end

-- Desenha as cápsulas: um círculo dourado que pisca mais rápido quando o pavio está acabando.
function bombas.desenhar(lista, tam)
    for _, b in ipairs(lista) do
        local x, y = (b.c - 1) * tam + tam / 2, (b.l - 1) * tam + tam / 2
        local pulso = 1 + 0.08 * math.sin((config.PAVIO_BOMBA - b.tempo) * (4 + 10 / math.max(b.tempo, 0.3)))
        love.graphics.setColor(config.COR_BOMBA)
        love.graphics.circle("fill", x, y, tam * 0.3 * pulso)
        love.graphics.setColor(1, 1, 1, 0.7)
        love.graphics.circle("line", x, y, tam * 0.3 * pulso)
    end
end

return bombas
