import Foundation

// MARK: - Yahoo Finance Response Models

struct YahooQuoteResponse: Decodable {
    let quoteResponse: QuoteResponse

    struct QuoteResponse: Decodable {
        let result: [QuoteResult]
        let error: String?
    }

    struct QuoteResult: Decodable {
        let symbol: String
        let regularMarketPrice: Double?
        let regularMarketPreviousClose: Double?
        let regularMarketChange: Double?
        let regularMarketChangePercent: Double?
        let regularMarketVolume: Int?
        let marketCap: Double?
        let shortName: String?
        let longName: String?
    }
}

struct YahooChartResponse: Decodable {
    let chart: ChartData

    struct ChartData: Decodable {
        let result: [ChartResult]?
        let error: ChartError?
    }

    struct ChartResult: Decodable {
        let timestamp: [Int]?
        let indicators: Indicators?
    }

    struct Indicators: Decodable {
        let quote: [Quote]?
    }

    struct Quote: Decodable {
        let close: [Double?]?
        let open: [Double?]?
        let high: [Double?]?
        let low: [Double?]?
        let volume: [Int?]?
    }

    struct ChartError: Decodable {
        let code: String?
        let description: String?
    }
}

struct YahooFundamentalsResponse: Decodable {
    let quoteSummary: QuoteSummary

    struct QuoteSummary: Decodable {
        let result: [FundamentalResult]?
        let error: String?
    }

    struct FundamentalResult: Decodable {
        let defaultKeyStatistics: KeyStatistics?
        let financialData: FinancialData?
        let summaryDetail: SummaryDetail?
    }

    struct KeyStatistics: Decodable {
        let priceToBook: ValueContainer?
        let enterpriseToEbitda: ValueContainer?
        let forwardPE: ValueContainer?
        let trailingEps: ValueContainer?
        let beta: ValueContainer?
    }

    struct FinancialData: Decodable {
        let returnOnEquity: ValueContainer?
        let returnOnAssets: ValueContainer?
        let debtToEquity: ValueContainer?
        let currentRatio: ValueContainer?
        let profitMargins: ValueContainer?
        let grossMargins: ValueContainer?
        let operatingMargins: ValueContainer?
        let revenueGrowth: ValueContainer?
        let earningsGrowth: ValueContainer?
    }

    struct SummaryDetail: Decodable {
        let trailingPE: ValueContainer?
        let forwardPE: ValueContainer?
        let dividendYield: ValueContainer?
        let payoutRatio: ValueContainer?
        let priceToSalesTrailing12Months: ValueContainer?
    }

    struct ValueContainer: Decodable {
        let raw: Double?
        let fmt: String?
    }
}

// MARK: - Market Data Service

