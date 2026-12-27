# Produto

## O que é
Monitor de sistema na barra de menu do Mac: CPU e memória em duas barras, e um painel com os processos somados por app.

## Entra na v1
CPU e RAM como duas barras, verde, amarelo ou vermelho conforme o uso; painel com CPU, memória, GPU e disco; lista de apps com os processos agrupados (CPU na mesma escala do topo, Docker, Flutter, Android e simulador em linhas próprias, o simulador sem encerrar em bloco; em ordem de CPU, a linha Sistema abre os processos de root e de outros usuários); encerrar e forçar encerrar; abrir no login.

## Fica de fora
Gráficos com histórico longo, alertas, temperatura e ventoinhas, rede, atualização automática, App Store.

## Regras de negócio
1. Processos do sistema (`kernel_task`, `launchd`, `WindowServer`, `loginwindow`), de outro usuário e o próprio Pulso não podem ser encerrados.
2. Forçar encerrar sempre pede confirmação, com o nome e a quantidade de processos.
3. Antes de mandar o sinal, confere se o PID ainda é o mesmo processo (início e caminho).

## Critérios de pronto
- Com o painel fechado: até 40 MB de memória e 0,5% de CPU em média.
- A memória total fica a até 10% do Monitor de Atividade. Por app, só a RAM física (sem comprimido e swap), então fica abaixo da coluna Memória do Monitor.
- `scripts/check.sh` passa sem aviso.

## Para quem
Quem usa macOS 26 ou mais novo em Mac com Apple Silicon. Código aberto, licença MIT.
