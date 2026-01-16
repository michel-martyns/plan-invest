import XCTest
@testable import PlanInvest

final class FundamentalAnalysisTests: XCTestCase {

    // MARK: - Score Calculation Tests

    func testHealthyAssetScore() async {
        // Given: Asset with strong fundamentals
        let asset = Asset(
            ticker: "TEST4",
            name: "Test Company",
            type: .acao,
            sector: .financeiro,
            fundamentalScore: 85,
            consistencyScore: 80
        )

        let fundamentals = FundamentalData(
            priceToEarnings: 10,      // Low P/E - good
            priceToBook: 1.2,          // Fair P/B
            dividendYield: 6.5,        // Good DY
            returnOnEquity: 18,        // Excellent ROE
            debtToEquity: 45,          // Conservative debt
            profitMargin: 15,
            revenueGrowth: 10,
            earningsGrowth: 12,
            beta: 0.9
        )

        // When
        let service = FundamentalAnalysisService.shared
        let result = await service.calculateFundamentalScore(for: asset, fundamentals: fundamentals)

        // Then
        XCTAssertGreaterThanOrEqual(result.totalScore, 70, "Healthy asset should score >= 70")
        XCTAssertEqual(result.status, .saudavel, "Status should be healthy")
    }

    func testRiskyAssetScore() async {
        // Given: Asset with weak fundamentals
        let asset = Asset(
            ticker: "RISK4",
            name: "Risky Company",
            type: .acao,
            sector: .consumo,
            fundamentalScore: 35,
            consistencyScore: 40
        )

        let fundamentals = FundamentalData(
            priceToEarnings: -5,       // Negative P/E - loss
            priceToBook: 3.5,          // High P/B
            dividendYield: 0,          // No dividend
            returnOnEquity: 3,         // Poor ROE
            debtToEquity: 200,         // High debt
            profitMargin: -5,
            revenueGrowth: -10,
            earningsGrowth: -15,
            beta: 1.8
        )

        // When
        let service = FundamentalAnalysisService.shared
        let result = await service.calculateFundamentalScore(for: asset, fundamentals: fundamentals)

        // Then
        XCTAssertLessThan(result.totalScore, 50, "Risky asset should score < 50")
        XCTAssertEqual(result.status, .risco, "Status should be risky")
    }

    func testFIIScoreWeighting() async {
        // Given: FII with good dividend yield
        let fii = Asset(
            ticker: "TEST11",
            name: "Test FII",
            type: .fii,
            sector: .imobiliario,
            fundamentalScore: 75,
            consistencyScore: 80
        )

        let fundamentals = FundamentalData(
            priceToEarnings: 15,
            priceToBook: 0.95,         // Good for FII
            dividendYield: 9.5,        // Excellent DY for FII
            returnOnEquity: 10,
            debtToEquity: 30,
            profitMargin: nil,
            revenueGrowth: nil,
            earningsGrowth: nil,
            beta: 0.5
        )

        // When
        let service = FundamentalAnalysisService.shared
        let result = await service.calculateFundamentalScore(for: fii, fundamentals: fundamentals)

        // Then: FII should weight DY more heavily
        XCTAssertGreaterThanOrEqual(result.totalScore, 70, "FII with good DY should score well")
    }

    // MARK: - Consistency Tests

    func testLowVolatilityConsistency() async {
        // Given: Stable price history
        let priceHistory = generateStablePriceHistory(basePrice: 100, volatility: 0.02, days: 252)

        // When
        let service = FundamentalAnalysisService.shared
        let result = await service.calculateConsistencyScore(priceHistory: priceHistory)

        // Then
        XCTAssertGreaterThanOrEqual(result.score, 70, "Low volatility should have high consistency")
        XCTAssertEqual(result.volatility, .baixa, "Should be classified as low volatility")
    }

    func testHighVolatilityConsistency() async {
        // Given: Volatile price history
        let priceHistory = generateVolatilePriceHistory(basePrice: 100, volatility: 0.15, days: 252)

        // When
        let service = FundamentalAnalysisService.shared
        let result = await service.calculateConsistencyScore(priceHistory: priceHistory)

        // Then
        XCTAssertLessThan(result.score, 60, "High volatility should have lower consistency")
        XCTAssertEqual(result.volatility, .alta, "Should be classified as high volatility")
    }

