-- main.lua: é por aqui que o LÖVE (versão 11.5) começa a rodar o BioBomber.
--
-- COMO UM JOGO FUNCIONA
-- Um jogo é um programa que repete três coisas, umas 60 vezes por segundo:
--
--     love.load()      roda UMA vez, quando o jogo abre: prepara tudo
--     love.update(dt)  muda o mundo: o tempo passa, os inimigos andam, as cápsulas explodem
--     love.draw()      desenha o mundo como ele está agora
--
-- "dt" é quanto tempo passou desde a última volta (uns 0,016 segundo). Descontar o tempo
-- usando dt faz o jogo andar na mesma velocidade em qualquer computador.
-- Quando o jogador aperta uma tecla, o LÖVE chama love.keypressed(tecla).
--
-- ONDE FICA CADA COISA
--     jogo/config.lua        números e cores fixos (fase 1)
--     jogo/agente.lua        o defensor, a célula que o jogador controla (fases 1 e 2)
--     jogo/mapa.lua          o tecido do corpo: paredes, biofilme e saída (fase 3)
--     jogo/bombas.lua        as cápsulas de anticorpos e a explosão em cruz (fase 3)
--     jogo/inimigos.lua      os agressores: bactérias, leveduras, vírus (fases 3 e 4)
--     jogo/iot/              os nanossensores e o monitor do paciente (fase 4)
--     niveis/nivelNN.lua     o desenho e os textos de cada fase
--     testes/                os testes de cada fase
--
-- As marcas ">>> FASE N (passo X)" mostram onde cada roteiro (docs/roteiros) mexe neste arquivo.

-- Todos os módulos do jogo ficam na tabela J. É assim que o F5 consegue recarregar tudo.
local J = {}

local DURACAO_EXPLOSAO = 0.55   -- segundos que os anticorpos ficam na tela (e ainda machucam)
local ESPERA_FIM = 0.8          -- segundos na tela de vitória/derrota antes de aceitar o Enter
local AMOSTRAGEM = 0.5          -- FASE 4: cada sensor envia uma leitura a cada 0,5 s (2 por segundo)

-- Tudo o que muda durante a partida fica guardado aqui, numa tabela só.
local estado = {
    nivel = 1,          -- fase atual (de 1 a 10)
    dados = nil,        -- o que foi lido de niveis/nivelNN.lua
    tempo = 0,          -- segundos restantes
    pontos = 0,
    eliminados = 0,
    agente = nil,       -- FASE 1
    mapa = nil,         -- FASE 3
    inimigos = {},      -- FASE 3
    bombas = {},        -- FASE 3
    explosoes = {},     -- FASE 3: células com anticorpos na tela { c, l, tempo, golpe, nova }
    situacao = "titulo",    -- "titulo", "intro", "jogando", "pausa", "vitoria", "derrota" ou "fim"
    placar = nil,       -- pontos da última fase vencida, para a tela de vitória
    motivo = nil,       -- por que a fase foi perdida, para a tela de derrota
    espera = 0,         -- FASE 3: segundos até poder sair da tela de vitória/derrota
    broker = nil,       -- FASE 4: o broker MQTT simulado
    sensores = {},      -- FASE 4: nanossensores do nível
    monitor = nil,      -- FASE 4: o monitor do paciente (jogo/iot/painel.lua)
    relogio_amostra = 0,    -- FASE 4: tempo acumulado desde a última leitura
    relogio_replicacao = { tempo = 0 },    -- FASE 4: tempo desde o último vírus novo (um relógio só)
    resultado_testes = nil,
    erro = nil,         -- mensagem de quando algum módulo não carrega
}

-- ===================================================================
-- PREPARAR: carregar o código e a fase
-- ===================================================================

