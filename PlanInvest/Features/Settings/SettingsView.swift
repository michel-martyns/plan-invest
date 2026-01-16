import SwiftUI
import SwiftData

struct SettingsView: View {
    @AppStorage("autoUpdateEnabled") private var autoUpdateEnabled = true
    @AppStorage("updateIntervalMinutes") private var updateIntervalMinutes = 10
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @AppStorage("alertsOnlyStructural") private var alertsOnlyStructural = true

    @EnvironmentObject private var updateManager: UpdateManager

    var body: some View {
        NavigationStack {
            Form {
                // Update Settings
                Section {
                    Toggle("Atualização Automática", isOn: $autoUpdateEnabled)

                    if autoUpdateEnabled {
                        Picker("Intervalo", selection: $updateIntervalMinutes) {
                            Text("5 minutos").tag(5)
                            Text("10 minutos").tag(10)
                            Text("15 minutos").tag(15)
                            Text("30 minutos").tag(30)
                        }
                    }

                    HStack {
                        Text("Última atualização")
                        Spacer()
                        Text(updateManager.lastUpdateFormatted)
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("Atualização de Dados")
                } footer: {
                    Text("Os dados são atualizados automaticamente em segundo plano para manter as análises atualizadas.")
                }

                // Notification Settings
                Section {
                    Toggle("Notificações", isOn: $notificationsEnabled)

                    if notificationsEnabled {
                        Toggle("Apenas Mudanças Estruturais", isOn: $alertsOnlyStructural)
                    }
                } header: {
                    Text("Notificações")
                } footer: {
                    Text("Quando ativado, você será notificado apenas sobre mudanças significativas nos fundamentos, não por volatilidade normal.")
                }

                // Philosophy Section
                Section {
                    NavigationLink {
                        PhilosophyView()
                    } label: {
                        Label("Filosofia de Análise", systemImage: "brain.head.profile")
                    }

                    NavigationLink {
                        MethodologyView()
                    } label: {
                        Label("Metodologia", systemImage: "function")
                    }
                } header: {
                    Text("Sobre")
                }

                // Data Management
                Section {
                    Button {
                        Task {
                            await NetworkClient.shared.clearCache()
                        }
                    } label: {
                        Label("Limpar Cache", systemImage: "trash")
                    }
                } header: {
                    Text("Dados")
                } footer: {
                    Text("Limpar o cache força o aplicativo a buscar dados novos na próxima atualização.")
                }

                // Legal
                Section {
                    NavigationLink {
                        LegalDisclaimerView()
                    } label: {
                        Label("Aviso Legal", systemImage: "doc.text")
                    }

                    NavigationLink {
                        PrivacyPolicyView()
                    } label: {
                        Label("Política de Privacidade", systemImage: "hand.raised")
                    }
                } header: {
                    Text("Legal")
                }

                // App Info
                Section {
                    HStack {
                        Text("Versão")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        Text("Build")
                        Spacer()
                        Text("1")
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("Aplicativo")
                }
            }
            .navigationTitle("Ajustes")
        }
    }
}

// MARK: - Philosophy View

struct PhilosophyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Section {
                    Text("O PlanInvest foi desenvolvido com uma filosofia de investimento conservadora, focada no longo prazo e na manutenção de ativos sólidos.")
                        .font(.subheadline)
                }

                Section {
                    Text("Princípios Fundamentais")
                        .font(.headline)

                    PrincipleItem(
                        icon: "checkmark.shield",
                        title: "Manutenção de Bons Ativos",
                        description: "Nunca recomendamos troca de um ativo apenas por volatilidade. Mantemos a recomendação enquanto os fundamentos forem sólidos."
                    )

                    PrincipleItem(
                        icon: "exclamationmark.triangle",
                        title: "Alertas Responsáveis",
                        description: "Alertamos apenas para mudanças estruturais reais, não para ruídos de mercado ou correções normais."
                    )

                    PrincipleItem(
                        icon: "text.alignleft",
                        title: "Explicações Claras",
                        description: "Toda análise vem com justificativa clara e objetiva, sem termos exagerados ou promessas irreais."
                    )

                    PrincipleItem(
                        icon: "clock",
                        title: "Visão de Longo Prazo",
                        description: "Focamos em tendências de médio e longo prazo, não em movimentos de curto prazo."
                    )
                }

                Section {
                    Text("O que NÃO Fazemos")
                        .font(.headline)

                    VStack(alignment: .leading, spacing: 8) {
                        ProhibitionItem(text: "Recomendar trocas frequentes de ativos")
                        ProhibitionItem(text: "Alertar por volatilidade normal de mercado")
                        ProhibitionItem(text: "Usar linguagem alarmista ou sensacionalista")
                        ProhibitionItem(text: "Prometer retornos ou garantir resultados")
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Filosofia")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct PrincipleItem: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.blue)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct ProhibitionItem: View {
    let text: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "xmark.circle.fill")
                .foregroundStyle(.red)
            Text(text)
                .font(.subheadline)
        }
    }
}

