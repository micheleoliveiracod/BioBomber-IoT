-- niveis/nivel06.lua: os dados da fase 6. Molde: enquanto não houver mapa, o jogo não abre esta fase.
--
-- Como ler: compare com niveis/nivel04.lua, que está completo e traz a legenda dos símbolos.

return {
    numero = 6,
    nome = "Vigilância",
    local_corpo = "Tecido com lesão neoplásica inicial",
    regiao = "tecido",        -- usado nos tópicos IoT
    defensor = "Célula NK",
    ameaca = "Célula neoplásica",
    descricao = "A célula neoplásica só aparece quando um sensor registra uma leitura fora do padrão.",
    imunologia = "A célula NK ataca células com pouco MHC I. O linfócito T citotóxico precisa do MHC I para reconhecer o antígeno.",
    iot = true,

    -- TODO: tempo, em segundos. Dica: jogue a fase e meça; deve ser apertado, mas possível.
    -- TODO: cores (chao, parede, biofilme), coerentes com o local do corpo. Dica: o agressor precisa se destacar do chão.
    -- TODO: mapa, com 15 colunas e 13 linhas. Precisa de P, E, sensores (S) e do agressor da fase (letra "m").
    --       Dica: deixe livres as células vizinhas ao P, para o defensor escapar da primeira cápsula.
}