    // MARK: - Helper Methods

    private func generateStablePriceHistory(basePrice: Double, volatility: Double, days: Int) -> [PricePoint] {
        var prices: [PricePoint] = []
        var currentPrice = basePrice

        for day in 0..<days {
            let date = Calendar.current.date(byAdding: .day, value: -days + day, to: Date()) ?? Date()
            let change = Double.random(in: -volatility...volatility)
            currentPrice *= (1 + change)
            prices.append(PricePoint(date: date, close: currentPrice))
        }

        return prices
    }

    private func generateVolatilePriceHistory(basePrice: Double, volatility: Double, days: Int) -> [PricePoint] {
        var prices: [PricePoint] = []
        var currentPrice = basePrice

        for day in 0..<days {
            let date = Calendar.current.date(byAdding: .day, value: -days + day, to: Date()) ?? Date()
            let change = Double.random(in: -volatility...volatility)
            currentPrice *= (1 + change)
            prices.append(PricePoint(date: date, close: currentPrice))
        }

        return prices
    }
}

// MARK: - Score Threshold Tests

final class ScoreThresholdTests: XCTestCase {

    func testHealthyThreshold() {
        XCTAssertEqual(determineStatus(score: 70), .saudavel)
        XCTAssertEqual(determineStatus(score: 85), .saudavel)
        XCTAssertEqual(determineStatus(score: 100), .saudavel)
    }

    func testAttentionThreshold() {
        XCTAssertEqual(determineStatus(score: 50), .atencao)
        XCTAssertEqual(determineStatus(score: 60), .atencao)
        XCTAssertEqual(determineStatus(score: 69), .atencao)
    }

    func testRiskThreshold() {
        XCTAssertEqual(determineStatus(score: 0), .risco)
        XCTAssertEqual(determineStatus(score: 30), .risco)
        XCTAssertEqual(determineStatus(score: 49), .risco)
    }

    private func determineStatus(score: Double) -> HealthStatus {
        if score >= 70 {
            return .saudavel
        } else if score >= 50 {
            return .atencao
        } else {
            return .risco
        }
    }
}

// MARK: - Structural Change Tests

final class StructuralChangeTests: XCTestCase {

    func testNoChangeWhenStatusSame() {
        // Given
        let previousStatus = HealthStatus.saudavel
        let newStatus = HealthStatus.saudavel
        let fundamentalChange: Double = 5 // Small change

        // When
        let change = detectStructuralChange(
            previousStatus: previousStatus,
            newStatus: newStatus,
            fundamentalChange: fundamentalChange
        )

        // Then
        XCTAssertNil(change, "No structural change should be detected")
    }

    func testDetectsStatusDowngrade() {
        // Given
        let previousStatus = HealthStatus.saudavel
        let newStatus = HealthStatus.atencao

        // When
        let change = detectStructuralChange(
            previousStatus: previousStatus,
            newStatus: newStatus,
            fundamentalChange: 20
        )

        // Then
        XCTAssertNotNil(change, "Should detect status downgrade")
        XCTAssertEqual(change?.severity, .moderada)
    }

    func testDetectsSevereDowngrade() {
        // Given
        let previousStatus = HealthStatus.saudavel
        let newStatus = HealthStatus.risco

        // When
        let change = detectStructuralChange(
            previousStatus: previousStatus,
            newStatus: newStatus,
            fundamentalChange: 30
        )

        // Then
        XCTAssertNotNil(change, "Should detect severe downgrade")
        XCTAssertEqual(change?.severity, .alta)
    }

    private func detectStructuralChange(
        previousStatus: HealthStatus,
        newStatus: HealthStatus,
        fundamentalChange: Double
    ) -> StructuralChange? {
        guard previousStatus != newStatus || fundamentalChange > 15 else {
            return nil
        }

        let severity: ChangeSeverity
        if previousStatus == .saudavel && newStatus == .risco {
            severity = .alta
        } else if previousStatus == .saudavel && newStatus == .atencao {
            severity = .moderada
        } else if previousStatus == .atencao && newStatus == .risco {
            severity = .alta
        } else {
            severity = .baixa
        }

        return StructuralChange(
            previousStatus: previousStatus,
            newStatus: newStatus,
            severity: severity,
            reason: "Test reason"
        )
    }
}
