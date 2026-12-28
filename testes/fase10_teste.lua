-- testes/fase10_teste.lua: testes da fase 10, classes em C++. Molde (docs/roteiros/fase10.md).
--
-- Troque cada a_escrever por function(t) ... end. Dica: leia testes/fase01_teste.lua para ver t.igual e t.perto.
-- Escreva o teste ANTES da função: ele deve falhar primeiro e passar depois.
-- As funções em C chegam pelo campo lib de require("nativo.ponte").

local function a_escrever() error("teste ainda não escrito", 0) end

return {
    -- Casos: tópicos iguais, um nível diferente e tamanhos diferentes.
    { "passo 2 · bb_topico_casa: exato", a_escrever },
    -- Casos: no meio, no fim e quando sobra um nível.
    { "passo 2 · bb_topico_casa: curinga +", a_escrever },
    -- Casos: vários níveis, o nível de cima e outra região.
    { "passo 2 · bb_topico_casa: curinga #", a_escrever },
    -- Casos: uma sequência que sobe, oscila entre os limites e desce; alarme NULL.
    { "passo 2 · AlarmeHisterese", a_escrever },
}
