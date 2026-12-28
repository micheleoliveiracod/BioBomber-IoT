-- Implementacao Fase 3 · Lua: tabelas como lista e como dicionário, ipairs e pairs  (docs/roteiros/fase03.md, passo 5)
--
-- Informacoes:
-- jogo/inimigos.lua — os agentes agressores (bactérias, leveduras, vírus...).
-- Cada inimigo é uma tabela { tipo, c, l, vida, ... } e todos ficam juntos numa lista.
-- A novidade da fase 3 é a levedura Candida: quando morre, ela se reproduz por BROTAMENTO
-- e deixa até dois brotos nas células vizinhas.

local mapa = require("jogo.mapa")
local colisao = require("jogo.colisao")
local bombas = require("jogo.bombas")
local Inimigo = require("jogo.inimigo")   -- fase 4: a classe Inimigo
local conversoes = require("jogo.conversoes")

local inimigos = {}

-- Fase 4: a vida e o intervalo de cada tipo passaram para a classe Inimigo.
-- Os nomes antigos continuam valendo, apontando para as mesmas tabelas.
inimigos.VIDA = Inimigo.VIDA
inimigos.INTERVALO = Inimigo.INTERVALO

-- Quantos brotos uma levedura deixa ao morrer, no máximo.
inimigos.MAX_BROTOS = 2

-- Quem persegue o defensor em vez de andar ao acaso (fase 4).
inimigos.PERSEGUIDORES = { influenza = true }

-- Quem tem cápsula só é atingido no INSTANTE da explosão: o fogo que fica na tela não passa
-- pela cápsula. Por isso a encapsulada precisa de duas explosões diretas (fase 2).
inimigos.RESISTE_AO_FOGO = { encapsulada = true, superbacteria = true }

-- Replicação viral (fase 4): a cada REPLICACAO segundos, um vírus encostado no tecido
-- infecta uma célula e ela libera um vírus novo. MAX_REPLICAS limita quantos podem existir.
inimigos.REPLICANTES = { influenza = true }
inimigos.REPLICACAO = 10
inimigos.MAX_REPLICAS = 8

-- TODO 3.9 — Cria um inimigo do tipo dado na célula (c, l).
-- Fase 4: agora quem cria é o construtor da classe (Inimigo.novo).
function inimigos.novo(tipo, c, l)
    return Inimigo.novo(tipo, c, l)
end

-- TODO 3.10 — Cria a lista de inimigos a partir do que o mapa.carregar encontrou (m.inimigos).
-- ipairs percorre uma lista em ordem: 1, 2, 3...
-- São tabelas NOVAS: assim recomeçar a fase não reaproveita inimigos já machucados.
function inimigos.criar(do_mapa)
    local lista = {}
    for _, e in ipairs(do_mapa) do
        table.insert(lista, inimigos.novo(e.tipo, e.c, e.l))
    end
    return lista
end

-- TODO 3.11 — Conta quantos inimigos de cada tipo existem: { bacteria = 2, levedura = 1 }.
-- O resultado é um dicionário. Na primeira vez que um tipo aparece, contagem[tipo] é nil,
-- por isso o "(contagem[tipo] or 0) + 1". Para percorrer o resultado depois, use pairs.
function inimigos.contar_por_tipo(lista)
    local contagem = {}
    for _, e in ipairs(lista) do
        contagem[e.tipo] = (contagem[e.tipo] or 0) + 1
    end
    return contagem
end

-- TODO 3.12 — Qual inimigo está mais perto da célula (c, l)? Devolve o inimigo e a distância.
-- A distância é em passos no tabuleiro (distância de Manhattan): |dc| + |dl|.
-- Ideia: guardar o melhor até agora e trocar sempre que achar um mais perto.
-- Lista vazia: devolve nil, nil.
function inimigos.mais_proximo(lista, c, l)
    local melhor, melhor_dist = nil, nil
    for _, e in ipairs(lista) do
        local dist = math.abs(e.c - c) + math.abs(e.l - l)
        if melhor_dist == nil or dist < melhor_dist then
            melhor, melhor_dist = e, dist
        end
    end
    return melhor, melhor_dist
