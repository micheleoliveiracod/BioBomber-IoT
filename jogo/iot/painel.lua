-- Implementacao Fase 4 · IoT: monitor do paciente  (docs/roteiros/fase04.md, passo 8)
--
-- Informacoes:
-- jogo/iot/painel.lua — o monitor do paciente, que ASSINA os tópicos dos sensores.
-- Ele não conhece os sensores: só recebe (tópico, mensagem) do broker e descobre de quem é a
-- leitura lendo o próprio tópico. Para isso usa string.match com um PADRÃO:
--
--     ("biobomber/pulmao/sensor03/carga"):match("^biobomber/([%w_]+)/([%w_]+)/([%w_]+)$")
--         -> "pulmao", "sensor03", "carga"
--
--   ^ e $     o texto inteiro precisa seguir o padrão (do começo ao fim)
--   [%w_]+    uma ou mais letras, números ou "_"
--   ( )       cada parênteses CAPTURA um pedaço, e o match devolve os pedaços capturados
--
-- No MQTT a mensagem chega como texto (bytes); tonumber transforma "4" em 4.

local painel = {}

painel.MAX_HISTORICO = 40    -- quantas leituras de cada sensor o gráfico guarda
painel.ALERTA = 3            -- carga a partir da qual o monitor acusa alerta

function painel.novo()
    return { leituras = {}, ordem = {} }
end

-- TODO 4.11 — Recebe uma mensagem do broker e guarda a leitura. Devolve true se aceitou.
-- Ignora (devolve false) tópico fora do padrão e mensagem que não é número.
-- Cada sensor tem: regiao, id, grandeza, valor (última leitura) e historico (lista).
-- O histórico tem limite: quando passa de MAX_HISTORICO, sai o mais antigo (table.remove(h, 1)).
function painel.receber(p, topico, mensagem)
    local regiao, id, grandeza = string.match(topico, "^biobomber/([%w_]+)/([%w_]+)/([%w_]+)$")
    if not regiao then return false end
    local valor = tonumber(mensagem)
    if not valor then return false end

    local leitura = p.leituras[id]
    if leitura == nil then
        leitura = { regiao = regiao, id = id, grandeza = grandeza, valor = valor, historico = {} }
        p.leituras[id] = leitura
        table.insert(p.ordem, id)    -- para desenhar sempre na mesma ordem
    end
    leitura.valor = valor
    table.insert(leitura.historico, valor)
    if #leitura.historico > painel.MAX_HISTORICO then
        table.remove(leitura.historico, 1)
    end
    return true
end

-- TODO 4.12 — Desenha o monitor: uma linha por sensor, com a carga atual e um gráfico do histórico.
-- Devolve a altura ocupada, para o painel lateral posicionar o que vem depois.
function painel.desenhar(p, x, y, largura, mensagens)
    local altura_linha = 30
    local altura = 24 + math.max(1, #p.ordem) * altura_linha
    love.graphics.setColor(0.02, 0.06, 0.05)
    love.graphics.rectangle("fill", x, y, largura, altura, 6)
    love.graphics.setColor(0.3, 0.9, 0.6)
    love.graphics.rectangle("line", x, y, largura, altura, 6)
    love.graphics.print(string.format("MONITOR DO PACIENTE  ·  %d msg MQTT", mensagens or 0), x + 8, y + 4)

    if #p.ordem == 0 then
        love.graphics.setColor(0.5, 0.7, 0.6)
        love.graphics.print("aguardando telemetria...", x + 8, y + 26)
        return altura
    end

    for i, id in ipairs(p.ordem) do
        local leitura = p.leituras[id]
        local ly = y + 22 + (i - 1) * altura_linha
        local alerta = leitura.valor >= painel.ALERTA
        if alerta then love.graphics.setColor(1, 0.45, 0.4) else love.graphics.setColor(0.4, 1, 0.65) end
        love.graphics.print(string.format("%s  carga %d%s", leitura.id, leitura.valor, alerta and "  ALERTA" or ""), x + 8, ly + 6)

        -- gráfico do histórico (estilo eletrocardiograma), à direita.
        -- Cada leitura vira um ponto; uma linha liga cada ponto ao anterior.
        --   x: cada leitura fica um "degrau" à direita da anterior (cabem MAX_HISTORICO leituras);
        --   y: quanto maior a carga, mais alto o ponto. Na tela o y cresce para BAIXO,
        --      por isso a conta é "fundo do gráfico - altura da carga".
        local gx, gw, gh = x + largura - 128, 120, altura_linha - 8   -- posição, largura e altura
        local h = leitura.historico
        local teto = painel.ALERTA + 1          -- cargas acima disso ficam no topo do gráfico
        local degrau = gw / (painel.MAX_HISTORICO - 1)
        local function altura_do_ponto(carga)
            return ly + 4 + gh - math.min(carga, teto) / teto * gh
        end
        for k = 2, #h do
            local x1 = gx + (k - 2) * degrau
            local x2 = gx + (k - 1) * degrau
            love.graphics.line(x1, altura_do_ponto(h[k - 1]), x2, altura_do_ponto(h[k]))
        end
    end
    return altura   -- quem chamou sabe onde o próximo bloco do painel pode começar
end

return painel
