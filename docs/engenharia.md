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
- Baú contra uma galeria de verdade: subir um Immich descartável, da mesma versão, e rodar `BAU_TESTE_URL=… BAU_TESTE_SENHA=… swift test --filter GalleryTests` (conta `teste@bau.test`). Nunca com a galeria em uso. A versão de desenvolvimento guarda tudo com outro nome (`Place.swift`), e `Bau --vitrine` mostra as telas.
- Instalar: `scripts/instalar.sh` (assina com Apple Development, para o macOS reconhecer o mesmo app depois do rebuild).
- Publicar: `scripts/publicar.sh <versão>` gera um `.dmg` por app, assinado com Developer ID e notarizado, e cria a release no GitHub.
- Ícones: `python3 icons/gerar.py` escreve os `.icon`; o `build.sh` compila com o `actool`.
