-- jogo/ui.lua: desenha a faixa do topo, o painel lateral com as instruções da fase
-- e as mensagens de erro.
--
-- O painel tem dois modos:
--   - painel simples (padrão): só o que ajuda a jogar e a entender a fase;
--   - detalhes técnicos (F2): mostra também os testes da fase e o arquivo do roteiro.
-- O painel é montado de cima para baixo: cada bloco mede a altura do próprio texto
-- e o próximo começa logo abaixo. Assim nada se sobrepõe, qualquer que seja o tamanho do texto.

local escala = require("jogo.escala")
local utf8 = require("utf8")

local ui = {}

ui.TOPO = 60          -- altura da faixa do topo, em pixels
ui.PAINEL_X = 600     -- onde começa o painel lateral (à direita do mapa)
ui.LARGURA = 960
ui.ALTURA = 580

local MARGEM = 16
local LARGURA_TEXTO = ui.LARGURA - ui.PAINEL_X - 2 * MARGEM

local function texto(t, x, y, cor, tamanho)
    if tamanho then love.graphics.setFont(escala.fonte(tamanho)) end
    love.graphics.setColor(cor or { 1, 1, 1 })
    love.graphics.print(t, x, y)
end

-- Escreve um parágrafo com quebra de linha e devolve a altura que ele ocupou.
local function paragrafo(t, x, y, largura, cor, tamanho)
    local f = escala.fonte(tamanho)
    love.graphics.setFont(f)
    love.graphics.setColor(cor)
    love.graphics.printf(t, x, y, largura)
    local _, linhas = f:getWrap(t, largura)
    return #linhas * f:getHeight() * f:getLineHeight()
end

-- Como paragrafo, mas escreve só as linhas que cabem em altura_max; se cortar, termina com "...".
local function paragrafo_limitado(t, x, y, largura, altura_max, cor, tamanho)
    local f = escala.fonte(tamanho)
    local _, linhas = f:getWrap(t, largura)
    local cabem = math.floor(altura_max / (f:getHeight() * f:getLineHeight()))
    if cabem < 1 then return end
    if #linhas > cabem then
        local ultima = linhas[cabem]
        while ultima ~= "" and f:getWidth(ultima .. "...") > largura do
            ultima = ultima:sub(1, utf8.offset(ultima, -1) - 1)   -- tira uma letra (com acento ou não)
        end
        linhas[cabem] = ultima .. "..."
        t = table.concat(linhas, "\n", 1, cabem)
    end
    paragrafo(t, x, y, largura, cor, tamanho)
end

-- Usa conversoes.formatar_tempo (da fase 1) quando ela já estiver escrita.
-- (pcall testa sem travar o jogo: quem ainda está na fase 1 vê "--:--" em vez de um erro)
-- Enquanto não estiver, mostra "--:--".
local function tempo_formatado(segundos)
    local ok, conv = pcall(require, "jogo.conversoes")
    if ok and type(conv.formatar_tempo) == "function" then
        local ok2, s = pcall(conv.formatar_tempo, segundos)
        if ok2 and type(s) == "string" then return s end
    end
    return "--:--"
end

function ui.fundo()
    love.graphics.setColor(0.08, 0.09, 0.11)
    love.graphics.rectangle("fill", 0, 0, ui.LARGURA, ui.ALTURA)   -- só a área do jogo (fora dela fica preto)
end

-- Mostra o erro de quando um módulo não carrega (por exemplo, quando falta um "end").
function ui.erro(mensagem)
    texto("Erro ao carregar um dos módulos:", 20, 20, { 1, 0.6, 0.6 }, 14)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf(mensagem, 20, 50, ui.LARGURA - 40)
    texto("Após a correção, F5 recarrega os módulos.", 20, ui.ALTURA - 40, { 0.6, 0.9, 1 })
end

-- Um coração (vida): dois círculos em cima e um triângulo embaixo.
-- "cheio" = vida que ainda tem; vazio = vida perdida (fica quase transparente).
local function coracao(x, y, r, cheio)
    if cheio then love.graphics.setColor(1, 0.35, 0.45) else love.graphics.setColor(1, 1, 1, 0.18) end
    love.graphics.circle("fill", x - r * 0.5, y, r * 0.55)
    love.graphics.circle("fill", x + r * 0.5, y, r * 0.55)
    love.graphics.polygon("fill", x - r * 1.03, y + r * 0.15, x + r * 1.03, y + r * 0.15, x, y + r * 1.15)
end

