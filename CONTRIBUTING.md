# Como contribuir com o BioBomber-IoT

O BioBomber-IoT é um projeto **educacional e aberto**: um jogo construído em 10 fases para ensinar Lua, C, C++ e IoT, com o sistema imunológico como tema. Qualquer pessoa pode estudar o código, aprender com ele e ajudar o jogo a evoluir, seja corrigindo bugs, escrevendo testes, melhorando os roteiros ou propondo novidades.

Não precisa ter experiência. Se esta é a sua primeira contribuição em código aberto, este guia mostra o caminho inteiro.

A convenção completa (branches, commits, PRs, Kanban e CI) está em [docs/gitflow.md](docs/gitflow.md). Este guia resume o que quem contribui de fora precisa seguir.

## Resumo

1. Abra ou escolha uma **issue** e comente que vai trabalhar nela.
2. Faça um **fork** do repositório.
3. Crie a branch a partir da `develop`, seguindo o **Gitflow**.
4. Faça **commits semânticos**, um por passo, cada um com o teste passando.
5. Abra um **Pull Request padronizado** para a `develop` do repositório original.

Contribuições entram **somente por fork e Pull Request**. Ninguém faz push direto em `main` ou `develop`.

## 1. Comece por uma issue

Antes de programar, abra uma issue usando um dos templates (bug, teste, documentação ou manutenção) ou escolha uma que já exista. Para mudanças grandes, como uma mecânica nova, espere a conversa na issue antes de começar. Assim ninguém investe tempo numa ideia que não vai entrar.

## 2. Fork e clone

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
| `docs/<nome>` | roteiros, README e documentação | `docs/roteiro-fase03` |
| `chore/<nome>` | CI, Makefile, configuração, refatoração | `chore/ci-cache-love` |

As branches `release/*` e `hotfix/*` são usadas só pela mantenedora.

```bash
git switch -c bugfix/explosao-na-borda develop
```

Uma branch resolve **um** assunto. Duas mudanças sem relação viram dois PRs.

## 4. Commits semânticos

Os commits seguem o [Conventional Commits](https://www.conventionalcommits.org/pt-br/):

```
<tipo>(<escopo>): <descrição curta, no imperativo, minúscula>
```

- **Tipos:** `feat`, `fix`, `test`, `docs`, `chore`, `refactor`, `ci`, `build`.
- **Escopo:** a fase (`fase01` a `fase10`) ou o módulo (`mapa`, `broker`, `nativo`, `testes`...).
- **Exemplos:**
  - `feat(fase05): implementa bb_adc_para_valor`
  - `fix(fase03): corrige a explosão em cruz na borda do mapa`
  - `test(fase06): adiciona caso de vetor com desvio zero`
  - `docs(fase04): explica publish/subscribe no roteiro`
- **Um commit por passo**, feito só depois de o teste daquele passo passar. Evite um commit único com a fase inteira.

## 5. Testes

Rode os testes antes de cada commit e antes de abrir o PR:

```powershell
.\testar.bat NN    # testes da fase NN
.\testar.bat       # testes de todas as fases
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
4. **Issue:** termine com `Closes #N` para a issue fechar no merge.
5. Mudanças visuais ou de jogabilidade ficam mais fáceis de revisar com um print ou GIF.

A mantenedora revisa os PRs e faz o merge com `--no-ff`. Pedidos de ajuste fazem parte do processo e são uma boa oportunidade de aprender. Responda os comentários e faça novos commits na mesma branch: o PR se atualiza sozinho.

## Conteúdo de imunologia

O jogo ensina imunologia. Ao escrever roteiros, dicas ou nomes de células e patógenos:

- confira a informação numa fonte confiável e cite-a no PR;
- use linguagem simples, pensando em quem está aprendendo;
- não apresente o jogo como orientação médica.

## Licença

Ao contribuir, você concorda que a sua contribuição será distribuída sob a [Licença MIT](LICENSE) do projeto.
