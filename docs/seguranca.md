# Segurança

Tipo: desktop nativo Mac, uso pessoal, sem rede.

## Ameaças
1. Encerrar o processo errado (PID reaproveitado) ou um processo do sistema.
2. Outro código rodar dentro dos apps (biblioteca injetada).
3. Framework privado mudar e deixar ícones presos ou derrubar o app.
4. Rebuild com assinatura diferente fazer o macOS tratar o app como outro (login e preferências).

## Regras
- Hardened runtime ligado, sem `disable-library-validation` e sem `get-task-allow`.
- Nenhum acesso à rede, nenhum `Process`/shell, nenhum `sudo`.
- O app não pede permissão do sistema. Se a Acessibilidade já foi dada, serve só para ler quem tem ícone (`AXExtrasMenuBar`); nunca janelas, textos ou teclado.
- Encerrar passa por `KillGuard` e confere identidade antes do sinal.
- Chamada privada só em `MenuBarBridge`, com `@try` e verificação de seletores; erro libera a restrição.
- Nada de dado pessoal em log. Preferências: só bundle ids escolhidos.

## Antes de instalar versão nova
`scripts/check.sh` verde; `codesign -d --entitlements -` sem permissão extra; conferir que fechar a Gaveta devolve os ícones.

## Fontes da pesquisa (2026-12-19)
- Apple, TN3127 (requisito de assinatura usado pelo TCC): https://developer.apple.com/documentation/technotes/tn3127-inside-code-signing-requirements
- Fórum da Apple sobre Acessibilidade em desenvolvimento: https://developer.apple.com/forums/thread/721745
- Hidden Bar, limites no macOS 27: https://github.com/consolelabs/hidden/blob/develop/docs/macos27-known-limits.md
- Hidden Bar, arquitetura: https://github.com/consolelabs/hidden/blob/develop/docs/ARCHITECTURE.md
