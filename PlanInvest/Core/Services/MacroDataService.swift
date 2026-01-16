import Foundation

// MARK: - BCB Response Models

struct BCBSeriesResponse: Decodable {
    let data: String?
    let valor: String?
}

// MARK: - Macro Data Service

actor MacroDataService {
    static let shared = MacroDataService()

    private let networkClient = NetworkClient.shared

    private init() {}

    // MARK: - Fetch Methods

    func fetchSelic() async throws -> Double {
        let endpoint = BCBEndpoint.selic
        let response = try await networkClient.request(endpoint, type: [BCBSeriesResponse].self)
        guard let value = response.first?.valor,
              let selic = Double(value.replacingOccurrences(of: ",", with: ".")) else {
            throw MacroDataError.parseError("Selic")
        }
        return selic
    }

    func fetchIPCA() async throws -> Double {
        let endpoint = BCBEndpoint.ipca
        let response = try await networkClient.request(endpoint, type: [BCBSeriesResponse].self)

        // Calcula IPCA acumulado 12 meses
        var accumulated: Double = 1.0
        for item in response {
            if let value = item.valor,
               let monthlyRate = Double(value.replacingOccurrences(of: ",", with: ".")) {
                accumulated *= (1 + monthlyRate / 100)
            }
        }

        return (accumulated - 1) * 100
    }

    func fetchCambio() async throws -> Double {
        let endpoint = BCBEndpoint.cambio
        let response = try await networkClient.request(endpoint, type: [BCBSeriesResponse].self)
        guard let value = response.first?.valor,
              let cambio = Double(value.replacingOccurrences(of: ",", with: ".")) else {
            throw MacroDataError.parseError("Câmbio")
        }
        return cambio
    }

    func fetchAllIndicators() async throws -> MacroIndicators {
        async let selicTask = fetchSelic()
        async let ipcaTask = fetchIPCA()
        async let cambioTask = fetchCambio()

        let (selic, ipca, cambio) = try await (selicTask, ipcaTask, cambioTask)

        return MacroIndicators(
            selic: selic,
            ipca: ipca,
            cambio: cambio,
            lastUpdated: Date()
        )
    }

    // MARK: - Risk Brazil (CDS)

    func fetchRiscoBrasil() async throws -> Int {
        // CDS Brasil não está disponível diretamente no BCB
        // Usando valor estimado ou API alternativa
        // Em produção, integrar com fonte real (Anbima, Bloomberg, etc.)
        return 160
    }

    // MARK: - Analysis Generation

    func generateMacroAnalysis(indicators: MacroIndicators) -> MacroAnalysis {
        var outlook: EconomicOutlook = .neutro
        var risks: [String] = []
        var opportunities: [String] = []
        var trend: Trend = .estavel

        // Análise da Selic
        if indicators.selic > 12 {
            risks.append("Juros elevados pressionam crédito e consumo")
            opportunities.append("Renda fixa oferece retornos atrativos")
        } else if indicators.selic < 8 {
            opportunities.append("Juros baixos favorecem renda variável")
            opportunities.append("Financiamentos mais acessíveis")
        }

        // Análise da Inflação
        if indicators.ipca > 6 {
            risks.append("Inflação acima da meta pode exigir juros mais altos")
            outlook = .cauteloso
        } else if indicators.ipca < 3 {
            opportunities.append("Inflação controlada abre espaço para cortes de juros")
            outlook = .otimista
        }

        // Análise do Câmbio
        if indicators.cambio > 5.5 {
            risks.append("Dólar elevado pressiona inflação importada")
            opportunities.append("Exportadoras se beneficiam de câmbio favorável")
        } else if indicators.cambio < 4.5 {
            opportunities.append("Real forte reduz custos de importação")
            risks.append("Competitividade das exportações pode ser afetada")
        }

        // Determina tendência geral
        if indicators.selic > 11 && indicators.ipca > 4.5 {
            trend = .baixa
            outlook = .cauteloso
        } else if indicators.selic < 10 && indicators.ipca < 4 {
            trend = .alta
            outlook = .otimista
        }

        let analysisText = generateAnalysisText(
            indicators: indicators,
            outlook: outlook,
            trend: trend
        )

        return MacroAnalysis(
            outlook: outlook,
            trend: trend,
            confidence: .moderada,
            risks: risks,
            opportunities: opportunities,
            analysisText: analysisText
        )
    }

    private func generateAnalysisText(
        indicators: MacroIndicators,
        outlook: EconomicOutlook,
        trend: Trend
    ) -> String {
        var text = "Cenário macroeconômico brasileiro apresenta "

        switch outlook {
        case .otimista:
            text += "perspectiva positiva. "
        case .neutro:
            text += "estabilidade relativa. "
        case .cauteloso:
            text += "pontos de atenção. "
        case .pessimista:
            text += "desafios significativos. "
        }

        text += String(format: "Taxa Selic em %.2f%% ", indicators.selic)

        if indicators.selic > 12 {
            text += "mantém atratividade da renda fixa. "
        } else if indicators.selic < 9 {
            text += "favorece ativos de risco. "
        } else {
            text += "em patamar neutro. "
        }

        text += String(format: "Inflação acumulada de %.2f%% ", indicators.ipca)

        if indicators.ipca > 4.5 {
            text += "requer monitoramento. "
        } else {
            text += "dentro da meta do BC. "
        }

        text += String(format: "Câmbio a R$ %.2f ", indicators.cambio)

        if indicators.cambio > 5.2 {
            text += "beneficia exportadores mas pressiona custos."
        } else {
            text += "em patamar equilibrado."
        }

        return text
    }
}

// MARK: - Supporting Types

struct MacroIndicators {
    let selic: Double
    let ipca: Double
    let cambio: Double
    let lastUpdated: Date
}

struct MacroAnalysis {
    let outlook: EconomicOutlook
    let trend: Trend
    let confidence: ConfidenceLevel
    let risks: [String]
    let opportunities: [String]
    let analysisText: String
}

enum MacroDataError: Error, LocalizedError {
    case parseError(String)
    case dataUnavailable

    var errorDescription: String? {
        switch self {
        case .parseError(let field):
            return "Erro ao processar \(field)"
        case .dataUnavailable:
            return "Dados macroeconômicos indisponíveis"
        }
    }
}
