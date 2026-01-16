import Foundation

enum Constants {
    // MARK: - App Configuration

    enum App {
        static let name = "PlanInvest"
        static let version = "1.0.0"
        static let build = "1"
        static let minimumIOSVersion = "17.0"
    }

    // MARK: - Update Intervals

    enum UpdateInterval {
        static let automatic: TimeInterval = 600 // 10 minutes
        static let background: TimeInterval = 900 // 15 minutes
        static let cacheValidity: TimeInterval = 600 // 10 minutes
        static let newsCache: TimeInterval = 900 // 15 minutes
    }

    // MARK: - Score Thresholds

    enum Score {
        static let healthyMinimum: Double = 70
        static let attentionMinimum: Double = 50

        enum Weights {
            static let fundamental: Double = 0.40
            static let consistency: Double = 0.30
            static let macro: Double = 0.20
            static let momentum: Double = 0.10
        }
    }

    // MARK: - Fundamental Thresholds

    enum Fundamentals {
        enum PE {
            static let veryLow: Double = 6
            static let low: Double = 10
            static let fair: Double = 15
            static let high: Double = 20
            static let veryHigh: Double = 30
        }

        enum PB {
            static let veryLow: Double = 0.5
            static let low: Double = 1.0
            static let fair: Double = 1.5
            static let high: Double = 2.5
        }

        enum DY {
            static let low: Double = 2
            static let moderate: Double = 4
            static let good: Double = 6
            static let excellent: Double = 8
        }

        enum ROE {
            static let poor: Double = 5
            static let moderate: Double = 10
            static let good: Double = 15
            static let excellent: Double = 20
        }

        enum Debt {
            static let conservative: Double = 50
            static let moderate: Double = 100
            static let aggressive: Double = 150
            static let risky: Double = 200
        }
    }

    // MARK: - Macro Thresholds

    enum Macro {
        enum Selic {
            static let low: Double = 6
            static let neutral: Double = 9
            static let high: Double = 12
            static let veryHigh: Double = 14
        }

        enum IPCA {
            static let low: Double = 3
            static let targetLow: Double = 3.25
            static let target: Double = 4.5
            static let targetHigh: Double = 6
            static let high: Double = 8
        }

        enum Cambio {
            static let strong: Double = 4.5
            static let neutral: Double = 5.0
            static let weak: Double = 5.5
            static let veryWeak: Double = 6.0
        }
    }

    // MARK: - API URLs

    enum API {
        static let yahooFinanceBase = "https://query1.finance.yahoo.com"
        static let bcbBase = "https://api.bcb.gov.br/dados/serie/bcdata.sgs"
        static let newsAPIBase = "https://newsapi.org/v2"
    }

    // MARK: - BCB Series Codes

    enum BCBSeries {
        static let selic = "432"
        static let ipca = "433"
        static let cambio = "1"
        static let pib = "4380"
        static let desemprego = "24369"
        static let igpm = "189"
        static let cdi = "12"
    }

    // MARK: - UserDefaults Keys

    enum UserDefaultsKeys {
        static let autoUpdateEnabled = "autoUpdateEnabled"
        static let updateIntervalMinutes = "updateIntervalMinutes"
        static let notificationsEnabled = "notificationsEnabled"
        static let alertsOnlyStructural = "alertsOnlyStructural"
        static let lastUpdateDate = "lastUpdateDate"
        static let onboardingCompleted = "onboardingCompleted"
    }

    // MARK: - Notification Names

    enum NotificationName {
        static let dataDidUpdate = Notification.Name("dataDidUpdate")
        static let alertTriggered = Notification.Name("alertTriggered")
        static let networkStatusChanged = Notification.Name("networkStatusChanged")
    }

    // MARK: - Background Tasks

    enum BackgroundTask {
        static let refreshIdentifier = "com.planinvest.refresh"
        static let processingIdentifier = "com.planinvest.processing"
    }
}
