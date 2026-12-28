-- Implementacao Fase 4 · IoT: nanossensor e tópicos MQTT  (docs/roteiros/fase04.md, passos 3 e 4)
--
-- Informacoes:
-- jogo/iot/sensor.lua — a classe Sensor, um nanossensor implantado no tecido.
-- Em IoMT (Internet of Medical Things) os sensores não conversam direto com o monitor do paciente.
-- Eles PUBLICAM cada leitura num TÓPICO, e quem quiser receber ASSINA aquele tópico.
-- No MQTT o tópico é um texto com níveis separados por "/", do mais geral ao mais específico:
--
--     biobomber / pulmao / sensor03 / carga
--     projeto     região   sensor     grandeza medida
--
-- O sensor mede a CARGA PATOGÊNICA: quantos agentes agressores estão perto dele.

local conversoes = require("jogo.conversoes")

local Sensor = {}
Sensor.__index = Sensor

Sensor.RAIO_PADRAO = 3   -- alcance da medição, em células

-- TODO 4.5 — Construtor. O id tem sempre dois dígitos: o sensor 3 vira "sensor03".
-- string.format("sensor%02d", 3) -> "sensor03"   (o mesmo %02d do formatar_tempo da fase 1)
function Sensor.novo(regiao, numero, c, l)
    local s = {
        regiao = regiao,
        numero = numero,
        id = string.format("sensor%02d", numero),
        c = c,
        l = l,
        raio = Sensor.RAIO_PADRAO,
        ultima = 0,      -- última carga medida (para desenhar o sensor)
    }
    return setmetatable(s, Sensor)
end

-- TODO 4.6 — Monta o tópico em que este sensor publica.
function Sensor:topico()
    return string.format("biobomber/%s/%s/carga", self.regiao, self.id)
end

-- TODO 4.7 — Mede a carga: conta os agentes a até self.raio passos do sensor (|dc| + |dl|).
function Sensor:medir(lista_inimigos)
    local carga = 0
    for _, e in ipairs(lista_inimigos) do
        if math.abs(e.c - self.c) + math.abs(e.l - self.l) <= self.raio then
            carga = carga + 1
        end
    end
    self.ultima = carga
    return carga
end

-- Desenha o sensor: fica mais vermelho quanto maior a carga.
-- O alcance (losango) só aparece com mostrar_alcance, quando o defensor está por perto,
-- para não encher o mapa de linhas.
function Sensor:desenhar(tam, mostrar_alcance)
    local x, y = conversoes.centro_da_celula(self.c, self.l, tam)
    -- intensidade: 0 sem agressores perto, 1 com 3 ou mais.
    -- Com ela a cor vai do azul (calmo) para o vermelho (alerta): mais vermelho, menos verde e azul.
    local intensidade = math.min(1, self.ultima / 3)
    local vermelho = 0.4 + 0.6 * intensidade
    local verde = 0.8 - 0.5 * intensidade
    local azul = 1 - 0.7 * intensidade
    love.graphics.setColor(vermelho, verde, azul, 0.9)
    love.graphics.circle("fill", x, y, tam * 0.16)
    love.graphics.setColor(1, 1, 1, 0.25 + 0.35 * intensidade)
    if mostrar_alcance then
        -- o alcance é um losango, porque a distância é contada em passos (|dc| + |dl|)
        local r = tam * (0.5 + self.raio)
        love.graphics.polygon("line", x, y - r, x + r, y, x, y + r, x - r, y)
    end
    love.graphics.print(self.id:sub(-2), x - tam * 0.42, y - tam * 0.48)   -- "sensor03" -> "03"
end

return Sensor
