-- niveis/nivel04.lua: os dados da fase 4.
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
    numero = 4,
    nome = "Gripe",
    local_corpo = "Pulmões",
    regiao = "pulmao",        -- usado nos tópicos IoT: biobomber/pulmao/...
    defensor = "Macrófago",
    ameaca = "Vírus influenza",
    descricao = "O vírus da gripe chegou aos alvéolos, vai atrás do macrófago e se multiplica dentro das células do pulmão: cada vírus deixado para trás vira mais vírus. Nanossensores medem a carga viral e enviam tudo para o monitor do paciente.",
    imunologia = "O vírus usa a maquinaria da célula para se multiplicar. A célula infectada libera interferon, que deixa as vizinhas em estado antiviral.",
    tempo = 150,          -- 2 min e 30 s (eram 180 s)
    iot = true,
    -- Paleta da fase (mapa.desenhar): alvéolos pulmonares
    cores = {
        chao = { 0.10, 0.15, 0.25 },      -- ar dentro do alvéolo
        parede = { 0.92, 0.66, 0.70 },    -- parede alveolar
        biofilme = { 0.78, 0.80, 0.52 },  -- muco
    },
    mapa = {
        "###############",
        "#P..%..%...%..#",
        "#.#.#%#.#%#.#.#",
        "#..%..S..%..i.#",
        "#%#.#.#%#.#%#.#",
        "#..%.%.i.%.%..#",
        "#.#%#.#S#.#.#%#",
        "#i.%...%...%..#",
        "#.#.#%#.#%#.#.#",
        "#..%..%.%..S..#",
        "#%#.#.#%#.#.#%#",
        "#..%i..%..E%i.#",
        "###############",
    },
}
