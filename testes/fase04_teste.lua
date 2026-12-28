-- Testes da fase 4. A fase está pronta quando todos passam.

return {
    { "passo 1 · Inimigo: construtor e métodos", function(t)
        local Inimigo = require("jogo.inimigo")
        local e = Inimigo.novo("encapsulada", 3, 4)
        t.igual(getmetatable(e), Inimigo, "o objeto usa a classe como metatable")
        t.igual(e.tipo, "encapsulada"); t.igual(e.c, 3); t.igual(e.l, 4)
        t.igual(e.vida, 2, "vida da encapsulada")
        t.igual(e:esta_em(3, 4), true, "esta_em na própria célula")
        t.igual(e:esta_em(4, 3), false, "esta_em em outra célula")
        t.igual(e:vivo(), true)
        t.igual(e:levar_explosao(), 1, "a cápsula aguenta a primeira explosão")
        t.igual(e:levar_explosao(), 0, "a segunda elimina")
        t.igual(e:vivo(), false)
        t.igual(e:descricao(), "encapsulada em (3, 4), vida 0")
        -- métodos ficam na classe, e não copiados em cada objeto
        t.igual(rawget(e, "esta_em"), nil, "o método vem do __index")
    end },
    { "passo 2 · Inimigo:perseguir", function(t)
        local Inimigo = require("jogo.inimigo")
        local mapa = require("jogo.mapa")
        local m = mapa.carregar({
            "#######",
            "#.....#",
            "#.#.#.#",
            "#.....#",
            "#######",
        })
        local v = Inimigo.novo("influenza", 2, 2)
        t.igual(v:perseguir(6, 2, m), true, "andou")
        t.igual(v.c, 3, "chegou mais perto pela direita"); t.igual(v.l, 2)

        -- (3,3) é pilar: para descer de (3,2) até (3,4) o vírus precisa contornar.
        -- Saindo de (3,2) com alvo em (3,4), nenhum passo livre diminui a distância.
        -- Ele escolhe o passo livre de menor distância; (4,2) e (2,2) empatam, e no empate
        -- vale a ordem das direções: cima, direita, baixo, esquerda. Então vai para a direita.
        local w = Inimigo.novo("influenza", 3, 2)
        t.igual(w:perseguir(3, 4, m), true)
        t.igual(w.c, 4, "contornou pela direita"); t.igual(w.l, 2)

        -- Sem saída: fica parado e devolve false.
        local preso = mapa.carregar({ "###", "#.#", "###" })
        local p = Inimigo.novo("influenza", 2, 2)
        t.igual(p:perseguir(1, 1, preso), false, "não tinha para onde ir")
        t.igual(p.c, 2); t.igual(p.l, 2)

        -- Não entra onde já tem outro inimigo (a função "ocupado" é um callback).
        local x = Inimigo.novo("influenza", 2, 2)
        local ocupado = function(c, l) return c == 3 and l == 2 end
        x:perseguir(6, 2, m, ocupado)
        t.igual(x.c == 3 and x.l == 2, false, "respeitou a célula ocupada")

        -- inimigos.criar agora devolve objetos da classe
        local inimigos = require("jogo.inimigos")
        local lista = inimigos.criar({ { tipo = "influenza", c = 2, l = 2 } })
        t.igual(getmetatable(lista[1]), Inimigo, "inimigos.criar usa a classe")
    end },
    { "passo 3 · Sensor: tópico", function(t)
        local Sensor = require("jogo.iot.sensor")
        local s = Sensor.novo("pulmao", 3, 7, 5)
        t.igual(getmetatable(s), Sensor)
        t.igual(s.id, "sensor03", "id com dois dígitos")
        t.igual(s.c, 7); t.igual(s.l, 5)
        t.igual(s:topico(), "biobomber/pulmao/sensor03/carga")
        t.igual(Sensor.novo("sangue", 12, 1, 1):topico(), "biobomber/sangue/sensor12/carga")
    end },
    { "passo 4 · Sensor: medir", function(t)
        local Sensor = require("jogo.iot.sensor")
        local Inimigo = require("jogo.inimigo")
        local s = Sensor.novo("pulmao", 1, 5, 5)   -- raio padrão: 3 células
        local lista = {
            Inimigo.novo("influenza", 5, 5),   -- distância 0  -> conta
            Inimigo.novo("influenza", 7, 6),   -- distância 3  -> conta
            Inimigo.novo("influenza", 8, 6),   -- distância 4  -> fora do raio
            Inimigo.novo("bacteria", 4, 4),    -- distância 2  -> conta
        }
        t.igual(s:medir(lista), 3, "três agentes dentro do raio")
        t.igual(s:medir({}), 0, "sem agentes, carga zero")
        s.raio = 10
        t.igual(s:medir(lista), 4, "com raio maior conta todos")
    end },
    { "passo 5 · Broker: assinar e publicar", function(t)
        local Broker = require("jogo.iot.broker")
        local b = Broker.novo()
        local recebidas = {}
        local function guardar(topico, mensagem)
            table.insert(recebidas, topico .. "=" .. mensagem)
        end
        b:assinar("biobomber/pulmao/sensor01/carga", guardar)
        b:assinar("biobomber/pulmao/sensor01/carga", function() table.insert(recebidas, "segundo") end)
        b:assinar("biobomber/pulmao/sensor02/carga", guardar)

        t.igual(b:publicar("biobomber/pulmao/sensor01/carga", "4"), 2, "dois assinantes receberam")
        t.igual(recebidas[1], "biobomber/pulmao/sensor01/carga=4", "o callback recebe tópico e mensagem")
        t.igual(recebidas[2], "segundo", "na ordem em que assinaram")
        t.igual(b:publicar("biobomber/pulmao/sensor09/carga", "1"), 0, "ninguém assinou esse tópico")
        t.igual(#recebidas, 2, "nada novo chegou")
        t.igual(b.publicadas, 2, "o broker conta todas as mensagens publicadas")
    end },
    { "passo 8 · painel.receber", function(t)
        local painel = require("jogo.iot.painel")
        local p = painel.novo()
        t.igual(painel.receber(p, "biobomber/pulmao/sensor03/carga", "4"), true)
        local leitura = p.leituras.sensor03
        t.igual(leitura.regiao, "pulmao", "a região sai do tópico (string.match)")
        t.igual(leitura.valor, 4, "a mensagem vira número")
        painel.receber(p, "biobomber/pulmao/sensor03/carga", "2")
        t.igual(leitura.valor, 2, "guarda a última leitura")
        t.igual(#leitura.historico, 2, "e o histórico")
        t.igual(painel.receber(p, "outro/formato", "1"), false, "tópico fora do padrão é ignorado")
        t.igual(painel.receber(p, "biobomber/pulmao/sensor03/carga", "abc"), false, "mensagem que não é número é ignorada")
        for i = 1, 50 do painel.receber(p, "biobomber/pulmao/sensor03/carga", tostring(i)) end
        t.igual(#leitura.historico, painel.MAX_HISTORICO, "o histórico tem limite")
        t.igual(leitura.historico[#leitura.historico], 50, "o mais novo fica no fim")
    end },
    -- Ajustes de dificuldade (feature/dificuldade-progressiva)
    { "dificuldade · o vírus acha o caminho contornando a parede", function(t)
        local mapa = require("jogo.mapa")
        local inimigos = require("jogo.inimigos")
        -- vírus em (2, 2) e defensor em (4, 2), com uma parede no meio.
        -- Ir para a direita bate na parede; o caminho é descer, passar por baixo e subir.
        local m = mapa.carregar({
            "#####",
            "#.#.#",
            "#...#",
            "#####",
        })
        local d = inimigos.proximo_passo(m, { c = 2, l = 2 }, { c = 4, l = 2 })
        t.igual(d.dc, 0); t.igual(d.dl, 1, "primeiro passo: para baixo")

        local fechado = mapa.carregar({ "#####", "#.#.#", "#####" })
        t.igual(inimigos.proximo_passo(fechado, { c = 2, l = 2 }, { c = 4, l = 2 }), nil, "sem caminho: nil")
    end },
    { "dificuldade · o vírus infecta o tecido e se multiplica", function(t)
        local mapa = require("jogo.mapa")
        local inimigos = require("jogo.inimigos")
        local m = mapa.carregar({ "#####", "#...#", "#...#", "#####" })
        local lista = { inimigos.novo("influenza", 2, 2) }
        local relogio = { tempo = 0 }

        inimigos.replicar(lista, relogio, inimigos.REPLICACAO - 0.1, m)
        t.igual(#lista, 1, "antes do tempo, nada")
        inimigos.replicar(lista, relogio, 0.2, m)
        t.igual(#lista, 2, "um vírus novo")
        t.igual(lista[2].tipo, "influenza")

        local bacterias = { inimigos.novo("bacteria", 2, 2) }
        inimigos.replicar(bacterias, { tempo = 0 }, 100, m)
        t.igual(#bacterias, 1, "bactéria não se replica assim")

        for _ = 1, 20 do inimigos.replicar(lista, relogio, inimigos.REPLICACAO, m) end
        t.verdadeiro(#lista <= inimigos.MAX_REPLICAS, "nunca passa do máximo")
    end },
    { "dificuldade · no limite, o vírus eliminado não é reposto na hora", function(t)
        local mapa = require("jogo.mapa")
        local inimigos = require("jogo.inimigos")
        local m = mapa.carregar({ "############", "#..........#", "#..........#", "############" })
        local lista, relogio = {}, { tempo = 0 }
        for i = 1, inimigos.MAX_REPLICAS do
            table.insert(lista, inimigos.novo("influenza", i + 1, 2))
        end

        -- o tempo passa com a lista no limite
        for _ = 1, 3 * inimigos.REPLICACAO do inimigos.replicar(lista, relogio, 1, m) end
        t.igual(#lista, inimigos.MAX_REPLICAS, "continua no limite")

        table.remove(lista, 1)
        inimigos.replicar(lista, relogio, 1 / 60, m)
        t.igual(#lista, inimigos.MAX_REPLICAS - 1, "nenhum nasce no quadro seguinte")
        inimigos.replicar(lista, relogio, inimigos.REPLICACAO, m)
        t.igual(#lista, inimigos.MAX_REPLICAS, "depois do intervalo nasce um")
        inimigos.replicar(lista, relogio, 1 / 60, m)
        t.igual(#lista, inimigos.MAX_REPLICAS, "e só um")
    end },
}

