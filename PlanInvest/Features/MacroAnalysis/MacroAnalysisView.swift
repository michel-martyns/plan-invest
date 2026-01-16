import SwiftUI
import SwiftData

struct MacroAnalysisView: View {
    @State private var macroScenario: MacroScenario?
    @State private var macroAnalysis: MacroAnalysis?
    @State private var isLoading = true
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if isLoading {
                        LoadingView()
                    } else if let scenario = macroScenario {
                        // Outlook Card
                        OutlookCard(scenario: scenario, analysis: macroAnalysis)

                        // Main Indicators
                        MainIndicatorsCard(scenario: scenario)

                        // International Indicators
                        InternationalCard(scenario: scenario)

                        // Projections
                        ProjectionsCard(scenario: scenario)

                        // Risks & Opportunities
                        if let analysis = macroAnalysis {
                            RisksOpportunitiesCard(analysis: analysis)
                        }

                        // Analysis Text
                        AnalysisTextCard(scenario: scenario, analysis: macroAnalysis)

                        // Disclaimer
                        DisclaimerView()
                    } else if let error = errorMessage {
                        ErrorView(message: error) {
                            Task { await loadData() }
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Cenário Macro")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await loadData() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(isLoading)
                }
            }
            .task {
                await loadData()
            }
        }
    }

    private func loadData() async {
        isLoading = true
        errorMessage = nil

        do {
            let macroService = MacroDataService.shared
            let indicators = try await macroService.fetchAllIndicators()
            let analysis = await macroService.generateMacroAnalysis(indicators: indicators)

            // Create scenario from indicators
            macroScenario = MacroScenario(
                selic: indicators.selic,
                ipca: indicators.ipca,
                cambio: indicators.cambio,
                trend: analysis.trend,
                confianca: analysis.confidence,
                outlook: analysis.outlook,
                analise: analysis.analysisText,
                riscosPrincipais: analysis.risks,
                oportunidades: analysis.opportunities
            )

            macroAnalysis = analysis

        } catch {
            errorMessage = error.localizedDescription
            // Use sample data as fallback
            macroScenario = MacroScenario.sample
        }

        isLoading = false
    }
}

// MARK: - Loading View

struct LoadingView: View {
    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
            Text("Carregando dados macroeconômicos...")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
    }
}

// MARK: - Error View

struct ErrorView: View {
    let message: String
    let retryAction: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(.orange)

            Text("Erro ao carregar dados")
                .font(.headline)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button("Tentar Novamente", action: retryAction)
                .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
    }
}

// MARK: - Outlook Card

struct OutlookCard: View {
    let scenario: MacroScenario
    let analysis: MacroAnalysis?

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: scenario.outlook.icon)
                    .font(.title)
                    .foregroundStyle(outlookColor)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Perspectiva")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(scenario.outlook.rawValue)
                        .font(.title2)
                        .fontWeight(.semibold)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("Confiança")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(scenario.confianca.percentage)
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
            }

            Divider()

            HStack {
                Label("Tendência", systemImage: scenario.trend.icon)
                    .font(.subheadline)

                Spacer()

                Text(scenario.trend.rawValue)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(trendColor)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var outlookColor: Color {
        switch scenario.outlook {
        case .otimista: return .green
        case .neutro: return .blue
        case .cauteloso: return .orange
        case .pessimista: return .red
        }
    }

    private var trendColor: Color {
        switch scenario.trend {
        case .alta: return .green
        case .estavel: return .blue
        case .baixa: return .red
        }
    }
}

// MARK: - Main Indicators Card

struct MainIndicatorsCard: View {
    let scenario: MacroScenario

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Indicadores Principais")
                .font(.headline)

            VStack(spacing: 16) {
                IndicatorRow(
                    icon: "percent",
                    label: "Taxa Selic",
                    value: String(format: "%.2f%%", scenario.selic),
                    description: scenario.selicDescription,
                    trend: scenario.selic > 10 ? .alta : .baixa
                )

                Divider()

                IndicatorRow(
                    icon: "chart.line.uptrend.xyaxis",
                    label: "IPCA (12m)",
                    value: String(format: "%.2f%%", scenario.ipca),
                    description: scenario.inflationStatus,
                    trend: scenario.ipca > 4.5 ? .alta : .baixa
                )

                Divider()

                IndicatorRow(
                    icon: "dollarsign.circle",
                    label: "Câmbio (USD/BRL)",
                    value: String(format: "R$ %.2f", scenario.cambio),
                    description: scenario.cambio > 5 ? "Dólar elevado" : "Dólar moderado",
                    trend: scenario.cambio > 5 ? .alta : .baixa
                )

                if scenario.desemprego > 0 {
                    Divider()

                    IndicatorRow(
                        icon: "person.2",
                        label: "Desemprego",
                        value: String(format: "%.1f%%", scenario.desemprego),
                        description: scenario.desemprego > 10 ? "Elevado" : "Controlado",
                        trend: scenario.desemprego > 10 ? .alta : .baixa
                    )
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct IndicatorRow: View {
    let icon: String
    let label: String
    let value: String
    let description: String
    let trend: Trend

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.blue)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(value)
                    .font(.headline)

                Image(systemName: trend.icon)
                    .font(.caption)
                    .foregroundStyle(trend == .alta ? .red : .green)
            }
        }
    }
}

