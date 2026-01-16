# Guia de Configuração do Projeto Xcode

Este guia descreve como criar o projeto Xcode para o PlanInvest iOS App.

## Passo 1: Criar Novo Projeto

1. Abra o Xcode
2. `File > New > Project`
3. Selecione **iOS > App**
4. Configure:
   - Product Name: `PlanInvest`
   - Team: Sua conta de desenvolvedor
   - Organization Identifier: `com.seudominio`
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Storage: **SwiftData**
   - ✅ Include Tests

## Passo 2: Configurar Target

1. Selecione o target `PlanInvest`
2. Na aba **General**:
   - Minimum Deployments: **iOS 17.0**
   - Device Orientation: Portrait only (iPhone)

3. Na aba **Signing & Capabilities**:
   - Adicione: `Background Modes`
     - ✅ Background fetch
     - ✅ Background processing

## Passo 3: Copiar Arquivos

Copie todos os arquivos `.swift` da pasta `PlanInvest/` para o projeto:

```
PlanInvest/
├── App/
│   ├── PlanInvestApp.swift
│   └── ContentView.swift
├── Core/
│   ├── Models/
│   │   ├── Asset.swift
│   │   ├── MacroScenario.swift
│   │   └── NewsItem.swift
│   ├── Services/
│   │   ├── MarketDataService.swift
│   │   ├── MacroDataService.swift
│   │   ├── FundamentalAnalysisService.swift
│   │   ├── RecommendationEngine.swift
│   │   ├── NewsService.swift
│   │   └── UpdateManager.swift
│   ├── Repositories/
│   │   └── PortfolioRepository.swift
│   └── Utils/
│       ├── Extensions.swift
│       ├── Constants.swift
│       └── Components.swift
├── Features/
│   ├── Dashboard/
│   │   ├── DashboardView.swift
│   │   └── AddAssetView.swift
│   ├── AssetDetail/
│   │   └── AssetDetailView.swift
│   ├── MacroAnalysis/
│   │   └── MacroAnalysisView.swift
│   ├── News/
│   │   └── NewsListView.swift
│   └── Settings/
│       └── SettingsView.swift
└── Infrastructure/
    └── Network/
        └── NetworkClient.swift
```

## Passo 4: Configurar Info.plist

Adicione ao Info.plist:

```xml
<key>BGTaskSchedulerPermittedIdentifiers</key>
<array>
    <string>com.planinvest.refresh</string>
</array>
```

## Passo 5: Adicionar Testes

Copie os arquivos de teste para o target `PlanInvestTests`:

```
PlanInvestTests/
├── FundamentalAnalysisTests.swift
├── ModelTests.swift
└── ExtensionsTests.swift
```

## Passo 6: Criar Grupos no Xcode

Organize os arquivos em grupos que espelhem a estrutura de pastas:

1. Clique direito no navegador do projeto
2. `New Group` para cada pasta
3. Arraste os arquivos para os grupos correspondentes

## Passo 7: Assets (Opcional)

Adicione ao `Assets.xcassets`:

1. **AppIcon**: Ícone do app (1024x1024)
2. **AccentColor**: Cor principal (azul)
3. **LaunchScreenBackground**: Cor de fundo da launch screen

## Passo 8: Build e Test

1. Build: `Cmd + B`
2. Run Tests: `Cmd + U`
3. Run App: `Cmd + R`

## Estrutura Final do Projeto

```
PlanInvest.xcodeproj/
├── PlanInvest/
│   ├── App/
│   ├── Core/
│   ├── Features/
│   ├── Infrastructure/
│   ├── Resources/
│   │   └── Assets.xcassets
│   └── Info.plist
├── PlanInvestTests/
└── PlanInvestUITests/
```

## Troubleshooting

### Erro de SwiftData
Se houver erros com SwiftData, verifique:
- iOS mínimo é 17.0
- Todos os modelos têm `@Model`
- `ModelContainer` está configurado no `App`

### Erro de Background Tasks
Certifique-se de que:
- `BGTaskSchedulerPermittedIdentifiers` está no Info.plist
- Background Modes capability está ativada

### Erro de Network
Para testar em dispositivo real:
- Configure App Transport Security se necessário
- Verifique conexão com internet
