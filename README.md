# BioBomber-IoT

Jogo no estilo Bomberman que relaciona **programação em Lua, C e C++**, **Internet das Coisas (IoT)** e o **sistema imunológico humano**. Cada fase se passa em uma parte do corpo, defendida por uma célula do sistema imune.

> 💬 **Quer conversar sobre o projeto?** Participe da [discussão aberta](https://github.com/micheleoliveiracod/BioBomber-IoT/discussions/36). Não é preciso contribuir.
>
> 🤝 **Quer contribuir?** Escolha uma [issue](https://github.com/micheleoliveiracod/BioBomber-IoT/issues) e leia [Como contribuir](#como-contribuir).

## Objetivo e público
O objetivo é **aprender a escrever e a ler código**, relacionando três assuntos:
- **Programação:** Lua, C e C++, na ordem das [fases](#fases).
- **IoT:** sensores, telemetria e mensagens no modelo MQTT, em ambiente simulado.
- **Sistema imunológico:** a defesa do corpo, representada nas regras do jogo e no código.

O projeto nasceu como estudo pessoal e está aberto como **acervo de estudo** para:
- **jovens no ensino médio ou na faculdade** que estão aprendendo programação e imunologia;
- **adultos que atuam no mercado de trabalho** e precisam dessas tecnologias, em qualquer área.

## Como o jogo funciona
- **Defesa:** você controla uma célula imune e solta cápsulas de anticorpos, que explodem em cruz.
- **Agressores:** bactérias, vírus, fungos, toxinas e células neoplásicas.
- **Vitória:** elimine todos os agressores e chegue à saída, escondida sob o biofilme.
- **IoT, a partir da fase 4:** nanossensores medem a carga patogênica e publicam as leituras em um broker. O monitor do paciente recebe e mostra os dados.

## Fases
As fases 1 a 4 estão concluídas. As fases 5 a 10 estão abertas a contribuições: os arquivos são **moldes**, com TODOs e dicas, e o código é escrito por quem assume a issue. O passo a passo de cada uma está no [roteiro de desenvolvimento](docs/roteiros/).

| Fase | Local | Defensor | Agressor | Programação | IoT |
|---|---|---|---|---|---|
| [1](../../issues/1) | Lesão cutânea | Neutrófilo | Bactéria | Lua: variáveis e aritmética | — |
| [2](../../issues/2) | Corrente sanguínea | Neutrófilo | Bactéria encapsulada | Lua: condições | — |
| [3](../../issues/3) | Mucosa orofaríngea | Macrófago | Levedura *Candida* | Lua: laços e tabelas | — |
| [4](../../issues/4) | Pulmões | Macrófago | Vírus influenza | Lua: strings, funções e objetos | Sensor, tópicos e publish/subscribe |
| [5](../../issues/5) | Corrente sanguínea (bacteremia) | Neutrófilo | Colônia bacteriana | C: tipos e funções | Conversão analógico-digital (ADC) |
| [6](../../issues/6) | Tecido com lesão neoplásica inicial | Célula NK | Célula neoplásica | C: vetores e laços | Ruído de medição e critério de 3σ |
| [7](../../issues/7) | Seios paranasais | Macrófago | Fungo *Aspergillus* | C: ponteiros e structs | Gêmeo digital |
| [8](../../issues/8) | Tecido muscular | Linfócito B | Toxina | C: strings e buffers | JSON |
| [9](../../issues/9) | Linfonodo (pós-vacinação) | Linfócito B de memória | Surto viral | C: operações com bits | Pacote MQTT |
| [10](../../issues/10) | Infecção sistêmica | Resposta imune integrada | Superbactéria | C++: classes e `std::string` | Curingas de tópico e histerese |

## Como executar
**Requisitos:** Windows e [LÖVE 11.5](https://love2d.org), instalado em `C:\Program Files\LOVE`. Para desenvolver as fases 5 a 10, também o [MSYS2](https://www.msys2.org) UCRT64, com gcc, g++ e make.

```powershell
git clone https://github.com/micheleoliveiracod/BioBomber-IoT.git
cd BioBomber-IoT

.\jogar.bat        # abre o jogo
.\testar.bat       # testa todas as fases concluídas
.\testar.bat 3     # testa só a fase 3
.\empacotar.bat    # gera um .exe que abre sem instalar o LÖVE

& "C:\Program Files\LOVE\love.exe" . --fase 4    # abre direto na fase 4
```

| Tecla | Ação |
|---|---|
| Setas ou WASD | Andar |
| Espaço | Soltar a cápsula |
| Enter | Avançar as telas |
| P | Pausar |
| M | Ligar ou desligar o som |
| PgUp / PgDn | Próxima fase / fase anterior |
| F2 | Mostrar os detalhes técnicos |
| F5 | Recarregar o código |
| F11 | Tela cheia |
| Esc | Sair |

## Estrutura
```
main.lua, conf.lua    entrada do jogo e configuração do LÖVE
jogo/                 lógica do jogo em Lua
  iot/                sensor, broker e monitor do paciente
niveis/               mapa e dados de cada fase
nativo/               biblioteca em C e C++ (fases 5 a 10)
testes/               testes automatizados de cada fase
docs/                 plano, gitflow e roteiros de desenvolvimento
ferramentas/          script que gera o .exe
FASE_CONCLUIDA        número da última fase concluída
```

## Como contribuir
Pessoas com qualquer nível de experiência são bem-vindas. O caminho é sempre o mesmo:

1. **Issue:** escolha uma issue aberta ou relate um bug em uma nova.
2. **Candidatura:** comente que deseja assumi-la e aguarde a aprovação.
3. **Fork:** crie a branch a partir da `develop` (`feature/`, `bugfix/`, `test/` ou `refactor/`) e desenvolva.
4. **Pull Request:** abra o PR para a `develop`, com o template preenchido.
5. **Merge:** acontece com o CI todo verde e a aprovação da manutenção do projeto.

**Aberto a contribuições:** `jogo/`, `niveis/`, `nativo/`, `testes/`, `main.lua` e `FASE_CONCLUIDA`, além da sua linha em `CONTRIBUTORS.md`. Os demais arquivos, inclusive a documentação, são alterados somente pela manutenção do projeto.

O desenvolvimento acontece na `develop`. A `main` recebe a versão final, `v1.0`, depois das 10 fases.

Leia o guia completo em [CONTRIBUTING.md](CONTRIBUTING.md) e as convenções de branches e commits em [docs/gitflow.md](docs/gitflow.md).

## Contribuidores
Quem participou do projeto, com os Pull Requests de cada pessoa, está em [CONTRIBUTORS.md](CONTRIBUTORS.md). Ao contribuir, adicione o seu nome.

## Licença
Distribuído sob a [Licença MIT](LICENSE). É permitido usar, estudar, modificar e redistribuir o projeto, desde que o aviso de copyright e a licença sejam mantidos.
