# Barra Mac

Três apps nativos de barra de menu para o macOS 26 ou mais novo, escritos em Swift, sem dependências de terceiros.

| | App | O que faz | Site | Baixar |
|---|---|---|---|---|
| <img src="docs/img/pulso-icone.png" width="48" alt=""> | **Pulso** | CPU e memória na barra; painel com GPU, disco e processos somados por app | [pulso.mikaeldavid.dev](https://pulso.mikaeldavid.dev) | [Pulso.dmg](https://github.com/MikaelDDavidd/barra-mac/releases/latest/download/Pulso.dmg) |
| <img src="docs/img/gaveta-icone.png" width="48" alt=""> | **Gaveta** | Guarda ícones da barra numa seta perto do relógio | [gaveta.mikaeldavid.dev](https://gaveta.mikaeldavid.dev) | [Gaveta.dmg](https://github.com/MikaelDDavidd/barra-mac/releases/latest/download/Gaveta.dmg) |
| <img src="docs/img/bau-icone.png" width="48" alt=""> | **Baú** | Copia as fotos e os vídeos do Mac para um servidor Immich seu | [bau.mikaeldavid.dev](https://bau.mikaeldavid.dev) | [Bau.dmg](https://github.com/MikaelDDavidd/barra-mac/releases/latest/download/Bau.dmg) |

Os três são independentes: instale só o que for usar.

## Instalar

1. Baixe o `.dmg` do app.
2. Abra o arquivo e arraste o app para **Aplicativos**.
3. Abra de lá. O ícone aparece na barra de menu; nenhum deles fica no Dock.

Os instaladores são assinados e notarizados pela Apple (CURRALTECH LTDA). Precisa de um Mac com Apple Silicon. A interface está em português.

Para desinstalar, escolha **Sair** no app e arraste-o para o Lixo.

## Pulso

![Site do Pulso com o painel do app](docs/img/pulso.jpg)

- As colunas mudam de cor em pontos diferentes: CPU e GPU em 60% e 85%, memória em 75% e 90%, disco em 80% e 92%.
- Docker, Flutter, Android e o simulador de iOS têm linha própria. Em ordem de CPU, a linha Sistema abre os processos de root.
- Encerrar e forçar encerrar pelo painel. Forçar pede confirmação, e processos do macOS são protegidos.
- Não pede permissão nenhuma e não acessa a rede.

## Gaveta

![Site da Gaveta com a barra de menu e o notch](docs/img/gaveta.jpg)

- Uma janela lista os apps abertos; ligar a chave esconde o ícone na hora.
- A seta perto do relógio mostra o que está guardado. Com a permissão de Acessibilidade (opcional), clicar num nome já abre o menu do app.
- Fechar a Gaveta devolve todos os ícones.

**Limites.** A Gaveta usa um recurso privado do macOS. Com ela fechada, clicar no relógio não abre a Central de Notificações, e Foco e Tocando Agora ficam ocultos. O beta do macOS 27.4 já recusa o recurso: nesse caso ela deixa tudo visível e avisa no ícone. Testada no macOS 27.2.1.

## Baú

![Site do Baú com o baú e as fotos](docs/img/bau.jpg)

- Precisa de um servidor [Immich](https://immich.app) 4 acessível pelo Mac.
- Envia o que ainda não está lá, do app Fotos e das pastas escolhidas. Arrastar um arquivo para o ícone envia na hora.
- Na entrada, informe o endereço do servidor. Sem criptografia só no próprio Mac, na rede de casa ou no Tailscale; fora disso, `https`.
- A senha não é guardada: ela cria uma chave que envia e lê o espaço livre, guardada no Keychain.
- **Limpar do Mac** só quando você pedir, depois de o servidor confirmar cada item. Foto vai para Apagados Recentemente, arquivo vai para o Lixo. Com o iCloud Fotos ligado, a foto também sai do iPhone.
- Só o original é enviado. Edições feitas no app Fotos e o álbum Oculto ficam de fora.

## Compilar

Precisa do Xcode 26 ou mais novo.

```sh
scripts/build.sh      # monta os três em dist/
scripts/instalar.sh   # compila e instala em /Applications (ou só um: scripts/instalar.sh Bau)
scripts/check.sh      # SwiftLint, build e testes (precisa do swiftlint)
```

Sem certificado de desenvolvedor no chaveiro, os apps saem com assinatura local, que o macOS trata como outro app a cada versão.

| Pasta | Conteúdo |
|---|---|
| `Sources/` | um alvo por app, mais o `Core` testado de cada um |
| `icons/` | `gerar.py` escreve os ícones no formato do Icon Composer |
| `site/` | os três sites, estáticos |
| `docs/` | produto, arquitetura, decisões, engenharia e segurança |

## Privacidade

Nenhum dos apps coleta dados. Só o Baú usa a rede, e apenas com o servidor que você informar.

## Licença

[MIT](LICENSE). A técnica de esconder ícones vem do [Hidden Bar](https://github.com/consolelabs/hidden); ver [NOTICE.md](NOTICE.md).
