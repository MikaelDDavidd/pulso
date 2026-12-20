# Produto

## O que é
Dois apps de barra de menu para o Mac, nativos e leves: **Pulso** (monitor) e **Gaveta** (organizador de ícones). Os nomes são provisórios.

## Para quem
Só o Mac do Mikael (MacBook Pro com notch, macOS 27).

## Entra na v1
**Pulso:** CPU e RAM como duas barras na barra de menu, verde, amarelo ou vermelho conforme o uso; painel com CPU, memória, GPU e disco; lista de apps com os processos agrupados (CPU na mesma escala do topo, simulador num grupo só e sem encerrar em bloco); encerrar e forçar encerrar; abrir no login.

**Gaveta:** um botão que abre, para baixo, a lista dos ícones guardados (clicar em um abre o menu dele); opção de mostrar todos na barra; janela para escolher quais, sem pedir permissão nenhuma e com efeito na hora; abrir no login.

## Fica de fora
Gráficos com histórico longo, alertas, temperatura e ventoinhas, rede, reordenar ícones, segunda barra horizontal, atualização automática, notarização, landing, App Store.

## Regras de negócio
1. Processos do sistema (`kernel_task`, `launchd`, `WindowServer`, `loginwindow`), de outro usuário e o próprio Pulso não podem ser encerrados.
2. Forçar encerrar sempre pede confirmação, com o nome e a quantidade de processos.
3. Antes de mandar o sinal, confere se o PID ainda é o mesmo processo (início e caminho).
4. Se o macOS recusar o esconder, a Gaveta deixa todos os ícones visíveis e avisa no próprio ícone.
5. Fechar a Gaveta devolve todos os ícones.

## Critérios de pronto
- Pulso com o painel fechado: até 40 MB de memória e 0,5% de CPU em média.
- Gaveta parada: até 30 MB de memória e 0,1% de CPU, sem nenhum timer.
- A memória total fica a até 10% do Monitor de Atividade. Por app, o Pulso mostra só a RAM física (sem comprimido e swap), então fica abaixo da coluna Memória do Monitor.
- `scripts/check.sh` passa sem aviso.

## Por decidir
Nomes definitivos; ícone dos apps; abrir o centro de notificações pelo relógio com a gaveta fechada.
