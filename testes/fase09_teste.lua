-- testes/fase09_teste.lua: testes da fase 9, bits e bytes em C. Molde (docs/roteiros/fase09.md).
--
-- Troque cada a_escrever por function(t) ... end. Dica: leia testes/fase01_teste.lua para ver t.igual e t.perto.
-- Escreva o teste ANTES da função: ele deve falhar primeiro e passar depois.
-- As funções em C chegam pelo campo lib de require("nativo.ponte").

local function a_escrever() error("teste ainda não escrito", 0) end

return {
    -- Casos: cada linha da tabela do roteiro e um valor acima do máximo.
    { "passo 2 · bb_mqtt_codificar_comprimento", a_escrever },
    -- Casos: a mesma tabela ao contrário, um buffer cortado e um que não termina.
    { "passo 2 · bb_mqtt_decodificar_comprimento", a_escrever },
    -- Casos: o exemplo do roteiro, byte a byte, e uma capacidade insuficiente.
    { "passo 2 · bb_mqtt_cabecalho_publish", a_escrever },
}
