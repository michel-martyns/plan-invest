import SwiftUI
import SwiftData
import Charts

struct AssetDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var asset: Asset

    @State private var recommendation: AssetRecommendation?
    @State private var priceHistory: [PricePoint] = []
    @State private var relatedNews: [NewsItem] = []
    @State private var isLoading = true
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header Card
                    AssetHeaderCard(asset: asset, recommendation: recommendation)

                    // Price Chart
                    if !priceHistory.isEmpty {
                        PriceChartCard(priceHistory: priceHistory, asset: asset)
                    }

                    // Scores Card
                    ScoresCard(asset: asset, recommendation: recommendation)

                    // Analysis Card
                    AnalysisCard(asset: asset, recommendation: recommendation)

                    // Fundamentals Card
                    if asset.priceToEarnings != nil || asset.dividendYield != nil {
                        FundamentalsCard(asset: asset)
                    }

                    // Related News
                    if !relatedNews.isEmpty {
                        RelatedNewsCard(news: relatedNews)
                    }

                    // Disclaimer
                    DisclaimerView()
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(asset.ticker)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .task {
                await loadData()
            }
            .overlay {
                if isLoading {
                    ProgressView("Carregando análise...")
                        .padding()
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }

    private func loadData() async {
        isLoading = true

        do {
            // Load price history
            let marketService = MarketDataService.shared
            priceHistory = try await marketService.fetchHistoricalPrices(symbol: asset.ticker)

            // Load related news
            let newsService = NewsService.shared
            relatedNews = try await newsService.fetchNewsForAsset(asset)

            // Run full analysis
            let engine = RecommendationEngine.shared
            recommendation = try await engine.analyzeAsset(asset)

        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}

// MARK: - Header Card

struct AssetHeaderCard: View {
    let asset: Asset
    let recommendation: AssetRecommendation?

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(asset.ticker)
                            .font(.title)
                            .fontWeight(.bold)

                        Image(systemName: asset.type.icon)
                            .foregroundStyle(.secondary)
                    }

                    Text(asset.name)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                StatusBadge(status: recommendation?.newStatus ?? asset.status)
            }

            Divider()

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Cotação Atual")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text(String(format: "R$ %.2f", recommendation?.currentPrice ?? asset.currentPrice))
                        .font(.title)
                        .fontWeight(.semibold)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("Variação")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    let change = recommendation?.priceChange ?? asset.priceChange
                    HStack(spacing: 4) {
                        Image(systemName: change >= 0 ? "arrow.up.right" : "arrow.down.right")
                        Text(String(format: "%+.2f%%", change))
                    }
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundStyle(change >= 0 ? .green : .red)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Price Chart Card

struct PriceChartCard: View {
    let priceHistory: [PricePoint]
    let asset: Asset

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Histórico de Preços")
                .font(.headline)

            Chart(priceHistory) { point in
                LineMark(
                    x: .value("Data", point.date),
                    y: .value("Preço", point.close)
                )
                .foregroundStyle(chartColor)

                AreaMark(
                    x: .value("Data", point.date),
                    y: .value("Preço", point.close)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [chartColor.opacity(0.3), chartColor.opacity(0.0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
            .frame(height: 200)
            .chartXAxis {
                AxisMarks(values: .stride(by: .month, count: 3)) { _ in
                    AxisGridLine()
                    AxisValueLabel(format: .dateTime.month(.abbreviated))
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let price = value.as(Double.self) {
                            Text(String(format: "%.0f", price))
                        }
                    }
                }
            }

            HStack {
                Text("12 meses")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                let priceChange = calculatePeriodChange()
                Text(String(format: "%+.1f%%", priceChange))
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(priceChange >= 0 ? .green : .red)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var chartColor: Color {
        guard let first = priceHistory.first?.close,
              let last = priceHistory.last?.close else {
            return .blue
        }
        return last >= first ? .green : .red
    }

    private func calculatePeriodChange() -> Double {
        guard let first = priceHistory.first?.close,
              let last = priceHistory.last?.close,
              first > 0 else {
            return 0
        }
        return ((last - first) / first) * 100
    }
}

// MARK: - Scores Card

struct ScoresCard: View {
    let asset: Asset
    let recommendation: AssetRecommendation?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Indicadores")
                .font(.headline)

            VStack(spacing: 12) {
                ScoreRow(
                    label: "Score Geral",
                    score: recommendation?.overallScore ?? asset.overallScore,
                    icon: "star.fill"
                )

                ScoreRow(
                    label: "Fundamentos",
                    score: recommendation?.fundamentalScore ?? asset.fundamentalScore,
                    icon: "chart.bar.fill"
                )

                ScoreRow(
                    label: "Consistência",
                    score: recommendation?.consistencyScore ?? asset.consistencyScore,
                    icon: "waveform.path.ecg"
                )

                Divider()

                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Exposição Macro")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(asset.macroExposure.rawValue)
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Dep. Externa")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(asset.externalDependency.rawValue)
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct ScoreRow: View {
    let label: String
    let score: Double
    let icon: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(scoreColor)
                .frame(width: 24)

            Text(label)
                .font(.subheadline)

            Spacer()

            Text("\(Int(score))/100")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(scoreColor)

            ProgressView(value: score, total: 100)
                .frame(width: 60)
                .tint(scoreColor)
        }
    }

    private var scoreColor: Color {
        if score >= 70 {
            return .green
        } else if score >= 50 {
            return .orange
        } else {
            return .red
        }
    }
}

// MARK: - Analysis Card

struct AnalysisCard: View {
    let asset: Asset
    let recommendation: AssetRecommendation?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Análise")
                    .font(.headline)
                Spacer()
                Text(asset.sector.rawValue)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.secondary.opacity(0.1))
                    .clipShape(Capsule())
            }

            Text(recommendation?.analysisText ?? asset.analysis)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            if let insights = recommendation?.insights, !insights.isEmpty {
                Divider()

                VStack(alignment: .leading, spacing: 8) {
                    Text("Destaques")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    ForEach(insights.prefix(3), id: \.self) { insight in
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "lightbulb.fill")
                                .font(.caption)
                                .foregroundStyle(.yellow)
                            Text(insight)
                                .font(.caption)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Fundamentals Card

struct FundamentalsCard: View {
    let asset: Asset

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Indicadores Fundamentalistas")
                .font(.headline)

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                if let pe = asset.priceToEarnings {
                    FundamentalItem(label: "P/L", value: String(format: "%.1f", pe))
                }

                if let pb = asset.priceToBook {
                    FundamentalItem(label: "P/VP", value: String(format: "%.2f", pb))
                }

                if let dy = asset.dividendYield {
                    FundamentalItem(label: "DY", value: String(format: "%.1f%%", dy))
                }

                if let roe = asset.returnOnEquity {
                    FundamentalItem(label: "ROE", value: String(format: "%.1f%%", roe))
                }

                if let debt = asset.debtToEquity {
                    FundamentalItem(label: "Dív/PL", value: String(format: "%.0f%%", debt))
                }

                if let margin = asset.netMargin {
                    FundamentalItem(label: "Margem", value: String(format: "%.1f%%", margin))
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct FundamentalItem: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
        }
    }
}

// MARK: - Related News Card

struct RelatedNewsCard: View {
    let news: [NewsItem]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Notícias Relacionadas")
                .font(.headline)

            ForEach(news.prefix(3)) { item in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Image(systemName: item.impact.icon)
                            .foregroundStyle(impactColor(item.impact))
                            .font(.caption)

                        Text(item.source)
                            .font(.caption2)
                            .foregroundStyle(.secondary)

                        Spacer()

                        Text(item.timeAgo)
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }

                    Text(item.title)
                        .font(.subheadline)
                        .lineLimit(2)
                }
                .padding(.vertical, 4)

                if item.id != news.prefix(3).last?.id {
                    Divider()
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func impactColor(_ impact: ImpactLevel) -> Color {
        switch impact {
        case .positivo: return .green
        case .neutro: return .blue
        case .negativo: return .red
        }
    }
}

// MARK: - Preview

#Preview {
    AssetDetailView(asset: Asset.sampleAssets[0])
        .modelContainer(for: Asset.self, inMemory: true)
}
