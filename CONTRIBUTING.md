# Como contribuir com o BioBomber-IoT

Agradecemos o seu interesse em contribuir com o BioBomber-IoT.

O projeto nasceu como estudo pessoal e está aberto à participação de outras pessoas. É um jogo construído em 10 fases que relaciona programação em Lua, C e C++, sistemas IoT e o sistema imunológico humano. Destina-se a jovens no ensino médio ou na faculdade que estão aprendendo programação e imunologia, e a adultos que atuam no mercado de trabalho e precisam aplicar essas tecnologias na indústria, na saúde ou em qualquer outra área. Você pode colaborar assumindo issues abertas ou relatando bugs.

Pessoas com qualquer nível de experiência são bem-vindas. Se esta for a sua primeira contribuição em código aberto, este guia apresenta o caminho completo.

## Premissas do projeto

Pedimos a gentileza de considerar estas premissas antes de se candidatar a uma issue. Elas são permanentes:

- **O código existe para ser lido.** Esta é a premissa mais importante. Prefira a solução clara à mais curta, use nomes que expliquem a intenção e comente o que o trecho faz e por que foi feito assim.
- **Construção explicada.** Cada mudança deve permitir que o leitor entenda como o jogo foi construído. Explique no PR as decisões tomadas e respeite a ordem de conteúdos das fases.
- **Aplicação profissional.** Prefira técnicas e práticas usadas em projetos reais, que o leitor possa levar para os estudos e para o trabalho.
- **Conteúdos relacionados.** Sempre que possível, a mecânica do jogo, o conceito de programação ou de IoT e o conceito de imunologia devem se explicar mutuamente.
- **Rigor técnico.** Os conceitos devem estar corretos. Simplificações são aceitas quando não distorcem o conteúdo.
- **Público jovem e adulto.** O jogo se destina a estudantes do ensino médio e da faculdade e a profissionais de qualquer área. Textos, visual, mecânicas e dificuldade devem ser adequados a esse público.

