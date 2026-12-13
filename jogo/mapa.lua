-- Implementacao Fase 2 e 3 · Lua: laços (for) e tabelas  (docs/licoes/fase03.md, passos 1 e 2)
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

-- Cor de cada tipo de célula. Outro dicionário, agora de tipo -> cor.
local CORES = {
    parede = config.COR_PAREDE,
    biofilme = config.COR_BIOFILME,
    piso = config.COR_CHAO,
    porta = config.COR_PORTA,
    sensor = config.COR_SENSOR,
    bomba = config.COR_CHAO,   -- a bomba é desenhada por cima, pelo jogo/bombas.lua
}

-- TODO 3.4 — Desenha o mapa: um quadrado por célula, com a cor do tipo.
-- Os mesmos dois for do carregar. O pixel de cada célula sai do conversoes.celula_para_pixel
-- (como a coluna 1 começa no pixel 0, (c - 1) * tam já dá o canto de cima à esquerda).
function mapa.desenhar(m, tam)
    for l = 1, m.linhas do
        for c = 1, m.colunas do
            local tipo = m.celulas[l][c]
            local x, y = (c - 1) * tam, (l - 1) * tam
            love.graphics.setColor(CORES[tipo] or config.COR_CHAO)
            love.graphics.rectangle("fill", x, y, tam, tam)

            if tipo == "biofilme" then
                -- pontinhos para parecer muco/biofilme, e não uma parede lisa
                love.graphics.setColor(1, 1, 1, 0.18)
                love.graphics.circle("fill", x + tam * 0.3, y + tam * 0.35, tam * 0.09)
                love.graphics.circle("fill", x + tam * 0.68, y + tam * 0.6, tam * 0.11)
            elseif tipo == "porta" then
                love.graphics.setColor(1, 1, 1, 0.8)
                love.graphics.rectangle("line", x + 6, y + 6, tam - 12, tam - 12)
            elseif tipo == "sensor" then
                love.graphics.setColor(1, 1, 1, 0.8)
                love.graphics.circle("line", x + tam / 2, y + tam / 2, tam * 0.25)
            end

            if config.MOSTRAR_GRADE then
                love.graphics.setColor(0, 0, 0, 0.15)
                love.graphics.rectangle("line", x, y, tam, tam)
            end
        end
    end
end

return mapa
