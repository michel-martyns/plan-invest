import Foundation

// MARK: - News Service

actor NewsService {
    static let shared = NewsService()

    private let networkClient = NetworkClient.shared
    private var cachedNews: [NewsItem] = []
    private var lastFetch: Date?
    private let cacheValidityMinutes: Double = 15

    private init() {}

    // MARK: - Fetch Methods

    func fetchNews(forSectors sectors: [Sector]? = nil) async throws -> [NewsItem] {
        // Check cache validity
        if let lastFetch = lastFetch,
           Date().timeIntervalSince(lastFetch) < cacheValidityMinutes * 60,
           !cachedNews.isEmpty {
            if let sectors = sectors {
                return filterNews(cachedNews, bySectors: sectors)
            }
            return cachedNews
        }

        // Fetch from multiple sources
        async let economicNews = fetchEconomicNews()
        async let marketNews = fetchMarketNews()

        let allNews = await (try? economicNews) ?? [] + (await (try? marketNews) ?? [])

        // Process and classify news
        let processedNews = classifyAndScoreNews(allNews)

        // Update cache
        cachedNews = processedNews
        lastFetch = Date()

        if let sectors = sectors {
            return filterNews(processedNews, bySectors: sectors)
        }

        return processedNews
    }

    func fetchNewsForAsset(_ asset: Asset) async throws -> [NewsItem] {
        let allNews = try await fetchNews()

        return allNews.filter { news in
            // Match by sector
            if news.affectedSectors.contains(asset.sector) {
                return true
            }

            // Match by ticker mention in title
            if news.title.localizedCaseInsensitiveContains(asset.ticker) {
                return true
            }

            // Match by company name
            if news.title.localizedCaseInsensitiveContains(asset.name) {
                return true
            }

            return false
        }
    }

    // MARK: - Private Methods

    private func fetchEconomicNews() async throws -> [NewsItem] {
        // In production, integrate with NewsAPI, RSS feeds, etc.
        // For now, return sample data to demonstrate the structure
        return NewsItem.sampleNews.filter { $0.category == .economia || $0.category == .bancosCentrais }
    }

    private func fetchMarketNews() async throws -> [NewsItem] {
        return NewsItem.sampleNews.filter { $0.category == .empresas || $0.category == .mercados }
    }

    private func classifyAndScoreNews(_ news: [NewsItem]) -> [NewsItem] {
        // Classify impact and calculate relevance
        return news.sorted { $0.relevance > $1.relevance }
    }

    private func filterNews(_ news: [NewsItem], bySectors sectors: [Sector]) -> [NewsItem] {
        news.filter { newsItem in
            !Set(newsItem.affectedSectors).isDisjoint(with: Set(sectors))
        }
    }

    // MARK: - Impact Analysis

    func analyzeNewsImpact(on sectors: [Sector]) -> NewsImpactSummary {
        let relevantNews = cachedNews.filter { news in
            !Set(news.affectedSectors).isDisjoint(with: Set(sectors))
        }

        let positiveCount = relevantNews.filter { $0.impact == .positivo }.count
        let negativeCount = relevantNews.filter { $0.impact == .negativo }.count
        let neutralCount = relevantNews.filter { $0.impact == .neutro }.count

        let overallSentiment: ImpactLevel
        if positiveCount > negativeCount * 2 {
            overallSentiment = .positivo
        } else if negativeCount > positiveCount * 2 {
            overallSentiment = .negativo
        } else {
            overallSentiment = .neutro
        }

        let topNews = relevantNews.sorted { $0.relevance > $1.relevance }.prefix(3)

        return NewsImpactSummary(
            totalNews: relevantNews.count,
            positiveCount: positiveCount,
            negativeCount: negativeCount,
            neutralCount: neutralCount,
            overallSentiment: overallSentiment,
            topNews: Array(topNews),
            lastUpdated: lastFetch ?? Date()
        )
    }

    // MARK: - Keyword Search

    func searchNews(keyword: String) async -> [NewsItem] {
        if cachedNews.isEmpty {
            _ = try? await fetchNews()
        }

        return cachedNews.filter { news in
            news.title.localizedCaseInsensitiveContains(keyword) ||
            news.summary.localizedCaseInsensitiveContains(keyword)
        }
    }

    // MARK: - Cache Management

    func clearCache() {
        cachedNews.removeAll()
        lastFetch = nil
    }
}

// MARK: - Supporting Types

struct NewsImpactSummary {
    let totalNews: Int
    let positiveCount: Int
    let negativeCount: Int
    let neutralCount: Int
    let overallSentiment: ImpactLevel
    let topNews: [NewsItem]
    let lastUpdated: Date

    var sentimentDescription: String {
        switch overallSentiment {
        case .positivo:
            return "O noticiário atual é predominantemente positivo para os setores monitorados."
        case .neutro:
            return "O noticiário atual apresenta equilíbrio entre fatores positivos e negativos."
        case .negativo:
            return "O noticiário atual traz mais fatores de atenção para os setores monitorados."
        }
    }
}

// MARK: - News Endpoints

enum NewsEndpoint: APIEndpoint {
    case topHeadlines(country: String, category: String)
    case everything(query: String)

    var baseURL: String {
        "https://newsapi.org/v2"
    }

    var path: String {
        switch self {
        case .topHeadlines:
            return "/top-headlines"
        case .everything:
            return "/everything"
        }
    }

    var method: HTTPMethod { .get }

    var headers: [String: String]? {
        // In production, use secure API key storage
        ["X-Api-Key": "YOUR_NEWS_API_KEY"]
    }

    var queryItems: [URLQueryItem]? {
        switch self {
        case .topHeadlines(let country, let category):
            return [
                URLQueryItem(name: "country", value: country),
                URLQueryItem(name: "category", value: category)
            ]
        case .everything(let query):
            return [
                URLQueryItem(name: "q", value: query),
                URLQueryItem(name: "language", value: "pt"),
                URLQueryItem(name: "sortBy", value: "publishedAt")
            ]
        }
    }
}