actor MarketDataService {
    static let shared = MarketDataService()

    private let networkClient = NetworkClient.shared

    private init() {}

    // MARK: - Quote Methods

    func fetchQuotes(symbols: [String]) async throws -> [String: QuoteData] {
        let brazilianSymbols = symbols.map { $0.hasSuffix(".SA") ? $0 : "\($0).SA" }

        let endpoint = YahooFinanceEndpoint.quote(symbols: brazilianSymbols)
        let response = try await networkClient.request(endpoint, type: YahooQuoteResponse.self)

        var quotes: [String: QuoteData] = [:]

        for result in response.quoteResponse.result {
            let ticker = result.symbol.replacingOccurrences(of: ".SA", with: "")
            quotes[ticker] = QuoteData(
                ticker: ticker,
                price: result.regularMarketPrice ?? 0,
                previousClose: result.regularMarketPreviousClose ?? 0,
                change: result.regularMarketChange ?? 0,
                changePercent: result.regularMarketChangePercent ?? 0,
                volume: result.regularMarketVolume ?? 0,
                marketCap: result.marketCap
            )
        }

        return quotes
    }

    func fetchQuote(symbol: String) async throws -> QuoteData {
        let quotes = try await fetchQuotes(symbols: [symbol])
        guard let quote = quotes[symbol] else {
            throw MarketDataError.symbolNotFound(symbol)
        }
        return quote
    }

    // MARK: - Historical Data Methods

    func fetchHistoricalPrices(
        symbol: String,
        range: HistoricalRange = .oneYear,
        interval: HistoricalInterval = .daily
    ) async throws -> [PricePoint] {
        let brazilianSymbol = symbol.hasSuffix(".SA") ? symbol : "\(symbol).SA"

        let endpoint = YahooFinanceEndpoint.chart(
            symbol: brazilianSymbol,
            range: range.rawValue,
            interval: interval.rawValue
        )

        let response = try await networkClient.request(endpoint, type: YahooChartResponse.self)

        guard let result = response.chart.result?.first,
              let timestamps = result.timestamp,
              let closes = result.indicators?.quote?.first?.close else {
            throw MarketDataError.noDataAvailable
        }

        var pricePoints: [PricePoint] = []

        for (index, timestamp) in timestamps.enumerated() {
            if let close = closes[safe: index] ?? nil {
                pricePoints.append(PricePoint(
                    date: Date(timeIntervalSince1970: TimeInterval(timestamp)),
                    close: close
                ))
            }
        }

        return pricePoints
    }

    // MARK: - Fundamentals Methods

    func fetchFundamentals(symbol: String) async throws -> FundamentalData {
        let brazilianSymbol = symbol.hasSuffix(".SA") ? symbol : "\(symbol).SA"

        let endpoint = YahooFinanceEndpoint.fundamentals(symbol: brazilianSymbol)
        let response = try await networkClient.request(endpoint, type: YahooFundamentalsResponse.self)

        guard let result = response.quoteSummary.result?.first else {
            throw MarketDataError.noDataAvailable
        }

        return FundamentalData(
            priceToEarnings: result.summaryDetail?.trailingPE?.raw,
            priceToBook: result.defaultKeyStatistics?.priceToBook?.raw,
            dividendYield: result.summaryDetail?.dividendYield?.raw.map { $0 * 100 },
            returnOnEquity: result.financialData?.returnOnEquity?.raw.map { $0 * 100 },
            debtToEquity: result.financialData?.debtToEquity?.raw,
            profitMargin: result.financialData?.profitMargins?.raw.map { $0 * 100 },
            revenueGrowth: result.financialData?.revenueGrowth?.raw.map { $0 * 100 },
            earningsGrowth: result.financialData?.earningsGrowth?.raw.map { $0 * 100 },
            beta: result.defaultKeyStatistics?.beta?.raw
        )
    }
}

// MARK: - Supporting Types

struct QuoteData {
    let ticker: String
    let price: Double
    let previousClose: Double
    let change: Double
    let changePercent: Double
    let volume: Int
    let marketCap: Double?

    var formattedPrice: String {
        String(format: "R$ %.2f", price)
    }

    var formattedChange: String {
        let sign = changePercent >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f", changePercent))%"
    }
}

struct PricePoint: Identifiable {
    let id = UUID()
    let date: Date
    let close: Double
}

struct FundamentalData {
    let priceToEarnings: Double?
    let priceToBook: Double?
    let dividendYield: Double?
    let returnOnEquity: Double?
    let debtToEquity: Double?
    let profitMargin: Double?
    let revenueGrowth: Double?
    let earningsGrowth: Double?
    let beta: Double?
}

enum HistoricalRange: String {
    case oneMonth = "1mo"
    case threeMonths = "3mo"
    case sixMonths = "6mo"
    case oneYear = "1y"
    case twoYears = "2y"
    case fiveYears = "5y"
}

enum HistoricalInterval: String {
    case daily = "1d"
    case weekly = "1wk"
    case monthly = "1mo"
}

enum MarketDataError: Error, LocalizedError {
    case symbolNotFound(String)
    case noDataAvailable
    case apiError(String)

    var errorDescription: String? {
        switch self {
        case .symbolNotFound(let symbol):
            return "Símbolo não encontrado: \(symbol)"
        case .noDataAvailable:
            return "Dados não disponíveis"
        case .apiError(let message):
            return "Erro da API: \(message)"
        }
    }
}

// MARK: - Array Safe Subscript

extension Array {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