local function carregar_modulos()
    J.ui = require("jogo.ui")
    J.testes = require("testes.rodar")

    -- >>> FASE 1 (docs/roteiros/fase01.md, passo 5): carregue config, conversoes e agente
    J.config = require("jogo.config")
    J.conversoes = require("jogo.conversoes")
    J.agente = require("jogo.agente")

    -- >>> FASE 2 (docs/roteiros/fase02.md, passo 5): carregue colisao e dano
    J.colisao = require("jogo.colisao")
    J.dano = require("jogo.dano")

    -- >>> FASE 3 (docs/roteiros/fase03.md, passo 6): carregue mapa, bombas e inimigos
    J.mapa = require("jogo.mapa")
    J.bombas = require("jogo.bombas")
    J.inimigos = require("jogo.inimigos")

    -- >>> FASE 4 (docs/roteiros/fase04.md, passo 6): carregue as classes da IoT
    J.Sensor = require("jogo.iot.sensor")
    J.Broker = require("jogo.iot.broker")
    J.painel = require("jogo.iot.painel")

    -- Apresentação: desenho de cada defensor, telas, sons e tamanho da janela
    J.defensores = require("jogo.defensores")
    J.telas = require("jogo.telas")
    J.sons = require("jogo.sons")
    J.sons.iniciar()
    J.escala = require("jogo.escala")
    if love.window and love.window.isOpen() then
        J.escala.atualizar(love.graphics.getDimensions())
    end
end

-- Existe o arquivo niveis/nivelNN.lua? (%02d escreve o número com 2 dígitos: 3 vira "03")
local function existe_nivel(n)
    if not love.filesystem.getInfo(string.format("niveis/nivel%02d.lua", n)) then return false end
    return require(string.format("niveis.nivel%02d", n)).mapa ~= nil   -- sem mapa, a fase ainda é um molde
end

local function carregar_nivel(n)
    estado.nivel = n
    estado.dados = require(string.format("niveis.nivel%02d", n))
    assert(estado.dados.mapa, string.format("A fase %d ainda não foi desenvolvida. Veja docs/roteiros/fase%02d.md", n, n))
    estado.resultado_testes = J.testes.resultado(n)

    -- >>> FASE 3 (passo 6): monte o mapa a partir do desenho do nível
    estado.mapa = J.mapa.carregar(estado.dados.mapa)

    -- >>> FASE 1 (passo 5): crie o agente e comece o relógio da fase
    -- (na fase 3 o agente passa a nascer no "P" do mapa)
    estado.agente = J.agente.novo(estado.mapa.inicio.c, estado.mapa.inicio.l)
    estado.tempo = estado.dados.tempo

    -- >>> FASE 3 (passo 7): inimigos, cápsulas e situação da partida
    estado.inimigos = J.inimigos.criar(estado.mapa.inimigos)
    estado.bombas = {}
    estado.explosoes = {}
    estado.eliminados = 0
    estado.situacao = "intro"     -- cada fase começa com a tela de apresentação
    estado.espera = 0

    -- >>> FASE 4 (passo 6): broker, sensores e o monitor assinando o tópico de cada sensor
    estado.broker = J.Broker.novo()
    estado.monitor = J.painel.novo()
    estado.sensores = {}
    estado.relogio_amostra = 0
    estado.relogio_replicacao = { tempo = 0 }
    if estado.dados.iot then
        for i, s in ipairs(estado.mapa.sensores) do
            local sensor = J.Sensor.novo(estado.dados.regiao, i, s.c, s.l)
            table.insert(estado.sensores, sensor)
            -- o monitor "assina" o tópico: toda mensagem desse sensor chega nesta função
            estado.broker:assinar(sensor:topico(), function(topico, mensagem)
                J.painel.receber(estado.monitor, topico, mensagem)
            end)
        end
    end
end

-- Carrega os módulos e a fase. Se der erro, a mensagem aparece na tela e o jogo não fecha.
-- pcall ("chamada protegida") roda a função e, se der erro, devolve false em vez de travar.
local function iniciar()
    package.loaded["jogo.ui"] = nil
    local ok, erro = pcall(function()
        carregar_modulos()
        carregar_nivel(estado.nivel)
    end)
    if ok then
        estado.erro = nil
    else
        estado.erro = tostring(erro)
    end