end

-- Existe algum inimigo da lista na célula (c, l)?
function inimigos.em(lista, c, l)
    for _, e in ipairs(lista) do
        if e.c == c and e.l == l then return e end
    end
    return nil
end

-- TODO 3.13 — Brotamento: a levedura "mae" morreu e deixa brotos nas células vizinhas.
-- Olha os vizinhos na ordem das bombas.DIRECOES (cima, direita, baixo, esquerda).
-- Um broto só nasce onde dá para andar (colisao.pode_andar) e onde não tem outro inimigo.
-- Para quando já nasceram MAX_BROTOS. Devolve quantos brotos nasceram.
-- "evitar" (opcional) é o defensor: o broto não nasce na casa dele nem encostado nele
-- (distância de pelo menos 2 passos), para não tirar uma vida sem dar chance de reagir.
-- Se faltar vizinho livre para algum dos dois brotos (corredor estreito ou beco), ele pode nascer
-- DUAS casas adiante, em linha reta, desde que a casa do meio seja de andar.
function inimigos.brotar(lista, mae, m, evitar)
    -- a célula (c, l) serve para um broto nascer?
    local function serve(c, l)
        local longe = not evitar or math.abs(c - evitar.c) + math.abs(l - evitar.l) >= 2
        return longe and colisao.pode_andar(mapa.tipo(m, c, l)) and not inimigos.em(lista, c, l)
    end

    -- candidatos: primeiro os 4 vizinhos, depois as casas a 2 passos (na mesma ordem)
    local candidatos = {}
    for _, d in ipairs(bombas.DIRECOES) do
        table.insert(candidatos, { c = mae.c + d.dc, l = mae.l + d.dl })
    end
    for _, d in ipairs(bombas.DIRECOES) do
        local meio_livre = colisao.pode_andar(mapa.tipo(m, mae.c + d.dc, mae.l + d.dl))
        if meio_livre then
            table.insert(candidatos, { c = mae.c + 2 * d.dc, l = mae.l + 2 * d.dl })
        end
    end

    local nasceram = 0
    for _, p in ipairs(candidatos) do
        if nasceram >= inimigos.MAX_BROTOS then break end
        if serve(p.c, p.l) then
            local broto = inimigos.novo("broto", p.c, p.l)
            broto.vc, broto.vl = mae.c, mae.l   -- na tela, o broto "sai" de dentro da mãe
            table.insert(lista, broto)
            nasceram = nasceram + 1
        end
    end
    return nasceram
end

-- O broto sai de dentro da mãe protegido: o fogo que já está na tela não atinge ele.
-- (marca o broto como "já atingido" por todas as chamas atuais; uma explosão nova atinge)
function inimigos.proteger_das_chamas(e, chamas)
    for _, chama in ipairs(chamas) do
        chama.golpe[e] = true
    end
end

