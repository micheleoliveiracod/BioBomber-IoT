-- Implementacao Fase 4 · Lua: orientação a objetos com metatables  (docs/roteiros/fase04.md, passos 1 e 2)
--
-- Informacoes:
-- jogo/inimigo.lua — a CLASSE Inimigo.
-- Na fase 3 cada inimigo era uma tabela solta e as funções que mexiam nele ficavam espalhadas.
-- Agora o inimigo vira um OBJETO: os dados (tipo, c, l, vida) ficam no objeto e o
-- comportamento (métodos) fica na classe, compartilhado por todos.
--
-- Como funciona em Lua:
--   - a classe é uma tabela comum (Inimigo) com os métodos dentro;
--   - Inimigo.__index = Inimigo diz: "o que não achar no objeto, procure na classe";
--   - setmetatable(objeto, Inimigo) liga o objeto à classe.
-- Com ":" o Lua passa o próprio objeto como primeiro parâmetro, chamado self:
--   e:vivo()   é o mesmo que   Inimigo.vivo(e)

local dano = require("jogo.dano")
local mapa = require("jogo.mapa")
local colisao = require("jogo.colisao")
local bombas = require("jogo.bombas")

local Inimigo = {}
Inimigo.__index = Inimigo

-- Vida de cada tipo (dicionário). Quem não aparece aqui tem 1 de vida.
Inimigo.VIDA = {
    encapsulada = 2,      -- a cápsula pede duas explosões (fase 2)
    superbacteria = 6,
}

-- Segundos entre um passo e outro. Quanto menor, mais rápido o inimigo anda.
Inimigo.INTERVALO = {
    bacteria = 0.6,       -- era 0.7
    encapsulada = 0.8,    -- era 0.9
    levedura = 1.2,
    broto = 1.0,       -- fase 3: era 0.8, rápido demais para encurralar no fim da fase
    influenza = 0.7,      -- era 0.85: a gripe persegue mais depressa
}

-- TODO 4.1 — Construtor: cria o objeto e liga ele à classe com setmetatable.
function Inimigo.novo(tipo, c, l)
    local e = {
        tipo = tipo,
        c = c,
        l = l,
        vida = Inimigo.VIDA[tipo] or 1,
        espera = Inimigo.INTERVALO[tipo] or 0.8,   -- tempo até o próximo passo
        dir = nil,                                   -- direção em que está andando
    }
    return setmetatable(e, Inimigo)
end

-- TODO 4.2 — Métodos simples. Repare no self: é o objeto que chamou o método.
function Inimigo:esta_em(c, l)
    return self.c == c and self.l == l
end

function Inimigo:vivo()
    return self.vida > 0
end

-- Leva uma explosão de anticorpos. A regra de cada tipo continua no dano.lua da fase 2.
function Inimigo:levar_explosao()
    self.vida = dano.explosao_em_inimigo(self.tipo, self.vida)
    return self.vida
end

-- TODO 4.3 — Texto que descreve o inimigo. string.format monta o texto com os valores:
-- %s recebe um texto e %d recebe um número inteiro.
function Inimigo:descricao()
    return string.format("%s em (%d, %d), vida %d", self.tipo, self.c, self.l, self.vida)
end

-- TODO 4.4 — Perseguição (é assim que a influenza vai atrás do macrófago).
-- Olha as quatro direções (cima, direita, baixo, esquerda) e escolhe, entre as LIVRES,
-- a que deixa o inimigo mais perto do alvo (distância em passos: |dc| + |dl|).
-- Em caso de empate vale a primeira na ordem. Se nenhuma estiver livre, fica parado.
-- "ocupado" é opcional: uma FUNÇÃO recebida como parâmetro (callback) que responde
-- se já tem alguém na célula (c, l). Assim o Inimigo não precisa conhecer a lista inteira.
-- Devolve true se andou, false se ficou parado.
function Inimigo:perseguir(alvo_c, alvo_l, m, ocupado)
    local melhor, melhor_dist = nil, nil
    for _, d in ipairs(bombas.DIRECOES) do
        local c, l = self.c + d.dc, self.l + d.dl
        local livre = colisao.pode_andar(mapa.tipo(m, c, l)) and not (ocupado and ocupado(c, l))
        if livre then
            local dist = math.abs(alvo_c - c) + math.abs(alvo_l - l)
            if melhor_dist == nil or dist < melhor_dist then
                melhor, melhor_dist = d, dist
            end
        end
    end
    if melhor == nil then return false end
    self.c, self.l = self.c + melhor.dc, self.l + melhor.dl
    self.dir = melhor
    return true
end

return Inimigo