end

-- O F5 recarrega o código sem precisar fechar o jogo: esquece os módulos já lidos e lê de novo.
local function recarregar()
    for nome in pairs(package.loaded) do
        if nome:match("^jogo%.") or nome:match("^niveis%.") or nome:match("^testes%.") then
            package.loaded[nome] = nil
        end
    end
    iniciar()
    if not estado.erro then estado.situacao = "jogando" end   -- no F5 volta direto para o jogo
end

-- ===================================================================
-- REGRAS DA PARTIDA
-- ===================================================================

-- Muda a situação para "vitoria" ou "derrota" e toca o som certo.
local function terminar_fase(situacao, motivo)
    estado.situacao = situacao
    estado.motivo = motivo
    estado.espera = ESPERA_FIM
    J.sons.tocar(situacao)    -- os sons se chamam "vitoria" e "derrota", igual à situação
end

-- >>> FASE 3 (passo 7): o que acontece quando o defensor é atingido (por inimigo ou anticorpo)
local function atingir_agente()
    local resultado = J.dano.agente_atingido(estado.agente)
    if resultado ~= "invencivel" then
        J.sons.tocar("dano")
    end
    if resultado == "fim" then
        terminar_fase("derrota", "O defensor perdeu todas as vidas.")
    end
end

-- Os anticorpos que ainda estão na tela atingem os inimigos que estão (ou entram) neles.
-- Quem morre sai da lista; a levedura deixa brotos (brotamento), longe do defensor.
local function aplicar_chamas()
    J.inimigos.atingir_por_chamas(estado.inimigos, estado.explosoes)
    for _, morto in ipairs(J.inimigos.remover_mortos(estado.inimigos)) do
        estado.eliminados = estado.eliminados + 1
        J.sons.tocar("eliminar")
        if morto.tipo == "levedura" then
            local antes = #estado.inimigos
            J.inimigos.brotar(estado.inimigos, morto, estado.mapa, estado.agente)
            for i = antes + 1, #estado.inimigos do   -- os brotos novos ficam no fim da lista
                J.inimigos.proteger_das_chamas(estado.inimigos[i], estado.explosoes)
            end
        end
    end
end

-- >>> FASE 3 (passo 8): a cápsula explode e libera anticorpos em cruz
local function explodir(b)
    local m = estado.mapa
    J.mapa.definir(m, b.c, b.l, "piso")   -- a cápsula sai da célula
    J.sons.tocar("explosao")

    local golpe = {}   -- quem esta explosão já atingiu (dividido por todas as células dela)
    for _, p in ipairs(J.bombas.celulas_explosao(m, b)) do
        table.insert(estado.explosoes, { c = p.c, l = p.l, tempo = DURACAO_EXPLOSAO, golpe = golpe, nova = true })

        -- o biofilme é destruído; se a saída estava embaixo dele, ela aparece
        if J.mapa.tipo(m, p.c, p.l) == "biofilme" then
            local e_a_saida = (p.c == m.porta.c and p.l == m.porta.l)
            if e_a_saida then
                J.mapa.definir(m, p.c, p.l, "porta")
                m.porta.revelada = true
                J.sons.tocar("porta")
            else
                J.mapa.definir(m, p.c, p.l, "piso")
            end
        end

        -- reação em cadeia: outra cápsula atingida explode logo em seguida
        for _, outra in ipairs(estado.bombas) do
            if outra.c == p.c and outra.l == p.l then
                outra.tempo = 0
            end
        end
    end

    -- inimigos atingidos perdem vida (a regra de cada tipo está no dano.lua da fase 2)
    aplicar_chamas()
end

-- Tem anticorpo na célula (c, l) agora?
local function explosao_em(c, l)
    for _, x in ipairs(estado.explosoes) do
        if x.c == c and x.l == l then return true end
    end
    return false
