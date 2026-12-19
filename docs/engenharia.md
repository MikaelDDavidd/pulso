# Engenharia

- **Gate:** `scripts/check.sh` = SwiftLint `--strict`, `swift build` e `swift test`. Aviso é erro.
- **Swift 6** com concorrência estrita. Alvos de app isolados no `MainActor`.
- **Sem dependência de terceiros.**
- **Regra fica no Core** (testada sem tela); o app só desenha e liga eventos.
- Arquivo até 300 linhas, função até 40, até 3 parâmetros (depois, struct).
- Sem `catch` vazio, sem `print`, sem `try!`, sem `!` forçado.
- Telas com dados: carregando, vazio, erro e pronto.
- Teste obrigatório: agrupamento, regra de encerrar, lista de permitidos.
- **Leveza:** nada de timer com o que não está visível (exceto a barra do Pulso, 2 s com tolerância); redesenhar só se o valor mudou; medir com `footprint` e `ps` antes de dar por pronto.
- Instalar: `scripts/instalar.sh` (assina com Apple Development, para a permissão de Acessibilidade sobreviver ao rebuild).
