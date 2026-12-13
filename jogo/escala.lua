-- jogo/escala.lua: faz o jogo caber em qualquer tamanho de janela (e na tela cheia do projetor).
--
-- O jogo é desenhado sempre numa área "virtual" de 960 x 580 pixels. Na hora de mostrar, essa
-- área é ampliada (ou reduzida) para caber na janela, sem distorcer: sobra uma faixa preta
-- nas laterais ou em cima e embaixo quando a proporção da tela é diferente.
-- As fontes são criadas já na resolução da tela (dpiscale), para o texto não ficar borrado.

local escala = {
    LARGURA = 960,
    ALTURA = 580,
    s = 1,          -- quanto a área virtual foi ampliada
    ox = 0,         -- deslocamento (faixa preta) à esquerda
    oy = 0,         -- deslocamento (faixa preta) em cima
    fontes = {},
}

-- Recalcula a escala para uma janela de w x h pixels.
function escala.atualizar(w, h)
    escala.s = math.min(w / escala.LARGURA, h / escala.ALTURA)
    escala.ox = math.floor((w - escala.LARGURA * escala.s) / 2)
    escala.oy = math.floor((h - escala.ALTURA * escala.s) / 2)
    escala.fontes = {}   -- as fontes são refeitas na nova resolução
end

-- Fonte de "tamanho" pixels virtuais, nítida na escala atual.
function escala.fonte(tamanho)
    local f = escala.fontes[tamanho]
    if not f then
        f = love.graphics.newFont(tamanho, "normal", escala.s * love.graphics.getDPIScale())
        escala.fontes[tamanho] = f
    end
    return f
end

-- Começa a desenhar na área virtual (chamar escala.terminar() no fim).
function escala.comecar()
    love.graphics.push()
    love.graphics.translate(escala.ox, escala.oy)
    love.graphics.scale(escala.s)
end

function escala.terminar()
    love.graphics.pop()
end

-- Liga/desliga a tela cheia (F11).
function escala.alternar_tela_cheia()
    love.window.setFullscreen(not love.window.getFullscreen(), "desktop")
    escala.atualizar(love.graphics.getDimensions())
end

-- Tamanho inicial da janela: o maior que cabe em ~85% da área de trabalho, mantendo a proporção.
function escala.janela_inicial()
    local dw, dh = love.window.getDesktopDimensions()
    local s = math.max(1, math.min(dw * 0.85 / escala.LARGURA, dh * 0.85 / escala.ALTURA))
    love.window.setMode(math.floor(escala.LARGURA * s), math.floor(escala.ALTURA * s),
        { resizable = true, minwidth = 640, minheight = 387 })
    escala.atualizar(love.graphics.getDimensions())
end

return escala