end

-- O defensor está em cima da saída?
local function agente_na_saida()
    local a, porta = estado.agente, estado.mapa.porta
    return a.c == porta.c and a.l == porta.l
end

-- Terminou a tela de vitória ou derrota: vai para a próxima fase ou repete a atual.
local function depois_do_fim()
    if estado.situacao == "vitoria" and existe_nivel(estado.nivel + 1) then
        estado.nivel = estado.nivel + 1
        iniciar()
    elseif estado.situacao == "vitoria" then
        estado.situacao = "fim"       -- ainda não há próxima fase
    elseif estado.situacao == "fim" then
        estado.nivel = 1
        estado.pontos = 0
        iniciar()
    else
        iniciar()                      -- derrota: recomeça a mesma fase
    end
end

-- ===================================================================
-- LOVE.LOAD: roda uma vez, quando o jogo abre
-- ===================================================================

function love.load(args)
    -- Lê as opções da linha de comando (o que vem depois de "love .")
    for i, a in ipairs(args) do
        -- "lovec . --teste 3" roda os testes da fase 3 e fecha o jogo.
        if a == "--teste" then
            local falhas = require("testes.rodar").executar(tonumber(args[i + 1]))
            love.event.quit(falhas == 0 and 0 or 1)
            return
        end
        -- "love . --fase 4" abre o jogo direto na fase 4 (bom para demonstrar e testar)
        if a == "--fase" and tonumber(args[i + 1]) then
            estado.nivel = math.max(1, math.min(10, tonumber(args[i + 1])))
        end
        -- "love . --fase 3 --captura" salva um print da fase (na pasta de dados do LÖVE) e fecha
        if a == "--captura" then
            estado.captura = 1.2
        end
    end

    love.graphics.setDefaultFilter("nearest", "nearest")
    local fase_escolhida = estado.nivel ~= 1
    iniciar()
    if J.escala then J.escala.janela_inicial() end   -- janela grande e redimensionável

    -- o jogo abre na tela de título (com --fase N vai direto para a apresentação da fase)
    if not estado.erro and not fase_escolhida then estado.situacao = "titulo" end
    if estado.captura then estado.situacao = "jogando" end
end

-- ===================================================================
-- LOVE.UPDATE: o mundo muda um pouquinho a cada volta
-- ===================================================================

-- Só para o "--captura": espera um pouco, tira o print e fecha o jogo.
local function cuidar_da_captura(dt)
    if estado.captura then
        estado.captura = estado.captura - dt
        if estado.captura <= 0 then
            estado.captura = nil
            love.graphics.captureScreenshot(string.format("captura_fase%02d.png", estado.nivel))
            estado.sair = 0.3   -- espera o print ser salvo antes de fechar
        end
    end
    if estado.sair then
        estado.sair = estado.sair - dt
        if estado.sair <= 0 then love.event.quit() end
    end
end

-- Movimento suave: a posição na tela (vc, vl) desliza até a célula de verdade (c, l).
-- A lógica do jogo continua toda em células; isto só muda o desenho.
-- A cada volta, a posição na tela anda uma parte (k) do que falta até a célula.
local function suavizar(obj, dt)
    local longe = obj.vc and math.abs(obj.vc - obj.c) + math.abs(obj.vl - obj.l) > 2
    if not obj.vc or longe then
        obj.vc, obj.vl = obj.c, obj.l     -- primeira vez, ou um salto grande: vai direto
        return
    end
    local k = math.min(1, dt * 18)
    obj.vc = obj.vc + (obj.c - obj.vc) * k
    obj.vl = obj.vl + (obj.l - obj.vl) * k
end

