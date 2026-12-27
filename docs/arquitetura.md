# Arquitetura

Swift 6.4, AppKit para barra e janelas, SwiftUI para o conteúdo, pacote SwiftPM sem dependências. macOS 26+. Sem daemon, sem helper. Só o Baú usa rede, e só com o servidor que a pessoa informa (padrão `127.0.0.1:2283`, ADR 004).

| Alvo | Faz | Depende de |
|---|---|---|
| `PulsoCore` | leitura do sistema e dos processos, agrupamento, regra de encerrar | nada |
| `Pulso` | item na barra, popover, telas | `PulsoCore`, `BarraKit` |
| `GavetaCore` | lista de apps permitidos | nada |
| `MenuBarBridge` | única fronteira com o framework privado (Objective-C) | nada |
| `Gaveta` | botão, janela de escolha, leitura opcional por Acessibilidade | `GavetaCore`, `MenuBarBridge`, `BarraKit` |
| `BauCore` | conversa com a galeria, fontes (app Fotos e pastas), comprovantes, limpeza | nada |
| `Bau` | item na barra, painel, ajustes, janela de limpeza | `BauCore`, `BarraKit` |
| `BarraKit` | abrir no login | nada |

Fluxo do Pulso: painel fechado lê só CPU e memória a cada 2 s. Painel aberto lê processos, GPU e disco; ao fechar, a tela e o modelo são liberados.

Fluxo da Gaveta: clique ativa uma lista de permitidos (apps abertos menos os guardados). App que abre ou fecha refaz a lista. Sem timer.

Fluxo do Baú: um aviso do macOS (biblioteca mudou, pasta mudou, Mac acordou, tomada) agenda uma rodada. A rodada lista o que falta pelos comprovantes (`~/Library/Application Support/Bau/guardados.txt`), e cada item passa por impressão digital, pergunta à galeria e envio. Item do iCloud é baixado para a pasta temporária e apagado em seguida. Decisão em `docs/adr/003-bau-envia-pelo-tunel.md`.

Agrupamento: o dono vem do sistema (processo responsável). Ferramenta baixada por um app para outra pasta, como o Claude Code, entra no app instalado que a abriu. Ferramentas de `ToolGroup` (Docker, Flutter, Android, simulador) saem de quem as abriu e viram linha própria, pelo caminho do executável.

CPU que os apps não explicam: processo curto é contado no pai que o recolheu (`CPUBaseline`); processos de root e de outros usuários vêm do `/bin/ps` (`OtherProcesses`), só com o painel aberto e a lista em ordem de CPU.

Com a Acessibilidade dada, quem tem ícone vem no topo; os outros apps abertos ficam abaixo, porque alguns não informam o ícone. Sem ela, os apps de barra vêm primeiro. O app nunca pede a permissão.

Os dois ícones pedem um lugar perto do relógio na primeira vez (`BarPlacement`): item novo nasce à esquerda de todos, que no notch é fora de vista.

Limites: processo de outro usuário não informa memória e fica fora da lista; com a gaveta fechada o macOS também esconde itens dele (Foco, Tocando agora) e ignora clique no relógio; app que roda fora de `/Applications` é escondido mesmo sem estar marcado.
