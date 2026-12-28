# Fase 7: Ponteiros e structs (C) + gêmeo digital

| | |
|---|---|
| **Local do corpo** | Seios da face |
| **Defensor** | Macrófago |
| **Ameaça nova** | Fungo (*Aspergillus*): espalha biofilme por onde passa; um sensor cercado de biofilme fica offline |
| **Branch** | `feature/fase07-c-structs` |
| **No fim da fase** | cada sensor tem um **gêmeo digital** em C, que decide quando reenviar e detecta sensor offline |
| **Testes** | `.\testar.bat 7` (4 testes) |

> **Como trabalhar:** candidate-se na [issue #7](../../../../issues/7) e aguarde a aprovação ([guia](../../CONTRIBUTING.md)). Os arquivos já
> existem como **moldes**, com TODOs e dicas. A cada passo, escreva o teste, veja-o falhar, escreva o código e rode
> `.\testar.bat 7`. Com o teste `[ok]`, faça o commit.

## Imunologia
O *Aspergillus* chega pelo ar na forma de esporos, os **conídios**. Os macrófagos **fagocitam os conídios** e chamam os
neutrófilos. Se um conídio germina, ele forma filamentos, as **hifas**, que podem invadir o tecido. As hifas são
destruídas principalmente pelos **neutrófilos**. A infecção invasiva ocorre sobretudo em pessoas com a defesa comprometida.

**Fontes:** Brakhage e colaboradores, 2010, *Current Opinion in Microbiology*, [doi:10.1016/j.mib.2010.04.009](https://doi.org/10.1016/j.mib.2010.04.009);
Margalit e Kavanagh, 2015, *FEMS Microbiology Reviews*, [doi:10.1093/femsre/fuv018](https://doi.org/10.1093/femsre/fuv018).

## Conceitos
**C**
- **struct:** agrupa campos. `typedef struct { ... } BbGemeo;` cria o tipo `BbGemeo`.
- **Ponteiro:** `BbGemeo *g` guarda o **endereço** de um gêmeo.
  - `g->valor = 5` altera o original.
  - Sem ponteiro, a função receberia uma **cópia** e a mudança se perderia.
- **`const BbGemeo *g`:** a função só lê, não pode alterar.
- **`fabs`:** valor absoluto de um `double` (vem do `<math.h>`).

**IoT**
- **Gêmeo digital (device shadow):** uma cópia do estado do dispositivo, mantida no servidor. O painel consulta o gêmeo, não o aparelho.
- **Reportar só quando muda (deadband):** economiza rede e bateria.
- **Timeout:** se um aparelho fica sem mandar notícias por muito tempo, o gêmeo o marca como offline.

## Arquivos
| Arquivo | O que fazer |
|---|---|
| `nativo/include/biobomber.h` | adicionar a struct e 5 protótipos |
| `nativo/src/fase07_gemeo.c` | escrever as 5 funções |
| `nativo/ponte.lua` | declarar **a mesma struct** e os protótipos no `ffi.cdef` |
| Lua do jogo | um gêmeo por sensor e o fungo |

## Leitura: entenda antes de escrever
1. Em `jogo/iot/sensor.lua`, quais campos do sensor correspondem aos campos de `BbGemeo`?
2. Em `jogo/inimigo.lua`, o método recebe `self`. Qual parâmetro faz esse papel nas funções `bb_gemeo_...`?
3. Por que `bb_gemeo_precisa_enviar` recebe `const BbGemeo *` e `bb_gemeo_atualizar` não?

## Passo a passo

### Passo 1: a struct no header
Crie o tipo `BbGemeo` com estes campos, **nesta ordem**:

| Campo | Tipo | Significado |
|---|---|---|
| `id` | `int` | número do sensor |
| `valor` | `double` | última leitura recebida |
| `reportado` | `double` | último valor enviado ao painel |
| `atualizado_em` | `double` | instante da última leitura (segundos) |
| `online` | `int` | `1` recebendo leituras, `0` sem notícias |

### Passo 2: protótipos
| Protótipo | O que faz |
|---|---|
| `void bb_gemeo_iniciar(BbGemeo *g, int id)` | guarda o `id` e zera todo o resto (`online = 0`) |
| `void bb_gemeo_atualizar(BbGemeo *g, double leitura, double agora)` | `valor = leitura`, `atualizado_em = agora`, `online = 1` |
| `int bb_gemeo_precisa_enviar(const BbGemeo *g, double limiar)` | `1` se `fabs(valor − reportado) >= limiar` |
| `void bb_gemeo_marcar_enviado(BbGemeo *g)` | `reportado = valor` |
| `int bb_gemeo_verificar_online(BbGemeo *g, double agora, double tempo_limite)` | se `agora − atualizado_em > tempo_limite`, faz `online = 0`; devolve `online` |

### Passo 3: `src/fase07_gemeo.c`
Implemente as 5 funções. Use `->` em todas.

### Passo 4: a struct no `ffi.cdef` (o "dos dois lados" da fase)
1. Em `nativo/ponte.lua`, declare a struct **idêntica**: mesmos tipos, mesma ordem.
2. Se a ordem for diferente, o Lua lê os bytes no lugar errado. Esse erro não aparece como mensagem, só como números absurdos.
3. Depois, crie um gêmeo pelo Lua com `ffi.new("BbGemeo")`. Os campos são lidos e escritos dos dois lados: `g.valor` no Lua e `g->valor` no C.

> O F5 **não** recarrega o `ponte.lua`: um `ffi.cdef` não pode ser declarado duas vezes.
> Feche e abra o jogo depois de mexer nele.

### Passo 5: compilar e testar
Feche o jogo, rode `make` e depois `.\testar.bat 7`.

### Passo 6: usar no jogo
1. **Um gêmeo por sensor:** cada sensor ganha `s.gemeo = ffi.new("BbGemeo")` e chama `bb_gemeo_iniciar` ao ser criado.
2. **A cada leitura:**
   - chame `bb_gemeo_atualizar`;
   - **publique só se** `bb_gemeo_precisa_enviar(g, 1)`, e depois chame `bb_gemeo_marcar_enviado`. O limiar é `1` porque
     a leitura é uma contagem: qualquer agressor a mais ou a menos já é uma mudança;
   - publique sempre a **primeira** leitura. Como `reportado` começa em `0`, um sensor que só mede `0` nunca apareceria
     no painel;
   - mostre no painel quantas mensagens foram economizadas.
3. **Offline:**
   - a cada quadro, chame `bb_gemeo_verificar_online(g, agora, 3)`;
   - se as **4 células vizinhas** do sensor forem biofilme, o sensor para de medir. Em 3 s, o gêmeo o marca offline;
   - o painel mostra `OFFLINE` em cinza.
4. **Fungo:** a cada 3 passos, ele transforma em biofilme a célula de onde saiu, se ela estiver vazia.

## Como testar
- `.\testar.bat 7` deve mostrar **4/4**.
- No jogo (fase 7), deixe o fungo cercar um sensor e veja-o ficar offline. Exploda o biofilme em volta e ele volta.

## Critérios de conclusão
- [ ] 4/4, fases anteriores verdes, `make` sem warnings
- [ ] painel com status online/offline e contagem de mensagens economizadas
- [ ] `FASE_CONCLUIDA` = `7`, PR do fork para a `develop` com `Closes #7`

## Desafio extra
Crie um vetor `BbGemeo gemeos[8]` no Lua (`ffi.new("BbGemeo[8]")`) e uma função em C que recebe o vetor e devolve quantos estão online.
