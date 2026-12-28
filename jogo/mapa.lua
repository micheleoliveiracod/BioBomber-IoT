-- Implementacao Fase 2 e 3 · Lua: laços (for) e tabelas  (docs/roteiros/fase03.md, passos 1 e 2)
--
-- Informacoes:
-- jogo/mapa.lua — a grade do tecido, um pedaço do corpo humano.
-- Na fase 2 ainda não existia mapa de verdade, então havia só um mapa.tipo provisório.
-- Na fase 3 o mapa passa a ser lido do arquivo niveis/nivelNN.lua, que guarda o desenho
-- do tecido como uma lista de textos (uma string por linha).
--
-- O mapa carregado é uma tabela assim:
--   m.colunas, m.linhas       tamanho da grade
--   m.celulas[l][c]           o que tem na célula: "parede", "biofilme", "piso", "sensor"...
--                             (uma MATRIZ: tabela de linhas, e cada linha é uma tabela de células)
--   m.inicio = { c, l }       onde o defensor começa
--   m.porta  = { c, l, revelada }   a saída, escondida embaixo do biofilme
--   m.inimigos = { { tipo, c, l }, ... }   lista com os inimigos do desenho
--   m.sensores = { { c, l }, ... }         lista com os nanossensores (usados a partir da fase 4)

local config = require("jogo.config")

local mapa = {}

-- Dicionário: símbolo do desenho -> tipo de inimigo.
-- Uma tabela com chaves de texto funciona como um dicionário: INIMIGOS["l"] devolve "levedura".
mapa.INIMIGOS = {
    b = "bacteria",
    e = "encapsulada",
    l = "levedura",
    i = "influenza",
    c = "colonia",
    m = "cancer",
    u = "fungo",
    o = "toxina",
    v = "virus",
    X = "superbacteria",
}

-- TODO 3.1 — Lê o desenho (lista de strings) e monta o mapa.
-- Dois for, um dentro do outro: o de fora percorre as linhas, o de dentro as colunas.
-- string.sub(texto, c, c) pega o caractere da posição c (o primeiro é a posição 1).
-- O que cada símbolo vira:
--   "#" -> "parede"      "%" -> "biofilme"      "." -> "piso"
--   "P" -> "piso", e guarda m.inicio
--   "E" -> "biofilme" (a saída começa escondida), e guarda m.porta
--   "S" -> "sensor", e guarda o sensor em m.sensores
--   letra de inimigo -> "piso", e guarda o inimigo em m.inimigos (table.insert)
function mapa.carregar(desenho)
    local m = {
        colunas = #desenho[1],
        linhas = #desenho,
        celulas = {},
        inicio = { c = 2, l = 2 },
        porta = { c = 0, l = 0, revelada = false },
        inimigos = {},
        sensores = {},
    }

    for l = 1, m.linhas do
        m.celulas[l] = {}
        local linha = desenho[l]
        for c = 1, m.colunas do
            local s = string.sub(linha, c, c)
            local tipo = "piso"

            if s == "#" then
                tipo = "parede"
            elseif s == "%" then
                tipo = "biofilme"
            elseif s == "P" then
                m.inicio = { c = c, l = l }
            elseif s == "E" then
                tipo = "biofilme"
                m.porta = { c = c, l = l, revelada = false }
            elseif s == "S" then
                tipo = "sensor"
                table.insert(m.sensores, { c = c, l = l })
            elseif mapa.INIMIGOS[s] then
                table.insert(m.inimigos, { tipo = mapa.INIMIGOS[s], c = c, l = l })
            end

            m.celulas[l][c] = tipo
        end
    end

    return m
end

-- Confere se (c, l) fica dentro da grade do mapa m.
local function dentro(m, c, l)
    return c >= 1 and c <= m.colunas and l >= 1 and l <= m.linhas
end

-- TODO 3.2 — O que tem na célula (c, l)? (substitui o mapa.tipo provisório da fase 2)
-- Fora do mapa não existe célula, então devolve nil (e o colisao.pode_andar(nil) bloqueia).
-- Dentro, basta ler a matriz: primeiro a linha, depois a coluna.
function mapa.tipo(m, c, l)
    if not dentro(m, c, l) then return nil end
    return m.celulas[l][c]
end

-- TODO 3.3 — Troca o que tem na célula (c, l). Exemplo: o biofilme destruído vira "piso".
-- Fora do mapa não faz nada, para não criar linhas novas sem querer na matriz.
function mapa.definir(m, c, l, tipo)
    if dentro(m, c, l) then
        m.celulas[l][c] = tipo
    end
end

-- Clareia (f > 1) ou escurece (f < 1) uma cor, para dar volume sem precisar de outra cor.
local function tom(cor, f, alfa)
    return { math.min(1, cor[1] * f), math.min(1, cor[2] * f), math.min(1, cor[3] * f), alfa or 1 }
end

-- Um "acaso" que é sempre o mesmo para a mesma célula: assim a textura não fica piscando.
local function variacao(c, l)
    return ((c * 7 + l * 13) % 5) / 5
end

