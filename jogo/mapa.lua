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

-- mapa.tipo provisório: as bordas e os pilares (coluna e linha ímpares) são parede, o resto é piso.
-- Ele ignora o "m" porque ainda não tem mapa carregado. Na fase 3 eu apago esta função e escrevo a versão de verdade (TODO 3.2).
function mapa.tipo(m, c, l)
    if c <= 1 or l <= 1 or c >= 15 or l >= 13 then return "parede" end
    if c % 2 == 1 and l % 2 == 1 then return "parede" end
    return "piso"
end

return mapa
