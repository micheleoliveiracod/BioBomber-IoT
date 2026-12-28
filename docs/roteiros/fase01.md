# Fase 1: Variáveis e aritmética (Lua)

| | |
|---|---|
| **Local do corpo** | Ferida na pele |
| **Defensor** | Neutrófilo |
| **Ameaça nova** | Bactéria (aparece no jogo na fase 3, quando os inimigos existirem) |
| **Branch de estudo** | `estudo/fase01` (a fase entrou no projeto por `feature/fase01-variaveis`) |
| **No fim da fase** | a janela mostra o defensor, o relógio descendo e os pontos |
| **Testes** | `.\testar.bat 1` (7 testes) |

> **Como trabalhar:** esta fase já está desenvolvida. Refaça-a na branch `estudo/fase01` ([como fazer](00-preparacao.md#estudar-uma-fase-já-concluída))
> e rode `.\testar.bat 1` a cada passo.

## Imunologia
Imunidade inata: os macrófagos residentes já estão no tecido quando a bactéria entra. O **neutrófilo** é uma
das primeiras células **recrutadas** do sangue para o local da infecção, onde **fagocita** (engloba) e destrói bactérias.

**Fonte:** Kolaczkowska e Kubes, 2013, *Nature Reviews Immunology*, [doi:10.1038/nri3399](https://doi.org/10.1038/nri3399).

## Conceitos
- **Variável:** um nome que guarda um valor. Use `local` para que ela só exista no arquivo ou na função onde foi criada.
- **Tipos:** `number` (`40`, `2.5`), `string` (`"Ana"`), `boolean` (`true`/`false`), `nil` (nada) e `table` (`{ 1, 2, 3 }`).
- **Aritmética:**
  - `+ - * /` são as quatro operações.
  - `%` dá o resto da divisão.
  - `math.floor` arredonda para baixo.
  - `..` junta textos.
- **Função:** `function nome(a, b) return a + b end`

## Arquivos desta fase
| Arquivo | Atividade |
|---|---|
| `jogo/config.lua` | TODO 1.1 a 1.3 |
| `jogo/conversoes.lua` | TODO 1.4 a 1.7 |
| `jogo/agente.lua` | TODO 1.8 e 1.9 |
| `main.lua` | blocos `>>> FASE 1` |

## Leitura: entenda antes de escrever
1. Em `conversoes.lua`, por que `celula_para_pixel` subtrai 1 e `pixel_para_celula` soma 1?
2. Em `agente.novo`, quais campos vêm de `config` e quais são escritos direto? O que muda no jogo se você alterar cada um?
3. Em `main.lua`, o que aconteceria com o relógio sem o `math.max(0, ...)`?

## Passo a passo

### Passo 1: `jogo/config.lua` (TODO 1.1 a 1.3)
Troque os valores por `nil`, veja o teste falhar e escreva cada um de novo. Dica: o comentário diz o **tipo** esperado.

### Passo 2: conversões (TODO 1.4 e 1.5)
Uma função é o inverso da outra. Dica: desenhe três células de 40 pixels no papel e marque onde cada uma começa.

### Passo 3: tempo e pontos (TODO 1.6 e 1.7)
- `formatar_tempo`: separe minutos e segundos. Dicas: divisão, resto e `string.format` com dois dígitos.
- `calcular_pontos`: três parcelas somadas. Dica: só os segundos **inteiros** contam.

### Passo 4: o defensor (TODO 1.8 e 1.9)
- `agente.novo` devolve uma tabela com os 7 campos do comentário.
- `agente.desenhar` acha o centro da célula, escolhe a cor e desenha. Dica: a conversão dá o **canto** da célula; o centro
  fica meia célula adiante. O núcleo em lóbulos é característico do neutrófilo.

### Passo 5: carregar e criar (`main.lua`)
Localize os blocos `>>> FASE 1`. Em `carregar_modulos()`, cada arquivo entra na tabela `J`. Em `carregar_nivel(n)`, o
defensor nasce no início do mapa e o relógio recebe o tempo do nível. Dica: siga `estado.mapa.inicio` até `mapa.carregar`.

### Passo 6: o relógio (`love.update`)
`dt` é o tempo, em segundos, desde o último quadro. Desconte-o sem deixar o relógio negativo. Dica: `math.max`.

### Passo 7: desenhar (`love.draw`)
O `main.lua` chama `J.defensores.desenhar`, que escolhe o desenho de cada célula. Descubra em `jogo/defensores.lua` quando ele
chama o seu `agente.desenhar`.

## Como testar
1. `.\testar.bat 1` deve mostrar **7/7**.
2. `.\jogar.bat`: o defensor aparece no canto de cima, à esquerda, e o tempo desce no topo.
3. Mude `COR_AGENTE` e aperte **F5**: a cor muda sem fechar o jogo.

## Critérios de conclusão
- [ ] 7/7 testes passando
- [ ] defensor desenhado e relógio funcionando
- [ ] perguntas da leitura respondidas
- [ ] `git diff develop` revisado: você sabe explicar cada diferença

## Desafio extra
Faça o defensor "piscar": desenhe um círculo menor e mais claro por cima. Use
`love.timer.getTime() % 1 < 0.5` para alternar.
