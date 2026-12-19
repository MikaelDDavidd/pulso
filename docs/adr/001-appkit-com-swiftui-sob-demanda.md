# 001: AppKit na barra, SwiftUI só com a tela aberta

**Contexto:** os apps precisam do menor consumo possível e da aparência nativa com Liquid Glass.
**Decisão:** `NSStatusItem` e `NSPopover` do AppKit; a tela SwiftUI é criada ao abrir e destruída ao fechar.
**Alternativas:** `MenuBarExtra` do SwiftUI (mantém a cena viva); Electron ou Tauri (fora, não são nativos).
**Consequência:** um pouco mais de código de cola; o vidro do popover vem do sistema.
