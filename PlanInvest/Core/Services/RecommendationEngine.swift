import Foundation

// MARK: - Recommendation Engine

/// Motor de recomendação conservador que prioriza manutenção de ativos sólidos
/// e só alerta para mudanças estruturais reais.
actor RecommendationEngine {
    static let shared = RecommendationEngine()

    private let fundamentalService = FundamentalAnalysisService.shared
    private let marketDataService = MarketDataService.shared
    private let macroService = MacroDataService.shared

    private init() {}

    // MARK: - Full Analysis

    func analyzeAsset(_ asset: Asset) async throws -> AssetRecommendation {
        // Busca dados de mercado
        let quote = try await marketDataService.fetchQuote(symbol: asset.ticker)
        let fundamentals = try await marketDataService.fetchFundamentals(symbol: asset.ticker)
        let priceHistory = try await marketDataService.fetchHistoricalPrices(symbol: asset.ticker)

        // Análise fundamentalista
        let fundamentalAnalysis = await fundamentalService.calculateFundamentalScore(
            for: asset,
            fundamentals: fundamentals
        )

        // Análise de consistência
        let consistencyAnalysis = await fundamentalService.calculateConsistencyScore(
            priceHistory: priceHistory
        )

        // Análise macro
        let macroIndicators = try await macroService.fetchAllIndicators()
        let macroAnalysis = await macroService.generateMacroAnalysis(indicators: macroIndicators)

        // Calcula exposição macro
        let macroExposure = calculateMacroExposure(
            asset: asset,
            macroAnalysis: macroAnalysis
        )

        // Score final consolidado
        let overallScore = calculateOverallScore(
            fundamental: fundamentalAnalysis.totalScore,
            consistency: consistencyAnalysis.score,
            macroExposure: macroExposure
        )

        // Determina status
        let newStatus = determineHealthStatus(score: overallScore)

        // Verifica se houve mudança estrutural
        let structuralChange = detectStructuralChange(
            previousStatus: asset.status,
            newStatus: newStatus,
            fundamentalChange: abs(fundamentalAnalysis.totalScore - asset.fundamentalScore)
        )

        // Gera texto de análise
        let analysisText = generateComprehensiveAnalysis(
            asset: asset,
            quote: quote,
            fundamentalAnalysis: fundamentalAnalysis,
            consistencyAnalysis: consistencyAnalysis,
            macroExposure: macroExposure,
            overallScore: overallScore,
            newStatus: newStatus
        )

        // Gera alerta apenas se necessário (filosofia conservadora)
        let alert = generateAlertIfNeeded(
            asset: asset,
            newStatus: newStatus,
            structuralChange: structuralChange,
            fundamentalAnalysis: fundamentalAnalysis
        )

        return AssetRecommendation(
            asset: asset,
            currentPrice: quote.price,
            previousClose: quote.previousClose,
            overallScore: overallScore,
            fundamentalScore: fundamentalAnalysis.totalScore,
            consistencyScore: consistencyAnalysis.score,
            newStatus: newStatus,
            macroExposure: macroExposure,
            analysisText: analysisText,
            alert: alert,
            structuralChange: structuralChange,
            insights: fundamentalAnalysis.insights,
            updatedAt: Date()
        )
    }

    // MARK: - Score Calculations

    private func calculateOverallScore(
        fundamental: Double,
        consistency: Double,
        macroExposure: ExposureLevel
    ) -> Double {
        let macroAdjustment = 1 - (macroExposure.value * 0.2)

        return (
            fundamental * 0.40 +
            consistency * 0.30 +
            (100 * macroAdjustment) * 0.30
        )
    }

    private func calculateMacroExposure(
        asset: Asset,
        macroAnalysis: MacroAnalysis
    ) -> ExposureLevel {
        // Setores mais sensíveis ao macro
        let highExposureSectors: Set<Sector> = [
            .financeiro, .imobiliario, .varejo, .consumo
        ]

        let moderateExposureSectors: Set<Sector> = [
            .industrial, .utilidades, .comunicacao
        ]

        var exposureScore: Double = 0.5

        if highExposureSectors.contains(asset.sector) {
            exposureScore += 0.25
        } else if moderateExposureSectors.contains(asset.sector) {
            exposureScore += 0.10
        }

        // Ajusta baseado no outlook macro
        switch macroAnalysis.outlook {
        case .pessimista:
            exposureScore += 0.15
        case .cauteloso:
            exposureScore += 0.05
        case .neutro:
            break
        case .otimista:
            exposureScore -= 0.10
        }

        if exposureScore >= 0.65 {
            return .alta
        } else if exposureScore >= 0.35 {
            return .moderada
        } else {
            return .baixa
        }
    }

    private func determineHealthStatus(score: Double) -> HealthStatus {
        if score >= 70 {
            return .saudavel
        } else if score >= 50 {
            return .atencao
        } else {
            return .risco
        }
    }

    // MARK: - Structural Change Detection

    private func detectStructuralChange(
        previousStatus: HealthStatus,
        newStatus: HealthStatus,
        fundamentalChange: Double
    ) -> StructuralChange? {
        // Só considera mudança estrutural se:
        // 1. Mudou de status (ex: saudável -> atenção)
        // 2. Houve variação significativa nos fundamentos (> 15 pontos)

        guard previousStatus != newStatus || fundamentalChange > 15 else {
            return nil
        }

        let severity: ChangeSeverity
        let reason: String

        if previousStatus == .saudavel && newStatus == .risco {
            severity = .alta
            reason = "Deterioração significativa dos fundamentos"
        } else if previousStatus == .saudavel && newStatus == .atencao {
            severity = .moderada
            reason = "Enfraquecimento dos fundamentos requer monitoramento"
        } else if previousStatus == .atencao && newStatus == .risco {
            severity = .alta
            reason = "Fundamentos continuam se deteriorando"
        } else if previousStatus == .risco && newStatus == .atencao {
            severity = .baixa
            reason = "Sinais de recuperação nos fundamentos"
        } else if previousStatus == .atencao && newStatus == .saudavel {
            severity = .baixa
            reason = "Melhora consistente dos fundamentos"
        } else {
            severity = .moderada
            reason = "Variação relevante nos indicadores"
        }

        return StructuralChange(
            previousStatus: previousStatus,
            newStatus: newStatus,
            severity: severity,
            reason: reason
        )
    }

    // MARK: - Alert Generation (Conservative Philosophy)

    private func generateAlertIfNeeded(
        asset: Asset,
        newStatus: HealthStatus,
        structuralChange: StructuralChange?,
        fundamentalAnalysis: FundamentalAnalysisResult
    ) -> AssetAlert? {
        // FILOSOFIA CONSERVADORA:
        // - Não alertar por volatilidade normal
        // - Não alertar por correções de curto prazo
        // - Só alertar para mudanças estruturais reais

        guard let change = structuralChange else {
            return nil // Sem mudança estrutural = sem alerta
        }

        // Não alerta para melhorias (só monitora)
        guard change.severity != .baixa else {
            return nil
        }

        let title: String
        let message: String
        let actionSuggestion: String

        switch change.severity {
        case .alta:
            title = "Alerta: Mudança Estrutural em \(asset.ticker)"
            message = "\(asset.name) apresenta mudança significativa nos fundamentos. \(change.reason)."
            actionSuggestion = "Recomenda-se revisar a tese de investimento e avaliar se os fundamentos ainda justificam a posição."

        case .moderada:
            title = "Atenção: \(asset.ticker) requer monitoramento"
            message = "\(asset.name) mostra sinais que merecem atenção. \(change.reason)."
            actionSuggestion = "Continue monitorando. Não há necessidade de ação imediata se os fundamentos de longo prazo permanecerem intactos."

        case .baixa:
            return nil // Não alerta para mudanças positivas
        }

        return AssetAlert(
            assetId: asset.id,
            ticker: asset.ticker,
            type: change.severity == .alta ? .risco : .atencao,
            title: title,
            message: message,
            actionSuggestion: actionSuggestion,
            createdAt: Date()
        )
    }

    // MARK: - Analysis Text Generation

    private func generateComprehensiveAnalysis(
        asset: Asset,
        quote: QuoteData,
        fundamentalAnalysis: FundamentalAnalysisResult,
        consistencyAnalysis: ConsistencyResult,
        macroExposure: ExposureLevel,
        overallScore: Double,
        newStatus: HealthStatus
    ) -> String {
        var text = ""

        // Abertura com status
        switch newStatus {
        case .saudavel:
            text = "\(asset.name) mantém fundamentos sólidos. "
        case .atencao:
            text = "\(asset.name) apresenta pontos de atenção, mas sem necessidade de ação imediata. "
        case .risco:
            text = "\(asset.name) mostra sinais de deterioração que merecem análise aprofundada. "
        }

        // Score geral
        text += "Score geral: \(Int(overallScore))/100. "

        // Análise de fundamentos
        text += "Fundamentos: \(Int(fundamentalAnalysis.totalScore))/100"
        if !fundamentalAnalysis.insights.isEmpty {
            text += " (\(fundamentalAnalysis.insights.first!)). "
        } else {
            text += ". "
        }

        // Consistência
        text += "Consistência: \(Int(consistencyAnalysis.score))/100 "
        text += "com volatilidade \(consistencyAnalysis.volatility.rawValue.lowercased()). "

        // Exposição macro
        text += "Exposição macroeconômica: \(macroExposure.rawValue.lowercased()). "

        // Conclusão
        switch newStatus {
        case .saudavel:
            text += "Recomenda-se manutenção enquanto fundamentos permanecerem positivos."
        case .atencao:
            text += "Monitorar evolução dos indicadores nas próximas semanas."
        case .risco:
            text += "Avaliar se a tese original de investimento ainda se sustenta."
        }

        return text
    }

    // MARK: - Batch Analysis

    func analyzePortfolio(_ assets: [Asset]) async -> [AssetRecommendation] {
        var recommendations: [AssetRecommendation] = []

        for asset in assets {
            do {
                let recommendation = try await analyzeAsset(asset)
                recommendations.append(recommendation)
            } catch {
                // Log error but continue with other assets
                print("Erro ao analisar \(asset.ticker): \(error.localizedDescription)")
            }
        }

        return recommendations
    }
}

