-- jogo/sons.lua: efeitos sonoros gerados em código (síntese), sem arquivos de áudio.
-- Cada som é uma onda calculada amostra por amostra: 22050 amostras por segundo, cada uma
-- um número de -1 a 1. Assim o projeto continua sem recursos externos (nem licenças de terceiros).
-- M liga e desliga o som.

local sons = { ligado = true, fontes = {} }

local TAXA = 22050

-- Gera um som de "duracao" segundos. "onda(t, p)" devolve a amostra no tempo t
-- (p vai de 0 no começo a 1 no fim, útil para o volume ir sumindo).
local function gerar(duracao, onda)
    local n = math.floor(duracao * TAXA)
    local dados = love.sound.newSoundData(n, TAXA, 16, 1)
    for i = 0, n - 1 do
        local t = i / TAXA
        local v = onda(t, i / n)
        dados:setSample(i, math.max(-1, math.min(1, v)))
    end
    return love.audio.newSource(dados, "static")
end

-- Dois "formatos" de onda. freq é quantas vibrações por segundo (Hz): quanto maior, mais agudo.
-- seno: som suave, como um apito.   quadrada: só pula entre -1 e 1, som de videogame antigo.
local function seno(freq, t)
    return math.sin(2 * math.pi * freq * t)
end

local function quadrada(freq, t)
    if seno(freq, t) >= 0 then return 1 else return -1 end
end

-- Cria todos os sons. Só roda com o jogo aberto (no modo de teste não existe áudio).
function sons.iniciar()
    if not (love.audio and love.sound) then return end
    if next(sons.fontes) then return end    -- já criados

    -- O número da frente (0.25, 0.3...) é o volume máximo. "(1 - p)" faz o volume cair até zero no
    -- fim; na vitória e na derrota ele só diminui, para as notas continuarem audíveis.
    sons.fontes.colocar = gerar(0.07, function(t, p) return 0.25 * quadrada(660, t) * (1 - p) end)

    -- explosão: ruído (números sorteados) misturado com um som grave que vai descendo
    sons.fontes.explosao = gerar(0.4, function(t, p)
        local ruido = math.random() * 2 - 1
        return 0.45 * ruido * (1 - p) ^ 2 + 0.25 * seno(70 - 40 * p, t) * (1 - p)
    end)

    sons.fontes.eliminar = gerar(0.12, function(t, p) return 0.3 * seno(500 + 900 * p, t) * (1 - p) end)

    sons.fontes.dano = gerar(0.3, function(t, p) return 0.3 * quadrada(300 - 180 * p, t) * (1 - p) end)

    sons.fontes.porta = gerar(0.35, function(t, p)
        local f = p < 0.5 and 880 or 1320
        return 0.22 * seno(f, t) * (1 - p)
    end)

    -- vitória e derrota: 4 notas em sequência (dó, mi, sol, dó subindo; sol, mi, dó, sol descendo).
    -- math.floor(p * 4) + 1 diz em qual quarto do som estamos, ou seja, qual nota tocar.
    local notas_vitoria = { 523, 659, 784, 1047 }
    sons.fontes.vitoria = gerar(0.8, function(t, p)
        local f = notas_vitoria[math.min(4, math.floor(p * 4) + 1)]
        return 0.25 * quadrada(f, t) * (1 - (p * 4 % 1) * 0.6)
    end)

    local notas_derrota = { 392, 330, 262, 196 }
    sons.fontes.derrota = gerar(0.9, function(t, p)
        local f = notas_derrota[math.min(4, math.floor(p * 4) + 1)]
        return 0.25 * seno(f, t) * (1 - p * 0.7)
    end)
end

function sons.tocar(nome)
    local s = sons.fontes[nome]
    if sons.ligado and s then
        s:stop()
        s:play()
    end
end

function sons.alternar()
    sons.ligado = not sons.ligado
    return sons.ligado
end

return sons
