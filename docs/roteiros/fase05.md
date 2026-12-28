# Fase 5: Tipos, operadores e funções (C) + leitura de sensor (ADC)

| | |
|---|---|
| **Local do corpo** | Corrente sanguínea (bacteremia) |
| **Defensor** | Neutrófilo |
| **Ameaça nova** | Colônia bacteriana: multiplica-se com o tempo (crescimento exponencial calculado em C) |
| **Branch** | `feature/fase05-c-funcoes` |
| **No fim da fase** | existe a `biobomber.dll`, o Lua chama o C, os sensores passam a falar em "leitura de ADC" e as colônias crescem |
| **Testes** | `.\testar.bat 5` (5 testes) |
| **Pré-requisito** | MSYS2 instalado (`docs/roteiros/00-preparacao.md`, item 5) |

> **Como trabalhar:** candidate-se na [issue #5](../../../../issues/5) e aguarde a aprovação ([guia](../../CONTRIBUTING.md)). Os arquivos já
> existem como **moldes**, com TODOs e dicas. A cada passo, escreva o teste, veja-o falhar, escreva o código e rode
> `.\testar.bat 5`. Com o teste `[ok]`, faça o commit.

## Imunologia
A presença de bactérias no sangue chama-se **bacteremia**. A **sepse** é outra coisa: é uma disfunção de órgãos, com
risco à vida, causada por uma **resposta desregulada do organismo à infecção**. Uma infecção que não é controlada pode
levar à sepse.

No jogo, a colônia simula apenas a multiplicação das bactérias. Em condições favoráveis, uma população bacteriana
cresce de forma exponencial, por isso agir cedo faz diferença.

**Fonte:** Singer e colaboradores, 2016, *JAMA* (Sepsis-3), [doi:10.1001/jama.2016.0287](https://doi.org/10.1001/jama.2016.0287).

## Conceitos
**C**
- **Tipos:** `int` (inteiro), `double` (real) e `char`.
- **Divisão inteira:** `5 / 2` dá `2`, mas `5 / 2.0` dá `2.5`. **Este é o erro clássico da fase.**
- **Funções:** cada uma tem um *protótipo* (a declaração no `.h`) e uma *definição* (o corpo, no `.c`).
- **Headers:** o `.h` lista o que existe; o `.c` implementa. O `#include` copia o `.h` para dentro do `.c`.
- **Constantes:** `#define ADC_MAXIMO 4095`
- **Biblioteca matemática:** `#include <math.h>`. Funções empregadas: `pow` (potência) e `lround` (arredondamento para o inteiro mais próximo).
- **Biblioteca compartilhada (DLL):** um arquivo com funções compiladas que outro programa carrega. No caso, o LÖVE.

**IoT**
- **ADC (conversor analógico-digital):** transforma a tensão de um sensor num número inteiro.
- **Resolução:** com 12 bits, a leitura vai de `0` a `4095`.
- **Conversão:** o firmware converte a leitura para a unidade física usando a faixa do sensor (mínimo e máximo).

## Arquivos (moldes)
```
nativo/
  include/biobomber.h     declarações (protótipos)
  src/versao.c            bb_versao()
  src/fase05_sensor.c     as 4 funções desta fase
  Makefile                receita de compilação
  ponte.lua               o lado Lua da ponte (FFI)
```

## Leitura: entenda antes de escrever
1. Em `jogo/iot/sensor.lua`, o que `Sensor:medir` conta? Qual é o menor valor possível?
2. Em `main.lua`, no bloco `>>> FASE 4 (passo 7)`, em que formato a leitura é publicada?
3. Em C, quanto vale `1365 * 15 / 4095`? E `1365 / 4095 * 15`? Por que o resultado muda com `4095.0`?

## Passo a passo

### Passo 1: `nativo/include/biobomber.h`
O header precisa ter:
1. **Include guard:** `#ifndef BIOBOMBER_H` / `#define BIOBOMBER_H` / `#endif`. Ele evita que o arquivo seja incluído duas vezes.
2. `#include <stdint.h>` e `#include <stddef.h>`. Eles serão usados nas fases 8 e 9.
3. Uma macro `BB_API`:
   - no Windows (`#ifdef _WIN32`), ela vale `__declspec(dllexport)`;
   - nos outros sistemas, vale `__attribute__((visibility("default")))`;
   - ela marca as funções que a DLL deve **exportar**.
4. Um bloco `#ifdef __cplusplus` / `extern "C" {` ... `}` em volta das declarações. Por enquanto ele não faz diferença. Na fase 10 ele permite que o C++ use o mesmo header.
5. Os protótipos, todos começando com `BB_API`:

| Protótipo | O que faz |
|---|---|
| `int bb_versao(void)` | devolve `1` (prova que a ponte funciona) |
| `int bb_adc_valido(int leitura)` | `1` se `0 <= leitura <= 4095`, senão `0` |
| `double bb_adc_para_valor(int leitura, double minimo, double maximo)` | `minimo + leitura * (maximo - minimo) / 4095.0`; leitura inválida devolve `-1.0` |
| `int bb_valor_para_adc(double valor, double minimo, double maximo)` | o inverso, arredondado com `lround`; abaixo do mínimo vira `0`, acima do máximo vira `4095` |
| `double bb_colonia_tamanho(double inicial, double tempo_duplicacao, double t)` | `inicial * 2^(t / tempo_duplicacao)`; se `tempo_duplicacao <= 0`, devolve `inicial` |

### Passo 2: os arquivos `.c`
- `src/versao.c`: inclua `"biobomber.h"` e escreva `bb_versao`.
- `src/fase05_sensor.c`:
  - inclua `<math.h>` e `"biobomber.h"`;
  - defina `ADC_MAXIMO` com `#define`;
  - escreva as 4 funções da tabela;
  - reaproveite `bb_adc_valido` dentro de `bb_adc_para_valor`.

### Passo 3: `nativo/Makefile`
Primeiro, compile **na mão** para entender o processo. No terminal MSYS2 UCRT64, dentro de `nativo/`:
```bash
gcc -std=c11 -Wall -Wextra -O2 -Iinclude -shared -o biobomber.dll src/*.c -lm
```
Depois transforme isso num Makefile com:
- variáveis `CC`, `CFLAGS` (`-std=c11 -Wall -Wextra -O2 -Iinclude`) e `ALVO`;
- `ALVO` vale `biobomber.dll` quando `$(OS)` é `Windows_NT`, e `biobomber.so` nos outros sistemas;
  - no Linux, adicione `-fPIC` ao `CFLAGS`;
  - é assim que o GitHub Actions compila;
- uma regra que gera o `ALVO` a partir de todos os `src/*.c` (use `$(wildcard src/*.c)`);
- no Windows, os flags `-static-libgcc -static` na ligação, para a DLL não depender de outras DLLs do MSYS2;
- um alvo `limpar` que apaga o que foi gerado;
- a regra: **`make` dentro de `nativo/` precisa gerar `nativo/biobomber.dll`**. O jogo e o CI procuram esse nome.

> As linhas de comando de uma regra do Makefile começam com **TAB**, não com espaços.

### Passo 4: `nativo/ponte.lua` (o lado Lua)
Este arquivo usa a **FFI do LuaJIT** e precisa:
1. Fazer `local ffi = require("ffi")`.
2. Chamar `ffi.cdef[[ ... ]]` com **os mesmos protótipos** do header, **sem** o `BB_API`.
   - Uma declaração errada aqui = travamento.
   - Copie exatamente.
3. Descobrir o caminho da DLL:
   - pasta do jogo: `love.filesystem.getSource()` quando `love` existir, senão `"./"`;
   - nome: `nativo/biobomber.dll` quando `ffi.os == "Windows"`, senão `nativo/biobomber.so`.
4. Carregar com `pcall(ffi.load, caminho)` e devolver uma tabela com:
   - `ponte.lib`: a biblioteca carregada, ou `nil`;
   - `ponte.ffi`: o próprio `ffi`;
   - `ponte.erro`: uma mensagem quando não carregou;
   - `ponte.disponivel()`: devolve `true` se `lib` existe.

> Os testes usam exatamente esses quatro campos.

### Passo 5: compilar e testar
1. **Feche o jogo.** O Windows trava a DLL em uso.
2. No MSYS2: `make`.
3. No PowerShell: `.\testar.bat 5`.

### Passo 6: usar no jogo (Lua)
1. **Sensores falam em ADC:**
   - em `main.lua`, carregue `J.ponte = require("nativo.ponte")`;
   - o sensor mede uma **contagem** de agressores. A faixa escolhida é de `0` a `15`: acima disso, a leitura satura
     em `4095`;
   - na publicação, publique a leitura bruta: `J.ponte.lib.bb_valor_para_adc(valor, 0, 15)`;
   - na função que `main.lua` passa para `broker:assinar`, converta de volta com
     `J.ponte.lib.bb_adc_para_valor(leitura, 0, 15)` e só depois chame `J.painel.receber` com o valor convertido, em texto.
     Assim `painel.receber` não muda e os testes da fase 4 continuam verdes;
   - mostre as duas coisas no painel: `ADC 1365 → 5.0`.
2. **Colônia:**
   - guarde `inicial` (quantas colônias a fase começou) e `decorrido` (o tempo, em segundos);
   - a cada segundo, calcule `math.floor(J.ponte.lib.bb_colonia_tamanho(inicial, 20, decorrido))`;
   - enquanto houver menos colônias vivas que esse número (limite de 12), crie uma nova numa célula de piso vizinha a
     uma colônia existente. Use `inimigos.brotar` como modelo: ele já procura uma vizinha livre e longe do defensor;
   - quando uma colônia for eliminada, recomece a conta: `inicial` passa a ser o número de vivas e `decorrido` volta
     a `0`. Sem isso, a conta reporia na hora as colônias que o defensor acabou de eliminar.
3. Se `J.ponte.disponivel()` for falso, mostre `J.ponte.erro` no painel e siga sem C: publique a contagem direto,
   como na fase 4.

## Como testar
- `.\testar.bat 5` deve mostrar **5/5**. As fases 1 a 4 continuam verdes.
- No GitHub, a aba *Actions* passa a compilar a DLL. Baixe o artifact `biobomber-dll` para comparar com a sua.

## Critérios de conclusão
- [ ] `make` compila **sem warnings**
- [ ] 5/5 e as fases anteriores verdes
- [ ] painel mostrando leitura ADC e valor convertido
- [ ] `FASE_CONCLUIDA` = `5`, PR do fork para a `develop` com `Closes #5`

## Desafio extra
Simule um ADC de 10 bits (0 a 1023): troque o `#define` e veja quantos testes quebram. Por isso não se espalha "4095" pelo código.
