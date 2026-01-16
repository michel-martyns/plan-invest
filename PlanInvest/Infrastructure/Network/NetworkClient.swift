import Foundation

// MARK: - Network Errors

enum NetworkError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingError(Error)
    case networkUnavailable
    case rateLimited
    case unknown(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "URL inválida"
        case .invalidResponse:
            return "Resposta inválida do servidor"
        case .httpError(let code):
            return "Erro HTTP: \(code)"
        case .decodingError:
            return "Erro ao processar dados"
        case .networkUnavailable:
            return "Sem conexão com a internet"
        case .rateLimited:
            return "Limite de requisições atingido"
        case .unknown(let error):
            return "Erro: \(error.localizedDescription)"
        }
    }
}

// MARK: - HTTP Method

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
}

// MARK: - API Endpoint Protocol

protocol APIEndpoint {
    var baseURL: String { get }
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String]? { get }
    var queryItems: [URLQueryItem]? { get }
}

// MARK: - Network Client

actor NetworkClient {
    static let shared = NetworkClient()

    private let session: URLSession
    private let decoder: JSONDecoder
    private var cache: [String: CachedResponse] = [:]
    private let cacheValiditySeconds: TimeInterval = 600 // 10 minutos

    private struct CachedResponse {
        let data: Data
        let timestamp: Date
    }

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        config.waitsForConnectivity = true
        self.session = URLSession(configuration: config)

        self.decoder = JSONDecoder()
        self.decoder.dateDecodingStrategy = .iso8601
        self.decoder.keyDecodingStrategy = .convertFromSnakeCase
    }

    // MARK: - Public Methods

    func request<T: Decodable>(_ endpoint: APIEndpoint, type: T.Type) async throws -> T {
        let urlRequest = try buildRequest(from: endpoint)
        let cacheKey = urlRequest.url?.absoluteString ?? ""

        // Check cache
        if let cached = cache[cacheKey],
           Date().timeIntervalSince(cached.timestamp) < cacheValiditySeconds {
            return try decoder.decode(T.self, from: cached.data)
        }

        // Make request
        do {
            let (data, response) = try await session.data(for: urlRequest)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.invalidResponse
            }

            guard 200..<300 ~= httpResponse.statusCode else {
                if httpResponse.statusCode == 429 {
                    throw NetworkError.rateLimited
                }
                throw NetworkError.httpError(statusCode: httpResponse.statusCode)
            }

            // Cache response
            cache[cacheKey] = CachedResponse(data: data, timestamp: Date())

            return try decoder.decode(T.self, from: data)
        } catch let error as DecodingError {
            throw NetworkError.decodingError(error)
        } catch let error as NetworkError {
            throw error
        } catch {
            throw NetworkError.unknown(error)
        }
    }

    func clearCache() {
        cache.removeAll()
    }

    func clearExpiredCache() {
        let now = Date()
        cache = cache.filter { now.timeIntervalSince($0.value.timestamp) < cacheValiditySeconds }
    }

    // MARK: - Private Methods

    private func buildRequest(from endpoint: APIEndpoint) throws -> URLRequest {
        guard var urlComponents = URLComponents(string: endpoint.baseURL + endpoint.path) else {
            throw NetworkError.invalidURL
        }

        urlComponents.queryItems = endpoint.queryItems

        guard let url = urlComponents.url else {
            throw NetworkError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue

        endpoint.headers?.forEach { key, value in
            request.setValue(value, forHTTPHeaderField: key)
        }

        return request
    }
}

// MARK: - Yahoo Finance Endpoints

enum YahooFinanceEndpoint: APIEndpoint {
    case quote(symbols: [String])
    case chart(symbol: String, range: String, interval: String)
    case fundamentals(symbol: String)

    var baseURL: String {
        "https://query1.finance.yahoo.com"
    }

    var path: String {
        switch self {
        case .quote:
            return "/v7/finance/quote"
        case .chart(let symbol, _, _):
            return "/v8/finance/chart/\(symbol)"
        case .fundamentals(let symbol):
            return "/v10/finance/quoteSummary/\(symbol)"
        }
    }

    var method: HTTPMethod { .get }

    var headers: [String: String]? {
        ["Accept": "application/json"]
    }

    var queryItems: [URLQueryItem]? {
        switch self {
        case .quote(let symbols):
            return [
                URLQueryItem(name: "symbols", value: symbols.joined(separator: ",")),
                URLQueryItem(name: "fields", value: "regularMarketPrice,regularMarketChange,regularMarketChangePercent,regularMarketPreviousClose,regularMarketVolume,marketCap")
            ]
        case .chart(_, let range, let interval):
            return [
                URLQueryItem(name: "range", value: range),
                URLQueryItem(name: "interval", value: interval),
                URLQueryItem(name: "includePrePost", value: "false")
            ]
        case .fundamentals:
            return [
                URLQueryItem(name: "modules", value: "defaultKeyStatistics,financialData,summaryDetail")
            ]
        }
    }
}

// MARK: - BCB (Banco Central) Endpoints

enum BCBEndpoint: APIEndpoint {
    case selic
    case ipca
    case cambio
    case pib
    case expectativas

    var baseURL: String {
        "https://api.bcb.gov.br/dados/serie/bcdata.sgs"
    }

    var path: String {
        switch self {
        case .selic:
            return ".432/dados/ultimos/1"
        case .ipca:
            return ".433/dados/ultimos/12"
        case .cambio:
            return ".1/dados/ultimos/1"
        case .pib:
            return ".4380/dados/ultimos/4"
        case .expectativas:
            return ""
        }
    }

    var method: HTTPMethod { .get }

    var headers: [String: String]? {
        ["Accept": "application/json"]
    }

    var queryItems: [URLQueryItem]? {
        [URLQueryItem(name: "formato", value: "json")]
    }
}
