import Foundation
import SwiftData

// MARK: - Enums

enum ImpactLevel: String, Codable {
    case positivo = "Positivo"
    case neutro = "Neutro"
    case negativo = "Negativo"

    var color: String {
        switch self {
        case .positivo: return "green"
        case .neutro: return "blue"
        case .negativo: return "red"
        }
    }

    var icon: String {
        switch self {
        case .positivo: return "arrow.up.circle.fill"
        case .neutro: return "minus.circle.fill"
        case .negativo: return "arrow.down.circle.fill"
        }
    }
}

enum NewsCategory: String, Codable, CaseIterable {
    case economia = "Economia"
    case politica = "Política"
    case empresas = "Empresas"
    case internacional = "Internacional"
    case commodities = "Commodities"
    case bancosCentrais = "Bancos Centrais"
    case mercados = "Mercados"

    var icon: String {
        switch self {
        case .economia: return "chart.line.uptrend.xyaxis"
        case .politica: return "building.columns.fill"
        case .empresas: return "building.2.fill"
        case .internacional: return "globe"
        case .commodities: return "shippingbox.fill"
        case .bancosCentrais: return "banknote.fill"
        case .mercados: return "chart.bar.fill"
        }
    }
}

// MARK: - NewsItem Model

@Model
final class NewsItem {
    @Attribute(.unique) var id: String
    var title: String
    var source: String
    var url: String
    var publishedAt: Date
    var impactRaw: String
    var categoryRaw: String
    var affectedSectorsRaw: [String]
    var summary: String
    var relevance: Double
    var isRead: Bool

    // Computed properties
    var impact: ImpactLevel {
        get { ImpactLevel(rawValue: impactRaw) ?? .neutro }
        set { impactRaw = newValue.rawValue }
    }

    var category: NewsCategory {
        get { NewsCategory(rawValue: categoryRaw) ?? .economia }
        set { categoryRaw = newValue.rawValue }
    }

    var affectedSectors: [Sector] {
        get { affectedSectorsRaw.compactMap { Sector(rawValue: $0) } }
        set { affectedSectorsRaw = newValue.map { $0.rawValue } }
    }

    var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: publishedAt, relativeTo: Date())
    }

    var isRecent: Bool {
        let hourAgo = Calendar.current.date(byAdding: .hour, value: -1, to: Date()) ?? Date()
        return publishedAt > hourAgo
    }

    init(
        id: String = UUID().uuidString,
        title: String,
        source: String,
        url: String = "",
        publishedAt: Date = Date(),
        impact: ImpactLevel = .neutro,
        category: NewsCategory = .economia,
        affectedSectors: [Sector] = [],
        summary: String = "",
        relevance: Double = 0.5,
        isRead: Bool = false
    ) {
        self.id = id
        self.title = title
        self.source = source
        self.url = url
        self.publishedAt = publishedAt
        self.impactRaw = impact.rawValue
        self.categoryRaw = category.rawValue
        self.affectedSectorsRaw = affectedSectors.map { $0.rawValue }
        self.summary = summary
        self.relevance = relevance
        self.isRead = isRead
    }
}

// MARK: - Sample Data

extension NewsItem {
    static var sampleNews: [NewsItem] {
        [
            NewsItem(
                title: "Copom mantém Selic em 11,75% e sinaliza cautela",
                source: "Valor Econômico",
                publishedAt: Date().addingTimeInterval(-3600),
                impact: .neutro,
                category: .bancosCentrais,
                affectedSectors: [.financeiro, .imobiliario],
                summary: "Banco Central manteve a taxa básica de juros inalterada, em linha com expectativas do mercado. Comunicado indica cautela com cenário fiscal e inflação de serviços.",
                relevance: 0.95
            ),
            NewsItem(
                title: "China anuncia novo pacote de estímulos à economia",
                source: "Reuters",
                publishedAt: Date().addingTimeInterval(-7200),
                impact: .positivo,
                category: .internacional,
                affectedSectors: [.materiais, .petroleo, .agronegocio],
                summary: "Governo chinês anunciou medidas de estímulo fiscal e monetário para impulsionar crescimento. Commodities reagem positivamente às expectativas de maior demanda.",
                relevance: 0.88
            ),
            NewsItem(
                title: "Petrobras divulga resultados do 3T com lucro acima do esperado",
                source: "InfoMoney",
                publishedAt: Date().addingTimeInterval(-14400),
                impact: .positivo,
                category: .empresas,
                affectedSectors: [.petroleo],
                summary: "Estatal reportou lucro líquido de R$ 26,6 bilhões no trimestre, superando projeções dos analistas. Dividendos extraordinários em discussão.",
                relevance: 0.82
            ),
            NewsItem(
                title: "Congresso aprova nova regra fiscal com alterações",
                source: "Folha de S.Paulo",
                publishedAt: Date().addingTimeInterval(-28800),
                impact: .negativo,
                category: .politica,
                affectedSectors: [.financeiro, .utilidades],
                summary: "Texto aprovado inclui exceções que enfraquecem âncora fiscal. Mercado reage com cautela, pressionando juros futuros e real.",
                relevance: 0.90
            ),
            NewsItem(
                title: "Fed sinaliza possível pausa no ciclo de alta de juros",
                source: "Bloomberg",
                publishedAt: Date().addingTimeInterval(-43200),
                impact: .positivo,
                category: .bancosCentrais,
                affectedSectors: [.tecnologia, .consumo],
                summary: "Dirigentes do Federal Reserve indicam que taxa de juros pode ter atingido pico. Mercados emergentes se beneficiam com perspectiva de dólar mais fraco.",
                relevance: 0.85
            )
        ]
    }
}