// MARK: - International Card

struct InternationalCard: View {
    let scenario: MacroScenario

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "globe")
                Text("Cenário Internacional")
                    .font(.headline)
            }

            HStack(spacing: 20) {
                InternationalIndicator(
                    label: "Fed Funds",
                    value: String(format: "%.2f%%", scenario.fedFundsRate)
                )

                InternationalIndicator(
                    label: "S&P 500",
                    value: String(format: "%+.1f%%", scenario.sp500Change),
                    isPositive: scenario.sp500Change >= 0
                )

                InternationalIndicator(
                    label: "Risco BR",
                    value: "\(scenario.riscoBrasil) pts"
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct InternationalIndicator: View {
    let label: String
    let value: String
    var isPositive: Bool? = nil

    var body: some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(valueColor)
        }
        .frame(maxWidth: .infinity)
    }

    private var valueColor: Color {
        guard let isPositive = isPositive else { return .primary }
        return isPositive ? .green : .red
    }
}

// MARK: - Projections Card

struct ProjectionsCard: View {
    let scenario: MacroScenario

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "chart.line.flattrend.xyaxis")
                Text("Projeções")
                    .font(.headline)
            }

            HStack(spacing: 16) {
                ProjectionItem(
                    label: "Selic",
                    current: scenario.selic,
                    projected: scenario.selicProjetada
                )

                ProjectionItem(
                    label: "IPCA",
                    current: scenario.ipca,
                    projected: scenario.ipcaProjetado
                )

                ProjectionItem(
                    label: "Câmbio",
                    current: scenario.cambio,
                    projected: scenario.cambioProjetado,
                    prefix: "R$"
                )
            }

            Text("Projeções baseadas em expectativas de mercado. Sujeitas a alterações.")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct ProjectionItem: View {
    let label: String
    let current: Double
    let projected: Double
    var prefix: String = ""

    var body: some View {
        VStack(spacing: 8) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)

            VStack(spacing: 2) {
                Text("Atual")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                Text(formatValue(current))
                    .font(.caption)
            }

            Image(systemName: projected < current ? "arrow.down" : projected > current ? "arrow.up" : "arrow.right")
                .font(.caption)
                .foregroundStyle(arrowColor)

            VStack(spacing: 2) {
                Text("Proj.")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                Text(formatValue(projected))
                    .font(.caption)
                    .fontWeight(.semibold)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func formatValue(_ value: Double) -> String {
        if prefix.isEmpty {
            return String(format: "%.2f%%", value)
        } else {
            return String(format: "%@ %.2f", prefix, value)
        }
    }

    private var arrowColor: Color {
        // For rates, lower is generally better
        if prefix.isEmpty {
            return projected < current ? .green : .red
        } else {
            return projected > current ? .red : .green
        }
    }
}

// MARK: - Risks & Opportunities Card

struct RisksOpportunitiesCard: View {
    let analysis: MacroAnalysis

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Risks
            if !analysis.risks.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                        Text("Riscos")
                            .font(.headline)
                    }

                    ForEach(analysis.risks, id: \.self) { risk in
                        HStack(alignment: .top, spacing: 8) {
                            Circle()
                                .fill(.orange)
                                .frame(width: 6, height: 6)
                                .padding(.top, 6)
                            Text(risk)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            if !analysis.risks.isEmpty && !analysis.opportunities.isEmpty {
                Divider()
            }

            // Opportunities
            if !analysis.opportunities.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "lightbulb.fill")
                            .foregroundStyle(.green)
                        Text("Oportunidades")
                            .font(.headline)
                    }

                    ForEach(analysis.opportunities, id: \.self) { opportunity in
                        HStack(alignment: .top, spacing: 8) {
                            Circle()
                                .fill(.green)
                                .frame(width: 6, height: 6)
                                .padding(.top, 6)
                            Text(opportunity)
                                .font(.subheadline)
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
}

// MARK: - Analysis Text Card

struct AnalysisTextCard: View {
    let scenario: MacroScenario
    let analysis: MacroAnalysis?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "doc.text")
                Text("Análise")
                    .font(.headline)
            }

            Text(analysis?.analysisText ?? scenario.analise)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            HStack {
                Text("Última atualização: \(scenario.lastUpdated.formatted())")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)

                Spacer()

                Text("Confiança: \(scenario.confianca.rawValue)")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Preview

#Preview {
    MacroAnalysisView()
}
