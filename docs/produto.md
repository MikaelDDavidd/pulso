# Produto

## O que é
Três apps de barra de menu para o Mac, nativos e leves: **Pulso** (monitor), **Gaveta** (organizador de ícones) e **Baú** (guarda fotos e vídeos num servidor Immich seu). Código aberto, licença MIT.

## Para quem
Quem usa macOS 26 ou mais novo em Mac com Apple Silicon. Nasceu para o MacBook Pro com notch do Mikael, no macOS 27.

## Entra na v1
**Pulso:** CPU e RAM como duas barras na barra de menu, verde, amarelo ou vermelho conforme o uso; painel com CPU, memória, GPU e disco; lista de apps com os processos agrupados (CPU na mesma escala do topo, Docker, Flutter, Android e simulador em linhas próprias, o simulador sem encerrar em bloco; em ordem de CPU, a linha Sistema abre os processos de root e de outros usuários); encerrar e forçar encerrar; abrir no login.

**Gaveta:** um botão que abre, para baixo, a lista dos ícones guardados (clicar em um abre o menu dele); opção de mostrar todos na barra; janela para escolher quais, sem pedir permissão nenhuma e com efeito na hora; abrir no login.

**Baú:** envia sozinho as fotos e os vídeos do app Fotos e das pastas escolhidas para a galeria (Immich) no endereço informado; arrastar para o ícone envia na hora; pausar; só na tomada; pular capturas de tela (no app Fotos e nas pastas); últimas guardadas e espaço livre no servidor; limpar do Mac o que já está guardado.

## Fica de fora
Baú: edições feitas no app Fotos (só o original vai), álbum Oculto, trazer fotos de volta para o Mac, limpeza automática, notificações.

Gráficos com histórico longo, alertas, temperatura e ventoinhas, rede, reordenar ícones, segunda barra horizontal, atualização automática, App Store.

## Regras de negócio
1. Processos do sistema (`kernel_task`, `launchd`, `WindowServer`, `loginwindow`), de outro usuário e o próprio Pulso não podem ser encerrados.
2. Forçar encerrar sempre pede confirmação, com o nome e a quantidade de processos.
3. Antes de mandar o sinal, confere se o PID ainda é o mesmo processo (início e caminho).
4. Se o macOS recusar o esconder, a Gaveta deixa todos os ícones visíveis e avisa no próprio ícone.
5. Fechar a Gaveta devolve todos os ícones.
6. O Baú só envia depois do primeiro "Começar" e nunca manda a mesma foto duas vezes.
7. A limpeza só acontece quando a pessoa manda. Antes de cada uma, a galeria confirma que tem todas as partes do item, fora da lixeira dela; arquivo de pasta ainda precisa estar igual ao que foi enviado.
8. Nada é apagado de vez: foto vai para Apagados Recentemente, arquivo vai para o Lixo. Foto editada nunca entra na limpeza.

## Critérios de pronto
- Pulso com o painel fechado: até 40 MB de memória e 0,5% de CPU em média.
- Gaveta parada: até 30 MB de memória e 0,1% de CPU, sem nenhum timer.
- A memória total fica a até 10% do Monitor de Atividade. Por app, o Pulso mostra só a RAM física (sem comprimido e swap), então fica abaixo da coluna Memória do Monitor.
- Baú parado: até 40 MB de memória e 0,1% de CPU, sem relógio rodando.
- `scripts/check.sh` passa sem aviso.

## Por decidir
Abrir o centro de notificações pelo relógio com a gaveta fechada.
