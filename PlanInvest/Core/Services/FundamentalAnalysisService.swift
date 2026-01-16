import Foundation

// MARK: - Fundamental Analysis Service

actor FundamentalAnalysisService {
    static let shared = FundamentalAnalysisService()

    private let marketDataService = MarketDataService.shared

    private init() {}

    // MARK: - Score Calculation

    func calculateFundamentalScore(
        for asset: Asset,
        fundamentals: FundamentalData
    ) -> FundamentalAnalysisResult {
        var scores: [String: Double] = [:]
        var insights: [String] = []

        // P/L Score (0-100)
        if let pe = fundamentals.priceToEarnings {
            let peScore = calculatePEScore(pe, assetType: asset.type)
            scores["P/L"] = peScore

            if pe < 8 {
                insights.append("P/L baixo indica possível subvalorização")
            } else if pe > 25 {
                insights.append("P/L elevado requer crescimento para justificar")
            }
        }

        // P/VP Score
        if let pb = fundamentals.priceToBook {
            let pbScore = calculatePBScore(pb, assetType: asset.type)
            scores["P/VP"] = pbScore

            if pb < 1 {
                insights.append("Negociando abaixo do valor patrimonial")
            }
        }

        // Dividend Yield Score
        if let dy = fundamentals.dividendYield {
            let dyScore = calculateDYScore(dy, assetType: asset.type)
            scores["DY"] = dyScore

            if dy > 6 {
                insights.append("Dividend yield atrativo para geração de renda")
            }
        }

        // ROE Score
        if let roe = fundamentals.returnOnEquity {
            let roeScore = calculateROEScore(roe)
            scores["ROE"] = roeScore

            if roe > 15 {
                insights.append("Retorno sobre patrimônio acima da média")
            } else if roe < 8 {
                insights.append("ROE baixo pode indicar ineficiência")
            }
        }

        // Debt Score
        if let debt = fundamentals.debtToEquity {
            let debtScore = calculateDebtScore(debt, sector: asset.sector)
            scores["Dívida"] = debtScore

            if debt > 150 {
                insights.append("Nível de endividamento requer atenção")
            } else if debt < 50 {
                insights.append("Estrutura de capital conservadora")
            }
        }

        // Calculate weighted average
        let totalScore = calculateWeightedScore(scores, assetType: asset.type)

        // Determine health status
        let status: HealthStatus
        if totalScore >= 70 {
            status = .saudavel
        } else if totalScore >= 50 {
            status = .atencao
        } else {
            status = .risco
        }

        return FundamentalAnalysisResult(
            totalScore: totalScore,
            componentScores: scores,
            status: status,
            insights: insights,
            analysisText: generateAnalysisText(
                asset: asset,
                score: totalScore,
                status: status,
                insights: insights
            )
        )
    }

    // MARK: - Individual Score Calculations

    private func calculatePEScore(_ pe: Double, assetType: AssetType) -> Double {
        let idealPE: Double
        switch assetType {
        case .acao:
            idealPE = 12
        case .fii:
            idealPE = 15
        case .etf:
            idealPE = 15
        case .rendaFixa:
            return 80 // N/A para renda fixa
        }

        if pe <= 0 {
            return 20 // Prejuízo
        } else if pe < idealPE * 0.5 {
            return 95 // Muito barato
        } else if pe < idealPE {
            return 85 // Barato
        } else if pe < idealPE * 1.5 {
            return 70 // Justo
        } else if pe < idealPE * 2 {
            return 50 // Caro
        } else {
            return 30 // Muito caro
        }
    }

    private func calculatePBScore(_ pb: Double, assetType: AssetType) -> Double {
        if pb <= 0 {
            return 20
        } else if pb < 0.8 {
            return 95
        } else if pb < 1.2 {
            return 85
        } else if pb < 2 {
            return 70
        } else if pb < 3 {
            return 50
        } else {
            return 30
        }
    }

    private func calculateDYScore(_ dy: Double, assetType: AssetType) -> Double {
        let minDY: Double
        switch assetType {
        case .fii:
            minDY = 6
        case .acao:
            minDY = 3
        default:
            minDY = 4
        }

        if dy >= minDY * 2 {
            return 95
        } else if dy >= minDY * 1.5 {
            return 85
        } else if dy >= minDY {
            return 75
        } else if dy >= minDY * 0.5 {
            return 55
        } else {
            return 35
        }
    }

    private func calculateROEScore(_ roe: Double) -> Double {
        if roe >= 20 {
            return 95
        } else if roe >= 15 {
            return 85
        } else if roe >= 10 {
            return 70
        } else if roe >= 5 {
            return 50
        } else {
            return 30
        }
    }

    private func calculateDebtScore(_ debt: Double, sector: Sector) -> Double {
        // Setores com tolerância maior a dívida
        let tolerantSectors: Set<Sector> = [.financeiro, .utilidades, .imobiliario]
        let maxDebt: Double = tolerantSectors.contains(sector) ? 200 : 100

        if debt < maxDebt * 0.25 {
            return 95
        } else if debt < maxDebt * 0.5 {
            return 85
        } else if debt < maxDebt * 0.75 {
            return 70
        } else if debt < maxDebt {
            return 50
        } else {
            return 30
        }
    }

    private func calculateWeightedScore(
        _ scores: [String: Double],
        assetType: AssetType
    ) -> Double {
        // Pesos variam por tipo de ativo
        let weights: [String: Double]

        switch assetType {
        case .acao:
            weights = ["P/L": 0.25, "P/VP": 0.15, "DY": 0.15, "ROE": 0.25, "Dívida": 0.20]
        case .fii:
            weights = ["P/L": 0.15, "P/VP": 0.25, "DY": 0.35, "ROE": 0.10, "Dívida": 0.15]
        case .etf:
            weights = ["P/L": 0.30, "P/VP": 0.20, "DY": 0.20, "ROE": 0.15, "Dívida": 0.15]
        case .rendaFixa:
            return 75 // Score padrão para renda fixa
        }

        var totalScore: Double = 0
        var totalWeight: Double = 0

        for (key, weight) in weights {
            if let score = scores[key] {
                totalScore += score * weight
                totalWeight += weight
            }
        }

        return totalWeight > 0 ? totalScore / totalWeight * totalWeight : 50
    }

    // MARK: - Analysis Text Generation

    private func generateAnalysisText(
        asset: Asset,
        score: Double,
        status: HealthStatus,
        insights: [String]
    ) -> String {
        var text = "\(asset.name) (\(asset.ticker)) apresenta "

        switch status {
        case .saudavel:
            text += "fundamentos sólidos com score de \(Int(score))/100. "
        case .atencao:
            text += "fundamentos moderados com score de \(Int(score))/100. Monitorar evolução. "
        case .risco:
            text += "fundamentos fracos com score de \(Int(score))/100. Atenção redobrada. "
        }

        if !insights.isEmpty {
            text += insights.prefix(2).joined(separator: ". ") + "."
        }

        return text
    }

    // MARK: - Consistency Analysis

    func calculateConsistencyScore(
        priceHistory: [PricePoint],
        dividendHistory: [Double]? = nil
    ) -> ConsistencyResult {
        guard priceHistory.count >= 20 else {
            return ConsistencyResult(score: 50, volatility: .moderada, trend: .estavel)
        }

        // Calcula volatilidade
        let prices = priceHistory.map { $0.close }
        let returns = zip(prices.dropFirst(), prices).map { ($0 - $1) / $1 }
        let avgReturn = returns.reduce(0, +) / Double(returns.count)
        let variance = returns.map { pow($0 - avgReturn, 2) }.reduce(0, +) / Double(returns.count)
        let stdDev = sqrt(variance)
        let annualizedVolatility = stdDev * sqrt(252) * 100

        let volatility: VolatilityLevel
        let volatilityScore: Double

        if annualizedVolatility < 20 {
            volatility = .baixa
            volatilityScore = 90
        } else if annualizedVolatility < 35 {
            volatility = .moderada
            volatilityScore = 70
        } else {
            volatility = .alta
            volatilityScore = 40
        }

        // Calcula tendência
        let firstHalf = Array(prices.prefix(prices.count / 2))
        let secondHalf = Array(prices.suffix(prices.count / 2))
        let firstAvg = firstHalf.reduce(0, +) / Double(firstHalf.count)
        let secondAvg = secondHalf.reduce(0, +) / Double(secondHalf.count)

        let trend: Trend
        let trendChange = (secondAvg - firstAvg) / firstAvg * 100

        if trendChange > 10 {
            trend = .alta
        } else if trendChange < -10 {
            trend = .baixa
        } else {
            trend = .estavel
        }

        // Score final de consistência
        let consistencyScore = volatilityScore * 0.7 + (trend == .alta ? 90 : trend == .estavel ? 70 : 40) * 0.3

        return ConsistencyResult(
            score: consistencyScore,
            volatility: volatility,
            trend: trend,
            annualizedVolatility: annualizedVolatility
        )
    }
}

// MARK: - Supporting Types

struct FundamentalAnalysisResult {
    let totalScore: Double
    let componentScores: [String: Double]
    let status: HealthStatus
    let insights: [String]
    let analysisText: String
}

struct ConsistencyResult {
    let score: Double
    let volatility: VolatilityLevel
    let trend: Trend
    var annualizedVolatility: Double?
}

enum VolatilityLevel: String {
    case baixa = "Baixa"
    case moderada = "Moderada"
    case alta = "Alta"

    var color: String {
        switch self {
        case .baixa: return "green"
        case .moderada: return "yellow"
        case .alta: return "red"
        }
    }
}
