-- testes/fase05_teste.lua: testes da fase 5, tipos e funções em C. Molde (docs/roteiros/fase05.md).
--
-- Troque cada a_escrever por function(t) ... end. Dica: leia testes/fase01_teste.lua para ver t.igual e t.perto.
-- Escreva o teste ANTES da função: ele deve falhar primeiro e passar depois.
-- As funções em C chegam pelo campo lib de require("nativo.ponte").

local function a_escrever() error("teste ainda não escrito", 0) end

return {
    -- Casos: a ponte está disponível e bb_versao devolve o número combinado.
    { "passo 4 · ponte Lua -> C funcionando (bb_versao)", a_escrever },
    -- Casos: os dois extremos da faixa e um valor logo fora de cada lado.
    { "passo 2 · bb_adc_valido", a_escrever },
    -- Casos: mínimo, máximo, o exemplo do roteiro (use t.perto) e uma leitura inválida.
    { "passo 2 · bb_adc_para_valor", a_escrever },
    -- Casos: ida e volta do mesmo valor; abaixo do mínimo e acima do máximo.
    { "passo 2 · bb_valor_para_adc", a_escrever },
    -- Casos: no instante 0, após uma e duas duplicações, e com tempo de duplicação 0.
    { "passo 2 · bb_colonia_tamanho", a_escrever },
}