-- TODO 3.4 — Desenha o mapa: um quadrado por célula, com a cor do tipo.
-- Os mesmos dois for do carregar. O pixel de cada célula sai do conversoes.celula_para_pixel
-- (como a coluna 1 começa no pixel 0, (c - 1) * tam já dá o canto de cima à esquerda).
--
-- "cores" (opcional) é a paleta do nível (niveis/nivelNN.lua, campo cores), para cada parte
-- do corpo ter a sua cara. O que faltar na paleta vem do config.lua.
-- Cada tipo tem também uma FORMA diferente (tecido com células, biofilme arredondado), para que
-- dê para distinguir mesmo sem perceber bem as cores (daltonismo).
function mapa.desenhar(m, tam, cores)
    cores = cores or {}
    local cor_chao = cores.chao or config.COR_CHAO
    local cor_parede = cores.parede or config.COR_PAREDE
    local cor_biofilme = cores.biofilme or config.COR_BIOFILME

    for l = 1, m.linhas do
        for c = 1, m.colunas do
            local tipo = m.celulas[l][c]
            local x, y = (c - 1) * tam, (l - 1) * tam
            local v = variacao(c, l)

            -- o chão aparece embaixo de tudo, com uma leve variação de tom (textura)
            love.graphics.setColor(tom(cor_chao, 0.92 + 0.16 * v))
            love.graphics.rectangle("fill", x, y, tam, tam)

            if tipo == "parede" then
                -- tecido: bloco com borda clara em cima (volume) e duas células com núcleo
                love.graphics.setColor(cor_parede)
                love.graphics.rectangle("fill", x, y, tam, tam)
                love.graphics.setColor(tom(cor_parede, 1.12))
                love.graphics.rectangle("fill", x, y, tam, tam * 0.12)
                love.graphics.setColor(tom(cor_parede, 0.82))
                love.graphics.rectangle("fill", x, y + tam * 0.9, tam, tam * 0.1)
                love.graphics.setColor(tom(cor_parede, 0.9))
                love.graphics.ellipse("line", x + tam * 0.3, y + tam * 0.42, tam * 0.2, tam * 0.15)
                love.graphics.ellipse("line", x + tam * 0.7, y + tam * (0.55 + 0.1 * v), tam * 0.18, tam * 0.14)
                love.graphics.setColor(tom(cor_parede, 0.75))
                love.graphics.circle("fill", x + tam * 0.3, y + tam * 0.42, tam * 0.05)
                love.graphics.circle("fill", x + tam * 0.7, y + tam * (0.55 + 0.1 * v), tam * 0.045)
            elseif tipo == "biofilme" then
                -- biofilme / muco: massa arredondada com bolhas (não é parede lisa)
                love.graphics.setColor(tom(cor_biofilme, 0.7))
                love.graphics.rectangle("fill", x + 2, y + 3, tam - 4, tam - 4, tam * 0.3)
                love.graphics.setColor(cor_biofilme)
                love.graphics.rectangle("fill", x + 2, y + 1, tam - 4, tam - 5, tam * 0.3)
                love.graphics.setColor(1, 1, 1, 0.35)
                love.graphics.circle("fill", x + tam * (0.28 + 0.1 * v), y + tam * 0.32, tam * 0.08)
                love.graphics.circle("fill", x + tam * 0.66, y + tam * (0.58 - 0.08 * v), tam * 0.11)
                love.graphics.circle("line", x + tam * 0.4, y + tam * 0.7, tam * 0.06)
            elseif tipo == "porta" then
                -- saída: anel brilhante com uma seta
                local brilho = 0.6 + 0.4 * math.abs(math.sin((love.timer and love.timer.getTime() or 0) * 3))
                love.graphics.setColor(config.COR_PORTA[1], config.COR_PORTA[2], config.COR_PORTA[3], brilho)
                love.graphics.circle("fill", x + tam / 2, y + tam / 2, tam * 0.38)
                love.graphics.setColor(1, 1, 1, 0.9)
                love.graphics.circle("line", x + tam / 2, y + tam / 2, tam * 0.38)
                love.graphics.polygon("fill", x + tam * 0.5, y + tam * 0.25, x + tam * 0.72, y + tam * 0.5,
                    x + tam * 0.58, y + tam * 0.5, x + tam * 0.58, y + tam * 0.74, x + tam * 0.42, y + tam * 0.74,
                    x + tam * 0.42, y + tam * 0.5, x + tam * 0.28, y + tam * 0.5)
            elseif tipo == "sensor" then
                love.graphics.setColor(config.COR_SENSOR)
                love.graphics.rectangle("fill", x + 4, y + 4, tam - 8, tam - 8, 6)
                love.graphics.setColor(1, 1, 1, 0.8)
                love.graphics.circle("line", x + tam / 2, y + tam / 2, tam * 0.25)
            end

            if config.MOSTRAR_GRADE then
                love.graphics.setColor(0, 0, 0, 0.06)   -- grade bem suave: ajuda a contar casas sem poluir
                love.graphics.rectangle("line", x, y, tam, tam)
            end
        end
    end
end

return mapa
