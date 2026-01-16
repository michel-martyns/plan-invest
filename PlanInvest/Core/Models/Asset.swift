import Foundation
import SwiftData

// MARK: - Enums

enum AssetType: String, Codable, CaseIterable {
    case acao = "Ação"
    case fii = "FII"
    case etf = "ETF"
    case rendaFixa = "Renda Fixa"

    var icon: String {
        switch self {
        case .acao: return "building.2.fill"
        case .fii: return "building.fill"
        case .etf: return "chart.bar.fill"
        case .rendaFixa: return "banknote.fill"
        }
    }
}

enum Sector: String, Codable, CaseIterable {
    case financeiro = "Financeiro"
    case energia = "Energia"
    case consumo = "Consumo"
    case saude = "Saúde"
    case tecnologia = "Tecnologia"
    case industrial = "Industrial"
    case materiais = "Materiais Básicos"
    case utilidades = "Utilidades"
    case imobiliario = "Imobiliário"
    case comunicacao = "Comunicação"
    case petroleo = "Petróleo e Gás"
    case agronegocio = "Agronegócio"
    case varejo = "Varejo"
    case outros = "Outros"

    var color: String {
        switch self {
        case .financeiro: return "blue"
        case .energia: return "yellow"
        case .consumo: return "orange"
        case .saude: return "red"
        case .tecnologia: return "purple"
        case .industrial: return "gray"
        case .materiais: return "brown"
        case .utilidades: return "green"
        case .imobiliario: return "cyan"
        case .comunicacao: return "indigo"
        case .petroleo: return "black"
        case .agronegocio: return "mint"
        case .varejo: return "pink"
        case .outros: return "secondary"
        }
    }
}

enum HealthStatus: String, Codable {
    case saudavel = "Saudável"
    case atencao = "Atenção"
    case risco = "Risco"

    var color: String {
        switch self {
        case .saudavel: return "green"
        case .atencao: return "yellow"
        case .risco: return "red"
        }
    }

    var icon: String {
        switch self {
        case .saudavel: return "checkmark.circle.fill"
        case .atencao: return "exclamationmark.triangle.fill"
        case .risco: return "xmark.octagon.fill"
        }
    }
}

enum ExposureLevel: String, Codable {
    case baixa = "Baixa"
    case moderada = "Moderada"
    case alta = "Alta"

    var value: Double {
        switch self {
        case .baixa: return 0.25
        case .moderada: return 0.5
        case .alta: return 0.75
        }
    }
}

// MARK: - Asset Model

@Model
final class Asset {
    @Attribute(.unique) var id: String
    var ticker: String
    var name: String
    var typeRaw: String
    var sectorRaw: String
    var statusRaw: String
    var currentPrice: Double
    var previousClose: Double
    var fundamentalScore: Double
    var consistencyScore: Double
    var macroExposureRaw: String
    var externalDependencyRaw: String
    var analysis: String
    var lastUpdated: Date
    var isWatched: Bool

    // Dados fundamentalistas
    var priceToEarnings: Double?      // P/L
    var priceToBook: Double?          // P/VP
    var dividendYield: Double?        // DY
    var returnOnEquity: Double?       // ROE
    var debtToEquity: Double?         // Dívida/PL
    var netMargin: Double?            // Margem Líquida

    // Computed properties
    var type: AssetType {
        get { AssetType(rawValue: typeRaw) ?? .acao }
        set { typeRaw = newValue.rawValue }
    }

    var sector: Sector {
        get { Sector(rawValue: sectorRaw) ?? .outros }
        set { sectorRaw = newValue.rawValue }
    }

    var status: HealthStatus {
        get { HealthStatus(rawValue: statusRaw) ?? .atencao }
        set { statusRaw = newValue.rawValue }
    }

    var macroExposure: ExposureLevel {
        get { ExposureLevel(rawValue: macroExposureRaw) ?? .moderada }
        set { macroExposureRaw = newValue.rawValue }
    }

