import Foundation
import SwiftUI
import Combine
import BackgroundTasks

// MARK: - Update Manager

@MainActor
class UpdateManager: ObservableObject {
    static let backgroundTaskIdentifier = "com.planinvest.refresh"

    // Published state
    @Published var isUpdating = false
    @Published var lastUpdateTime: Date?
    @Published var updateError: String?
    @Published var progress: UpdateProgress = .idle

    // Configuration
    private let autoUpdateInterval: TimeInterval = 600 // 10 minutes
    private var autoUpdateTimer: Timer?
    private var cancellables = Set<AnyCancellable>()

    // Services
    private let recommendationEngine = RecommendationEngine.shared
    private let marketDataService = MarketDataService.shared
    private let macroService = MacroDataService.shared
    private let newsService = NewsService.shared

    init() {
        setupAutoUpdate()
        registerBackgroundTask()
    }

    deinit {
        autoUpdateTimer?.invalidate()
    }

    // MARK: - Public Methods

    func updateNow() async {
        guard !isUpdating else { return }

        isUpdating = true
        updateError = nil
        progress = .fetching

        do {
            // Update in sequence to manage progress
            progress = .fetchingMarket
            try await updateMarketData()

            progress = .fetchingMacro
            try await updateMacroData()

            progress = .fetchingNews
            try await updateNews()

            progress = .analyzing
            try await runAnalysis()

            progress = .completed
            lastUpdateTime = Date()
            updateError = nil

        } catch {
            updateError = error.localizedDescription
            progress = .error(error.localizedDescription)
        }

        isUpdating = false

        // Reset to idle after a delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            if case .completed = self?.progress {
                self?.progress = .idle
            }
        }
    }

    func startAutoUpdate() {
        autoUpdateTimer?.invalidate()
        autoUpdateTimer = Timer.scheduledTimer(
            withTimeInterval: autoUpdateInterval,
            repeats: true
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                await self?.updateNow()
            }
        }
    }

    func stopAutoUpdate() {
        autoUpdateTimer?.invalidate()
        autoUpdateTimer = nil
    }

    // MARK: - Private Methods

    private func setupAutoUpdate() {
        startAutoUpdate()
    }

    private func updateMarketData() async throws {
        // Clear expired cache
        await NetworkClient.shared.clearExpiredCache()
    }

    private func updateMacroData() async throws {
        _ = try await macroService.fetchAllIndicators()
    }

    private func updateNews() async throws {
        _ = try await newsService.fetchNews()
    }

    private func runAnalysis() async throws {
        // Analysis will be run per-asset when displayed
        // This ensures fresh data is used
    }

    // MARK: - Background Tasks

    private func registerBackgroundTask() {
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: Self.backgroundTaskIdentifier,
            using: nil
        ) { [weak self] task in
            self?.handleBackgroundRefresh(task: task as! BGAppRefreshTask)
        }
    }

    func scheduleBackgroundRefresh() {
        let request = BGAppRefreshTaskRequest(identifier: Self.backgroundTaskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: autoUpdateInterval)

        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            print("Failed to schedule background refresh: \(error)")
        }
    }

    private func handleBackgroundRefresh(task: BGAppRefreshTask) {
        scheduleBackgroundRefresh() // Schedule next refresh

        let updateTask = Task {
            await updateNow()
        }

        task.expirationHandler = {
            updateTask.cancel()
        }

        Task {
            await updateTask.value
            task.setTaskCompleted(success: updateError == nil)
        }
    }

    // MARK: - Time Formatting

    var lastUpdateFormatted: String {
        guard let lastUpdate = lastUpdateTime else {
            return "Nunca atualizado"
        }

        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.unitsStyle = .abbreviated

        return "Atualizado \(formatter.localizedString(for: lastUpdate, relativeTo: Date()))"
    }

    var isStale: Bool {
        guard let lastUpdate = lastUpdateTime else { return true }
        return Date().timeIntervalSince(lastUpdate) > autoUpdateInterval * 2
    }
}

// MARK: - Update Progress

enum UpdateProgress: Equatable {
    case idle
    case fetching
    case fetchingMarket
    case fetchingMacro
    case fetchingNews
    case analyzing
    case completed
    case error(String)

    var description: String {
        switch self {
        case .idle:
            return ""
        case .fetching:
            return "Iniciando atualização..."
        case .fetchingMarket:
            return "Buscando dados de mercado..."
        case .fetchingMacro:
            return "Atualizando indicadores macro..."
        case .fetchingNews:
            return "Carregando notícias..."
        case .analyzing:
            return "Analisando ativos..."
        case .completed:
            return "Atualização concluída"
        case .error(let message):
            return "Erro: \(message)"
        }
    }

    var isActive: Bool {
        switch self {
        case .idle, .completed, .error:
            return false
        default:
            return true
        }
    }
}
