import Foundation
import SwiftData

// MARK: - Enums

enum Trend: String, Codable {
    case alta = "Alta"
    case estavel = "Estável"
    case baixa = "Baixa"

    var icon: String {
        switch self {
        case .alta: return "arrow.up.right"
        case .estavel: return "arrow.right"
        case .baixa: return "arrow.down.right"
        }
    }

    var color: String {
        switch self {
        case .alta: return "green"
        case .estavel: return "blue"
        case .baixa: return "red"
        }
    }
}

enum ConfidenceLevel: String, Codable {
    case alta = "Alta"
    case moderada = "Moderada"
    case baixa = "Baixa"

    var percentage: String {
        switch self {
        case .alta: return "80-90%"
        case .moderada: return "60-80%"
        case .baixa: return "40-60%"
        }
    }
}

enum EconomicOutlook: String, Codable {
    case otimista = "Otimista"
    case neutro = "Neutro"
    case cauteloso = "Cauteloso"
    case pessimista = "Pessimista"

    var color: String {
        switch self {
        case .otimista: return "green"
        case .neutro: return "blue"
        case .cauteloso: return "yellow"
        case .pessimista: return "red"
        }
    }

    var icon: String {
        switch self {
        case .otimista: return "sun.max.fill"
        case .neutro: return "cloud.sun.fill"
        case .cauteloso: return "cloud.fill"
        case .pessimista: return "cloud.rain.fill"
        }
    }
}

// MARK: - MacroScenario Model

@Model
final class MacroScenario {
    @Attribute(.unique) var id: String

    // Indicadores principais
    var selic: Double                    // Taxa Selic (%)
    var ipca: Double                     // IPCA acumulado 12m (%)
    var cambio: Double                   // USD/BRL
    var pib: Double                      // Crescimento PIB (%)
    var riscoBrasil: Int                 // CDS Brasil (pontos)
    var desemprego: Double               // Taxa de desemprego (%)

    // Indicadores internacionais
    var fedFundsRate: Double             // Taxa Fed (%)
    var sp500Change: Double              // Variação S&P 500 (%)
    var dxyIndex: Double                 // Índice Dólar

    // Análise
    var trendRaw: String
    var confiancaRaw: String
    var outlookRaw: String
    var analise: String
    var riscosPrincipais: [String]
    var oportunidades: [String]

    // Projeções
    var selicProjetada: Double
    var ipcaProjetado: Double
    var cambioProjetado: Double

    var lastUpdated: Date

    // Computed properties
    var trend: Trend {
        get { Trend(rawValue: trendRaw) ?? .estavel }
        set { trendRaw = newValue.rawValue }
    }

    var confianca: ConfidenceLevel {
        get { ConfidenceLevel(rawValue: confiancaRaw) ?? .moderada }
        set { confiancaRaw = newValue.rawValue }
    }

    var outlook: EconomicOutlook {
        get { EconomicOutlook(rawValue: outlookRaw) ?? .neutro }
        set { outlookRaw = newValue.rawValue }
    }

    var selicDescription: String {
        if selic > 12 {
            return "Elevada - Favorece renda fixa"
        } else if selic > 8 {
            return "Moderada - Equilíbrio entre classes"
        } else {
            return "Baixa - Favorece renda variável"
        }
    }

    var inflationStatus: String {
        if ipca > 6 {
            return "Acima da meta - Pressão inflacionária"
        } else if ipca > 4.5 {
            return "No limite superior da meta"
        } else if ipca > 3 {
            return "Dentro da meta"
        } else {
            return "Abaixo da meta - Espaço para cortes"
        }
    }

    init(
        id: String = UUID().uuidString,
        selic: Double = 0,
        ipca: Double = 0,
        cambio: Double = 0,
        pib: Double = 0,
        riscoBrasil: Int = 0,
        desemprego: Double = 0,
        fedFundsRate: Double = 0,
        sp500Change: Double = 0,
        dxyIndex: Double = 0,
        trend: Trend = .estavel,
        confianca: ConfidenceLevel = .moderada,
        outlook: EconomicOutlook = .neutro,
        analise: String = "",
        riscosPrincipais: [String] = [],
        oportunidades: [String] = [],
        selicProjetada: Double = 0,
        ipcaProjetado: Double = 0,
        cambioProjetado: Double = 0
    ) {
        self.id = id
        self.selic = selic
        self.ipca = ipca
        self.cambio = cambio
        self.pib = pib
        self.riscoBrasil = riscoBrasil
        self.desemprego = desemprego
        self.fedFundsRate = fedFundsRate
        self.sp500Change = sp500Change
        self.dxyIndex = dxyIndex
        self.trendRaw = trend.rawValue
        self.confiancaRaw = confianca.rawValue
        self.outlookRaw = outlook.rawValue
        self.analise = analise
        self.riscosPrincipais = riscosPrincipais
        self.oportunidades = oportunidades
        self.selicProjetada = selicProjetada
        self.ipcaProjetado = ipcaProjetado
        self.cambioProjetado = cambioProjetado
        self.lastUpdated = Date()
    }
}

// MARK: - Sample Data

extension MacroScenario {
    static var sample: MacroScenario {
        MacroScenario(
            selic: 11.75,
            ipca: 4.62,
            cambio: 4.95,
            pib: 2.9,
            riscoBrasil: 158,
            desemprego: 7.8,
            fedFundsRate: 5.25,
            sp500Change: 12.5,
            dxyIndex: 104.2,
            trend: .estavel,
            confianca: .moderada,
            outlook: .neutro,
            analise: "Cenário macroeconômico brasileiro apresenta estabilidade relativa. Inflação controlada dentro da meta permite ciclo de corte de juros. Risco fiscal permanece como principal ponto de atenção. Mercado externo favorável com Fed sinalizando pausa no aperto monetário.",
            riscosPrincipais: [
                "Risco fiscal: Pressão por aumento de gastos públicos",
                "China: Desaceleração pode impactar commodities",
                "Geopolítica: Tensões podem afetar fluxo de capitais"
            ],
            oportunidades: [
                "Ciclo de corte de juros favorece ativos de risco",
                "Valuations atrativos em setores defensivos",
                "FIIs se beneficiam de juros menores"
            ],
            selicProjetada: 10.0,
            ipcaProjetado: 4.0,
            cambioProjetado: 5.10
        )
    }
}
