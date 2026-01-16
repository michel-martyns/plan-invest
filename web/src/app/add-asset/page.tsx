'use client'

import { useState } from 'react'
import { useRouter } from 'next/navigation'
import { ArrowLeft, Search, Plus } from 'lucide-react'
import { useStore } from '@/lib/store'
import { Asset, AssetType, Sector, assetTypeLabels, sectorLabels } from '@/types'
import { cn } from '@/lib/utils'

const popularAssets = [
  { ticker: 'ITUB4', name: 'Itaú Unibanco', type: 'acao' as AssetType, sector: 'financeiro' as Sector },
  { ticker: 'VALE3', name: 'Vale', type: 'acao' as AssetType, sector: 'materiais' as Sector },
  { ticker: 'PETR4', name: 'Petrobras', type: 'acao' as AssetType, sector: 'petroleo' as Sector },
  { ticker: 'BBDC4', name: 'Bradesco', type: 'acao' as AssetType, sector: 'financeiro' as Sector },
  { ticker: 'HGLG11', name: 'CSHG Logística', type: 'fii' as AssetType, sector: 'imobiliario' as Sector },
  { ticker: 'XPML11', name: 'XP Malls', type: 'fii' as AssetType, sector: 'imobiliario' as Sector },
  { ticker: 'BOVA11', name: 'iShares Ibovespa', type: 'etf' as AssetType, sector: 'outros' as Sector },
  { ticker: 'IVVB11', name: 'iShares S&P 500', type: 'etf' as AssetType, sector: 'outros' as Sector },
]

export default function AddAssetPage() {
  const router = useRouter()
  const { addAsset, assets } = useStore()

  const [ticker, setTicker] = useState('')
  const [name, setName] = useState('')
  const [type, setType] = useState<AssetType>('acao')
  const [sector, setSector] = useState<Sector>('outros')
  const [error, setError] = useState('')

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault()
    setError('')

    if (!ticker.trim()) {
      setError('Digite o ticker do ativo')
      return
    }

    if (!name.trim()) {
      setError('Digite o nome do ativo')
      return
    }

    // Check if already exists
    if (assets.some(a => a.ticker.toUpperCase() === ticker.toUpperCase())) {
      setError('Este ativo já está na sua carteira')
      return
    }

    const newAsset: Asset = {
      id: Date.now().toString(),
      ticker: ticker.toUpperCase(),
      name,
      type,
      sector,
      status: 'atencao',
      currentPrice: 0,
      previousClose: 0,
      fundamentalScore: 50,
      consistencyScore: 50,
      macroExposure: 'moderada',
      externalDependency: 'moderada',
      analysis: 'Análise pendente. Os dados serão atualizados em breve.',
      lastUpdated: new Date(),
      isWatched: true
    }

    addAsset(newAsset)
    router.push('/')
  }

  const handleQuickAdd = (asset: typeof popularAssets[0]) => {
    if (assets.some(a => a.ticker === asset.ticker)) {
      setError('Este ativo já está na sua carteira')
      return
    }

    setTicker(asset.ticker)
    setName(asset.name)
    setType(asset.type)
    setSector(asset.sector)
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900">
      <header className="bg-white dark:bg-gray-800 border-b border-gray-100 dark:border-gray-700 sticky top-0 z-10">
        <div className="px-4 py-4 flex items-center gap-4">
          <button onClick={() => router.back()} className="p-2 -ml-2 hover:bg-gray-100 rounded-full">
            <ArrowLeft className="w-5 h-5" />
          </button>
          <h1 className="text-xl font-bold">Adicionar Ativo</h1>
        </div>
      </header>

      <div className="p-4 space-y-6">
        <form onSubmit={handleSubmit} className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm space-y-4">
          <h2 className="font-semibold">Informações do Ativo</h2>

          <div>
            <label className="block text-sm text-gray-500 mb-1">Ticker</label>
            <input
              type="text"
              value={ticker}
              onChange={(e) => setTicker(e.target.value.toUpperCase())}
              placeholder="Ex: ITUB4"
              className="w-full px-4 py-2 rounded-lg border border-gray-200 dark:border-gray-700 bg-white dark:bg-gray-800 focus:ring-2 focus:ring-blue-500 focus:border-transparent outline-none"
            />
          </div>

          <div>
            <label className="block text-sm text-gray-500 mb-1">Nome</label>
            <input
              type="text"
              value={name}
              onChange={(e) => setName(e.target.value)}
              placeholder="Ex: Itaú Unibanco"
              className="w-full px-4 py-2 rounded-lg border border-gray-200 dark:border-gray-700 bg-white dark:bg-gray-800 focus:ring-2 focus:ring-blue-500 focus:border-transparent outline-none"
            />
          </div>

          <div>
            <label className="block text-sm text-gray-500 mb-1">Tipo</label>
            <select
              value={type}
              onChange={(e) => setType(e.target.value as AssetType)}
              className="w-full px-4 py-2 rounded-lg border border-gray-200 dark:border-gray-700 bg-white dark:bg-gray-800 focus:ring-2 focus:ring-blue-500 focus:border-transparent outline-none"
            >
              {Object.entries(assetTypeLabels).map(([value, label]) => (
                <option key={value} value={value}>{label}</option>
              ))}
            </select>
          </div>

          <div>
            <label className="block text-sm text-gray-500 mb-1">Setor</label>
            <select
              value={sector}
              onChange={(e) => setSector(e.target.value as Sector)}
              className="w-full px-4 py-2 rounded-lg border border-gray-200 dark:border-gray-700 bg-white dark:bg-gray-800 focus:ring-2 focus:ring-blue-500 focus:border-transparent outline-none"
            >
              {Object.entries(sectorLabels).map(([value, label]) => (
                <option key={value} value={value}>{label}</option>
              ))}
            </select>
          </div>

          {error && (
            <p className="text-sm text-red-500">{error}</p>
          )}

          <button
            type="submit"
            className="w-full py-3 bg-blue-500 text-white font-medium rounded-lg hover:bg-blue-600 transition-colors flex items-center justify-center gap-2"
          >
            <Plus className="w-5 h-5" />
            Adicionar Ativo
          </button>
        </form>

        <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm">
          <h2 className="font-semibold mb-4">Ativos Populares</h2>
          <div className="space-y-2">
            {popularAssets.map((asset) => {
              const isAdded = assets.some(a => a.ticker === asset.ticker)
              return (
                <button
                  key={asset.ticker}
                  onClick={() => !isAdded && handleQuickAdd(asset)}
                  disabled={isAdded}
                  className={cn(
                    'w-full p-3 rounded-lg flex items-center justify-between transition-colors',
                    isAdded
                      ? 'bg-gray-100 dark:bg-gray-700 opacity-50'
                      : 'hover:bg-gray-50 dark:hover:bg-gray-700/50'
                  )}
                >
                  <div className="text-left">
                    <p className="font-medium">{asset.ticker}</p>
                    <p className="text-sm text-gray-500">{asset.name}</p>
                  </div>
                  {isAdded ? (
                    <span className="text-xs text-gray-500">Adicionado</span>
                  ) : (
                    <Plus className="w-5 h-5 text-blue-500" />
                  )}
                </button>
              )
            })}
          </div>
        </div>
      </div>
    </div>
  )
}
