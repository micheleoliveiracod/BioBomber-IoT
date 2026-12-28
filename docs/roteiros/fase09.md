# Fase 9: Bits e bytes (C) + o protocolo MQTT por dentro

| | |
|---|---|
| **Local do corpo** | Linfonodo (após a vacina) |
| **Defensor** | Linfócito B de memória |
| **Ameaça nova** | Surto viral: um enxame de vírus grande e rápido que se move junto |
| **Branch** | `feature/fase09-c-bits` |
| **No fim da fase** | cada mensagem ganha um cabeçalho MQTT PUBLISH real, montado byte a byte; o painel mostra o pacote em hexadecimal |
| **Testes** | `.\testar.bat 9` (3 testes) |

> **Como trabalhar:** candidate-se na [issue #9](../../../../issues/9) e aguarde a aprovação ([guia](../../CONTRIBUTING.md)). Os arquivos já
> existem como **moldes**, com TODOs e dicas. A cada passo, escreva o teste, veja-o falhar, escreva o código e rode
> `.\testar.bat 9`. Com o teste `[ok]`, faça o commit.

## Imunologia
A **vacina** apresenta ao sistema imune um **antígeno que não causa a doença** e induz a formação de anticorpos e de
**linfócitos de memória**. Quando a infecção real chega, a resposta é mais rápida e mais forte. No jogo, a fase começa com +1 cápsula e +1 de alcance.

**Fonte:** Pollard e Bijker, 2021, *Nature Reviews Immunology*, [doi:10.1038/s41577-020-00479-7](https://doi.org/10.1038/s41577-020-00479-7).

## Conceitos
**C**
- **`uint8_t`:** um byte sem sinal (0 a 255), de `<stdint.h>`. `uint32_t` tem 4 bytes.
- **Operadores de bits:**

  | Operador | Nome | Exemplo de uso |
  |---|---|---|
  | `&` | E | `x & 0x7F` pega os 7 bits baixos |
  | `\|` | OU | `x \| 0x80` liga o bit 7 |
  | `>>` | deslocamento à direita | `x >> 7` é o mesmo que ÷128 |
  | `<<` | deslocamento à esquerda | — |
  | `~` | NÃO (inverte os bits) | — |

- **Hexadecimal:** `0x30` = 48 = `0011 0000`.
- **Big-endian:** em números de 2 bytes, o byte mais significativo vai primeiro.
- **`memcpy(destino, origem, n)`:** copia `n` bytes.

**IoT: o pacote PUBLISH do MQTT**
```
byte 0      0x30               tipo 3 (PUBLISH) nos 4 bits altos, flags 0
bytes 1..4  comprimento restante  (tamanho variável, ver abaixo)
2 bytes     tamanho do tópico  (big-endian)
N bytes     o tópico
...         o payload (não faz parte desta fase)
```
**Comprimento variável:** cada byte carrega 7 bits do número. O bit 7 (`0x80`) avisa
"tem mais um byte depois".

| Número | Bytes |
|---|---|
| 0 | `00` |
| 127 | `7F` |
| 128 | `80 01` |
| 321 | `C1 02` |
| 16383 | `FF 7F` |
| 2097152 | `80 80 80 01` |

## Arquivos
| Arquivo | O que fazer |
|---|---|
| `nativo/include/biobomber.h` e `nativo/ponte.lua` | 3 protótipos |
| `nativo/src/fase09_pacote.c` | escrever as 3 funções |
| Lua do jogo | mostrar os pacotes e o enxame |

## Leitura: entenda antes de escrever
1. Em `Sensor:topico()`, quantos caracteres tem o tópico do sensor 1 do linfonodo? Quanto é isso em hexadecimal?
2. Faça no papel a codificação de `321`: por que o resultado é `C1 02`, e não `02 C1`?
3. O tamanho do tópico usa 2 bytes em big-endian. Quais são os 2 bytes de um tópico de 34 caracteres?

## Passo a passo

### Passo 1: protótipos
| Protótipo | O que faz |
|---|---|
| `int bb_mqtt_codificar_comprimento(uint32_t comprimento, uint8_t *saida)` | escreve de 1 a 4 bytes em `saida` e devolve quantos usou; acima de `268435455`, devolve `-1` |
| `int bb_mqtt_decodificar_comprimento(const uint8_t *buf, int n, uint32_t *saida)` | lê até 4 bytes, escreve o número em `*saida` e devolve quantos bytes consumiu; se o buffer acabar ou passar de 4 bytes sem terminar, devolve `-1` |
| `int bb_mqtt_cabecalho_publish(uint8_t *buf, int capacidade, const char *topico, int tam_payload)` | monta `0x30` + comprimento restante + tamanho do tópico + tópico; devolve o total de bytes, ou `-1` se não couber |

### Passo 2: `src/fase09_pacote.c`
1. **Codificar:** um laço `do { ... } while (comprimento > 0);`. Em cada volta:
   - separe os 7 bits baixos;
   - desloque o número para descartá-los;
   - se ainda sobrou número, ligue o bit 7 do byte.
2. **Decodificar:**
   - some os 7 bits de cada byte, com o peso certo. Dica: cada byte vale 128 vezes o anterior;
   - pare quando o byte não tiver o bit 7 ligado.
3. **Cabeçalho:**
   - comprimento restante = `2 + strlen(topico) + tam_payload`;
   - o tamanho do tópico ocupa 2 bytes, em big-endian. Dica: um deslocamento separa o byte alto;
   - **verifique a capacidade antes de cada escrita**.
4. Para conferir: o tópico `"a/b"` com payload de 5 bytes resulta em `30 0A 00 03 61 2F 62`.

### Passo 3: compilar e testar
Feche o jogo, rode `make` e depois `.\testar.bat 9`.

### Passo 4: usar no jogo
1. **Pacotes:** a cada publicação, monte o cabeçalho com `ffi.new("uint8_t[64]")`.
2. **Painel:** mostre os bytes em hexadecimal, com `string.format("%02X", buf[i])`.
3. **Tamanho:** mostre `cabeçalho + JSON` em bytes. Compare com o total de bytes da fase 8: quanto o cabeçalho pesa de verdade?
4. **Vacina:** em `carregar_nivel`, se `n == 9`, comece com `estado.agente.bombas = 2` e `estado.agente.alcance = 3` (a memória imunológica).
5. **Enxame de vírus:**
   - guarde uma direção comum em `estado.direcao_enxame`;
   - sorteie uma nova a cada 2 s;
   - todo vírus tenta andar nessa direção e, se estiver bloqueado, faz um passo aleatório.

## Como testar
- `.\testar.bat 9` deve mostrar **3/3**.
- No jogo (fase 9), o painel mostra pacotes como `30 42 00 22 62 69 6F ...`. Para ler esse exemplo:
  - `30`: tipo PUBLISH;
  - `42` = 66 bytes restantes: 2 (tamanho do tópico) + 34 (tópico) + 30 (JSON);
  - `00 22` = 34, o tamanho de `biobomber/linfonodo/sensor01/carga`;
  - `62 69 6F`: as letras `bio`, o começo do tópico;
  - o JSON do exemplo é `{"id":1,"valor":3.00,"t":48.5}`.

## Critérios de conclusão
- [ ] 3/3, fases anteriores verdes, `make` sem warnings
- [ ] painel com pacote em hexadecimal e tamanho em bytes
- [ ] `FASE_CONCLUIDA` = `9`, PR do fork para a `develop` com `Closes #9`

## Desafio extra
Monte um PUBLISH com **QoS 1**:
- as flags passam a ser `0x32`;
- entra um *packet identifier* de 2 bytes depois do tópico;
- explique no PR o que muda na entrega da mensagem.
