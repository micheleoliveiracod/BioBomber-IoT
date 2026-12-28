-- testes/fase06_teste.lua: testes da fase 6, vetores em C. Molde (docs/roteiros/fase06.md).
--
-- Troque cada a_escrever por function(t) ... end. Dica: leia testes/fase01_teste.lua para ver t.igual e t.perto.
-- Escreva o teste ANTES da função: ele deve falhar primeiro e passar depois.
-- As funções em C chegam pelo campo lib de require("nativo.ponte").

local function a_escrever() error("teste ainda não escrito", 0) end

return {
    -- Casos: uma lista conhecida, um único elemento e n = 0.
    { "passo 2 · bb_media", a_escrever },
    -- Casos: o exemplo do roteiro (use t.perto), valores iguais e n = 1.
    { "passo 2 · bb_desvio_padrao", a_escrever },
    -- Casos: dentro do limite, fora para cima, fora para baixo, desvio zero e n = 1.
    { "passo 2 · bb_fora_3sigma", a_escrever },
}
