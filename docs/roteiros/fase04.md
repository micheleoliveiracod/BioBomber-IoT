# Fase 4: Strings, funções e objetos (Lua) + primeira IoT (nanossensores)

| | |
|---|---|
| **Local do corpo** | Pulmões |
| **Defensor** | Macrófago |
| **Ameaça nova** | Influenza: persegue o defensor |
| **Branch de estudo** | `estudo/fase04` (a fase entrou no projeto por `feature/fase04-objetos-iot`) |
| **No fim da fase** | nanossensores no tecido medem a carga de patógenos e publicam num broker; o monitor do paciente assina e mostra os valores |
| **Testes** | `.\testar.bat 4` (6 testes) |

> **Como trabalhar:** esta fase já está desenvolvida. Refaça-a na branch `estudo/fase04` ([como fazer](00-preparacao.md#estudar-uma-fase-já-concluída))
> e rode `.\testar.bat 4` a cada passo.

## Imunologia
Os vírus usam a maquinaria das células para se multiplicar. A célula infectada libera **interferon**, um sinal que as
células vizinhas recebem por receptores. Esse sinal ativa genes de defesa e induz nelas um **estado antiviral**, que
dificulta a multiplicação do vírus.

A IoT desta fase é uma analogia com essa comunicação: o nanossensor envia um sinal e quem está inscrito o recebe. O
sensor do jogo, porém, só mede e informa. Ele não protege o tecido.

**Fonte:** Goraya e colaboradores, 2020, *Microbial Pathogenesis*, [doi:10.1016/j.micpath.2019.103919](https://doi.org/10.1016/j.micpath.2019.103919).

## Conceitos
**Lua**
- **Metatable e `__index`:** é o jeito Lua de fazer "classes".
- **Método:** `function Classe:metodo()`. O `:` recebe o próprio objeto em `self`.
- **Strings:**
  - `string.format("sensor%02d", 3)` dá `"sensor03"`;
  - `string.match(texto, "sensor(%d+)")` captura o número.
- **Funções como valores:** dá para guardar uma função numa tabela e chamá-la depois (callback).

**IoT (IoMT: Internet das Coisas Médicas)**
- **Sensor:** mede uma grandeza do corpo. Aqui, a **carga de patógenos**, ou seja, quantos invasores existem por perto.
- **Tópico:** o "endereço" da mensagem, organizado em níveis, como `biobomber/pulmao/sensor03/carga`.
- **Publish/Subscribe:**
  - o sensor **publica** no broker;
  - o monitor do paciente **assina** o tópico no broker;
  - um não conhece o outro, os dois só falam com o broker.

## Arquivos desta fase
| Arquivo | Atividade |
|---|---|
| `jogo/inimigo.lua` | TODO 4.1 a 4.4 |
| `jogo/inimigos.lua` | fazer `novo` usar a classe (passo 2) |
| `jogo/iot/sensor.lua` | TODO 4.5 a 4.7 |
| `jogo/iot/broker.lua` | TODO 4.8 a 4.10 |
| `jogo/iot/painel.lua` | TODO 4.11 e 4.12 |
| `main.lua` | blocos `>>> FASE 4` |

## Leitura: entenda antes de escrever
1. Em `inimigo.lua`, o que `Inimigo.__index = Inimigo` permite fazer? O que daria errado sem essa linha?
2. Em `broker.lua`, por que o sensor não precisa conhecer o monitor do paciente?
3. Em `painel.receber`, em que casos a mensagem é ignorada?

## Passo a passo

### Passo 1: a classe `Inimigo` (TODO 4.1 a 4.3)
O construtor cria a tabela e a liga à classe. Dica: `setmetatable`. Os métodos `esta_em`, `vivo`, `levar_explosao` e
`descricao` recebem o objeto em `self`. A vida e o intervalo de cada tipo ficam em `Inimigo.VIDA` e `Inimigo.INTERVALO`.

### Passo 2: perseguir (TODO 4.4)
- `Inimigo:perseguir(alvo_c, alvo_l, m, ocupado)`: entre as vizinhas livres, escolha a mais próxima do alvo. Dica: é a mesma
  ideia de `mais_proximo`.
- Em `jogo/inimigos.lua`, `inimigos.novo` passa a usar a classe, e `atualizar` consulta `PERSEGUIDORES`. Os testes da fase 3
  precisam continuar passando.

### Passo 3: `Sensor.novo` e `Sensor:topico` (TODO 4.5 e 4.6)
O `id` tem sempre dois dígitos. Dica: monte o tópico a partir da região e do `id`, sem repetir a formatação.

### Passo 4: `Sensor:medir` (TODO 4.7)
Conte os agressores a até `self.raio` passos. Dica: a distância é `|dc| + |dl|`.

### Passo 5: o `Broker` (TODO 4.8 a 4.10)
`assinaturas` liga cada tópico a uma lista de funções. Dicas: na primeira assinatura, a lista ainda não existe; `publicar`
devolve quantos receberam, inclusive zero.

### Passo 6: montar a rede (`main.lua`)
Blocos `>>> FASE 4`: um broker, um monitor e um sensor por `S` do mapa. Cada sensor tem o tópico assinado com um **callback**
que entrega a mensagem a `painel.receber`. Dica: só monte os sensores se o nível tiver `iot`.

### Passo 7: medir e publicar (`love.update`)
Acumule `dt` em `estado.relogio_amostra` e publique a cada `AMOSTRAGEM` segundos. Um período fixo é a **taxa de amostragem**:
aqui, 2 Hz. Dicas: a mensagem é texto, como no MQTT; por que o código usa `while`, e não `if`?

### Passo 8: o monitor do paciente (TODO 4.11 e 4.12)
- `painel.receber`: descubra o sensor pelo tópico (`string.match`), converta a mensagem (`tonumber`) e guarde o histórico, com
  limite. Dica: recuse o que estiver fora do padrão.
- `painel.desenhar`: uma linha por sensor. Em `main.lua`, o monitor entra no painel lateral por `extras.monitor`.

## Como testar
- `.\testar.bat 4` deve mostrar **6/6**. As fases 1 a 3 continuam verdes.
- Na fase 4, a aproximação de uma influenza a um sensor eleva a leitura exibida no monitor.

## Critérios de conclusão
- [ ] 6/6 e as fases anteriores verdes
- [ ] painel mostrando os 3 sensores da fase 4
- [ ] perguntas da leitura respondidas
- [ ] `git diff develop` revisado: você sabe explicar cada diferença

## Desafio extra
O monitor já mostra `ALERTA` quando a carga chega a `painel.ALERTA` (3). Conte quantas leituras seguidas cada sensor passou em
alerta e mostre esse número no painel.
