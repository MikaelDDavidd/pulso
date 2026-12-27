# Engenharia

- **Gate:** `scripts/check.sh` = SwiftLint `--strict`, `swift build` e `swift test`. Aviso é erro.
- **Swift 6** com concorrência estrita. O alvo do app é isolado no `MainActor`.
- **Sem dependência de terceiros.**
- **Regra fica no Core** (testada sem tela); o app só desenha e liga eventos.
- Arquivo até 300 linhas, função até 40, até 3 parâmetros (depois, struct).
- Sem `catch` vazio, sem `print`, sem `try!`, sem `!` forçado.
- Telas com dados: carregando, vazio, erro e pronto.
- Teste obrigatório: agrupamento e regra de encerrar.
- **Leveza:** nada de timer com o que não está visível (exceção: a barra, 2 s com tolerância); redesenhar só se o valor mudou; medir com `footprint` e `ps` antes de dar por pronto.
- Instalar: `scripts/instalar.sh` (assina com Apple Development, para o macOS reconhecer o mesmo app depois do rebuild).
- Publicar: `scripts/publicar.sh <versão>` gera o `.dmg`, assinado com Developer ID e notarizado; a release é criada no GitHub.
- Ícone: `python3 icons/gerar.py` escreve o `.icon`; o `build.sh` compila com o `actool`.
