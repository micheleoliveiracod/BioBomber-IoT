-- Implementacao Fase 4 · IoT: broker e publish/subscribe  (docs/roteiros/fase04.md, passo 5)
--
-- Informacoes:
-- jogo/iot/broker.lua — a classe Broker, o "correio" do MQTT.
-- O broker fica no meio: quem publica não sabe quem vai receber, e quem recebe não sabe
-- quem publicou. Os dois só combinam o TÓPICO. Isso é o modelo publish/subscribe:
--
--     sensor03 --publicar("biobomber/pulmao/sensor03/carga", "4")--> BROKER --> monitor do paciente
--                                                                         \--> qualquer outro assinante
--
-- Cada assinatura guarda uma FUNÇÃO (callback). Em Lua uma função é um valor como outro
-- qualquer: dá para guardar numa tabela e chamar depois.
-- Aqui o tópico precisa ser exatamente igual. Os curingas do MQTT (+ e #) chegam na fase 10.

local Broker = {}
Broker.__index = Broker

-- TODO 4.8 — Construtor. "assinaturas" é um dicionário: tópico -> lista de callbacks.
function Broker.novo()
    return setmetatable({ assinaturas = {}, publicadas = 0 }, Broker)
end

-- TODO 4.9 — Assinar: guarda o callback na lista daquele tópico (criando a lista se não existir).
function Broker:assinar(topico, callback)
    if self.assinaturas[topico] == nil then
        self.assinaturas[topico] = {}
    end
    table.insert(self.assinaturas[topico], callback)
end

-- TODO 4.10 — Publicar: entrega a mensagem a cada assinante do tópico, na ordem em que assinaram.
-- Cada callback recebe (topico, mensagem). Devolve quantos assinantes receberam.
function Broker:publicar(topico, mensagem)
    self.publicadas = self.publicadas + 1
    local lista = self.assinaturas[topico] or {}
    for _, callback in ipairs(lista) do
        callback(topico, mensagem)
    end
    return #lista
end

return Broker
