# Fase 10: Classes e std::string (C++) + curingas e alarmes

| | |
|---|---|
| **Local do corpo** | Infecção sistêmica |
| **Defensor** | Todo o sistema imune |
| **Ameaça nova** | Superbactéria: multirresistente, 6 de vida, persegue o defensor e gera bactérias |
| **Branch** | `feature/fase10-cpp-classes` |
| **No fim da fase** | o broker aceita curingas `+` e `#` (decididos em C++); cada sensor tem um alarme com histerese que avisa quando a carga de agressores fica alta |
| **Testes** | `.\testar.bat 10` (4 testes) |

> **Como trabalhar:** candidate-se na [issue #10](../../../../issues/10) e aguarde a aprovação ([guia](../../CONTRIBUTING.md)). Os arquivos já
> existem como **moldes**, com TODOs e dicas. A cada passo, escreva o teste, veja-o falhar, escreva o código e rode
> `.\testar.bat 10`. Com o teste `[ok]`, faça o commit.

## Imunologia
Resposta completa: **anticorpos** (secretados por plasmócitos, da linhagem B), **linfócitos T** e **fagócitos** juntos.
"Superbactéria" é o nome popular de bactérias resistentes a vários antibióticos. Por isso a prevenção, as vacinas e o
uso correto dos antibióticos importam.

**Fonte:** Rosini e colaboradores, 2020, *Frontiers in Immunology*, [doi:10.3389/fimmu.2020.01048](https://doi.org/10.3389/fimmu.2020.01048).

## Conceitos
**C++**
- **Classe:** dados privados (`private:`) + métodos públicos (`public:`). Construtor com *lista de inicialização*: `Classe(double a) : a_(a) {}`.
- **`std::string` e `std::vector`:** texto e lista que cuidam da própria memória. Métodos empregados: `find`, `substr` e `size`.
- **`namespace { ... }` (anônimo):** deixa as funções visíveis só dentro deste arquivo.
- **`new` / `delete`:** criam e destroem um objeto na memória dinâmica. Todo `new` precisa de um `delete`.
- **`extern "C"`:**
  - o C++ "decora" os nomes das funções no binário, e a FFI do Lua não acha nomes decorados;
  - as funções expostas ficam dentro de `extern "C" { ... }`;
  - o objeto C++ atravessa a fronteira como `void *` (um ponteiro "opaco").
- **`static_cast<AlarmeHisterese *>(p)`:** converte o `void *` de volta.

**IoT**
- **Curingas de assinatura:**
  - `+` casa com exatamente um nível;
  - `#` casa com todo o resto, inclusive com o próprio nível de cima (só pode aparecer no fim).

  | Filtro | Tópico | Casa? |
  |---|---|---|
  | `biobomber/+/sensor03/carga` | `biobomber/pulmao/sensor03/carga` | sim |
  | `biobomber/pulmao/#` | `biobomber/pulmao/sensor03/carga` | sim |
  | `biobomber/pulmao/#` | `biobomber/pulmao` | sim (o `#` inclui o nível de cima) |
  | `biobomber/pulmao/#` | `biobomber/sangue/sensor03/carga` | não |
  | `biobomber/+` | `biobomber/pulmao/sensor03` | não (`+` é um nível só) |
  | `biobomber/pulmao` | `biobomber/pulmao/sensor03` | não (o tópico é mais longo) |

- **Histerese:** o alarme **liga** quando o valor é **maior ou igual** ao limite alto e só **desliga** quando é **menor ou
  igual** ao limite baixo. Entre os dois, ele mantém o estado. Assim, o ruído não faz o alarme "piscar".

## Arquivos
| Arquivo | O que fazer |
|---|---|
| `nativo/include/biobomber.h` e `nativo/ponte.lua` | 4 protótipos |
| `nativo/src/fase10_broker.cpp` | escrever funções C++, a classe e a ponte `extern "C"` |
| `nativo/Makefile` | passar a compilar `.cpp` com `g++` |
| Lua do jogo | broker com curingas, alarmes e a superbactéria |

## Leitura: entenda antes de escrever
1. Em `Broker:publicar`, como a lista de assinantes é encontrada hoje? Por que isso não funciona com curingas?
2. Em `jogo/inimigo.lua`, compare `Inimigo.novo` e `self` com o construtor e os métodos de uma classe em C++.
3. Com limites 3 e 1, qual é o estado do alarme em cada leitura da sequência `0, 2, 3, 2, 1, 2`?

## Passo a passo

### Passo 1: protótipos (as funções que o Lua enxerga)
| Protótipo | O que faz |
|---|---|
| `int bb_topico_casa(const char *filtro, const char *topico)` | `1` se o filtro casa com o tópico |
| `void *bb_alarme_novo(double limite_alto, double limite_baixo)` | `new AlarmeHisterese(...)`; devolve o ponteiro |
| `int bb_alarme_atualizar(void *alarme, double valor)` | atualiza e devolve `1` se o alarme está ligado |
| `void bb_alarme_liberar(void *alarme)` | `delete` |

### Passo 2: `src/fase10_broker.cpp`, nesta ordem
1. `#include <string>`, `<vector>` e `"biobomber.h"`.
2. Dentro de um `namespace { }`:
   - `std::vector<std::string> dividir(const std::string &texto)`: quebra o texto nas `/`. Use `find('/', inicio)` e `substr`;
   - `bool topico_casa(const std::string &filtro, const std::string &topico)`: compara nível por nível, seguindo as regras da tabela;
   - `class AlarmeHisterese`:
     - campos privados `alto_`, `baixo_` e `ativo_` (começa `false`);
     - métodos `bool atualizar(double valor)` e `bool ativo() const`.
3. Fora do namespace, num bloco `extern "C" { }`, as 4 funções da tabela. Elas só "traduzem": recebem `const char *` ou `void *` e chamam o C++.
   - Proteja contra `NULL`: filtro ou tópico nulo devolve `0`; alarme nulo devolve `0`.

### Passo 3: Makefile para C++
- Adicione `CXX = g++` e `CXXFLAGS = -std=c++17 -Wall -Wextra -O2 -Iinclude`.
- Os `src/*.cpp` também entram na DLL.
- A **ligação** passa a ser feita com `$(CXX)`, porque ela precisa da biblioteca do C++.
- No Windows, adicione `-static-libstdc++` à ligação.

### Passo 4: compilar e testar
Feche o jogo, rode `make` e depois `.\testar.bat 10`.

### Passo 5: usar no jogo
1. **Broker com curingas:** em `jogo/iot/broker.lua`, troque a comparação exata. Em `publicar`, percorra **todos** os filtros assinados e entregue quando
   `bb_topico_casa(filtro, topico) == 1`. Sem a DLL, mantenha a comparação exata: os testes da fase 4 dependem dela.
2. **Painel:** o painel passa a assinar **um** filtro só, `"biobomber/+/+/carga"`, em vez de um por sensor.
3. **Alarmes:**
   - cada sensor ganha `s.alarme = bb_alarme_novo(3, 1)`: liga com 3 agressores ou mais no alcance e desliga com 1 ou
     menos. O limite alto é o mesmo `painel.ALERTA` da fase 4;
   - a cada leitura, chame `bb_alarme_atualizar`;
   - com o alarme ligado, o monitor do paciente fica vermelho e mostra "Carga de agressores elevada!".
4. **Memória:** ao trocar de nível, chame `bb_alarme_liberar` para cada sensor. Senão, cada nível "vaza" objetos C++.
5. **Superbactéria:**
   - vida 6;
   - persegue o defensor com `Inimigo:perseguir`;
   - a cada 8 s, gera uma bactéria numa célula de piso vizinha;
   - fica vermelha por 0,3 s quando é atingida.

## Como testar
- `.\testar.bat` (todas as fases) deve mostrar **tudo verde**.
- Jogue da fase 1 à 10 sem trocar com PgUp.

## Critérios de conclusão
- [ ] 4/4 e **todas** as fases verdes, `make` sem warnings
- [ ] superbactéria derrotável, alarmes com histerese funcionando
- [ ] `FASE_CONCLUIDA` = `10`, PR do fork para a `develop` com `Closes #10`

Com todas as fases na `develop`, a manutenção do projeto publica a release final, `v1.0`.

## Desafio extra
Troque o `void *` com `new`/`delete` manuais por um `std::vector<std::unique_ptr<AlarmeHisterese>>` guardado dentro do C++, e exponha só um índice inteiro para o Lua.
