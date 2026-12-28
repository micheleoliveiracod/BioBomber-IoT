-- niveis/nivel10.lua: os dados da fase 10. Molde: enquanto não houver mapa, o jogo não abre esta fase.
--
-- Como ler: compare com niveis/nivel04.lua, que está completo e traz a legenda dos símbolos.

return {
    numero = 10,
    nome = "Resposta integrada",
    local_corpo = "Infecção sistêmica",
    regiao = "sistemico",        -- usado nos tópicos IoT
    defensor = "Todo o sistema imune",
    ameaca = "Superbactéria",
    descricao = "A superbactéria persegue o defensor e gera outras bactérias.",
    imunologia = "Fagócitos, linfócitos T e anticorpos atuam juntos. Prevenção, vacinas e uso correto de antibióticos reduzem a resistência.",
    iot = true,

    -- TODO: tempo, em segundos. Dica: jogue a fase e meça; deve ser apertado, mas possível.
    -- TODO: cores (chao, parede, biofilme), coerentes com o local do corpo. Dica: o agressor precisa se destacar do chão.
    -- TODO: mapa, com 15 colunas e 13 linhas. Precisa de P, E, sensores (S) e do agressor da fase (letra "X").
    --       Dica: deixe livres as células vizinhas ao P, para o defensor escapar da primeira cápsula.
}
