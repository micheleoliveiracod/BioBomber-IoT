-- niveis/nivel03.lua: os dados da fase 3.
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
    numero = 3,
    nome = "Sapinho",
    local_corpo = "Mucosa orofaríngea",
    regiao = "boca",        -- usado nos tópicos IoT: biobomber/boca/...
    defensor = "Macrófago",
    ameaca = "Levedura (Candida)",
    descricao = "A Candida vive na boca sem causar problema, mas aqui ela cresceu demais. Cada levedura eliminada deixa até dois brotos, que também precisam ser fagocitados.",
    imunologia = "Fagocitose: o macrófago engole fungos e restos de células. A Candida faz parte da microbiota oral e se reproduz por brotamento.",
    tempo = 240,          -- eram 200 s: pouco para eliminar até 12 agressores (leveduras + brotos)
    iot = false,
    -- Paleta da fase (mapa.desenhar): mucosa da boca
    cores = {
        chao = { 0.33, 0.07, 0.17 },      -- tecido úmido, vermelho-arroxeado
        parede = { 0.95, 0.58, 0.66 },    -- mucosa rosada
        biofilme = { 0.70, 0.62, 0.80 },  -- muco / placa, lilás-acinzentado
    },
    mapa = {
        "###############",
        "#P..%%.%...l..#",
        "#.#%#.#%#.#%#.#",
        "#..%..%..%...%#",
        "#%#.#%#.#.#.#.#",
        "#.l.%...%%.%..#",
        "#.#%#.#.#%#.#%#",
        "#%..%.%..l..%.#",
        "#.#.#%#%#.#%#.#",
        "#..%.l.%.%..E%#",
        "#%#.#.#.#%#.#.#",
        "#..%%.l...%%..#",
        "###############",
    },
}
