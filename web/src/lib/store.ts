import { create } from 'zustand'
import { persist } from 'zustand/middleware'
import { Asset, MacroScenario, NewsItem, PortfolioStats } from '@/types'
import { sampleAssets, sampleMacro, sampleNews } from './sample-data'

interface AppState {
  // Data
  assets: Asset[]
  macroScenario: MacroScenario | null
  news: NewsItem[]

  // UI State
  isLoading: boolean
  lastUpdated: Date | null
  error: string | null

  // Actions
  addAsset: (asset: Asset) => void
  removeAsset: (id: string) => void
  updateAsset: (id: string, updates: Partial<Asset>) => void
  setAssets: (assets: Asset[]) => void
  setMacroScenario: (scenario: MacroScenario) => void
  setNews: (news: NewsItem[]) => void
  setLoading: (loading: boolean) => void
  setError: (error: string | null) => void
  refreshData: () => Promise<void>

  // Computed
  getAssetById: (id: string) => Asset | undefined
  getAssetByTicker: (ticker: string) => Asset | undefined
  getPortfolioStats: () => PortfolioStats
}

export const useStore = create<AppState>()(
  persist(
    (set, get) => ({
      // Initial State
      assets: sampleAssets,
      macroScenario: sampleMacro,
      news: sampleNews,
      isLoading: false,
      lastUpdated: new Date(),
      error: null,

      // Actions
      addAsset: (asset) => set((state) => ({
        assets: [...state.assets, asset]
      })),

      removeAsset: (id) => set((state) => ({
        assets: state.assets.filter(a => a.id !== id)
      })),

      updateAsset: (id, updates) => set((state) => ({
        assets: state.assets.map(a =>
          a.id === id ? { ...a, ...updates, lastUpdated: new Date() } : a
        )
      })),

      setAssets: (assets) => set({ assets }),

      setMacroScenario: (scenario) => set({ macroScenario: scenario }),

      setNews: (news) => set({ news }),

      setLoading: (loading) => set({ isLoading: loading }),

      setError: (error) => set({ error }),

      refreshData: async () => {
        set({ isLoading: true, error: null })
        try {
          // Simulate API call delay
          await new Promise(resolve => setTimeout(resolve, 1000))

          // Update with sample data (in production, fetch from real APIs)
          set({
            assets: sampleAssets.map(a => ({
              ...a,
              lastUpdated: new Date(),
              currentPrice: a.currentPrice * (1 + (Math.random() - 0.5) * 0.02)
            })),
            macroScenario: { ...sampleMacro, lastUpdated: new Date() },
            news: sampleNews.map(n => ({ ...n, publishedAt: new Date() })),
            lastUpdated: new Date(),
            isLoading: false
          })
        } catch (error) {
          set({ error: 'Erro ao atualizar dados', isLoading: false })
        }
      },

      // Computed
      getAssetById: (id) => get().assets.find(a => a.id === id),

      getAssetByTicker: (ticker) => get().assets.find(a => a.ticker === ticker),

      getPortfolioStats: () => {
        const assets = get().assets
        return {
          totalAssets: assets.length,
          healthyCount: assets.filter(a => a.status === 'saudavel').length,
          attentionCount: assets.filter(a => a.status === 'atencao').length,
          riskCount: assets.filter(a => a.status === 'risco').length,
          averageScore: assets.length > 0
            ? assets.reduce((sum, a) => sum + (a.fundamentalScore * 0.5 + a.consistencyScore * 0.5), 0) / assets.length
            : 0
        }
      }
    }),
    {
      name: 'planinvest-storage',
      partialize: (state) => ({
        assets: state.assets,
        lastUpdated: state.lastUpdated
      })
    }
  )
)
