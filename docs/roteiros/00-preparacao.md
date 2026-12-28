# Fase 0: Preparação

Antes da fase 1, deixe três coisas prontas: o LÖVE, um editor e o Git. O MSYS2,
que compila o C, só será necessário na fase 5.

## 1. LÖVE 11.5 (para as fases 1 a 10)
Baixe o instalador em https://love2d.org e mantenha a pasta padrão, `C:\Program Files\LOVE`: é nela que
o `jogar.bat` e o `testar.bat` procuram o LÖVE. Para conferir, abra o PowerShell e rode:
```powershell
& "C:\Program Files\LOVE\lovec.exe" --version
```
O resultado deve ser `LOVE 11.5 (Mysterious Mysteries)`.

## 2. Editor
Use o **VS Code** com a extensão **Lua** (sumneko). Abra a pasta do repositório inteira
(`File > Open Folder`).

## 3. Rodar o jogo e os testes
Na pasta do repositório:

| O que | Comando |
|---|---|
| Jogar | `.\jogar.bat` |
| Testes de uma fase | `.\testar.bat 3` |
| Testes de todas as fases | `.\testar.bat` |

Dentro do jogo:
- **F5** recarrega os módulos Lua.
- **PgUp/PgDn** troca de fase.
- **F2** mostra ou esconde os detalhes técnicos no painel da direita: quantos testes da fase passaram e
  qual é a primeira falha.

## 4. Git e GitHub
O fluxo de issue, aprovação, fork e Pull Request está em [CONTRIBUTING.md](../../CONTRIBUTING.md).

### Estudar uma fase já concluída
As fases 1 a 4 já estão prontas no projeto. Para aprender a **escrever** esse código, refaça a fase numa
branch só de estudo, na sua cópia:
1. Crie a branch: `git switch -c estudo/fase01 develop`.
2. Leia a função que o passo indica e a explicação do roteiro.
3. Apague só o **corpo** da função (o que está entre `function` e `end`) e rode o teste. Ele deve falhar.
4. Escreva a função de novo, com base no roteiro, até o teste ficar `[ok]`.
5. Compare com a versão do projeto: `git diff develop`. Se ficou diferente, explique para si o motivo.

A branch `estudo/...` fica só na sua cópia: não abra Pull Request dela e não altere o arquivo `FASE_CONCLUIDA`.

## 5. MSYS2 (só a partir da fase 5)
1. Baixe o instalador em https://www.msys2.org e instale em `C:\msys64`.
2. Abra o terminal **MSYS2 UCRT64** (ícone laranja) e rode:
   ```bash
   pacman -Syu
   pacman -S --needed mingw-w64-ucrt-x86_64-gcc make
   ```
3. Confira com `gcc --version` e `make --version`.
4. Para ir até o projeto dentro do MSYS2:
   ```bash
   cd "/c/caminho/da/sua/copia/BioBomber-IoT/nativo"
   ```
   O disco `C:\` vira `/c/` nesse terminal.

> **Atenção:** o LÖVE é 64 bits, então a DLL também precisa ser. O terminal **UCRT64**
> gera 64 bits. Não use o terminal "MSYS" nem o "MINGW32".

## Critérios de conclusão
- [ ] `.\jogar.bat` abre a janela do BioBomber.
- [ ] `.\testar.bat 1` executa e mostra `7/7`, porque a fase 1 já está concluída.
