-- niveis/nivel07.lua: os dados da fase 7. Molde: enquanto não houver mapa, o jogo não abre esta fase.
--
-- Como ler: compare com niveis/nivel04.lua, que está completo e traz a legenda dos símbolos.

return {
    numero = 7,
    nome = "Filamentos",
    local_corpo = "Seios da face",
    regiao = "seios",        -- usado nos tópicos IoT
    defensor = "Macrófago",
    ameaca = "Fungo Aspergillus",
    descricao = "O fungo espalha biofilme e pode deixar um sensor offline.",
    imunologia = "Macrófagos fagocitam os conídios do Aspergillus. As hifas são destruídas principalmente por neutrófilos.",
    iot = true,

    -- TODO: tempo, em segundos. Dica: jogue a fase e meça; deve ser apertado, mas possível.
    -- TODO: cores (chao, parede, biofilme), coerentes com o local do corpo. Dica: o agressor precisa se destacar do chão.
    -- TODO: mapa, com 15 colunas e 13 linhas. Precisa de P, E, sensores (S) e do agressor da fase (letra "u").
    --       Dica: deixe livres as células vizinhas ao P, para o defensor escapar da primeira cápsula.
}
