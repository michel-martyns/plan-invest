import XCTest
@testable import PlanInvest

final class AssetModelTests: XCTestCase {

    // MARK: - Asset Creation Tests

    func testAssetCreation() {
        let asset = Asset(
            ticker: "ITUB4",
            name: "Itaú Unibanco",
            type: .acao,
            sector: .financeiro
        )

        XCTAssertEqual(asset.ticker, "ITUB4")
        XCTAssertEqual(asset.name, "Itaú Unibanco")
        XCTAssertEqual(asset.type, .acao)
        XCTAssertEqual(asset.sector, .financeiro)
        XCTAssertEqual(asset.status, .atencao) // Default
        XCTAssertTrue(asset.isWatched)
    }

    func testAssetTypeIcon() {
        XCTAssertEqual(AssetType.acao.icon, "building.2.fill")
        XCTAssertEqual(AssetType.fii.icon, "building.fill")
        XCTAssertEqual(AssetType.etf.icon, "chart.bar.fill")
        XCTAssertEqual(AssetType.rendaFixa.icon, "banknote.fill")
    }

    func testHealthStatusColor() {
        XCTAssertEqual(HealthStatus.saudavel.color, "green")
        XCTAssertEqual(HealthStatus.atencao.color, "yellow")
        XCTAssertEqual(HealthStatus.risco.color, "red")
    }

    func testPriceChangeCalculation() {
        let asset = Asset(
            ticker: "TEST4",
            name: "Test",
            type: .acao,
            sector: .outros,
            currentPrice: 110,
            previousClose: 100
        )

        XCTAssertEqual(asset.priceChange, 10.0, accuracy: 0.01)
    }

    func testPriceChangeNegative() {
        let asset = Asset(
            ticker: "TEST4",
            name: "Test",
            type: .acao,
            sector: .outros,
            currentPrice: 90,
            previousClose: 100
        )

        XCTAssertEqual(asset.priceChange, -10.0, accuracy: 0.01)
    }

    func testPriceChangeZeroPreviousClose() {
        let asset = Asset(
            ticker: "TEST4",
            name: "Test",
            type: .acao,
            sector: .outros,
            currentPrice: 100,
            previousClose: 0
        )

        XCTAssertEqual(asset.priceChange, 0)
    }

    func testOverallScoreCalculation() {
        let asset = Asset(
            ticker: "TEST4",
            name: "Test",
            type: .acao,
            sector: .outros,
            fundamentalScore: 80,
            consistencyScore: 70,
            macroExposure: .baixa,
            externalDependency: .baixa
        )

        // Expected: 80*0.4 + 70*0.3 + (1-0.25)*100*0.2 + (1-0.25)*100*0.1
        // = 32 + 21 + 15 + 7.5 = 75.5
        let expected = 75.5
        XCTAssertEqual(asset.overallScore, expected, accuracy: 1.0)
    }
}

// MARK: - MacroScenario Tests

final class MacroScenarioTests: XCTestCase {

    func testSelicDescription() {
        let highSelic = MacroScenario(selic: 13.5)
        XCTAssertEqual(highSelic.selicDescription, "Elevada - Favorece renda fixa")

        let moderateSelic = MacroScenario(selic: 10)
        XCTAssertEqual(moderateSelic.selicDescription, "Moderada - Equilíbrio entre classes")

        let lowSelic = MacroScenario(selic: 6)
        XCTAssertEqual(lowSelic.selicDescription, "Baixa - Favorece renda variável")
    }

    func testInflationStatus() {
        let highInflation = MacroScenario(ipca: 7)
        XCTAssertEqual(highInflation.inflationStatus, "Acima da meta - Pressão inflacionária")

        let targetInflation = MacroScenario(ipca: 4)
        XCTAssertEqual(targetInflation.inflationStatus, "Dentro da meta")

        let lowInflation = MacroScenario(ipca: 2.5)
        XCTAssertEqual(lowInflation.inflationStatus, "Abaixo da meta - Espaço para cortes")
    }
}

// MARK: - NewsItem Tests

final class NewsItemTests: XCTestCase {

    func testNewsImpactColor() {
        XCTAssertEqual(ImpactLevel.positivo.color, "green")
        XCTAssertEqual(ImpactLevel.neutro.color, "blue")
        XCTAssertEqual(ImpactLevel.negativo.color, "red")
    }

    func testNewsCategory() {
        XCTAssertEqual(NewsCategory.economia.icon, "chart.line.uptrend.xyaxis")
        XCTAssertEqual(NewsCategory.politica.icon, "building.columns.fill")
        XCTAssertEqual(NewsCategory.empresas.icon, "building.2.fill")
    }

    func testIsRecent() {
        let recentNews = NewsItem(
            title: "Test",
            source: "Test",
            publishedAt: Date().addingTimeInterval(-30 * 60) // 30 min ago
        )
        XCTAssertTrue(recentNews.isRecent)

        let oldNews = NewsItem(
            title: "Test",
            source: "Test",
            publishedAt: Date().addingTimeInterval(-2 * 60 * 60) // 2 hours ago
        )
        XCTAssertFalse(oldNews.isRecent)
    }
}

// MARK: - Enum Tests

final class EnumTests: XCTestCase {

    func testExposureLevelValues() {
        XCTAssertEqual(ExposureLevel.baixa.value, 0.25)
        XCTAssertEqual(ExposureLevel.moderada.value, 0.5)
        XCTAssertEqual(ExposureLevel.alta.value, 0.75)
    }

    func testTrendIcon() {
        XCTAssertEqual(Trend.alta.icon, "arrow.up.right")
        XCTAssertEqual(Trend.estavel.icon, "arrow.right")
        XCTAssertEqual(Trend.baixa.icon, "arrow.down.right")
    }

    func testConfidenceLevelPercentage() {
        XCTAssertEqual(ConfidenceLevel.alta.percentage, "80-90%")
        XCTAssertEqual(ConfidenceLevel.moderada.percentage, "60-80%")
        XCTAssertEqual(ConfidenceLevel.baixa.percentage, "40-60%")
    }

    func testEconomicOutlook() {
        XCTAssertEqual(EconomicOutlook.otimista.color, "green")
        XCTAssertEqual(EconomicOutlook.neutro.color, "blue")
        XCTAssertEqual(EconomicOutlook.cauteloso.color, "yellow")
        XCTAssertEqual(EconomicOutlook.pessimista.color, "red")
    }

    func testSectorColor() {
        XCTAssertEqual(Sector.financeiro.color, "blue")
        XCTAssertEqual(Sector.energia.color, "yellow")
        XCTAssertEqual(Sector.saude.color, "red")
        XCTAssertEqual(Sector.tecnologia.color, "purple")
    }
}