// MARK: - Supporting Types

struct AssetRecommendation {
    let asset: Asset
    let currentPrice: Double
    let previousClose: Double
    let overallScore: Double
    let fundamentalScore: Double
    let consistencyScore: Double
    let newStatus: HealthStatus
    let macroExposure: ExposureLevel
    let analysisText: String
    let alert: AssetAlert?
    let structuralChange: StructuralChange?
    let insights: [String]
    let updatedAt: Date

    var priceChange: Double {
        guard previousClose > 0 else { return 0 }
        return ((currentPrice - previousClose) / previousClose) * 100
    }

    var hasAlert: Bool {
        alert != nil
    }
}

struct StructuralChange {
    let previousStatus: HealthStatus
    let newStatus: HealthStatus
    let severity: ChangeSeverity
    let reason: String
}

enum ChangeSeverity: String {
    case baixa = "Baixa"
    case moderada = "Moderada"
    case alta = "Alta"
}

struct AssetAlert: Identifiable {
    let id = UUID()
    let assetId: String
    let ticker: String
    let type: AlertType
    let title: String
    let message: String
    let actionSuggestion: String
    let createdAt: Date

    enum AlertType {
        case atencao
        case risco

        var icon: String {
            switch self {
            case .atencao: return "exclamationmark.triangle.fill"
            case .risco: return "xmark.octagon.fill"
            }
        }

        var color: String {
            switch self {
            case .atencao: return "yellow"
            case .risco: return "red"
            }
        }
    }
}