-- >>> FASE 4 (passo 7): amostragem. A cada AMOSTRAGEM segundos cada sensor mede e publica.
-- O "while" (e não "if") garante que nenhuma leitura se perde se o computador travar um pouco.
local function publicar_leituras(dt)
    estado.relogio_amostra = estado.relogio_amostra + dt
    while estado.relogio_amostra >= AMOSTRAGEM do
        estado.relogio_amostra = estado.relogio_amostra - AMOSTRAGEM
        for _, sensor in ipairs(estado.sensores) do
            local carga = sensor:medir(estado.inimigos)
            estado.broker:publicar(sensor:topico(), string.format("%d", carga))
        end
    end
end

-- >>> FASE 3 (passo 8): cápsulas que explodiram e anticorpos que somem
local function atualizar_explosoes(dt)
    for _, b in ipairs(J.bombas.atualizar(estado.bombas, dt)) do
        explodir(b)
    end
    -- de trás para frente, porque table.remove tira itens da lista (como nas bombas)
    for i = #estado.explosoes, 1, -1 do
        local x = estado.explosoes[i]
        x.nova = false   -- passou o instante da explosão: daqui em diante é o fogo que fica
        x.tempo = x.tempo - dt
        if x.tempo <= 0 then
            table.remove(estado.explosoes, i)
        end
    end
    aplicar_chamas()   -- inimigo que andou para dentro de uma chama também é atingido
end

-- Ganhou ou perdeu?
local function conferir_fim_da_fase()
    local a = estado.agente
    local todos_eliminados = #estado.inimigos == 0

    if estado.tempo <= 0 then
        terminar_fase("derrota", "O tempo acabou.")
    elseif todos_eliminados and estado.mapa.porta.revelada and agente_na_saida() then
        local ganhos = J.conversoes.calcular_pontos(estado.eliminados, estado.tempo, a.vidas)
        estado.pontos = estado.pontos + ganhos
        estado.placar = { eliminados = estado.eliminados, tempo = estado.tempo, vidas = a.vidas, pontos = ganhos }
        terminar_fase("vitoria")
    end
end

function love.update(dt)
    if not love.window or estado.erro then return end

    cuidar_da_captura(dt)
    estado.espera = math.max(0, estado.espera - dt)

    -- as animações continuam mesmo com o jogo pausado
    if estado.agente then suavizar(estado.agente, dt) end
    for _, e in ipairs(estado.inimigos) do
        suavizar(e, dt)
    end

    if estado.situacao ~= "jogando" then return end

    -- >>> FASE 1 (passo 6): desconte o tempo da fase
    estado.tempo = math.max(0, estado.tempo - dt)

    -- >>> FASE 3 (passo 7): lógica da partida
    local a = estado.agente
    a.invencivel = math.max(0, a.invencivel - dt)

    -- (fase 4: o defensor vira o alvo de quem persegue, como a influenza)
    J.inimigos.atualizar(estado.inimigos, dt, estado.mapa, a)
    J.inimigos.replicar(estado.inimigos, estado.relogio_replicacao, dt, estado.mapa, a)   -- fase 4: o vírus se multiplica

    publicar_leituras(dt)
    atualizar_explosoes(dt)

    -- o defensor se machuca ao encostar num inimigo ou ficar no meio dos anticorpos
    if J.inimigos.em(estado.inimigos, a.c, a.l) or explosao_em(a.c, a.l) then
        atingir_agente()
    end

    if estado.situacao == "jogando" then
        conferir_fim_da_fase()
    end
end

function love.resize(w, h)
    if J.escala then J.escala.atualizar(w, h) end
end

-- ============================================================
-- Teclas que funcionam em qualquer momento. Devolve true se a tecla já foi usada.
local function tecla_de_atalho(tecla)
    if tecla == "f5" then
        recarregar()
    elseif tecla == "f11" and J.escala then
        J.escala.alternar_tela_cheia()
    elseif tecla == "f2" then
        estado.mostrar_detalhes = not estado.mostrar_detalhes
    elseif tecla == "escape" then
        love.event.quit()
    elseif tecla == "pageup" and estado.nivel < 10 then
        estado.nivel = estado.nivel + 1
        iniciar()
    elseif tecla == "pagedown" and estado.nivel > 1 then
        estado.nivel = estado.nivel - 1
        iniciar()
    else
        return false
    end
    return true
