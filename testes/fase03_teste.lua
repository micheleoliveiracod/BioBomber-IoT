-- Testes da fase 3. A fase está pronta quando todos passam.

-- Um mapa pequeno (7 colunas x 5 linhas), mais fácil de conferir de cabeça do que o 15x13.
--   coluna: 1234567
local MAPA_PEQUENO = {
    "#######",   -- linha 1
    "#P.%.l#",   -- linha 2
    "#.#E#.#",   -- linha 3
    "#b.S.e#",   -- linha 4
    "#######",   -- linha 5
}

return {
    { "passo 1 · mapa.carregar: tamanho e células", function(t)
        local mapa = require("jogo.mapa")
        local m = mapa.carregar(MAPA_PEQUENO)
        t.igual(m.colunas, 7, "colunas")
        t.igual(m.linhas, 5, "linhas")
        t.igual(m.celulas[1][1], "parede", "# vira parede")
        t.igual(m.celulas[2][3], "piso", ". vira piso")
        t.igual(m.celulas[2][4], "biofilme", "% vira biofilme")
        t.igual(m.celulas[2][2], "piso", "embaixo do P tem piso")
        t.igual(m.celulas[3][4], "biofilme", "a saída E fica escondida embaixo do biofilme")
        t.igual(m.celulas[4][4], "sensor", "S vira sensor")
        t.igual(m.celulas[2][6], "piso", "embaixo de um inimigo tem piso")
    end },
    { "passo 1 · mapa.carregar: início, porta, inimigos, sensores", function(t)
        local mapa = require("jogo.mapa")
        local m = mapa.carregar(MAPA_PEQUENO)
        t.igual(m.inicio.c, 2, "início: coluna"); t.igual(m.inicio.l, 2, "início: linha")
        t.igual(m.porta.c, 4, "porta: coluna"); t.igual(m.porta.l, 3, "porta: linha")
        t.igual(m.porta.revelada, false, "a porta começa escondida")
        t.igual(#m.inimigos, 3, "quantidade de inimigos")
        -- A ordem é a da leitura: linha por linha, da esquerda para a direita.
        t.igual(m.inimigos[1].tipo, "levedura"); t.igual(m.inimigos[1].c, 6); t.igual(m.inimigos[1].l, 2)
        t.igual(m.inimigos[2].tipo, "bacteria"); t.igual(m.inimigos[2].c, 2); t.igual(m.inimigos[2].l, 4)
        t.igual(m.inimigos[3].tipo, "encapsulada")
        t.igual(#m.sensores, 1, "quantidade de sensores")
        t.igual(m.sensores[1].c, 4); t.igual(m.sensores[1].l, 4)
    end },
    { "passo 2 · mapa.tipo e mapa.definir", function(t)
        local mapa = require("jogo.mapa")
        local m = mapa.carregar(MAPA_PEQUENO)
        t.igual(mapa.tipo(m, 1, 1), "parede")
        t.igual(mapa.tipo(m, 3, 2), "piso")
        t.igual(mapa.tipo(m, 0, 2), nil, "fora do mapa (esquerda)")
        t.igual(mapa.tipo(m, 8, 2), nil, "fora do mapa (direita)")
        t.igual(mapa.tipo(m, 3, 6), nil, "fora do mapa (embaixo)")
        mapa.definir(m, 4, 2, "piso")
        t.igual(mapa.tipo(m, 4, 2), "piso", "biofilme destruído vira piso")
        mapa.definir(m, 99, 99, "piso")   -- fora do mapa: não pode dar erro nem criar nada
        t.igual(m.celulas[99], nil, "definir fora do mapa não cria linha nova")
    end },
    { "passo 3 · bombas.nova e bombas.atualizar", function(t)
        local bombas = require("jogo.bombas")
        local b = bombas.nova(3, 4, 2)
        t.igual(b.c, 3, "c"); t.igual(b.l, 4, "l"); t.igual(b.alcance, 2, "alcance")
        t.igual(b.tempo, 2.5, "tempo começa com o PAVIO_BOMBA")

        local lista = { bombas.nova(1, 1, 1), bombas.nova(2, 2, 1) }
        lista[2].tempo = 0.5
        local explodiram = bombas.atualizar(lista, 1)
        t.igual(#explodiram, 1, "só a segunda explodiu")
        t.igual(explodiram[1].c, 2, "a que explodiu é a da célula (2, 2)")
        t.igual(#lista, 1, "a bomba que explodiu sai da lista")
        t.perto(lista[1].tempo, 1.5, 1e-9, "a outra perdeu 1 segundo")
        explodiram = bombas.atualizar(lista, 2)
        t.igual(#explodiram, 1); t.igual(#lista, 0, "lista vazia")
    end },
    { "passo 4 · bombas.celulas_explosao", function(t)
        local mapa = require("jogo.mapa")
        local bombas = require("jogo.bombas")
        local m = mapa.carregar({
            "#######",
            "#.....#",
            "#.%...#",
            "#.....#",
            "#######",
        })
        -- Bomba em (4, 3) com alcance 2:
        --   esquerda: (3,3) é biofilme -> entra e para
        --   direita:  (5,3), (6,3)     -> as duas entram
        --   cima:     (4,2) entra, (4,1) é parede -> para
        --   baixo:    (4,4) entra, (4,5) é parede -> para
        local celulas = bombas.celulas_explosao(m, bombas.nova(4, 3, 2))
        local marcadas = {}
        for _, p in ipairs(celulas) do marcadas[p.c .. "," .. p.l] = true end
        t.igual(#celulas, 6, "quantidade de células")
        t.verdadeiro(marcadas["4,3"], "o centro explode")
        t.verdadeiro(marcadas["3,3"], "o biofilme é atingido")
        t.verdadeiro(not marcadas["2,3"], "a explosão para no biofilme")
        t.verdadeiro(marcadas["5,3"] and marcadas["6,3"], "direita com alcance 2")
        t.verdadeiro(marcadas["4,2"] and marcadas["4,4"], "cima e baixo")
        t.verdadeiro(not marcadas["4,1"], "a parede não entra")
    end },
    { "passo 5 · inimigos.criar e contar_por_tipo", function(t)
        local mapa = require("jogo.mapa")
        local inimigos = require("jogo.inimigos")
        local m = mapa.carregar(MAPA_PEQUENO)
        local lista = inimigos.criar(m.inimigos)
        t.igual(#lista, 3, "três inimigos")
        t.igual(lista[1].tipo, "levedura"); t.igual(lista[1].vida, 1, "vida da levedura")
        t.igual(lista[3].tipo, "encapsulada"); t.igual(lista[3].vida, 2, "a encapsulada tem 2 de vida")
        t.verdadeiro(lista[1] ~= m.inimigos[1], "criar faz tabelas novas, não reaproveita as do mapa")
        local contagem = inimigos.contar_por_tipo(lista)
        t.igual(contagem.levedura, 1); t.igual(contagem.bacteria, 1); t.igual(contagem.encapsulada, 1)
        t.igual(contagem.virus, nil, "tipo que não aparece fica nil")
    end },
    { "passo 5 · inimigos.mais_proximo", function(t)
        local inimigos = require("jogo.inimigos")
        local lista = {
            inimigos.novo("bacteria", 10, 10),
            inimigos.novo("levedura", 3, 4),
            inimigos.novo("bacteria", 6, 2),
        }
        local alvo, dist = inimigos.mais_proximo(lista, 2, 2)
        t.igual(alvo, lista[2], "o mais próximo é a levedura")
        t.igual(dist, 3, "distância em passos: |3-2| + |4-2|")
        alvo, dist = inimigos.mais_proximo({}, 2, 2)
        t.igual(alvo, nil, "lista vazia: nil")
        t.igual(dist, nil)
    end },
    { "passo 5 · inimigos.brotar", function(t)
        local mapa = require("jogo.mapa")
        local inimigos = require("jogo.inimigos")
        local m = mapa.carregar({
            "#####",
            "#...#",
            "#.%.#",
            "#####",
        })
        -- Levedura em (3, 2). Vizinhos na ordem cima, direita, baixo, esquerda:
        --   (3,1) parede · (4,2) piso · (3,3) biofilme · (2,2) piso mas ocupado
        local lista = { inimigos.novo("bacteria", 2, 2) }
        local mae = inimigos.novo("levedura", 3, 2)
        local n = inimigos.brotar(lista, mae, m)
        t.igual(n, 1, "só a direita estava livre")
        t.igual(#lista, 2)
        t.igual(lista[2].tipo, "broto"); t.igual(lista[2].c, 4); t.igual(lista[2].l, 2)

        -- Num espaço aberto nascem no máximo dois brotos.
        local aberto = mapa.carregar({ "#####", "#...#", "#...#", "#...#", "#####" })
        local lista2 = {}
        t.igual(inimigos.brotar(lista2, inimigos.novo("levedura", 3, 3), aberto), 2, "no máximo 2 brotos")
        t.igual(lista2[1].c, 3); t.igual(lista2[1].l, 2, "primeiro broto em cima")
        t.igual(lista2[2].c, 4); t.igual(lista2[2].l, 3, "segundo broto à direita")
    end },
    -- Correções encontradas jogando a fase 3 (bugfix/chamas-e-brotos-fase03)
    { "correção · chamas atingem quem entra nelas", function(t)
        local inimigos = require("jogo.inimigos")
        local golpe = {}   -- uma explosão: todas as células dela dividem o mesmo "golpe"
        local chamas = { { c = 3, l = 2, golpe = golpe, nova = true }, { c = 4, l = 2, golpe = golpe, nova = true } }
        local broto = inimigos.novo("broto", 5, 2)
        local capsulada = inimigos.novo("encapsulada", 3, 2)
        local lista = { broto, capsulada }

        inimigos.atingir_por_chamas(lista, chamas)
        t.igual(broto.vida, 1, "o broto ainda não chegou na chama")
        t.igual(capsulada.vida, 1, "a encapsulada perdeu a cápsula")

        broto.c = 4                                   -- o broto anda para dentro da chama
        inimigos.atingir_por_chamas(lista, chamas)
        t.igual(broto.vida, 0, "quem entra na chama depois também é atingido")

        capsulada.c = 4                               -- atravessa outra célula da MESMA explosão
        inimigos.atingir_por_chamas(lista, chamas)
        t.igual(capsulada.vida, 1, "a mesma explosão não atinge duas vezes")

        local nova = { { c = 4, l = 2, golpe = {}, nova = true } } -- outra explosão
        inimigos.atingir_por_chamas(lista, nova)
        t.igual(capsulada.vida, 0, "uma explosão nova atinge de novo")
    end },
    { "correção · broto não nasce colado no defensor", function(t)
        local mapa = require("jogo.mapa")
        local inimigos = require("jogo.inimigos")
        local m = mapa.carregar({ "#######", "#.....#", "#.....#", "#.....#", "#######" })
        -- levedura em (4, 3); o defensor está em (4, 2), logo acima dela
        local lista = {}
        local n = inimigos.brotar(lista, inimigos.novo("levedura", 4, 3), m, { c = 4, l = 2 })
        t.igual(n, 2, "ainda nascem 2 brotos")
        for _, b in ipairs(lista) do
            local dist = math.abs(b.c - 4) + math.abs(b.l - 2)
            t.verdadeiro(dist >= 2, string.format("broto em (%d, %d) colado no defensor", b.c, b.l))
        end
    end },
    -- Ajustes de dificuldade (feature/dificuldade-progressiva)
    { "dificuldade · broto nasce protegido do fogo que já estava na tela", function(t)
        local inimigos = require("jogo.inimigos")
        local golpe = {}
        local chamas = { { c = 3, l = 2, golpe = golpe }, { c = 4, l = 2, golpe = golpe } }
        local broto = inimigos.novo("broto", 4, 2)
        inimigos.proteger_das_chamas(broto, chamas)
        inimigos.atingir_por_chamas({ broto }, chamas)
        t.igual(broto.vida, 1, "o fogo da explosão que matou a mãe não atinge o broto")
        inimigos.atingir_por_chamas({ broto }, { { c = 4, l = 2, golpe = {} } })
        t.igual(broto.vida, 0, "uma explosão nova atinge")
    end },
    { "dificuldade · levedura presa ainda deixa broto mais longe", function(t)
        local mapa = require("jogo.mapa")
        local inimigos = require("jogo.inimigos")
        -- levedura em (2, 2), num beco: só o vizinho de baixo (2, 3) é piso, e ele está ocupado
        local m = mapa.carregar({ "#####", "#.###", "#...#", "#.###", "#####" })
        local lista = { inimigos.novo("bacteria", 2, 3) }
        local n = inimigos.brotar(lista, inimigos.novo("levedura", 2, 2), m)
        t.igual(n, 1, "nasce um broto duas casas abaixo")
        t.igual(lista[2].c, 2); t.igual(lista[2].l, 4)
    end },
    { "dificuldade · a cápsula protege do fogo que fica na tela", function(t)
        local inimigos = require("jogo.inimigos")
        local golpe = {}
        local e = inimigos.novo("encapsulada", 5, 2)
        local b = inimigos.novo("bacteria", 5, 3)
        local fogo = { { c = 5, l = 2, golpe = {} }, { c = 5, l = 3, golpe = {} } }   -- fogo antigo (nova = nil)
        inimigos.atingir_por_chamas({ e, b }, fogo)
        t.igual(e.vida, 2, "a encapsulada atravessa o fogo que ficou")
        t.igual(b.vida, 0, "a bactéria comum morre no fogo")
        inimigos.atingir_por_chamas({ e }, { { c = 5, l = 2, golpe = golpe, nova = true } })
        t.igual(e.vida, 1, "a explosão direta quebra a cápsula")
    end },
}