Quer só conversar sobre o projeto? Participe da [discussão aberta](https://github.com/micheleoliveiracod/BioBomber-IoT/discussions/36). As issues são para contribuir ou relatar um bug.

Em caso de dúvida sobre uma issue, pergunte nela mesma. Teremos prazer em conversar antes que você invista tempo na implementação.

## Convenções

A convenção completa (branches, commits, PRs, Kanban e CI) está em [docs/gitflow.md](docs/gitflow.md). Este guia resume o que quem contribui de fora precisa seguir.

## Resumo

Toda contribuição começa em uma **issue**, sem exceção:

1. Escolha uma **issue** aberta. Se encontrou um bug, abra uma issue para relatá-lo.
2. **Candidate-se** a assumi-la, com um comentário na issue.
3. **Aguarde a aprovação** na própria issue.
4. Após a aprovação, faça um **fork** do repositório.
5. Crie a branch a partir da `develop`, seguindo o **Gitflow**, e desenvolva o código.
6. Faça **commits semânticos**, um por passo, cada um com o teste passando.
7. Abra um **Pull Request padronizado** para a `develop` do repositório original.

O código entra **somente por fork e Pull Request**. Ninguém faz push direto em `main` ou `develop`.

## 1. Comece por uma issue

O escopo do projeto é definido nas issues. Por isso, o trabalho só começa depois que a sua candidatura for aprovada.

- **Features:** escolha uma issue já aberta e candidate-se a assumi-la. Features sem issue correspondente não fazem parte do escopo.
- **Bugs:** abra uma issue com o template de bug. Se quiser fazer a correção, informe isso na issue e aguarde a aprovação.
- **Testes:** seguem a mesma regra e também começam em uma issue.

**Como se candidatar:** comente na issue que deseja assumi-la e descreva brevemente como pretende resolvê-la.

**Aguarde a aprovação antes de fazer o fork e programar.** Esse cuidado evita trabalho duplicado e respeita o seu tempo. Pull Requests sem uma issue aprovada poderão ser encerrados, com a orientação de retomar o processo pela issue.

### Moldes, não soluções

O projeto fornece os arquivos de todas as fases com comentários, dicas e instruções para desenvolver, ler e interpretar o código. **O desenvolvimento é de quem assume a issue.** Escreva o código no lugar dos TODOs, com base no roteiro de desenvolvimento da fase, em `docs/roteiros/`.

### O que você pode alterar

| Onde | O que |
|---|---|
| `jogo/`, `niveis/`, `testes/` | lógica do jogo, dados das fases e testes |
| `nativo/` | biblioteca em C e C++ (fases 5 a 10) |
| `main.lua` | integração das fases ao jogo |
| `FASE_CONCLUIDA` | número da última fase concluída, atualizado ao terminar uma fase |
| `CONTRIBUTORS.md` | somente a sua própria linha e o link do seu PR |

O restante, inclusive `docs/`, os roteiros, o `README.md` e `.github/`, é alterado somente pela manutenção do projeto. Encontrou um erro nesses arquivos? Abra uma issue com o template de documentação.

## 2. Fork e clone

Com a candidatura aprovada:

1. No GitHub, clique em **Fork**.
2. Clone o **seu** fork:

   ```bash
   git clone https://github.com/SEU-USUARIO/BioBomber-IoT.git
   cd BioBomber-IoT
   ```

3. Cadastre o repositório original como `upstream`:

   ```bash
   git remote add upstream https://github.com/micheleoliveiracod/BioBomber-IoT.git
   git fetch upstream
   ```

4. Antes de cada trabalho novo, atualize a sua `develop`:

   ```bash
   git switch develop
   git pull upstream develop
   git push origin develop
   ```

## 3. Branch (Gitflow)

Toda branch de contribuição nasce da `develop` e volta para a `develop`:

| Branch | Quando usar | Exemplo |
|---|---|---|
| `feature/faseNN-<nome>` | desenvolvimento de uma fase | `feature/fase05-c-funcoes` |
| `bugfix/<nome>` | correção de bug | `bugfix/explosao-na-borda` |
| `test/<nome>` | novo teste ou revisão de teste | `test/colisao-com-parede` |
| `refactor/<nome>` | refatoração | `refactor/simplifica-mapa` |

As branches `docs/*`, `chore/*`, `release/*` e `hotfix/*` são reservadas à manutenção do projeto.

```bash
git switch -c bugfix/explosao-na-borda develop
```

Uma branch resolve **uma** issue. Duas issues viram dois PRs.

## 4. Commits semânticos

Os commits seguem o [Conventional Commits](https://www.conventionalcommits.org/pt-br/):

```
<tipo>(<escopo>): <descrição curta, no imperativo, minúscula>
```

- **Tipos:** `feat`, `fix`, `test`, `chore`, `refactor`, `ci`, `build`.
- **Escopo:** a fase (`fase01` a `fase10`) ou o módulo (`mapa`, `broker`, `nativo`, `testes`...).
- **Exemplos:**
  - `feat(fase05): implementa bb_adc_para_valor`
  - `fix(fase03): corrige a explosão em cruz na borda do mapa`
  - `test(fase06): adiciona caso de vetor com desvio zero`
- **Um commit por passo**, feito só depois de o teste daquele passo passar. Evite um commit único com a fase inteira.

## 5. Testes

Rode os testes antes de cada commit e antes de abrir o PR:

```powershell
.\testar.bat NN    # testes da fase NN
.\testar.bat       # testes de todas as fases concluídas
```

- Mudou comportamento? Adicione ou ajuste o teste correspondente em `testes/`.
- O CI (GitHub Actions) roda os testes da fase corrente e de todas as anteriores. O PR só é aceito com o CI verde.
- A partir da fase 5, `make` em `nativo/` precisa compilar sem warnings.

Antes de enviar, traga as novidades da `develop` para a sua branch:

```bash
git fetch upstream
git rebase upstream/develop
git push origin bugfix/explosao-na-borda --force-with-lease
```

## 6. Pull Request

1. No GitHub, abra o PR da branch do seu fork para a **`develop`** do repositório original.
2. **Título:** o mesmo padrão dos commits, por exemplo `fix(fase03): corrige a explosão em cruz na borda do mapa`.
3. **Corpo:** preencha o template que aparece automaticamente: contexto, camadas impactadas, o que mudou, como testar, checklist e observações.
4. **Issue:** termine com `Closes #N`, em que N é a issue que você assumiu. Ela fecha no merge.
5. Mudanças visuais ou de jogabilidade ficam mais fáceis de revisar com um print ou GIF.
6. Com o PR aberto, adicione o seu nome à lista de contribuidores, conforme a [seção 7](#7-seu-nome-na-lista-de-contribuidores).

Todo PR passa por revisão e aprovação antes do merge, feito com `--no-ff`. Pedidos de ajuste fazem parte do processo e são conduzidos com respeito e objetividade. Responda os comentários e faça novos commits na mesma branch: o PR se atualiza sozinho.

## 7. Seu nome na lista de contribuidores

O [CONTRIBUTORS.md](CONTRIBUTORS.md) reúne quem participou do projeto. Cada pessoa adiciona a própria linha, no mesmo Pull Request da contribuição:

1. Abra o PR. O GitHub gera o número dele.
2. Na mesma branch, adicione a sua linha **ao fim da tabela Contribuidores**, trocando `N` pelo número do PR:

   ```markdown
   | Seu Nome | [@seu-usuario](https://github.com/seu-usuario) | [#N] |
   ```

3. Adicione o link do PR ao fim do arquivo, na lista em ordem numérica:

   ```markdown
   [#N]: https://github.com/micheleoliveiracod/BioBomber-IoT/pull/N
   ```

4. Faça o commit e o push. O PR se atualiza sozinho:

   ```bash
   git add CONTRIBUTORS.md
   git commit -m "chore(contribuidores): adiciona seu-usuario"
   git push
   ```

Regras do arquivo:

- **Altere somente a sua linha** e o link do seu PR.
- **Já está na lista?** Acrescente o novo PR à sua linha, sem criar outra.
- **Nome:** pode ser o seu nome ou um apelido. Participar da lista é opcional.
- **Conflito no arquivo?** Mantenha as linhas de todas as pessoas.

## Conteúdo de imunologia

O jogo representa o sistema imunológico humano. Ao escrever comentários, textos do jogo ou nomes de células e patógenos:

- confira a informação numa fonte confiável e cite-a no PR;
- use linguagem clara, objetiva e profissional, e explique os termos técnicos sem deixar de usá-los;
- não apresente o jogo como orientação médica.

## Licença

Ao contribuir, você concorda que a sua contribuição será distribuída sob a [Licença MIT](LICENSE) do projeto.
