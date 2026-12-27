# Pulso

<img src="docs/img/pulso-icone.png" width="96" alt="Ícone do Pulso">

App nativo de barra de menu que mostra CPU e memória e soma os processos de cada app numa linha só. Para o macOS 26 ou mais novo, em Mac com Apple Silicon. Escrito em Swift, sem dependências de terceiros.

**Site:** [pulso.mikaeldavid.dev](https://pulso.mikaeldavid.dev) · **Baixar:** [Pulso.dmg](https://github.com/MikaelDDavidd/pulso/releases/latest/download/Pulso.dmg)

## Instalar

1. Baixe o [Pulso.dmg](https://github.com/MikaelDDavidd/pulso/releases/latest/download/Pulso.dmg).
2. Abra o arquivo e arraste o app para **Aplicativos**.
3. Abra de lá. O ícone aparece na barra de menu; ele não fica no Dock.

O instalador é assinado e notarizado pela Apple (CURRALTECH LTDA). A interface está em português. Para desinstalar, escolha **Sair** no app e arraste-o para o Lixo.

## O que faz

![Site do Pulso com o painel do app](docs/img/pulso.jpg)

- As colunas mudam de cor em pontos diferentes: CPU e GPU em 60% e 85%, memória em 75% e 90%, disco em 80% e 92%.
- Docker, Flutter, Android e o simulador de iOS têm linha própria. Em ordem de CPU, a linha Sistema abre os processos de root.
- Encerrar e forçar encerrar pelo painel. Forçar pede confirmação, e processos do macOS são protegidos.

## Compilar

Precisa do Xcode 26 ou mais novo.

```sh
scripts/build.sh      # monta o app em dist/
scripts/instalar.sh   # compila e instala em /Applications
scripts/check.sh      # SwiftLint, build e testes (precisa do swiftlint)
```

Sem certificado de desenvolvedor no chaveiro, o app sai com assinatura local, que o macOS trata como outro app a cada versão.

| Pasta | Conteúdo |
|---|---|
| `Sources/` | o app e o `Core` testado |
| `icons/` | `gerar.py` escreve o ícone no formato do Icon Composer |
| `site/` | o site, estático |
| `docs/` | produto, arquitetura, decisões, engenharia e segurança |

## Privacidade

Não pede permissão nenhuma, não acessa a rede e não coleta dados.

## Licença

[MIT](LICENSE).