-- TODO 3.14 — Movimento aleatório (é assim que bactérias e leveduras "andam" no tecido).
-- Um passo tem três partes:
--   1. descobrir quais das 4 direções estão livres (dá para andar e não tem outro inimigo lá);
--   2. na maioria das vezes (75%), seguir em frente, se a frente estiver livre;
--   3. senão, sortear uma das direções livres (math.random).
-- Cercado por todos os lados, o inimigo fica parado.
local function passo_aleatorio(e, lista, m)
    -- 1. direções livres
    local livres = {}
    for _, d in ipairs(bombas.DIRECOES) do
        local c, l = e.c + d.dc, e.l + d.dl
        if colisao.pode_andar(mapa.tipo(m, c, l)) and not inimigos.em(lista, c, l) then
            table.insert(livres, d)
        end
    end
    if #livres == 0 then return end

    -- 2. seguir em frente? (math.random() sorteia um número entre 0 e 1)
    local seguir_em_frente = false
    if e.dir and math.random() < 0.75 then
        for _, d in ipairs(livres) do
            if d == e.dir then seguir_em_frente = true end
        end
    end

    -- 3. senão, sorteia uma direção livre (math.random(n) sorteia um inteiro de 1 a n)
    if not seguir_em_frente then
        e.dir = livres[math.random(#livres)]
    end
    e.c = e.c + e.dir.dc
    e.l = e.l + e.dir.dl
end

-- Busca em largura (fase 4): qual o primeiro passo do caminho mais curto de "origem" até "alvo"?
-- Funciona como uma mancha de tinta que se espalha pelo piso, uma casa de cada vez:
--   1. a fila começa com os vizinhos livres da origem, cada um lembrando a direção do 1º passo;
--   2. tira o primeiro da fila; se chegou no alvo, devolve a direção do 1º passo;
--   3. senão, põe no fim da fila os vizinhos dele que ainda não foram visitados.
-- Como a fila anda por "ondas" (1 passo, depois 2, depois 3...), o primeiro a chegar é o mais curto.
-- Sem caminho (alvo cercado por parede, biofilme ou em cima de uma cápsula), devolve nil.
-- "ocupado" (opcional) só vale para o primeiro passo: não dá para entrar onde já tem alguém.
function inimigos.proximo_passo(m, origem, alvo, ocupado)
    local function chave(c, l) return l * 1000 + c end   -- um número diferente para cada célula
    local visitado = { [chave(origem.c, origem.l)] = true }
    local fila = {}

    for _, d in ipairs(bombas.DIRECOES) do
        local c, l = origem.c + d.dc, origem.l + d.dl
        if colisao.pode_andar(mapa.tipo(m, c, l)) and not (ocupado and ocupado(c, l)) then
            visitado[chave(c, l)] = true
            table.insert(fila, { c = c, l = l, primeiro = d })
        end
    end

    local i = 1
    while i <= #fila do
        local p = fila[i]
        i = i + 1
        if p.c == alvo.c and p.l == alvo.l then
            return p.primeiro
        end
        for _, d in ipairs(bombas.DIRECOES) do
            local c, l = p.c + d.dc, p.l + d.dl
            if not visitado[chave(c, l)] and colisao.pode_andar(mapa.tipo(m, c, l)) then
                visitado[chave(c, l)] = true
                table.insert(fila, { c = c, l = l, primeiro = p.primeiro })
            end
        end
    end
    return nil
end

-- Este inimigo pode infectar uma célula agora? Precisa estar encostado no tecido ("parede") e
-- ter uma casa livre ao lado. Devolve a casa livre { c, l }, ou nil se não puder.
local function casa_para_replicar(e, lista, m, evitar)
    local encostado_no_tecido, livre = false, nil
    for _, d in ipairs(bombas.DIRECOES) do
        local c, l = e.c + d.dc, e.l + d.dl
        local tipo = mapa.tipo(m, c, l)
        local longe = not evitar or math.abs(c - evitar.c) + math.abs(l - evitar.l) >= 2
        if tipo == "parede" then
            encostado_no_tecido = true
        elseif not livre and longe and colisao.pode_andar(tipo) and not inimigos.em(lista, c, l) then
            livre = { c = c, l = l }
        end
    end
    if encostado_no_tecido then return livre end
    return nil
end

-- Replicação: a cada REPLICACAO segundos, UM dos vírus da fase (sorteado) gera um vírus novo.
-- "relogio" é uma tabela { tempo = 0 }, uma só para a fase inteira. Se cada vírus tivesse o seu
-- relógio, no limite todos ficariam prontos ao mesmo tempo, e cada vírus eliminado seria reposto
-- no quadro seguinte. Com um relógio único, eliminar um vírus sempre abre uma folga.
-- "evitar" (opcional) é o defensor: o vírus novo não nasce colado nele.
function inimigos.replicar(lista, relogio, dt, m, evitar)
    relogio.tempo = relogio.tempo + dt
    if relogio.tempo < inimigos.REPLICACAO then return end
    relogio.tempo = 0                         -- recomeça mesmo no limite: a vez não fica guardada
    if #lista >= inimigos.MAX_REPLICAS then return end

    local candidatos = {}
    for _, e in ipairs(lista) do
        local casa = inimigos.REPLICANTES[e.tipo] and casa_para_replicar(e, lista, m, evitar)
        if casa then
            table.insert(candidatos, { mae = e, casa = casa })
        end
    end
    if #candidatos == 0 then return end

    local sorteado = candidatos[math.random(#candidatos)]
    local mae, casa = sorteado.mae, sorteado.casa
    local novo = inimigos.novo(mae.tipo, casa.c, casa.l)
    novo.vc, novo.vl = mae.c, mae.l           -- na tela, sai de perto de quem o gerou
    table.insert(lista, novo)
end

-- Fase 4: "alvo" (opcional) é o defensor. Os PERSEGUIDORES seguem o caminho mais curto até ele
-- (inimigos.proximo_passo). Sem caminho, usam Inimigo:perseguir, que só tenta chegar mais perto.
-- De vez em quando (15%) dão um passo ao acaso, para não ficarem previsíveis.
-- Cada inimigo desconta dt da sua "espera". Quando ela chega a 0, ele dá um passo e a espera
-- recomeça (INTERVALO do tipo). É assim que cada tipo anda numa velocidade diferente.
function inimigos.atualizar(lista, dt, m, alvo)
    -- "ocupado" responde se já tem inimigo na célula; vai para o proximo_passo e para o perseguir
    local function ocupado(c, l) return inimigos.em(lista, c, l) ~= nil end
    for _, e in ipairs(lista) do
        e.espera = e.espera - dt
        if e.espera <= 0 then
            e.espera = inimigos.INTERVALO[e.tipo] or 0.8
            local persegue = alvo and inimigos.PERSEGUIDORES[e.tipo]
            if persegue and math.random() < 0.85 then
                -- segue o caminho mais curto; sem caminho, tenta chegar perto (Inimigo:perseguir)
                local d = inimigos.proximo_passo(m, e, alvo, ocupado)
                if d then
                    e.c, e.l, e.dir = e.c + d.dc, e.l + d.dl, d
                else
                    e:perseguir(alvo.c, alvo.l, m, ocupado)
                end
            else
                passo_aleatorio(e, lista, m)
            end
        end
    end
end

-- Chamas: as células de explosão que ainda estão na tela. Cada uma tem um "golpe", uma tabela
-- dividida por todas as células da MESMA explosão, que lembra quem já foi atingido por ela.
-- Quem estiver numa chama e ainda não levou aquele golpe perde vida (Inimigo:levar_explosao).
-- Assim o inimigo que ENTRA na chama depois da explosão também é atingido, como o defensor,
-- e a encapsulada não perde duas vidas só por atravessar duas células da mesma explosão.
-- "chama.nova" é true só no instante da explosão; quem RESISTE_AO_FOGO só é atingido nela.
function inimigos.atingir_por_chamas(lista, chamas)
    for _, e in ipairs(lista) do
        for _, chama in ipairs(chamas) do
            local protegido_pela_capsula = inimigos.RESISTE_AO_FOGO[e.tipo] and not chama.nova
            if e.c == chama.c and e.l == chama.l and not chama.golpe[e] and not protegido_pela_capsula then
                chama.golpe[e] = true
                e:levar_explosao()
            end
        end
    end
end

-- Remove da lista os inimigos com vida 0 e devolve os que morreram (de trás para frente, como nas bombas).
function inimigos.remover_mortos(lista)
    local mortos = {}
    for i = #lista, 1, -1 do
        if lista[i].vida <= 0 then
            table.insert(mortos, 1, table.remove(lista, i))
        end
    end
    return mortos
end

-- Desenho de cada tipo, só com formas geométricas (retângulos, círculos, elipses e linhas).
-- Os tamanhos são frações de "tam" (o tamanho da célula): tam * 0.3 é 30% da célula.
-- Assim o desenho cresce ou diminui junto com a célula.
local function desenhar_bacteria(x, y, tam, cor)
    love.graphics.setColor(cor)
    love.graphics.rectangle("fill", x - tam * 0.3, y - tam * 0.14, tam * 0.6, tam * 0.28, tam * 0.14)
    love.graphics.setColor(0, 0, 0, 0.6)   -- contorno escuro: destaca do chão sem depender da cor
    love.graphics.rectangle("line", x - tam * 0.3, y - tam * 0.14, tam * 0.6, tam * 0.28, tam * 0.14)
    love.graphics.line(x + tam * 0.3, y, x + tam * 0.42, y - tam * 0.08)   -- flagelo
end

function inimigos.desenhar(lista, tam)
    for _, e in ipairs(lista) do
        -- vc/vl é a posição "visual" (desliza até c/l); sem ela, usa a própria célula
        local x, y = conversoes.centro_da_celula(e.vc or e.c, e.vl or e.l, tam)
        if e.tipo == "bacteria" then
            desenhar_bacteria(x, y, tam, { 0.55, 0.85, 0.30 })
        elseif e.tipo == "encapsulada" then
            -- a cápsula some depois da primeira explosão (opsonização)
            if e.vida >= 2 then
                love.graphics.setColor(0.95, 0.85, 0.55, 0.55)
                love.graphics.ellipse("fill", x, y, tam * 0.42, tam * 0.28)
            end
            desenhar_bacteria(x, y, tam, { 0.80, 0.70, 0.25 })
        elseif e.tipo == "levedura" then
            love.graphics.setColor(0.96, 0.93, 0.80)
            love.graphics.ellipse("fill", x - tam * 0.05, y + tam * 0.03, tam * 0.26, tam * 0.2)
            love.graphics.circle("fill", x + tam * 0.22, y - tam * 0.12, tam * 0.1)   -- broto preso à mãe
            love.graphics.setColor(0.6, 0.55, 0.4)
            love.graphics.ellipse("line", x - tam * 0.05, y + tam * 0.03, tam * 0.26, tam * 0.2)
        elseif e.tipo == "broto" then
            love.graphics.setColor(0.96, 0.93, 0.80)
            love.graphics.circle("fill", x, y, tam * 0.15)
            love.graphics.setColor(0.6, 0.55, 0.4)
            love.graphics.circle("line", x, y, tam * 0.15)
        elseif e.tipo == "influenza" then
            -- vírion esférico com espículas (hemaglutinina e neuraminidase)
            -- 10 espículas em volta: cada uma girada 1/10 de volta (math.pi / 5 = 36 graus).
            -- cos e sin do ângulo dizem para onde apontar (cos = para o lado, sin = para baixo).
            love.graphics.setColor(0.95, 0.45, 0.55)
            for k = 0, 9 do
                local ang = k * math.pi / 5
                local px, py = x + math.cos(ang) * tam * 0.3, y + math.sin(ang) * tam * 0.3
                love.graphics.line(x + math.cos(ang) * tam * 0.2, y + math.sin(ang) * tam * 0.2, px, py)
                love.graphics.circle("fill", px, py, tam * 0.04)
            end
            love.graphics.circle("fill", x, y, tam * 0.2)
            love.graphics.setColor(0.6, 0.15, 0.3)
            love.graphics.circle("line", x, y, tam * 0.2)
        else
            love.graphics.setColor(0.9, 0.4, 0.5)
            love.graphics.circle("fill", x, y, tam * 0.25)
        end
    end
end

return inimigos
