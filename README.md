# TimelineApp

[![CI](https://github.com/vivianespavao/TimelineApp/actions/workflows/ci.yml/badge.svg)](https://github.com/vivianespavao/TimelineApp/actions/workflows/ci.yml)

App UIKit de demonstração do [HTTPContractKit](https://github.com/vivianespavao/HTTPContractKit). Usa a API pública [DummyJSON](https://dummyjson.com) para mostrar a biblioteca em cenários reais: login, timeline paginada, criação, edição, exclusão e curtidas de posts.

- iOS 15+, Swift 6, UIKit com view code
- MVVM + Coordinators
- Toda a comunicação com servidores passa pelo HTTPContractKit (nenhum uso direto de `URLSession`)

## Como rodar o app

1. Abra o `TimelineApp.xcodeproj` no Xcode 26.
2. Escolha um simulador de iPhone e use **⌘R**.
3. Na tela de login, toque em **Entrar com conta teste** (usuário `emilys`) ou em **Entrar sem conta**.

## Automação (CI)

Um único comando valida todo o ecossistema, com a versão mais recente do HTTPContractKit. Requer apenas o Xcode:

```bash
./scripts/ci.sh
```

Ele executa, em ordem:

1. **Biblioteca:** resolve a versão mais recente do HTTPContractKit e roda os testes unitários dela num simulador de iPhone.
2. **Compilação do app:** compila o TimelineApp para iPhone (`generic/platform=iOS`) com essa versão da biblioteca.
3. **Testes do app:** roda os testes do TimelineApp num simulador de iPhone.

Para rodar só uma das etapas:

```bash
./scripts/ci.sh library
```

```bash
./scripts/ci.sh build
```

```bash
./scripts/ci.sh test
```

Para escolher o simulador, passe o identificador dele em `SIMULATOR_ID` (veja a lista com `xcrun simctl list devices available`).

### GitHub Actions

O workflow [`.github/workflows/ci.yml`](.github/workflows/ci.yml) roda as mesmas etapas, pelo mesmo `scripts/ci.sh`:

- a cada push na `main` e a cada pull request;
- sob demanda, em **Actions ▸ CI ▸ Run workflow**.

## Arquitetura

```
TimelineApp/
├── App/        AppDelegate, SceneDelegate, AppCoordinator e injeção de dependências
├── Scenes/     Login, Timeline e PostEditor (Coordinator, ViewModel, ViewController, View, ViewData)
├── Workers/    Auth, Posts e Users: endpoints, DTOs e chamadas via HTTPContractKit
├── Models/     modelos de domínio
└── Common/     sessão, imagens, localização e componentes de UI
```

- **View / ViewController:** renderização e eventos da tela.
- **ViewModel:** lógica de apresentação; não importa UIKit e é testada com dublês.
- **Workers + Endpoints:** regras de cada endpoint e conversão dos DTOs para o domínio.
- **Coordinators:** navegação entre as telas.