function ui.topo(estado)
    love.graphics.setColor(0.13, 0.15, 0.19)
    love.graphics.rectangle("fill", 0, 0, ui.LARGURA, ui.TOPO)
    local d = estado.dados or {}

    -- nome da fase
    texto(string.format("Fase %d", estado.nivel), 14, 8, { 0.6, 0.9, 1 }, 13)
    texto(d.nome or "?", 14, 26, { 1, 1, 1 }, 20)

    -- vidas em corações
    local a = estado.agente
    local vidas = a and a.vidas or 0
    local maximo = math.max(5, vidas)
    for i = 1, maximo do
        coracao(222 + (i - 1) * 24, 28, 9, i <= vidas)
    end

    -- barra de tempo: vai esvaziando e fica vermelha nos últimos 30 segundos.
    -- A parte cheia é a largura total vezes a fração de tempo que sobrou (resto / total).
    local total = d.tempo or 1
    local resto = math.max(0, estado.tempo or 0)
    local bx, by, bw, bh = 370, 22, 300, 16
    love.graphics.setColor(1, 1, 1, 0.12)
    love.graphics.rectangle("fill", bx, by, bw, bh, 8)
    if resto <= 30 then love.graphics.setColor(1, 0.4, 0.4) else love.graphics.setColor(0.45, 0.85, 1) end
    love.graphics.rectangle("fill", bx, by, bw * math.min(1, resto / total), bh, 8)
    texto(tempo_formatado(resto), bx + bw + 10, by - 3, { 1, 1, 1 }, 18)

    -- pontos
    love.graphics.setFont(escala.fonte(13))
    love.graphics.setColor(0.7, 0.75, 0.8)
    love.graphics.printf("PONTOS", ui.LARGURA - 200, 8, 186, "right")
    love.graphics.setFont(escala.fonte(22))
    love.graphics.setColor(1, 0.85, 0.3)
    love.graphics.printf(tostring(estado.pontos or 0), ui.LARGURA - 200, 24, 186, "right")
end

-- extras (opcional) vem do main.lua:
--   extras.agressores       texto com os inimigos restantes por tipo
--   extras.monitor(x, y, w) função que desenha o monitor do paciente e devolve a altura
function ui.painel_lateral(estado, extras)
    extras = extras or {}
    local x, y = ui.PAINEL_X + MARGEM, ui.TOPO + 12
    love.graphics.setColor(0.11, 0.12, 0.15)
    love.graphics.rectangle("fill", ui.PAINEL_X, ui.TOPO, ui.LARGURA - ui.PAINEL_X, ui.ALTURA - ui.TOPO)

    local d = estado.dados or {}

    -- onde estamos e quem luta contra quem
    texto(d.local_corpo or "?", x, y, { 0.6, 0.9, 1 }, 18)
    y = y + 26
    love.graphics.setFont(escala.fonte(14))
    local defensor = d.defensor or "?"
    texto(defensor, x, y, { 0.5, 1, 0.6 })
    local w = escala.fonte(14):getWidth(defensor .. "  ")
    texto("contra", x + w, y, { 0.6, 0.6, 0.65 })
    w = w + escala.fonte(14):getWidth("contra  ")
    texto(d.ameaca or "?", x + w, y, { 1, 0.75, 0.4 })
    y = y + 26

    -- descrição da fase
    y = y + paragrafo(d.descricao or "", x, y, LARGURA_TEXTO, { 0.85, 0.85, 0.85 }, 14) + 10

    -- "Você sabia?" num quadro destacado
    local f = escala.fonte(14)
    local _, linhas = f:getWrap(d.imunologia or "", LARGURA_TEXTO - 20)
    local altura_quadro = 30 + #linhas * f:getHeight() * f:getLineHeight()
    love.graphics.setColor(0.16, 0.2, 0.3)
    love.graphics.rectangle("fill", x - 4, y, LARGURA_TEXTO + 8, altura_quadro, 8)
    texto("Você sabia?", x + 6, y + 6, { 0.75, 0.82, 1 }, 13)
    paragrafo(d.imunologia or "", x + 6, y + 24, LARGURA_TEXTO - 20, { 0.88, 0.9, 1 }, 14)
    y = y + altura_quadro + 12

    -- agressores restantes
    if extras.agressores then
        y = y + paragrafo("Agressores: " .. extras.agressores, x, y, LARGURA_TEXTO, { 1, 0.75, 0.4 }, 14) + 10
    end

    -- monitor do paciente (fase 4 em diante)
    if extras.monitor then
        love.graphics.setFont(escala.fonte(13))
        y = y + extras.monitor(x - 4, y, LARGURA_TEXTO + 8) + 10
    end

    -- detalhes técnicos: testes e roteiro na mesma linha; a primeira falha usa o que sobrar até o rodapé
    if estado.mostrar_detalhes then
        local r = estado.resultado_testes
        local py = y - 6   -- aproveita parte do espaço entre blocos: na fase 4 a sobra é pequena
        local lx = x
        if r then
            local cor = (r.passou == r.total and r.total > 0) and { 0.5, 1, 0.5 } or { 1, 0.6, 0.6 }
            local placar = string.format("Testes: %d/%d  ·  ", r.passou, r.total)
            texto(placar, x, py, cor, 13)
            lx = x + escala.fonte(13):getWidth(placar)
        end
        texto(string.format("Roteiro: docs/roteiros/fase%02d.md", estado.nivel), lx, py, { 0.6, 0.9, 1 }, 13)
        if r and r.primeira_falha then
            paragrafo_limitado("Primeira falha: " .. r.primeira_falha, x, py + 16, LARGURA_TEXTO,
                ui.ALTURA - 54 - (py + 16), { 1, 0.7, 0.7 }, 13)
        end
    end

    -- ajuda no rodapé
    love.graphics.setFont(escala.fonte(12))
    love.graphics.setColor(0.55, 0.58, 0.62)
    if estado.mostrar_detalhes then
        love.graphics.printf("F5 recarrega  ·  PgUp/PgDn troca de fase", x, ui.ALTURA - 54, LARGURA_TEXTO)
    end
    love.graphics.printf("Setas andam  ·  Espaço cápsula  ·  P pausa", x, ui.ALTURA - 38, LARGURA_TEXTO)
    love.graphics.printf("M som  ·  F11 tela cheia  ·  F2 detalhes",
        x, ui.ALTURA - 22, LARGURA_TEXTO)
end

return ui
