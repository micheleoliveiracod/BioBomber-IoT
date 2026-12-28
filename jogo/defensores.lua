-- jogo/defensores.lua: o desenho de cada célula efetora, só com formas geométricas.
-- O neutrófilo continua sendo desenhado pelo agente.desenhar (fase 1). Os outros defensores
-- ganham aqui um desenho que lembra a célula de verdade, para quem joga reconhecer cada uma.

local agente = require("jogo.agente")
local conversoes = require("jogo.conversoes")

local defensores = {}

local function centro(a, tam)
    return conversoes.centro_da_celula(a.c, a.l, tam)
end

-- Macrófago: célula grande e irregular, com pseudópodes (os "braços" que englobam o
-- patógeno) e um núcleo redondo. O corpo "respira" devagar.
local function macrofago(a, tam, t)
    local x, y = centro(a, tam)
    -- O contorno é um polígono de 12 pontos em volta do centro (um a cada 30 graus).
    -- O raio de cada ponto muda com math.sin do tempo, e a célula parece se mexer.
    local pontos = {}
    for k = 0, 11 do
        local ang = k * math.pi / 6
        local r = tam * (0.36 + 0.07 * math.sin(k * 2.3 + t * 2.5))
        table.insert(pontos, x + math.cos(ang) * r)
        table.insert(pontos, y + math.sin(ang) * r)
    end
    love.graphics.setColor(0.85, 0.78, 0.95)
    love.graphics.polygon("fill", pontos)
    love.graphics.setColor(0.55, 0.45, 0.7)
    love.graphics.polygon("line", pontos)
    love.graphics.setColor(0.45, 0.3, 0.65)
    love.graphics.circle("fill", x - tam * 0.05, y + tam * 0.02, tam * 0.13)
    love.graphics.setColor(0.65, 0.55, 0.8)   -- vacúolos (o que já foi fagocitado)
    love.graphics.circle("fill", x + tam * 0.16, y - tam * 0.12, tam * 0.05)
    love.graphics.circle("fill", x + tam * 0.12, y + tam * 0.15, tam * 0.04)
end

-- Linfócitos (NK, B, T): células redondas e menores, com núcleo grande que ocupa quase tudo.
local function linfocito(a, tam, cor_corpo, cor_nucleo, detalhe)
    local x, y = centro(a, tam)
    love.graphics.setColor(cor_corpo)
    love.graphics.circle("fill", x, y, tam * 0.33)
    love.graphics.setColor(cor_nucleo)
    love.graphics.circle("fill", x + tam * 0.03, y, tam * 0.25)
    if detalhe == "granulos" then          -- NK: grânulos de perforina e granzimas
        love.graphics.setColor(1, 0.85, 0.4)
        for k = 0, 4 do
            local ang = k * 1.3
            love.graphics.circle("fill", x + math.cos(ang) * tam * 0.29, y + math.sin(ang) * tam * 0.29, tam * 0.035)
        end
    elseif detalhe == "anticorpos" then     -- B: anticorpos em Y na superfície
        love.graphics.setColor(0.95, 0.95, 1)
        for k = 0, 5 do
            local ang = k * math.pi / 3
            local bx, by = x + math.cos(ang) * tam * 0.33, y + math.sin(ang) * tam * 0.33
            local px, py = x + math.cos(ang) * tam * 0.43, y + math.sin(ang) * tam * 0.43
            love.graphics.line(bx, by, px, py)
            love.graphics.line(px, py, px + math.cos(ang + 0.7) * tam * 0.06, py + math.sin(ang + 0.7) * tam * 0.06)
            love.graphics.line(px, py, px + math.cos(ang - 0.7) * tam * 0.06, py + math.sin(ang - 0.7) * tam * 0.06)
        end
    elseif detalhe == "memoria" then        -- B de memória: anel dourado (lembra a vacina)
        love.graphics.setColor(1, 0.85, 0.3)
        love.graphics.circle("line", x, y, tam * 0.38)
    elseif detalhe == "receptor" then       -- T: receptores (TCR) curtinhos
        love.graphics.setColor(0.95, 0.95, 1)
        for k = 0, 7 do
            local ang = k * math.pi / 4
            love.graphics.line(x + math.cos(ang) * tam * 0.33, y + math.sin(ang) * tam * 0.33,
                x + math.cos(ang) * tam * 0.4, y + math.sin(ang) * tam * 0.4)
        end
    end
end

-- Desenha o defensor certo para o nome que está no nível (dados.defensor).
-- "t" é o tempo (love.timer.getTime) para as pequenas animações.
function defensores.desenhar(a, tam, nome, t)
    nome = nome or ""
    t = t or 0
    if nome:find("Macrófago") then
        macrofago(a, tam, t)
    elseif nome:find("NK") then
        linfocito(a, tam, { 0.8, 0.9, 0.85 }, { 0.3, 0.5, 0.45 }, "granulos")
    elseif nome:find("memória") then
        linfocito(a, tam, { 0.85, 0.85, 1 }, { 0.3, 0.35, 0.7 }, "memoria")
    elseif nome:find("Linfócito B") then
        linfocito(a, tam, { 0.85, 0.85, 1 }, { 0.3, 0.35, 0.7 }, "anticorpos")
    elseif nome:find("Linfócito T") then
        linfocito(a, tam, { 0.9, 0.85, 0.95 }, { 0.5, 0.3, 0.6 }, "receptor")
    else
        agente.desenhar(a, tam)   -- Neutrófilo (e qualquer outro): o desenho da fase 1
    end
end

return defensores
