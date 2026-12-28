-- testes/fase08_teste.lua: testes da fase 8, strings em C. Molde (docs/roteiros/fase08.md).
--
-- Troque cada a_escrever por function(t) ... end. Dica: leia testes/fase01_teste.lua para ver t.igual e t.perto.
-- Escreva o teste ANTES da função: ele deve falhar primeiro e passar depois.
-- As funções em C chegam pelo campo lib de require("nativo.ponte").

local function a_escrever() error("teste ainda não escrito", 0) end

return {
    -- Casos: o texto exato do formato e o comprimento devolvido.
    { "passo 2 · bb_json_montar", a_escrever },
    -- Casos: capacidade menor, capacidade igual ao texto (e o \0?) e buffer NULL.
    { "passo 2 · bb_json_montar sem espaço", a_escrever },
    -- Casos: um JSON válido, um sem a chave e um sem número: *saida não pode mudar nos dois últimos.
    { "passo 2 · bb_json_ler_valor", a_escrever },
}
