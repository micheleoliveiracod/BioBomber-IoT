-- niveis/nivel09.lua: os dados da fase 9. Molde: enquanto não houver mapa, o jogo não abre esta fase.
--
-- Como ler: compare com niveis/nivel04.lua, que está completo e traz a legenda dos símbolos.

return {
    numero = 9,
    nome = "Memória",
    local_corpo = "Linfonodo",
    regiao = "linfonodo",        -- usado nos tópicos IoT
    defensor = "Linfócito B de memória",
    ameaca = "Surto viral",
    descricao = "Os vírus se movem juntos, em enxame. A vacina concede um reforço inicial.",
    imunologia = "A vacina apresenta um antígeno que não causa a doença e induz memória: a resposta seguinte é mais rápida e mais forte.",
    iot = true,

    -- TODO: tempo, em segundos. Dica: jogue a fase e meça; deve ser apertado, mas possível.
    -- TODO: cores (chao, parede, biofilme), coerentes com o local do corpo. Dica: o agressor precisa se destacar do chão.
    -- TODO: mapa, com 15 colunas e 13 linhas. Precisa de P, E, sensores (S) e do agressor da fase (letra "v").
    --       Dica: deixe livres as células vizinhas ao P, para o defensor escapar da primeira cápsula.
}
