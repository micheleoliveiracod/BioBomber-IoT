# Fase 6: Vetores e laços (C) + filtragem de ruído

| | |
|---|---|
| **Local do corpo** | Tecido (tumor inicial) |
| **Defensor** | Célula NK |
| **Ameaça nova** | Célula neoplásica: disfarçada de célula normal (invisível). Só aparece quando um nanossensor detecta um marcador fora de 3σ |
| **Branch** | `feature/fase06-c-vetores` |
| **No fim da fase** | cada sensor guarda um histórico; uma leitura fora de 3σ revela as células neoplásicas próximas |
| **Testes** | `.\testar.bat 6` (3 testes) |

> **Como trabalhar:** candidate-se na [issue #6](../../../../issues/6) e aguarde a aprovação ([guia](../../CONTRIBUTING.md)). Os arquivos já
> existem como **moldes**, com TODOs e dicas. A cada passo, escreva o teste, veja-o falhar, escreva o código e rode
> `.\testar.bat 6`. Com o teste `[ok]`, faça o commit.

## Imunologia
Quase todas as células do corpo exibem na superfície moléculas de **MHC de classe I**. Duas células de defesa usam esse
sinal de formas opostas:
- **Linfócito T citotóxico (CD8):** reconhece um **antígeno apresentado no MHC I**. Sem MHC I, ele não enxerga o alvo.
- **Célula NK:** ataca células com **pouco ou nenhum MHC I**, o que se chama reconhecimento da "ausência do próprio"
  (*missing self*). Alguns tumores perdem o MHC I e escapam do linfócito T, mas ficam expostos à célula NK.

No jogo, a célula neoplásica fica invisível até um sensor registrar uma leitura fora do padrão. A regra dos 3σ é uma
analogia com a busca por sinais anormais, e não um método de diagnóstico.

**Fonte:** Malmberg e colaboradores, 2017, *Immunogenetics*, [doi:10.1007/s00251-017-1011-9](https://doi.org/10.1007/s00251-017-1011-9).

## Conceitos
**C**
- **Vetor (array):**
  - `double v[20]` são 20 doubles seguidos na memória, com índices de `0` a `19`;
  - ao passar um vetor para uma função, vai **um ponteiro para o primeiro elemento**: `const double *v`. Por isso o tamanho `n` vai junto;
  - `const` promete que a função não altera o vetor.
- **Laço:** `for (int i = 0; i < n; i++)`.
- **Função de outra função:** `bb_fora_3sigma` pode chamar `bb_media` e `bb_desvio_padrao`.

**IoT e estatística**
- Todo sensor real tem **ruído**. O sensor do jogo faz uma contagem exata, então a variação vem dos agressores que
  entram e saem do alcance. A **média** mostra o comportamento típico e o **desvio padrão** (σ) mostra quanto as leituras variam.
- **Regra dos 3σ:** quando as leituras seguem uma distribuição próxima da normal, só cerca de 0,3% delas ficam a mais
  de 3σ da média. Por isso, um valor assim é tratado como anomalia. É a base das cartas de controle (CEP).

## Arquivos
| Arquivo | O que fazer |
|---|---|
| `nativo/include/biobomber.h` | adicionar 3 protótipos |
| `nativo/src/fase06_estatistica.c` | escrever as 3 funções |
| `nativo/ponte.lua` | adicionar os 3 protótipos no `ffi.cdef` |
| Lua do jogo | histórico por sensor e a célula neoplásica |

## Leitura: entenda antes de escrever
1. Em `jogo/iot/painel.lua`, como o histórico é limitado a `MAX_HISTORICO`? Você usará a mesma técnica com 20 leituras.
2. Em Lua, a primeira posição de uma lista é `1`. Em C, é `0`. O que acontece em C se o laço usar `i <= n`?
3. Por que `bb_desvio_padrao` precisa devolver `0.0` quando `n < 2`?

## Passo a passo

### Passo 1: protótipos (no `.h` e no `ffi.cdef`)
| Protótipo | O que faz |
|---|---|
| `double bb_media(const double *v, int n)` | soma ÷ n; se `n <= 0`, devolve `0.0` |
| `double bb_desvio_padrao(const double *v, int n)` | desvio **amostral**: `sqrt( Σ(v[i] − média)² / (n − 1) )`; se `n < 2`, devolve `0.0` |
| `int bb_fora_3sigma(const double *v, int n, double x)` | `1` se `x < média − 3s` ou `x > média + 3s`; se `n < 2`, devolve `0`; se `s == 0`, qualquer `x` diferente da média devolve `1` |

### Passo 2: `src/fase06_estatistica.c`
- Inclua `<math.h>` por causa do `sqrt` e `fabs`.
- Cada função é um laço `for`. O desvio precisa de **duas passadas**: a primeira calcula a média, a segunda soma os quadrados.
- Exemplo para conferir: o desvio de `{2, 4, 4, 4, 5, 5, 7, 9}` é `≈ 2.138`.
- O Makefile da fase 5 já inclui todos os `src/*.c`, desde que use `wildcard`.

### Passo 3: compilar e testar
Feche o jogo, rode `make` e depois `.\testar.bat 6`.

### Passo 4: histórico no Lua
1. Em `jogo/iot/sensor.lua`, cada sensor ganha `self.historico = {}`. Ele guarda as **últimas 20** leituras: insira no fim e remova a primeira quando passar de 20.
2. Para chamar o C, converta a tabela num vetor C:
   `local v = ffi.new("double[?]", #h, h)`. Depois chame `bb_fora_3sigma(v, #h, leitura_nova)`.
3. Só teste depois de ter pelo menos 10 leituras no histórico. Antes disso, a amostra é pequena demais.
4. Compare a leitura nova com o histórico **antes** de inseri-la nele. Senão, a própria anomalia altera a média e o desvio.

### Passo 5: a célula neoplásica
No código, o tipo dela é `cancer` (letra `m` em `mapa.INIMIGOS`).
1. **Invisível:** em `inimigos.desenhar`, só desenhe a célula neoplásica se `e.visivel` for maior que `0`. Desconte `dt` de `e.visivel` a cada quadro.
2. **Cresce devagar:** a cada 15 s, se houver menos de 6 células neoplásicas, uma delas se divide numa célula de piso vizinha (use o mesmo código de "criar inimigo vizinho" da colônia da fase 5).
3. **Revelação:** quando `bb_fora_3sigma` devolver `1` para um sensor, faça `e.visivel = 2` para todas as células neoplásicas a até 3 células desse sensor e pinte o sensor de vermelho por 1 s.

## Como testar
- `.\testar.bat 6` deve mostrar **3/3**.
- No jogo (fase 6), fique parado perto de um sensor: quando uma célula neoplásica está perto, ela "aparece" na tela.

## Critérios de conclusão
- [ ] 3/3, fases anteriores verdes, `make` sem warnings
- [ ] célula neoplásica invisível e revelada pelos sensores
- [ ] `FASE_CONCLUIDA` = `6`, PR do fork para a `develop` com `Closes #6`

## Desafio extra
Escreva `double bb_media_movel(const double *v, int n, int janela)`: a média dos últimos `janela` valores. Mostre no painel a leitura bruta e a filtrada lado a lado.
