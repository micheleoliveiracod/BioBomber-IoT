-- testes/fase07_teste.lua: testes da fase 7, structs em C. Molde (docs/roteiros/fase07.md).
--
-- Troque cada a_escrever por function(t) ... end. Dica: leia testes/fase01_teste.lua para ver t.igual e t.perto.
-- Escreva o teste ANTES da função: ele deve falhar primeiro e passar depois.
-- As funções em C chegam pelo campo lib de require("nativo.ponte").

local function a_escrever() error("teste ainda não escrito", 0) end

return {
    -- Casos: preencha a struct com lixo antes de iniciar e confira os cinco campos.
    { "passo 3 · bb_gemeo_iniciar", a_escrever },
    -- Casos: valor, instante e online mudam; reportado, não.
    { "passo 3 · bb_gemeo_atualizar", a_escrever },
    -- Casos: mudança igual, menor e maior que o limiar, para mais e para menos.
    { "passo 3 · precisa_enviar e marcar_enviado", a_escrever },
    -- Casos: dentro do limite, exatamente no limite e depois dele.
    { "passo 3 · bb_gemeo_verificar_online", a_escrever },
}
