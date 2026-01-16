import SwiftUI
import SwiftData

struct AddAssetView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var ticker = ""
    @State private var name = ""
    @State private var selectedType: AssetType = .acao
    @State private var selectedSector: Sector = .outros
    @State private var isSearching = false
    @State private var searchError: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Informações do Ativo") {
                    TextField("Ticker (ex: ITUB4)", text: $ticker)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()

                    TextField("Nome da empresa", text: $name)

                    Picker("Tipo", selection: $selectedType) {
                        ForEach(AssetType.allCases, id: \.self) { type in
                            Label(type.rawValue, systemImage: type.icon)
                                .tag(type)
                        }
                    }

                    Picker("Setor", selection: $selectedSector) {
                        ForEach(Sector.allCases, id: \.self) { sector in
                            Text(sector.rawValue).tag(sector)
                        }
                    }
                }

                Section {
                    Button {
                        searchAsset()
                    } label: {
                        HStack {
                            Text("Buscar Informações")
                            Spacer()
                            if isSearching {
                                ProgressView()
                            }
                        }
                    }
                    .disabled(ticker.isEmpty || isSearching)
                }

                if let error = searchError {
                    Section {
                        Text(error)
                            .foregroundStyle(.red)
                            .font(.caption)
                    }
                }

                Section("Ativos Populares") {
                    ForEach(popularAssets, id: \.ticker) { asset in
                        Button {
                            ticker = asset.ticker
                            name = asset.name
                            selectedType = asset.type
                            selectedSector = asset.sector
                        } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(asset.ticker)
                                        .font(.headline)
                                    Text(asset.name)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: asset.type.icon)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .foregroundStyle(.primary)
                    }
                }
            }
            .navigationTitle("Adicionar Ativo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Adicionar") {
                        addAsset()
                    }
                    .disabled(ticker.isEmpty || name.isEmpty)
                }
            }
        }
    }

    private var popularAssets: [PopularAsset] {
        [
            PopularAsset(ticker: "ITUB4", name: "Itaú Unibanco", type: .acao, sector: .financeiro),
            PopularAsset(ticker: "VALE3", name: "Vale", type: .acao, sector: .materiais),
            PopularAsset(ticker: "PETR4", name: "Petrobras", type: .acao, sector: .petroleo),
            PopularAsset(ticker: "BBDC4", name: "Bradesco", type: .acao, sector: .financeiro),
            PopularAsset(ticker: "HGLG11", name: "CSHG Logística", type: .fii, sector: .imobiliario),
            PopularAsset(ticker: "XPML11", name: "XP Malls", type: .fii, sector: .imobiliario),
            PopularAsset(ticker: "BOVA11", name: "iShares Ibovespa", type: .etf, sector: .outros),
            PopularAsset(ticker: "IVVB11", name: "iShares S&P 500", type: .etf, sector: .outros),
        ]
    }

    private func searchAsset() {
        isSearching = true
        searchError = nil

        Task {
            do {
                let marketService = MarketDataService.shared
                let quote = try await marketService.fetchQuote(symbol: ticker)

                await MainActor.run {
                    if name.isEmpty {
                        name = ticker
                    }
                    isSearching = false
                }
            } catch {
                await MainActor.run {
                    searchError = "Não foi possível encontrar o ativo. Verifique o ticker."
                    isSearching = false
                }
            }
        }
    }

    private func addAsset() {
        let newAsset = Asset(
            ticker: ticker.uppercased(),
            name: name,
            type: selectedType,
            sector: selectedSector
        )

        modelContext.insert(newAsset)

        do {
            try modelContext.save()
            dismiss()
        } catch {
            searchError = "Erro ao salvar: \(error.localizedDescription)"
        }
    }
}

struct PopularAsset {
    let ticker: String
    let name: String
    let type: AssetType
    let sector: Sector
}

#Preview {
    AddAssetView()
        .modelContainer(for: Asset.self, inMemory: true)
}
