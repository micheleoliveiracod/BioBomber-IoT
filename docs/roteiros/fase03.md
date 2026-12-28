# Fase 3: Laços e tabelas (Lua)

| | |
|---|---|
| **Local do corpo** | Boca e garganta (mucosa) |
| **Defensor** | Macrófago |
| **Ameaça nova** | Levedura: ao morrer, deixa até 2 brotos |
| **Branch de estudo** | `estudo/fase03` (a fase entrou no projeto por `feature/fase03-lacos-tabelas`) |
| **No fim da fase** | **o jogo funciona de verdade:** mapa, cápsulas de anticorpos, explosão em cruz, inimigos, saída e próxima fase |
| **Testes** | `.\testar.bat 3` (10 testes) |

> **Como trabalhar:** esta fase já está desenvolvida. Refaça-a na branch `estudo/fase03` ([como fazer](00-preparacao.md#estudar-uma-fase-já-concluída))
> e rode `.\testar.bat 3` a cada passo.

## Imunologia
A *Candida* faz parte da microbiota da boca de muitas pessoas sem causar doença. O problema surge quando ela cresce
demais, por exemplo quando a defesa está enfraquecida. Ela se reproduz por **brotamento**.

Na mucosa, o epitélio dá o alarme e a via da **IL-17** ajuda a recrutar **neutrófilos**, que são centrais no controle da
*Candida*. Os **macrófagos** também fagocitam fungos e restos de células. O macrófago como defensor desta fase é uma
escolha do jogo, para apresentar outro fagócito.

**Fonte:** Verma e colaboradores, 2017, *Journal of Fungi*, [doi:10.3390/jof3040060](https://doi.org/10.3390/jof3040060).

## Conceitos
- **Laços:**
  - `for i = 1, 10 do ... end` (contagem);
  - `for i = 10, 1, -1 do` (de trás para frente);
  - `while cond do ... end`.
- **Tabela como lista:** `t[1]`, `#t` (tamanho), `table.insert(t, v)`, `table.remove(t, i)`, `for i, v in ipairs(t)`
- **Tabela como dicionário:** `t["chave"]` ou `t.chave`, e `for k, v in pairs(t)`.
- **Tabela de tabelas** (matriz): `celulas[l][c]`.
- **Strings:** `#linha` é o tamanho e `linha:sub(c, c)` é o caractere da posição c.

## Arquivos desta fase
| Arquivo | Atividade |
|---|---|
| `jogo/mapa.lua` | TODO 3.1 a 3.4 |
| `jogo/bombas.lua` | TODO 3.5 a 3.8 |
| `jogo/inimigos.lua` | TODO 3.9 a 3.14 |
| `main.lua` | blocos `>>> FASE 3` |

## Leitura: entenda antes de escrever
1. Em `mapa.lua`, por que a célula é lida como `m.celulas[l][c]`, com a linha antes da coluna?
2. Em `bombas.atualizar`, o que aconteceria se o laço andasse do começo para o fim e duas cápsulas explodissem juntas?
3. Em `inimigos.lua`, por que `contar_por_tipo` usa `(contagem[e.tipo] or 0) + 1`?

## Passo a passo

### Passo 1: `mapa.carregar` (TODO 3.1)
Dois `for`, um dentro do outro: linhas e caracteres. Cada símbolo vira um tipo de célula. Dica: o início, a saída, os
inimigos e os sensores também são guardados à parte; `mapa.INIMIGOS` traduz a letra em tipo.

### Passo 2: `mapa.tipo`, `mapa.definir` e `mapa.desenhar` (TODO 3.2 a 3.4)
- `tipo` e `definir`: trate primeiro a célula fora do mapa.
- `desenhar`: comece com um quadrado de cor por tipo. Depois leia a versão do projeto, com paleta e formas.

### Passo 3: `bombas.nova` e `bombas.atualizar` (TODO 3.5 e 3.6)
Desconte `dt` de cada cápsula e devolva as que explodiram. Dica: remover um item andando para a frente pula o próximo.

### Passo 4: direções e `bombas.celulas_explosao` (TODO 3.7 e 3.8). **O coração do Bomberman.**
- `DIRECOES`: lista de `{ dc, dl }` na ordem cima, direita, baixo, esquerda. Os testes conferem a ordem.
- `celulas_explosao`: o centro e, em cada direção, um `while` até o alcance. Dicas: a parede para **antes** de entrar na
  lista; o biofilme e o sensor param **depois**; sem somar 1 ao passo, o laço não termina.

### Passo 5: `jogo/inimigos.lua` (TODO 3.9 a 3.14)
- `criar(do_mapa)`: devolve uma lista **nova**. O que aconteceria ao recomeçar a fase se a lista fosse a mesma?
- `contar_por_tipo`: um dicionário. Dica: na primeira vez, a chave vale `nil`.
- `mais_proximo`: guarde o melhor até agora.
- `brotar`: até `MAX_BROTOS` vizinhas livres, longe do defensor.
- `atualizar`: cada inimigo tem uma `espera`; quando ela acaba, ele dá um passo.

### Passo 6: carregar o mapa (`main.lua`)
Blocos `>>> FASE 3 (passo 6)`. Dica: o mapa precisa existir antes do defensor. Por quê?

### Passo 7: a lógica da partida (`love.update`)
Leia os blocos `>>> FASE 3` e escreva-os nesta ordem:
1. invencibilidade do defensor;
2. movimento dos inimigos;
3. cápsulas que explodiram;
4. explosões que somem;
5. dano nos inimigos (`aplicar_chamas`);
6. dano no defensor (`atingir_agente`);
7. vitória ou derrota.

Dica: vencer exige três condições ao mesmo tempo. A troca de fase acontece em `depois_do_fim()`, após o **Enter**.

### Passo 8: soltar a cápsula e explodir
- **Soltar** (`love.keypressed`): só com cápsula disponível e em célula do tipo `"piso"`. Dica: a célula muda de tipo para
  ninguém atravessar a cápsula.
- **Explodir** (`explodir(b)`): registre as células em `estado.explosoes`, destrua o biofilme, revele a saída e acione as
  cápsulas vizinhas. Dica: a tabela `golpe` é a mesma para toda a explosão. O que ela evita?

### Passo 9: desenhar (`love.draw`)
A ordem define quem fica por cima: mapa, cápsulas, explosões, inimigos. Dica: `desenhar_explosao` espera um progresso de 0 a 1.

## Como testar
- `.\testar.bat 3` deve mostrar **10/10**. As fases 1 e 2 continuam passando.
- Validação em execução das fases 1, 2 e 3:
  - quebrar biofilme;
  - eliminar a bactéria com 1 cápsula e a encapsulada com 2;
  - ver a levedura brotar;
  - achar a saída e passar de fase.

## Critérios de conclusão
- [ ] 10/10 e as fases anteriores verdes
- [ ] dá para vencer as fases 1, 2 e 3 jogando
- [ ] perguntas da leitura respondidas
- [ ] `git diff develop` revisado: você sabe explicar cada diferença

## Desafio extra
Escreva power-ups: ao destruir biofilme, 20% de chance de surgir "+1 cápsula" ou "+1 alcance".