// MARK: - Methodology View

struct MethodologyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Section {
                    Text("Cálculo do Score")
                        .font(.headline)

                    Text("O score geral de cada ativo é calculado considerando múltiplos fatores:")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    VStack(alignment: .leading, spacing: 8) {
                        MethodologyItem(factor: "Fundamentos", weight: "40%", description: "P/L, P/VP, DY, ROE, Dívida/PL")
                        MethodologyItem(factor: "Consistência", weight: "30%", description: "Volatilidade histórica e tendência")
                        MethodologyItem(factor: "Exposição Macro", weight: "20%", description: "Sensibilidade a juros, câmbio, inflação")
                        MethodologyItem(factor: "Momentum", weight: "10%", description: "Tendência recente de preços")
                    }
                }

                Section {
                    Text("Classificação de Status")
                        .font(.headline)

                    VStack(alignment: .leading, spacing: 12) {
                        StatusExplanation(
                            status: .saudavel,
                            range: "70-100",
                            description: "Fundamentos sólidos, tendência positiva, exposição controlada"
                        )

                        StatusExplanation(
                            status: .atencao,
                            range: "50-69",
                            description: "Alguns indicadores merecem monitoramento, mas sem risco imediato"
                        )

                        StatusExplanation(
                            status: .risco,
                            range: "0-49",
                            description: "Deterioração significativa dos fundamentos ou exposição elevada"
                        )
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Metodologia")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct MethodologyItem: View {
    let factor: String
    let weight: String
    let description: String

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(factor)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(weight)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.blue)
        }
        .padding(.vertical, 4)
    }
}

struct StatusExplanation: View {
    let status: HealthStatus
    let range: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            StatusBadge(status: status)

            VStack(alignment: .leading, spacing: 2) {
                Text("Score: \(range)")
                    .font(.caption)
                    .fontWeight(.medium)
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

// MARK: - Legal Disclaimer View

struct LegalDisclaimerView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Aviso Legal")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("""
                Este aplicativo fornece informações educacionais sobre o mercado financeiro e não constitui recomendação de investimento, consultoria financeira, ou qualquer forma de aconselhamento profissional.

                As análises apresentadas são baseadas em dados públicos e metodologias próprias, podendo conter imprecisões ou estar desatualizadas.

                Rentabilidade passada não é garantia de rentabilidade futura. Todo investimento envolve riscos, incluindo a possível perda do capital investido.

                Antes de tomar qualquer decisão de investimento, consulte um profissional certificado (CPA, CFP, AAI) que possa avaliar sua situação financeira individual, objetivos e tolerância a risco.

                O desenvolvedor não se responsabiliza por decisões tomadas com base nas informações apresentadas neste aplicativo.
                """)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle("Aviso Legal")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Privacy Policy View

struct PrivacyPolicyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Política de Privacidade")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("""
                Coleta de Dados:
                Este aplicativo coleta apenas os dados necessários para seu funcionamento, incluindo os ativos que você escolhe monitorar.

                Armazenamento:
                Todos os dados são armazenados localmente no seu dispositivo. Não enviamos seus dados pessoais para servidores externos.

                Dados de Mercado:
                As cotações e informações financeiras são obtidas de fontes públicas através de APIs de terceiros.

                Compartilhamento:
                Não compartilhamos, vendemos ou transferimos seus dados pessoais para terceiros.

                Seus Direitos:
                Você pode excluir todos os seus dados a qualquer momento desinstalando o aplicativo.
                """)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle("Privacidade")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Preview

#Preview {
    SettingsView()
        .environmentObject(UpdateManager())
}
