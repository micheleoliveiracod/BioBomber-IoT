-- niveis/nivel08.lua: os dados da fase 8. Molde: enquanto não houver mapa, o jogo não abre esta fase.
--
-- Como ler: compare com niveis/nivel04.lua, que está completo e traz a legenda dos símbolos.

return {
    numero = 8,
    nome = "Neutralização",
    local_corpo = "Músculo",
    regiao = "musculo",        -- usado nos tópicos IoT
    defensor = "Linfócito B",
    ameaca = "Toxina",
    descricao = "A toxina não anda, não aparece e fere ao contato.",
    imunologia = "Plasmócitos, originados dos linfócitos B, secretam anticorpos que impedem a toxina de se ligar às células.",
    iot = true,

    -- TODO: tempo, em segundos. Dica: jogue a fase e meça; deve ser apertado, mas possível.
    -- TODO: cores (chao, parede, biofilme), coerentes com o local do corpo. Dica: o agressor precisa se destacar do chão.
    -- TODO: mapa, com 15 colunas e 13 linhas. Precisa de P, E, sensores (S) e do agressor da fase (letra "o").
    --       Dica: deixe livres as células vizinhas ao P, para o defensor escapar da primeira cápsula.
}
