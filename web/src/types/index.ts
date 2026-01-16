// Tipos de Ativos
export type AssetType = 'acao' | 'fii' | 'etf' | 'renda-fixa'

export type Sector =
  | 'financeiro'
  | 'energia'
  | 'consumo'
  | 'saude'
  | 'tecnologia'
  | 'industrial'
  | 'materiais'
  | 'utilidades'
  | 'imobiliario'
  | 'comunicacao'
  | 'petroleo'
  | 'agronegocio'
  | 'varejo'
  | 'outros'

export type HealthStatus = 'saudavel' | 'atencao' | 'risco'

export type ExposureLevel = 'baixa' | 'moderada' | 'alta'

export type Trend = 'alta' | 'estavel' | 'baixa'

export type ImpactLevel = 'positivo' | 'neutro' | 'negativo'

export type ConfidenceLevel = 'alta' | 'moderada' | 'baixa'

export type EconomicOutlook = 'otimista' | 'neutro' | 'cauteloso' | 'pessimista'

// Interfaces
export interface Asset {
  id: string
  ticker: string
  name: string
  type: AssetType
  sector: Sector
  status: HealthStatus
  currentPrice: number
  previousClose: number
  fundamentalScore: number
  consistencyScore: number
  macroExposure: ExposureLevel
  externalDependency: ExposureLevel
  analysis: string
  lastUpdated: Date
  isWatched: boolean
  // Dados fundamentalistas
  priceToEarnings?: number
  priceToBook?: number
  dividendYield?: number
  returnOnEquity?: number
  debtToEquity?: number
}

export interface MacroScenario {
  id: string
  selic: number
  ipca: number
  cambio: number
  pib: number
  riscoBrasil: number
  desemprego: number
  fedFundsRate: number
  sp500Change: number
  trend: Trend
  confianca: ConfidenceLevel
  outlook: EconomicOutlook
  analise: string
  riscosPrincipais: string[]
  oportunidades: string[]
  selicProjetada: number
  ipcaProjetado: number
  cambioProjetado: number
  lastUpdated: Date
}

export interface NewsItem {
  id: string
  title: string
  source: string
  url: string
  publishedAt: Date
  impact: ImpactLevel
  category: NewsCategory
  affectedSectors: Sector[]
  summary: string
  relevance: number
  isRead: boolean
}

export type NewsCategory =
  | 'economia'
  | 'politica'
  | 'empresas'
  | 'internacional'
  | 'commodities'
  | 'bancos-centrais'
  | 'mercados'

export interface PricePoint {
  date: Date
  close: number
}

export interface PortfolioStats {
  totalAssets: number
  healthyCount: number
  attentionCount: number
  riskCount: number
  averageScore: number
}

// Helpers
export const assetTypeLabels: Record<AssetType, string> = {
  'acao': 'Ação',
  'fii': 'FII',
  'etf': 'ETF',
  'renda-fixa': 'Renda Fixa'
}

export const sectorLabels: Record<Sector, string> = {
  'financeiro': 'Financeiro',
  'energia': 'Energia',
  'consumo': 'Consumo',
  'saude': 'Saúde',
  'tecnologia': 'Tecnologia',
  'industrial': 'Industrial',
  'materiais': 'Materiais Básicos',
  'utilidades': 'Utilidades',
  'imobiliario': 'Imobiliário',
  'comunicacao': 'Comunicação',
  'petroleo': 'Petróleo e Gás',
  'agronegocio': 'Agronegócio',
  'varejo': 'Varejo',
  'outros': 'Outros'
}

export const statusLabels: Record<HealthStatus, string> = {
  'saudavel': 'Saudável',
  'atencao': 'Atenção',
  'risco': 'Risco'
}

export const statusColors: Record<HealthStatus, string> = {
  'saudavel': 'text-green-500',
  'atencao': 'text-yellow-500',
  'risco': 'text-red-500'
}

export const statusBgColors: Record<HealthStatus, string> = {
  'saudavel': 'bg-green-500/10 text-green-500',
  'atencao': 'bg-yellow-500/10 text-yellow-500',
  'risco': 'bg-red-500/10 text-red-500'
}

export const impactColors: Record<ImpactLevel, string> = {
  'positivo': 'text-green-500',
  'neutro': 'text-blue-500',
  'negativo': 'text-red-500'
}
