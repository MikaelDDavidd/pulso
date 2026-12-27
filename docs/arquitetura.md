# Arquitetura

Swift 6, AppKit para barra e janelas, SwiftUI para o conteúdo, pacote SwiftPM sem dependências. macOS 26+. Sem daemon, sem helper.

| Alvo | Faz | Depende de |
|---|---|---|
| `PulsoCore` | leitura do sistema e dos processos, agrupamento, regra de encerrar | nada |
| `Pulso` | item na barra, popover, telas, abrir no login | `PulsoCore` |

Painel fechado lê só CPU e memória a cada 2 s. Painel aberto lê processos, GPU e disco; ao fechar, a tela e o modelo são liberados.

Agrupamento: o dono vem do sistema (processo responsável). Ferramenta baixada por um app para outra pasta, como o Claude Code, entra no app instalado que a abriu. Ferramentas de `ToolGroup` (Docker, Flutter, Android, simulador) saem de quem as abriu e viram linha própria, pelo caminho do executável.

CPU que os apps não explicam: processo curto é contado no pai que o recolheu (`CPUBaseline`); processos de root e de outros usuários vêm do `/bin/ps` (`OtherProcesses`), só com o painel aberto e a lista em ordem de CPU.

O ícone pede um lugar perto do relógio na primeira vez (`BarPlacement`): item novo nasce à esquerda de todos, que no notch é fora de vista.

Limite: processo de outro usuário não informa memória e fica fora da lista.
