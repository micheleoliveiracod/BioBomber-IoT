-- niveis/nivel05.lua: os dados da fase 5. Molde: enquanto não houver mapa, o jogo não abre esta fase.
--
-- Como ler: compare com niveis/nivel04.lua, que está completo e traz a legenda dos símbolos.

return {
    numero = 5,
    nome = "Bacteremia",
    local_corpo = "Corrente sanguínea",
    regiao = "sangue",        -- usado nos tópicos IoT
    defensor = "Neutrófilo",
    ameaca = "Colônia bacteriana",
    descricao = "A colônia se multiplica com o tempo.",
    imunologia = "Bactérias no sangue são uma bacteremia. A sepse é outra coisa: a disfunção de órgãos causada por uma resposta desregulada à infecção.",
    iot = true,

    -- TODO: tempo, em segundos. Dica: jogue a fase e meça; deve ser apertado, mas possível.
    -- TODO: cores (chao, parede, biofilme), coerentes com o local do corpo. Dica: o agressor precisa se destacar do chão.
    -- TODO: mapa, com 15 colunas e 13 linhas. Precisa de P, E, sensores (S) e do agressor da fase (letra "c").
    --       Dica: deixe livres as células vizinhas ao P, para o defensor escapar da primeira cápsula.
}
