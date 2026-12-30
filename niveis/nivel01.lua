-- niveis/nivel01.lua: os dados da fase 1.
-- Você pode mudar o mapa à vontade, mas ele precisa ter 15 colunas e 13 linhas.
--
-- O que cada símbolo do mapa quer dizer (o mapa é um pedaço do corpo humano):
--   #  tecido (não quebra)              %  biofilme / muco (a explosão destrói)
--   .  caminho livre                    P  início do defensor
--   E  saída (fica escondida embaixo do biofilme)
--   S  nanossensor IoT (fases 4 a 10)
--   b bactéria  e bactéria encapsulada  l levedura  i influenza  c colônia
--   m célula cancerígena  u fungo  o toxina  v vírus  X superbactéria

return {
    numero = 1,
    nome = "Primeira defesa",
    local_corpo = "Ferida na pele",
    regiao = "pele",        -- usado nos tópicos IoT: biobomber/pele/...
    defensor = "Neutrófilo",
    ameaca = "Bactéria",
    descricao = "Bactérias entraram por um corte. Elas andam ao acaso e morrem com uma explosão de anticorpos. Elimine todas e ache a saída escondida no biofilme.",
    imunologia = "Imunidade inata: os macrófagos já estão no tecido. O neutrófilo é uma das primeiras células recrutadas do sangue: ele fagocita e destrói bactérias.",
    tempo = 150,          -- 2 min e 30 s (eram 180 s)
    iot = false,
    -- Paleta da fase (mapa.desenhar): ferida na pele
    cores = {
        chao = { 0.24, 0.13, 0.11 },      -- derme exposta pelo corte
        parede = { 0.89, 0.72, 0.60 },    -- pele
        biofilme = { 0.86, 0.70, 0.32 },  -- crosta / pus
    },
    mapa = {
        "###############",
        "#P..%..%......#",
        "#.#.#.#%#.#.#.#",
        "#....%...%.b..#",
        "#.#.#%#.#.#.#%#",
        "#.%..%.b.%%..%#",
        "#.#.#%#.#.#.#.#",
        "#.%%.%.%..%%b.#",
        "#%#.#.#.#%#%#%#",
        "#..%.b..%.%E%.#",
        "#.#%#.#.#.#.#.#",
        "#%.%...b..%%..#",
        "###############",
    },
}