end

-- Teclas das telas por cima do jogo (título, apresentação, pausa, fim).
-- Devolve true se o jogo NÃO está rodando (aí as setas e o espaço não fazem nada).
local function tecla_nas_telas(tecla)
    local enter = (tecla == "return" or tecla == "kpenter")
    local s = estado.situacao

    if s == "titulo" then
        if enter then estado.situacao = "intro" end
    elseif s == "intro" then
        if enter then estado.situacao = "jogando" end
    elseif s == "vitoria" or s == "derrota" or s == "fim" then
        if enter and estado.espera <= 0 then depois_do_fim() end
    elseif s == "pausa" then
        if tecla == "p" then estado.situacao = "jogando" end
    else
        return false   -- situação "jogando"
    end
    return true
end

-- >>> FASE 3 (passo 8): espaço solta uma cápsula de anticorpos
-- Só dá se ainda houver cápsula disponível e se o defensor estiver no piso livre.
local function soltar_capsula()
    local a = estado.agente
    local tem_capsula = #estado.bombas < a.bombas
    local no_piso = J.mapa.tipo(estado.mapa, a.c, a.l) == "piso"
    if tem_capsula and no_piso then
        table.insert(estado.bombas, J.bombas.nova(a.c, a.l, a.alcance))
        J.mapa.definir(estado.mapa, a.c, a.l, "bomba")
        J.sons.tocar("colocar")
    end
end

function love.keypressed(tecla)
    if tecla_de_atalho(tecla) then return end
    if estado.erro then return end

    if tecla == "m" then
        J.sons.alternar()
        return
    end

    if tecla_nas_telas(tecla) then return end

    if tecla == "p" then
        estado.situacao = "pausa"
        return
    end

    -- >>> FASE 2 (passo 6): mova o agente com as setas/WASD
    local dc, dl = J.agente.direcao(tecla)
    if dc ~= 0 or dl ~= 0 then
        J.agente.mover(estado.agente, dc, dl, estado.mapa)
    end

    if tecla == "space" then
        soltar_capsula()
    end
end

-- ===================================================================
-- LOVE.DRAW: desenha tudo, de trás para frente (o que vem depois fica por cima)
-- ===================================================================

-- >>> FASE 3 (passo 9): mensagem no meio do mapa
local function aviso(texto, cor)
    local largura = J.config.COLUNAS * J.config.TAM_CELULA
    local y = J.config.LINHAS * J.config.TAM_CELULA / 2 - 30
    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.rectangle("fill", 0, y, largura, 60)
    love.graphics.setColor(cor)
    love.graphics.printf(texto, 0, y + 22, largura, "center")
end

-- O defensor pisca enquanto está invencível: aparece num décimo de segundo, some no outro.
local function agente_visivel()
    local inv = estado.agente.invencivel
    return inv <= 0 or math.floor(inv * 10) % 2 == 0
end

