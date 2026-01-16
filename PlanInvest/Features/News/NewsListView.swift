import SwiftUI
import SwiftData

struct NewsListView: View {
    @State private var news: [NewsItem] = []
    @State private var impactSummary: NewsImpactSummary?
    @State private var isLoading = true
    @State private var selectedCategory: NewsCategory?
    @State private var selectedImpact: ImpactLevel?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Filters
                FiltersSection(
                    selectedCategory: $selectedCategory,
                    selectedImpact: $selectedImpact
                )

                ScrollView {
                    VStack(spacing: 16) {
                        // Impact Summary
                        if let summary = impactSummary {
                            ImpactSummaryCard(summary: summary)
                        }

                        // News List
                        if isLoading {
                            LoadingView()
                        } else if filteredNews.isEmpty {
                            EmptyNewsView()
                        } else {
                            NewsSection(news: filteredNews)
                        }

                        // Disclaimer
                        DisclaimerView()
                    }
                    .padding()
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Notícias")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await loadNews() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(isLoading)
                }
            }
            .task {
                await loadNews()
            }
        }
    }

    private var filteredNews: [NewsItem] {
        var filtered = news

        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }

        if let impact = selectedImpact {
            filtered = filtered.filter { $0.impact == impact }
        }

        return filtered
    }

    private func loadNews() async {
        isLoading = true

        do {
            let newsService = NewsService.shared
            news = try await newsService.fetchNews()
            impactSummary = await newsService.analyzeNewsImpact(on: Sector.allCases)
        } catch {
            // Use sample data as fallback
            news = NewsItem.sampleNews
        }

        isLoading = false
    }
}

// MARK: - Filters Section

struct FiltersSection: View {
    @Binding var selectedCategory: NewsCategory?
    @Binding var selectedImpact: ImpactLevel?

    var body: some View {
        VStack(spacing: 12) {
            // Category Filter
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    FilterChip(
                        label: "Todas",
                        isSelected: selectedCategory == nil
                    ) {
                        selectedCategory = nil
                    }

                    ForEach(NewsCategory.allCases, id: \.self) { category in
                        FilterChip(
                            label: category.rawValue,
                            icon: category.icon,
                            isSelected: selectedCategory == category
                        ) {
                            selectedCategory = selectedCategory == category ? nil : category
                        }
                    }
                }
                .padding(.horizontal)
            }

            // Impact Filter
            HStack(spacing: 8) {
                Text("Impacto:")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                ForEach([ImpactLevel.positivo, .neutro, .negativo], id: \.self) { impact in
                    ImpactFilterChip(
                        impact: impact,
                        isSelected: selectedImpact == impact
                    ) {
                        selectedImpact = selectedImpact == impact ? nil : impact
                    }
                }

                Spacer()
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 12)
        .background(Color(.systemBackground))
    }
}

struct FilterChip: View {
    let label: String
    var icon: String? = nil
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.caption2)
                }
                Text(label)
                    .font(.caption)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isSelected ? Color.blue : Color(.systemGray5))
            .foregroundStyle(isSelected ? .white : .primary)
            .clipShape(Capsule())
        }
    }
}

struct ImpactFilterChip: View {
    let impact: ImpactLevel
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: impact.icon)
                    .font(.caption2)
                Text(impact.rawValue)
                    .font(.caption)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(isSelected ? impactColor.opacity(0.2) : Color(.systemGray6))
            .foregroundStyle(isSelected ? impactColor : .secondary)
            .clipShape(Capsule())
        }
    }

    private var impactColor: Color {
        switch impact {
        case .positivo: return .green
        case .neutro: return .blue
        case .negativo: return .red
        }
    }
}

// MARK: - Impact Summary Card

struct ImpactSummaryCard: View {
    let summary: NewsImpactSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Resumo do Noticiário")
                    .font(.headline)
                Spacer()
                Text("\(summary.totalNews) notícias")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            // Sentiment Bar
            GeometryReader { geometry in
                HStack(spacing: 2) {
                    Rectangle()
                        .fill(.green)
                        .frame(width: barWidth(for: summary.positiveCount, total: summary.totalNews, maxWidth: geometry.size.width))

                    Rectangle()
                        .fill(.blue)
                        .frame(width: barWidth(for: summary.neutralCount, total: summary.totalNews, maxWidth: geometry.size.width))

                    Rectangle()
                        .fill(.red)
                        .frame(width: barWidth(for: summary.negativeCount, total: summary.totalNews, maxWidth: geometry.size.width))
                }
                .clipShape(Capsule())
            }
            .frame(height: 8)

            HStack {
                SentimentIndicator(count: summary.positiveCount, label: "Positivas", color: .green)
                Spacer()
                SentimentIndicator(count: summary.neutralCount, label: "Neutras", color: .blue)
                Spacer()
                SentimentIndicator(count: summary.negativeCount, label: "Negativas", color: .red)
            }

            Divider()

            Text(summary.sentimentDescription)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func barWidth(for count: Int, total: Int, maxWidth: CGFloat) -> CGFloat {
        guard total > 0 else { return 0 }
        return max(CGFloat(count) / CGFloat(total) * maxWidth, count > 0 ? 4 : 0)
    }
}

struct SentimentIndicator: View {
    let count: Int
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 2) {
            Text("\(count)")
                .font(.headline)
                .foregroundStyle(color)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - News Section

struct NewsSection: View {
    let news: [NewsItem]

    var body: some View {
        VStack(spacing: 12) {
            ForEach(news) { item in
                NewsCard(item: item)
            }
        }
    }
}

struct NewsCard: View {
    let item: NewsItem

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Image(systemName: item.impact.icon)
                    .foregroundStyle(impactColor)

                Text(item.source)
                    .font(.caption)
                    .fontWeight(.medium)

                Spacer()

                if item.isRecent {
                    Text("NOVO")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.red)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }

                Text(item.timeAgo)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            // Title
            Text(item.title)
                .font(.subheadline)
                .fontWeight(.medium)
                .lineLimit(3)

            // Summary
            if !item.summary.isEmpty {
                Text(item.summary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(3)
            }

            // Footer
            HStack {
                // Category
                Label(item.category.rawValue, systemImage: item.category.icon)
                    .font(.caption2)
                    .foregroundStyle(.secondary)

                Spacer()

                // Affected Sectors
                if !item.affectedSectors.isEmpty {
                    HStack(spacing: 4) {
                        ForEach(item.affectedSectors.prefix(2), id: \.self) { sector in
                            Text(sector.rawValue)
                                .font(.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color(.systemGray5))
                                .clipShape(Capsule())
                        }

                        if item.affectedSectors.count > 2 {
                            Text("+\(item.affectedSectors.count - 2)")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var impactColor: Color {
        switch item.impact {
        case .positivo: return .green
        case .neutro: return .blue
        case .negativo: return .red
        }
    }
}

// MARK: - Empty State

struct EmptyNewsView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "newspaper")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)

            Text("Nenhuma notícia encontrada")
                .font(.headline)

            Text("Tente ajustar os filtros ou atualize a página")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
    }
}

// MARK: - Preview

#Preview {
    NewsListView()
}