    var externalDependency: ExposureLevel {
        get { ExposureLevel(rawValue: externalDependencyRaw) ?? .moderada }
        set { externalDependencyRaw = newValue.rawValue }
    }

    var priceChange: Double {
        guard previousClose > 0 else { return 0 }
        return ((currentPrice - previousClose) / previousClose) * 100
    }

    var overallScore: Double {
        (fundamentalScore * 0.4) + (consistencyScore * 0.3) +
        ((1 - macroExposure.value) * 100 * 0.2) +
        ((1 - externalDependency.value) * 100 * 0.1)
    }

    init(
        id: String = UUID().uuidString,
        ticker: String,
        name: String,
        type: AssetType,
        sector: Sector,
        status: HealthStatus = .atencao,
        currentPrice: Double = 0,
        previousClose: Double = 0,
        fundamentalScore: Double = 50,
        consistencyScore: Double = 50,
        macroExposure: ExposureLevel = .moderada,
        externalDependency: ExposureLevel = .moderada,
        analysis: String = "",
        isWatched: Bool = true
    ) {
        self.id = id
        self.ticker = ticker
        self.name = name
        self.typeRaw = type.rawValue
        self.sectorRaw = sector.rawValue
        self.statusRaw = status.rawValue
        self.currentPrice = currentPrice
        self.previousClose = previousClose
        self.fundamentalScore = fundamentalScore
        self.consistencyScore = consistencyScore
        self.macroExposureRaw = macroExposure.rawValue
        self.externalDependencyRaw = externalDependency.rawValue
        self.analysis = analysis
        self.lastUpdated = Date()
        self.isWatched = isWatched
    }
}

// MARK: - Sample Data

extension Asset {
    static var sampleAssets: [Asset] {
        [
            Asset(
                ticker: "ITUB4",
                name: "Itaú Unibanco",
                type: .acao,
                sector: .financeiro,
                status: .saudavel,
                currentPrice: 32.45,
                previousClose: 32.10,
                fundamentalScore: 82,
                consistencyScore: 88,
                macroExposure: .moderada,
                externalDependency: .baixa,
                analysis: "Itaú mantém fundamentos sólidos com ROE consistentemente acima de 18%. Carteira de crédito saudável com inadimplência controlada. Dividend yield atrativo e recorrente."
            ),
            Asset(
                ticker: "VALE3",
                name: "Vale",
                type: .acao,
                sector: .materiais,
                status: .atencao,
                currentPrice: 68.20,
                previousClose: 69.50,
                fundamentalScore: 75,
                consistencyScore: 65,
                macroExposure: .alta,
                externalDependency: .alta,
                analysis: "Vale apresenta fundamentos sólidos, porém alta exposição ao preço do minério de ferro e demanda chinesa. Monitorar desaceleração da China e políticas de estímulo."
            ),
            Asset(
                ticker: "HGLG11",
                name: "CSHG Logística",
                type: .fii,
                sector: .imobiliario,
                status: .saudavel,
                currentPrice: 158.90,
                previousClose: 158.45,
                fundamentalScore: 78,
                consistencyScore: 85,
                macroExposure: .baixa,
                externalDependency: .baixa,
                analysis: "FII logístico com portfólio diversificado e contratos de longo prazo. Vacância controlada e inquilinos de qualidade. Rendimentos consistentes."
            ),
            Asset(
                ticker: "BOVA11",
                name: "iShares Ibovespa",
                type: .etf,
                sector: .outros,
                status: .atencao,
                currentPrice: 112.30,
                previousClose: 113.10,
                fundamentalScore: 70,
                consistencyScore: 75,
                macroExposure: .alta,
                externalDependency: .moderada,
                analysis: "ETF que replica o Ibovespa. Exposição ampla ao mercado brasileiro. Performance atrelada ao cenário macroeconômico nacional."
            )
        ]
    }
}
