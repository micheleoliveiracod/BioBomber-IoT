-- jogo/telas.lua: as telas por cima do jogo (título, apresentação da fase, pausa, vitória,
-- derrota e fim). Cada tela é um quadro no meio da janela com o fundo escurecido.

local telas = {}

local LARGURA, ALTURA = 960, 580
local fontes = {}

local function fonte(tamanho)
    if not fontes[tamanho] then fontes[tamanho] = love.graphics.newFont(tamanho) end
    return fontes[tamanho]
end

-- Fundo escuro + quadro central. Devolve a posição do quadro.
local function quadro(largura, altura, cor_borda)
    love.graphics.setColor(0, 0, 0, 0.72)
    love.graphics.rectangle("fill", 0, 0, LARGURA, ALTURA)
    local x, y = (LARGURA - largura) / 2, (ALTURA - altura) / 2
    love.graphics.setColor(0.1, 0.11, 0.15, 0.97)
    love.graphics.rectangle("fill", x, y, largura, altura, 12)
    love.graphics.setColor(cor_borda or { 0.6, 0.9, 1 })
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", x, y, largura, altura, 12)
    love.graphics.setLineWidth(1)
    return x, y
end

local function centralizado(texto, y, tamanho, cor, x, largura)
    love.graphics.setFont(fonte(tamanho))
    love.graphics.setColor(cor or { 1, 1, 1 })
    love.graphics.printf(texto, x or 0, y, largura or LARGURA, "center")
end

local function texto_bloco(texto, x, y, largura, tamanho, cor)
    love.graphics.setFont(fonte(tamanho))
    love.graphics.setColor(cor or { 0.85, 0.85, 0.85 })
    love.graphics.printf(texto, x, y, largura, "left")
end

-- "Enter" piscando no rodapé do quadro
local function aviso_tecla(texto, y, t)
    local alfa = 0.55 + 0.45 * math.abs(math.sin(t * 3))
    centralizado(texto, y, 15, { 0.6, 0.9, 1, alfa })
end

function telas.titulo(t)
    local x, y = quadro(620, 330)
    centralizado("BioBomber", y + 40, 54, { 0.6, 0.95, 1 })
    centralizado("Defenda o corpo humano com cápsulas de anticorpos", y + 120, 17, { 0.85, 0.85, 0.85 })
    centralizado("Cada fase é um lugar do corpo, uma célula de defesa e um invasor diferente.", y + 150, 14, { 0.7, 0.75, 0.8 })
    centralizado("Setas/WASD andam  ·  Espaço solta a cápsula  ·  P pausa  ·  M som", y + 205, 14, { 0.7, 0.75, 0.8 })
    aviso_tecla("Aperte Enter para jogar", y + 270, t)
    love.graphics.setFont(fonte(12))
end

function telas.intro(dados, nivel, t)
    local x, y = quadro(640, 360, { 0.5, 1, 0.6 })
    centralizado(string.format("Fase %d", nivel), y + 22, 16, { 0.6, 0.9, 1 })
    centralizado(dados.nome or "", y + 44, 34, { 1, 1, 1 })
    centralizado(string.format("%s  ·  %s  contra  %s", dados.local_corpo or "?", dados.defensor or "?", dados.ameaca or "?"),
        y + 94, 15, { 1, 0.8, 0.45 })
    texto_bloco(dados.descricao or "", x + 36, y + 130, 568, 15)
    texto_bloco("Você sabia? " .. (dados.imunologia or ""), x + 36, y + 215, 568, 15, { 0.75, 0.82, 1 })
    aviso_tecla("Aperte Enter para começar", y + 315, t)
    love.graphics.setFont(fonte(12))
end

function telas.pausa(t)
    local _, y = quadro(360, 140)
    centralizado("Pausado", y + 30, 30, { 0.6, 0.9, 1 })
    aviso_tecla("P para continuar", y + 90, t)
    love.graphics.setFont(fonte(12))
end

function telas.vitoria(dados, placar, t)
    local x, y = quadro(560, 330, { 0.5, 1, 0.6 })
    centralizado("Infecção controlada!", y + 26, 32, { 0.5, 1, 0.6 })
    if placar then
        local linhas = {
            string.format("Agressores eliminados   %3d  x 100", placar.eliminados),
            string.format("Segundos restantes      %3d  x  10", math.floor(placar.tempo)),
            string.format("Vidas                   %3d  x 500", placar.vidas),
        }
        for i, linha in ipairs(linhas) do
            centralizado(linha, y + 76 + (i - 1) * 24, 16, { 0.85, 0.85, 0.85 })
        end
        centralizado(string.format("+%d pontos", placar.pontos), y + 156, 24, { 1, 0.85, 0.3 })
    end
    texto_bloco(dados.imunologia or "", x + 36, y + 200, 488, 14, { 0.75, 0.82, 1 })
    aviso_tecla("Enter: próxima fase", y + 290, t)
    love.graphics.setFont(fonte(12))
end

function telas.derrota(motivo, t)
    local _, y = quadro(520, 200, { 1, 0.5, 0.5 })
    centralizado("A infecção venceu desta vez", y + 30, 26, { 1, 0.6, 0.6 })
    centralizado(motivo or "", y + 82, 16, { 0.85, 0.85, 0.85 })
    aviso_tecla("Enter: tentar de novo", y + 145, t)
    love.graphics.setFont(fonte(12))
end

function telas.fim(pontos, t)
    local _, y = quadro(560, 220, { 1, 0.85, 0.3 })
    centralizado("Você concluiu todas as fases disponíveis!", y + 34, 22, { 1, 0.85, 0.3 })
    centralizado(string.format("Pontuação total: %d", pontos), y + 90, 26, { 1, 1, 1 })
    aviso_tecla("Enter: jogar de novo desde a fase 1", y + 160, t)
    love.graphics.setFont(fonte(12))
end

return telas