-- >>> FASE 3 (passo 9): mapa, cápsulas, anticorpos e inimigos
local function desenhar_mapa_e_personagens()
    local tam = J.config.TAM_CELULA
    local a = estado.agente

    J.mapa.desenhar(estado.mapa, tam, estado.dados.cores)   -- cada fase com a sua paleta

    for _, sensor in ipairs(estado.sensores) do   -- FASE 4
        -- o alcance do sensor só aparece quando o defensor está perto dele
        local distancia = math.abs(a.c - sensor.c) + math.abs(a.l - sensor.l)
        sensor:desenhar(tam, distancia <= sensor.raio + 1)
    end

    J.bombas.desenhar(estado.bombas, tam)
    for _, x in ipairs(estado.explosoes) do
        local progresso = 1 - x.tempo / DURACAO_EXPLOSAO   -- 0 no começo, 1 quando some
        J.bombas.desenhar_explosao(x.c, x.l, tam, progresso)
    end
    J.inimigos.desenhar(estado.inimigos, tam)

    -- >>> FASE 1 (passo 7): desenhe o agente
    -- (fase 3: pisca enquanto está invencível)
    -- (cada defensor tem o seu desenho: jogo/defensores.lua)
    if agente_visivel() then
        -- desenha na posição suave: uma "cópia" do agente com c/l da tela (o resto vem do agente)
        local na_tela = setmetatable({ c = a.vc or a.c, l = a.vl or a.l }, { __index = a })
        J.defensores.desenhar(na_tela, tam, estado.dados.defensor, love.timer.getTime())
    end

    local faltam_agressores = #estado.inimigos > 0
    if estado.situacao == "jogando" and estado.mapa.porta.revelada and faltam_agressores and agente_na_saida() then
        aviso("A saída só abre depois de eliminar todos os agressores.", { 1, 0.85, 0.4 })
    end
end

-- O que o painel lateral mostra além dos textos da fase.
local function montar_extras()
    -- >>> FASE 3 (passo 9): contagem de inimigos por tipo no painel (pairs percorre o dicionário)
    local partes = {}
    for tipo, n in pairs(J.inimigos.contar_por_tipo(estado.inimigos)) do
        table.insert(partes, tipo .. " " .. n)
    end
    table.sort(partes)   -- pairs não tem ordem fixa; ordenar evita que o texto fique trocando

    local extras = {}
    if #partes > 0 then
        extras.agressores = table.concat(partes, ", ")
    else
        extras.agressores = "nenhum"
    end

    -- >>> FASE 4 (passo 8): monitor do paciente com a telemetria dos sensores
    if estado.dados.iot then
        extras.monitor = function(x, y, largura)
            return J.painel.desenhar(estado.monitor, x, y, largura, estado.broker.publicadas)
        end
    end
    return extras
end

-- A tela que fica por cima de tudo (jogo/telas.lua), conforme a situação.
local function desenhar_tela_atual()
    local t = love.timer.getTime()   -- usado para as animações (o "Enter" piscando)
    local s = estado.situacao
    if s == "titulo" then
        J.telas.titulo(t)
    elseif s == "intro" then
        J.telas.intro(estado.dados, estado.nivel, t)
    elseif s == "pausa" then
        J.telas.pausa(t)
    elseif s == "vitoria" then
        J.telas.vitoria(estado.dados, estado.placar, t)
    elseif s == "derrota" then
        J.telas.derrota(estado.motivo, t)
    elseif s == "fim" then
        J.telas.fim(estado.pontos, t)
    end
end

function love.draw()
    love.graphics.clear(0, 0, 0)
    if J.escala then
        J.escala.comecar()                            -- tudo abaixo é desenhado na área virtual 960 x 580
        love.graphics.setFont(J.escala.fonte(14))
    end
    J.ui.fundo()
    if estado.erro then
        J.ui.erro(estado.erro)
        if J.escala then J.escala.terminar() end
        return
    end

    -- o mapa começa abaixo da faixa do topo: push guarda a posição, translate desce, pop volta
    love.graphics.push()
    love.graphics.translate(0, J.ui.TOPO)
    desenhar_mapa_e_personagens()
    love.graphics.pop()

    J.ui.topo(estado)
    J.ui.painel_lateral(estado, montar_extras())

    -- as telas trocam a fonte; guardo a de antes e devolvo no fim
    local fonte_anterior = love.graphics.getFont()
    desenhar_tela_atual()
    love.graphics.setFont(fonte_anterior)

    if not J.sons.ligado then
        love.graphics.setColor(1, 1, 1, 0.6)
        love.graphics.print("som desligado (M)", J.ui.LARGURA - 130, 8)
    end
    J.escala.terminar()
end
