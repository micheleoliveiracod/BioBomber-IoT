# Fase 2: Condições: if / elseif (Lua)

| | |
|---|---|
| **Local do corpo** | Corrente sanguínea |
| **Defensor** | Neutrófilo |
| **Ameaça nova** | Bactéria encapsulada: precisa de duas explosões (a regra de dano é escrita aqui) |
| **Branch de estudo** | `estudo/fase02` (a fase entrou no projeto por `feature/fase02-condicoes`) |
| **No fim da fase** | o defensor anda com as setas/WASD e para nas paredes de tecido |
| **Testes** | `.\testar.bat 2` (6 testes) |

> **Como trabalhar:** esta fase já está desenvolvida. Refaça-a na branch `estudo/fase02` ([como fazer](00-preparacao.md#estudar-uma-fase-já-concluída))
> e rode `.\testar.bat 2` a cada passo.

## Imunologia
Algumas bactérias têm uma cápsula de polissacarídeos (açúcares) que dificulta a fagocitose. Anticorpos específicos e
proteínas do **complemento** se ligam à cápsula e a marcam (**opsonização**). Assim, o fagócito consegue englobar e
destruir a bactéria. No jogo, isso vira duas explosões: a primeira marca, a segunda destrói.

**Fonte:** Lindberg, 1999, *Vaccine*, [doi:10.1016/s0264-410x(99)00232-7](https://doi.org/10.1016/s0264-410x%2899%2900232-7).

## Conceitos
- **Condições:** `if cond then ... elseif outra then ... else ... end`
- **Comparações:** `==`, `~=` (diferente), `<`, `<=`, `>`, `>=`.
- **Lógica:**
  - `and` (e);
  - `or` (ou);
  - `not` (não). Atenção: em Lua, só `false` e `nil` contam como falso.
- **Vários retornos:** `return 0, -1` e `local dc, dl = f()`

## Arquivos desta fase
| Arquivo | Atividade |
|---|---|
| `jogo/colisao.lua` | TODO 2.3 e 2.4 |
| `jogo/dano.lua` | TODO 2.5 e 2.6 |
| `jogo/agente.lua` | TODO 2.1 e 2.2 |
| `main.lua` | blocos `>>> FASE 2` |

## Leitura: entenda antes de escrever
1. Em `dano.agente_atingido`, o que mudaria no jogo se o teste do escudo viesse antes do teste de `invencivel`?
2. Em `agente.mover`, por que o destino é calculado em `nc, nl` antes de mudar `a.c` e `a.l`?
3. `colisao.pode_andar(nil)` devolve `false`. Em que situação do jogo isso protege o defensor?

## Passo a passo

### Passo 1: `jogo/colisao.lua` (TODO 2.3 e 2.4)
- `pode_andar`: só dois tipos de célula liberam a passagem. Dica: `or`.
- `dentro`: quatro limites numa única expressão. Dica: `and`.

### Passo 2: `jogo/dano.lua` (TODO 2.5 e 2.6)
- `explosao_em_inimigo`: três grupos, três ramos. Dica: a vida nunca fica negativa.
- `agente_atingido`: a **ordem dos `if`** é a regra do jogo. Siga a do comentário.

### Passo 3: `agente.direcao` (TODO 2.1)
Uma cadeia de `if`/`elseif` que devolve **dois** valores. Dica: cada direção aceita duas teclas.

### Passo 4: `agente.mover` (TODO 2.2)
Calcule o destino, pergunte ao mapa o que há lá e só então mude a posição. Dica: a função precisa dizer se andou ou não.

### Passo 5: carregar os módulos (`main.lua`)
Bloco `>>> FASE 2` de `carregar_modulos()`: o mesmo padrão da fase 1.

### Passo 6: mover com o teclado (`main.lua`)
Bloco `>>> FASE 2` de `love.keypressed`: transforme a tecla em direção e mova. Dica: o que `direcao` devolve para uma tecla
qualquer? Nesse caso, não há o que mover.

## Como testar
- `.\testar.bat 2` deve mostrar **6/6**.
- `.\testar.bat 1` continua **7/7**.
- No jogo, ande pelas bordas: o defensor não pode sair da área.

## Critérios de conclusão
- [ ] 6/6 testes da fase 2 e 7/7 da fase 1
- [ ] perguntas da leitura respondidas
- [ ] `git diff develop` revisado: você sabe explicar cada diferença

## Desafio extra
Em `love.update`, localize a linha que diminui `a.invencivel`. Apague-a, veja o que muda no jogo e escreva-a de novo:
o valor deve diminuir com o `dt`, sem ficar negativo.
