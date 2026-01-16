import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var updateManager: UpdateManager
    @Query(sort: \Asset.ticker) private var assets: [Asset]

    @State private var showingAddAsset = false
    @State private var selectedAsset: Asset?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Update Status Header
                    UpdateStatusHeader()

                    // Portfolio Summary
                    if !assets.isEmpty {
                        PortfolioSummaryCard(assets: assets)
                    }

                    // Assets List
                    if assets.isEmpty {
                        EmptyStateView(showingAddAsset: $showingAddAsset)
                    } else {
                        AssetsSection(assets: assets, selectedAsset: $selectedAsset)
                    }

                    // Legal Disclaimer
                    DisclaimerView()
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Carteira")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddAsset = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }

                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        Task {
                            await updateManager.updateNow()
                        }
                    } label: {
                        if updateManager.isUpdating {
                            ProgressView()
                        } else {
                            Image(systemName: "arrow.clockwise")
                        }
                    }
                    .disabled(updateManager.isUpdating)
                }
            }
            .sheet(isPresented: $showingAddAsset) {
                AddAssetView()
            }
            .sheet(item: $selectedAsset) { asset in
                AssetDetailView(asset: asset)
            }
            .refreshable {
                await updateManager.updateNow()
            }
        }
    }
}

// MARK: - Update Status Header

struct UpdateStatusHeader: View {
    @EnvironmentObject private var updateManager: UpdateManager

    var body: some View {
        HStack {
            if updateManager.progress.isActive {
                ProgressView()
                    .scaleEffect(0.8)
                Text(updateManager.progress.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Image(systemName: updateManager.isStale ? "exclamationmark.circle" : "checkmark.circle")
                    .foregroundStyle(updateManager.isStale ? .orange : .green)
                Text(updateManager.lastUpdateFormatted)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(.horizontal, 4)
    }
}

// MARK: - Portfolio Summary Card

struct PortfolioSummaryCard: View {
    let assets: [Asset]

    private var healthyCount: Int {
        assets.filter { $0.status == .saudavel }.count
    }

    private var attentionCount: Int {
        assets.filter { $0.status == .atencao }.count
    }

    private var riskCount: Int {
        assets.filter { $0.status == .risco }.count
    }

    private var averageScore: Double {
        guard !assets.isEmpty else { return 0 }
        return assets.reduce(0) { $0 + $1.overallScore } / Double(assets.count)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Resumo da Carteira")
                    .font(.headline)
                Spacer()
                Text("\(assets.count) ativos")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Divider()

            HStack(spacing: 20) {
                StatusIndicator(
                    count: healthyCount,
                    label: "Saudáveis",
                    color: .green,
                    icon: "checkmark.circle.fill"
                )

                StatusIndicator(
                    count: attentionCount,
                    label: "Atenção",
                    color: .yellow,
                    icon: "exclamationmark.triangle.fill"
                )

                StatusIndicator(
                    count: riskCount,
                    label: "Risco",
                    color: .red,
                    icon: "xmark.octagon.fill"
                )
            }

            Divider()

            HStack {
                Text("Score médio")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(Int(averageScore))/100")
                    .font(.headline)
                    .foregroundStyle(scoreColor)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var scoreColor: Color {
        if averageScore >= 70 {
            return .green
        } else if averageScore >= 50 {
            return .orange
        } else {
            return .red
        }
    }
}

struct StatusIndicator: View {
    let count: Int
    let label: String
    let color: Color
    let icon: String

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .foregroundStyle(color)
                Text("\(count)")
                    .font(.title2)
                    .fontWeight(.semibold)
            }
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Assets Section

struct AssetsSection: View {
    let assets: [Asset]
    @Binding var selectedAsset: Asset?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Seus Ativos")
                .font(.headline)
                .padding(.horizontal, 4)

            ForEach(assets) { asset in
                AssetCard(asset: asset)
                    .onTapGesture {
                        selectedAsset = asset
                    }
            }
        }
    }
}

// MARK: - Asset Card

struct AssetCard: View {
    let asset: Asset

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 8) {
                        Text(asset.ticker)
                            .font(.headline)

                        Image(systemName: asset.type.icon)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Text(asset.name)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer()

                StatusBadge(status: asset.status)
            }

            Divider()

            // Price Info
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(String(format: "R$ %.2f", asset.currentPrice))
                        .font(.title3)
                        .fontWeight(.semibold)

                    HStack(spacing: 4) {
                        Image(systemName: asset.priceChange >= 0 ? "arrow.up.right" : "arrow.down.right")
                        Text(String(format: "%+.2f%%", asset.priceChange))
                    }
                    .font(.caption)
                    .foregroundStyle(asset.priceChange >= 0 ? .green : .red)
                }

                Spacer()

                // Scores
                VStack(alignment: .trailing, spacing: 4) {
                    ScoreIndicator(label: "Fund.", score: asset.fundamentalScore)
                    ScoreIndicator(label: "Cons.", score: asset.consistencyScore)
                }
            }

            // Analysis Preview
            if !asset.analysis.isEmpty {
                Text(asset.analysis)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            // Footer
            HStack {
                Label(asset.sector.rawValue, systemImage: "tag")
                    .font(.caption2)
                    .foregroundStyle(.secondary)

                Spacer()

                Text("Atualizado \(asset.lastUpdated.formatted(.relative(presentation: .named)))")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct StatusBadge: View {
    let status: HealthStatus

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: status.icon)
            Text(status.rawValue)
        }
        .font(.caption)
        .fontWeight(.medium)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(backgroundColor)
        .foregroundStyle(foregroundColor)
        .clipShape(Capsule())
    }

    private var backgroundColor: Color {
        switch status {
        case .saudavel: return .green.opacity(0.15)
        case .atencao: return .yellow.opacity(0.15)
        case .risco: return .red.opacity(0.15)
        }
    }

    private var foregroundColor: Color {
        switch status {
        case .saudavel: return .green
        case .atencao: return .orange
        case .risco: return .red
        }
    }
}

struct ScoreIndicator: View {
    let label: String
    let score: Double

    var body: some View {
        HStack(spacing: 4) {
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text("\(Int(score))")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(scoreColor)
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

// MARK: - Empty State

struct EmptyStateView: View {
    @Binding var showingAddAsset: Bool

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.pie")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)

            Text("Nenhum ativo monitorado")
                .font(.headline)

            Text("Adicione ativos para começar a acompanhar sua carteira")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button {
                showingAddAsset = true
            } label: {
                Label("Adicionar Ativo", systemImage: "plus.circle.fill")
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(32)
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Disclaimer

struct DisclaimerView: View {
    var body: some View {
        Text("Este aplicativo fornece informações educacionais e não constitui recomendação de investimento. Consulte um profissional certificado antes de tomar decisões financeiras.")
            .font(.caption2)
            .foregroundStyle(.tertiary)
            .multilineTextAlignment(.center)
            .padding()
    }
}

// MARK: - Preview

#Preview {
    DashboardView()
        .modelContainer(for: Asset.self, inMemory: true) { result in
            if case .success(let container) = result {
                for asset in Asset.sampleAssets {
                    container.mainContext.insert(asset)
                }
            }
        }
        .environmentObject(UpdateManager())
}
