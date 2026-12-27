# Segurança

Tipo: desktop nativo Mac. Sem rede.

## Ameaças
1. Encerrar o processo errado (PID reaproveitado) ou um processo do sistema.
2. Outro código rodar dentro do app (biblioteca injetada).
3. Rebuild com assinatura diferente fazer o macOS tratar o app como outro.

## Regras
- Encerrar passa por `KillGuard` e confere identidade antes do sinal.
- Sem acesso à rede, sem shell, sem `sudo`, sem permissão do sistema. O único processo externo é o `/bin/ps`, com argumentos fixos.
- Hardened runtime ligado, sem `disable-library-validation` e sem `get-task-allow`.
- Nada de dado pessoal em log.
