# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Visão Geral do Projeto

PlanInvest é um aplicativo iOS nativo para análise financeira contínua de ativos do mercado brasileiro (ações, FIIs, ETFs, renda fixa), com foco em investidores conservadores de longo prazo.

## Tecnologias

- **iOS 17+** (mínimo)
- **Swift 5.9+**
- **SwiftUI** para interface
- **SwiftData** para persistência
- **Async/await** para operações assíncronas
- **Charts** para gráficos

## Arquitetura

O projeto segue MVVM + Clean Architecture:

```
PlanInvest/
├── App/                    # Entry point e configuração
├── Core/
│   ├── Models/            # Entidades SwiftData (@Model)
│   ├── Services/          # Lógica de negócio (actors)
│   └── Utils/             # Helpers
├── Features/              # Telas organizadas por feature
│   ├── Dashboard/         # Tela principal com cards de ativos
│   ├── AssetDetail/       # Detalhes e análise do ativo
│   ├── MacroAnalysis/     # Cenário macroeconômico
│   ├── News/              # Feed de notícias
│   └── Settings/          # Configurações
├── Infrastructure/
│   ├── Network/           # NetworkClient e endpoints
│   └── Persistence/       # Configuração SwiftData
└── Resources/
```

## Comandos de Build

Abrir no Xcode:
```bash
open PlanInvest.xcodeproj
```

Build: `Cmd+B`
Testes: `Cmd+U`
Run: `Cmd+R`

## Padrões Importantes

### Modelos SwiftData
Todos os modelos usam `@Model` e armazenam enums como `String` (rawValue):
```swift
@Model
final class Asset {
    var statusRaw: String  // Armazena enum como String
    var status: HealthStatus {
        get { HealthStatus(rawValue: statusRaw) ?? .atencao }
        set { statusRaw = newValue.rawValue }
    }
}
```

### Services como Actors
Serviços são implementados como `actor` para thread-safety:
```swift
actor MarketDataService {
    static let shared = MarketDataService()
    func fetchQuote(symbol: String) async throws -> QuoteData
}
```

### Filosofia de Recomendação
O app segue uma filosofia conservadora:
- NUNCA alertar por volatilidade normal
- Manter recomendação enquanto fundamentos forem sólidos
- Alertar APENAS para mudanças estruturais reais

### Cálculo de Score
```
Score Final = (Fundamentos * 0.4) + (Consistência * 0.3) + (Macro * 0.2) + (Momentum * 0.1)
- >= 70: Saudável
- 50-69: Atenção
- < 50: Risco
```

## APIs Utilizadas

| Dados | API Principal | Fallback |
|-------|---------------|----------|
| Cotações | Yahoo Finance | Alpha Vantage |
| Macro | BCB (Banco Central) | IBGE |
| Notícias | NewsAPI | RSS feeds |

Tickers brasileiros usam sufixo `.SA` na Yahoo Finance (ex: `ITUB4.SA`).

## Arquivos-Chave

### Core
- `PlanInvest/Core/Services/RecommendationEngine.swift` - Lógica de análise e alertas
- `PlanInvest/Core/Services/FundamentalAnalysisService.swift` - Cálculo de scores
- `PlanInvest/Core/Services/MarketDataService.swift` - Integração Yahoo Finance
- `PlanInvest/Core/Services/MacroDataService.swift` - Integração BCB
- `PlanInvest/Core/Models/Asset.swift` - Modelo principal com enums
- `PlanInvest/Core/Repositories/PortfolioRepository.swift` - Acesso a dados SwiftData

### Features
- `PlanInvest/Features/Dashboard/DashboardView.swift` - Tela principal
- `PlanInvest/Features/AssetDetail/AssetDetailView.swift` - Detalhes do ativo
- `PlanInvest/Features/MacroAnalysis/MacroAnalysisView.swift` - Cenário macro
- `PlanInvest/Features/News/NewsListView.swift` - Feed de notícias

### Testes
- `PlanInvestTests/FundamentalAnalysisTests.swift` - Testes de scores
- `PlanInvestTests/ModelTests.swift` - Testes de modelos
- `PlanInvestTests/ExtensionsTests.swift` - Testes de extensões

## Disclaimer Legal

Todas as telas de análise devem incluir:
> "Este aplicativo fornece informações educacionais e não constitui recomendação de investimento."
