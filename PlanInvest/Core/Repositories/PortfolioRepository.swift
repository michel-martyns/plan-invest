import Foundation
import SwiftData

// MARK: - Portfolio Repository Protocol

protocol PortfolioRepositoryProtocol {
    func fetchAssets() async throws -> [Asset]
    func fetchAsset(byTicker ticker: String) async throws -> Asset?
    func addAsset(_ asset: Asset) async throws
    func updateAsset(_ asset: Asset) async throws
    func deleteAsset(_ asset: Asset) async throws
    func deleteAsset(byTicker ticker: String) async throws

    func fetchMacroScenario() async throws -> MacroScenario?
    func saveMacroScenario(_ scenario: MacroScenario) async throws

    func fetchNews(limit: Int) async throws -> [NewsItem]
    func saveNews(_ news: [NewsItem]) async throws
    func clearOldNews(olderThan days: Int) async throws
}

// MARK: - Portfolio Repository

@ModelActor
actor PortfolioRepository: PortfolioRepositoryProtocol {

    // MARK: - Asset Methods

    func fetchAssets() async throws -> [Asset] {
        let descriptor = FetchDescriptor<Asset>(
            sortBy: [SortDescriptor(\.ticker)]
        )
        return try modelContext.fetch(descriptor)
    }

    func fetchWatchedAssets() async throws -> [Asset] {
        let predicate = #Predicate<Asset> { $0.isWatched }
        let descriptor = FetchDescriptor<Asset>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.ticker)]
        )
        return try modelContext.fetch(descriptor)
    }

    func fetchAsset(byTicker ticker: String) async throws -> Asset? {
        let predicate = #Predicate<Asset> { $0.ticker == ticker }
        let descriptor = FetchDescriptor<Asset>(predicate: predicate)
        return try modelContext.fetch(descriptor).first
    }

    func fetchAssets(byStatus status: HealthStatus) async throws -> [Asset] {
        let statusRaw = status.rawValue
        let predicate = #Predicate<Asset> { $0.statusRaw == statusRaw }
        let descriptor = FetchDescriptor<Asset>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.fundamentalScore, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    func fetchAssets(bySector sector: Sector) async throws -> [Asset] {
        let sectorRaw = sector.rawValue
        let predicate = #Predicate<Asset> { $0.sectorRaw == sectorRaw }
        let descriptor = FetchDescriptor<Asset>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.ticker)]
        )
        return try modelContext.fetch(descriptor)
    }

    func addAsset(_ asset: Asset) async throws {
        modelContext.insert(asset)
        try modelContext.save()
    }

    func updateAsset(_ asset: Asset) async throws {
        asset.lastUpdated = Date()
        try modelContext.save()
    }

    func deleteAsset(_ asset: Asset) async throws {
        modelContext.delete(asset)
        try modelContext.save()
    }

    func deleteAsset(byTicker ticker: String) async throws {
        if let asset = try await fetchAsset(byTicker: ticker) {
            modelContext.delete(asset)
            try modelContext.save()
        }
    }

    // MARK: - Macro Scenario Methods

    func fetchMacroScenario() async throws -> MacroScenario? {
        let descriptor = FetchDescriptor<MacroScenario>(
            sortBy: [SortDescriptor(\.lastUpdated, order: .reverse)]
        )
        return try modelContext.fetch(descriptor).first
    }

    func saveMacroScenario(_ scenario: MacroScenario) async throws {
        // Remove old scenarios
        let oldScenarios = try modelContext.fetch(FetchDescriptor<MacroScenario>())
        for old in oldScenarios {
            modelContext.delete(old)
        }

        modelContext.insert(scenario)
        try modelContext.save()
    }

    // MARK: - News Methods

    func fetchNews(limit: Int = 50) async throws -> [NewsItem] {
        var descriptor = FetchDescriptor<NewsItem>(
            sortBy: [SortDescriptor(\.publishedAt, order: .reverse)]
        )
        descriptor.fetchLimit = limit
        return try modelContext.fetch(descriptor)
    }

    func fetchNews(byCategory category: NewsCategory, limit: Int = 20) async throws -> [NewsItem] {
        let categoryRaw = category.rawValue
        let predicate = #Predicate<NewsItem> { $0.categoryRaw == categoryRaw }
        var descriptor = FetchDescriptor<NewsItem>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.publishedAt, order: .reverse)]
        )
        descriptor.fetchLimit = limit
        return try modelContext.fetch(descriptor)
    }

    func fetchNews(byImpact impact: ImpactLevel, limit: Int = 20) async throws -> [NewsItem] {
        let impactRaw = impact.rawValue
        let predicate = #Predicate<NewsItem> { $0.impactRaw == impactRaw }
        var descriptor = FetchDescriptor<NewsItem>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.publishedAt, order: .reverse)]
        )
        descriptor.fetchLimit = limit
        return try modelContext.fetch(descriptor)
    }

    func saveNews(_ news: [NewsItem]) async throws {
        for item in news {
            // Check if news already exists
            let existingPredicate = #Predicate<NewsItem> { $0.id == item.id }
            let existingDescriptor = FetchDescriptor<NewsItem>(predicate: existingPredicate)
            let existing = try modelContext.fetch(existingDescriptor)

            if existing.isEmpty {
                modelContext.insert(item)
            }
        }
        try modelContext.save()
    }

    func clearOldNews(olderThan days: Int = 7) async throws {
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        let predicate = #Predicate<NewsItem> { $0.publishedAt < cutoffDate }
        let descriptor = FetchDescriptor<NewsItem>(predicate: predicate)
        let oldNews = try modelContext.fetch(descriptor)

        for news in oldNews {
            modelContext.delete(news)
        }
        try modelContext.save()
    }

    func markNewsAsRead(_ newsId: String) async throws {
        let predicate = #Predicate<NewsItem> { $0.id == newsId }
        let descriptor = FetchDescriptor<NewsItem>(predicate: predicate)
        if let news = try modelContext.fetch(descriptor).first {
            news.isRead = true
            try modelContext.save()
        }
    }

    // MARK: - Statistics

    func getPortfolioStats() async throws -> PortfolioStats {
        let assets = try await fetchAssets()

        let totalAssets = assets.count
        let healthyCount = assets.filter { $0.status == .saudavel }.count
        let attentionCount = assets.filter { $0.status == .atencao }.count
        let riskCount = assets.filter { $0.status == .risco }.count

        let averageScore = assets.isEmpty ? 0 : assets.reduce(0) { $0 + $1.overallScore } / Double(assets.count)

        let sectorDistribution = Dictionary(grouping: assets) { $0.sector }
            .mapValues { $0.count }

        let typeDistribution = Dictionary(grouping: assets) { $0.type }
            .mapValues { $0.count }

        return PortfolioStats(
            totalAssets: totalAssets,
            healthyCount: healthyCount,
            attentionCount: attentionCount,
            riskCount: riskCount,
            averageScore: averageScore,
            sectorDistribution: sectorDistribution,
            typeDistribution: typeDistribution
        )
    }
}

// MARK: - Portfolio Stats

struct PortfolioStats {
    let totalAssets: Int
    let healthyCount: Int
    let attentionCount: Int
    let riskCount: Int
    let averageScore: Double
    let sectorDistribution: [Sector: Int]
    let typeDistribution: [AssetType: Int]

    var healthyPercentage: Double {
        guard totalAssets > 0 else { return 0 }
        return Double(healthyCount) / Double(totalAssets) * 100
    }

    var attentionPercentage: Double {
        guard totalAssets > 0 else { return 0 }
        return Double(attentionCount) / Double(totalAssets) * 100
    }

    var riskPercentage: Double {
        guard totalAssets > 0 else { return 0 }
        return Double(riskCount) / Double(totalAssets) * 100
    }

    var overallStatus: HealthStatus {
        if averageScore >= 70 {
            return .saudavel
        } else if averageScore >= 50 {
            return .atencao
        } else {
            return .risco
        }
    }
}
