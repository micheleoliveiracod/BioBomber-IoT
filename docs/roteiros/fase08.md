# Fase 8: Strings e buffers (C) + mensagens JSON

| | |
|---|---|
| **Local do corpo** | Músculo (ferimento profundo) |
| **Defensor** | Linfócito B |
| **Ameaça nova** | Toxina: parada, invisível e fere ao contato |
| **Branch** | `feature/fase08-c-strings` |
| **No fim da fase** | os sensores publicam JSON montado em C; o painel lê o JSON em C e mostra a última mensagem |
| **Testes** | `.\testar.bat 8` (3 testes) |

> **Como trabalhar:** candidate-se na [issue #8](../../../../issues/8) e aguarde a aprovação ([guia](../../CONTRIBUTING.md)). Os arquivos já
> existem como **moldes**, com TODOs e dicas. A cada passo, escreva o teste, veja-o falhar, escreva o código e rode
> `.\testar.bat 8`. Com o teste `[ok]`, faça o commit.

## Imunologia
Algumas bactérias liberam **toxinas** (ex.: tétano). Os **anticorpos
neutralizantes** se ligam à toxina e impedem que ela se ligue às células. Quem secreta os anticorpos são os
**plasmócitos** (e os plasmablastos), que se originam dos **linfócitos B** ativados. No jogo, o linfócito B representa
essa linhagem.

**Fontes:** Nutt e colaboradores, 2015, *Nature Reviews Immunology*, [doi:10.1038/nri3795](https://doi.org/10.1038/nri3795);
Wang e colaboradores, 2021, *Cell Reports*, [doi:10.1016/j.celrep.2021.109070](https://doi.org/10.1016/j.celrep.2021.109070).

## Conceitos
**C**
- **String em C:** um vetor de `char` terminado em `'\0'`. `"abc"` ocupa 4 bytes.
- **Buffer:** um espaço de tamanho fixo. Quem escreve nele **precisa respeitar a capacidade**. Escrever além é *buffer overflow*, a falha de segurança mais famosa do C.
- **`snprintf(buf, cap, formato, ...)`:**
  - nunca escreve além de `cap`;
  - devolve quantos caracteres *queria* escrever. Se esse número for `>= cap`, não coube.
- **`strstr(texto, trecho)`:** acha um trecho dentro do texto (devolve `NULL` se não achar).
- **`strtod(p, &fim)`:** converte texto em `double`. Se `fim == p`, não havia número.
- **Ponteiro de saída:** `double *saida` serve para a função "devolver" um segundo resultado.

**IoT**
- **Payload:** o conteúdo da mensagem. JSON é legível e universal, mas gasta bytes (compare com a fase 9).
- **Formato do BioBomber:** `{"id":3,"valor":3.00,"t":12.0}`, com 2 casas no valor e 1 no tempo.

## Arquivos
| Arquivo | O que fazer |
|---|---|
| `nativo/include/biobomber.h` e `nativo/ponte.lua` | 2 protótipos |
| `nativo/src/fase08_json.c` | escrever as 2 funções |
| Lua do jogo | publicar e ler JSON, toxina |

## Leitura: entenda antes de escrever
1. Em `painel.receber`, o que acontece com uma mensagem que não é número? O que muda quando ela for um JSON?
2. Quantos bytes ocupa `{"id":3,"valor":3.00,"t":12.0}` num buffer em C, contando o `'\0'`?
3. O que `snprintf` devolve quando o texto não cabe? Como a função percebe isso?

## Passo a passo

### Passo 1: protótipos
| Protótipo | O que faz |
|---|---|
| `int bb_json_montar(char *buf, int capacidade, int id, double valor, double t)` | escreve o JSON em `buf`; devolve o comprimento, ou `-1` se não couber ou se `buf == NULL` / `capacidade <= 0` |
| `int bb_json_ler_valor(const char *json, double *saida)` | acha `"valor":`, converte o número e escreve em `*saida`; devolve `1`. Se não achar ou não houver número, devolve `0` **sem mexer em `*saida`** |

### Passo 2: `src/fase08_json.c`
1. Inclua `<stdio.h>` (snprintf), `<stdlib.h>` (strtod) e `<string.h>` (strstr, strlen).
2. **Montar:** no formato do `snprintf`, as aspas do JSON precisam de `\"`. Use `%d`, `%.2f` e `%.1f`.
3. **Ler:**
   - procure `"\"valor\":"`;
   - avance o ponteiro pelo tamanho desse trecho (use `strlen`);
   - chame `strtod`.

### Passo 3: compilar e testar
Feche o jogo, rode `make` e depois `.\testar.bat 8`.

### Passo 4: usar no jogo
1. **Publicar:**
   - crie um buffer pelo Lua: `local buf = ffi.new("char[64]")`;
   - chame `bb_json_montar(buf, 64, id, valor, tempo)`;
   - publique `ffi.string(buf)`. O JSON leva o valor já convertido e substitui a leitura ADC da fase 5 como payload.
2. **Receber:** na função que `main.lua` passa para `broker:assinar`, use `bb_json_ler_valor` (com `ffi.new("double[1]")`
   como saída) para extrair o número e entregue-o a `J.painel.receber`, em texto. Guarde também o JSON bruto. Assim os
   testes da fase 4 continuam verdes.
3. **Painel:** mostre a última mensagem JSON completa e o total de bytes enviados.
4. **Toxina:**
   - não anda (pule-a em `inimigos.atualizar`) e é invisível (não a desenhe em `inimigos.desenhar`);
   - se o defensor entrar na célula dela, chame `dano.agente_atingido`;
   - morre com explosão normalmente;
   - os sensores medem a toxina como qualquer inimigo: use o painel para "triangular" onde ela está.

## Como testar
- `.\testar.bat 8` deve mostrar **3/3**.
- No jogo (fase 8), o painel mostra textos como `{"id":2,"valor":3.00,"t":48.5}`.

## Critérios de conclusão
- [ ] 3/3, fases anteriores verdes, `make` sem warnings
- [ ] mensagens JSON circulando e o total de bytes no painel
- [ ] `FASE_CONCLUIDA` = `8`, PR do fork para a `develop` com `Closes #8`

## Desafio extra
Escreva `bb_json_ler_int(const char *json, const char *campo, int *saida)`, que lê qualquer campo inteiro (ex.: `"id"`), montando a chave com `snprintf`.
