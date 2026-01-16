'use client'

import { useStore } from '@/lib/store'
import { UpdateHeader } from '@/components/update-header'
import { PortfolioSummary } from '@/components/portfolio-summary'
import { AssetCard } from '@/components/asset-card'
import { Plus, PieChart } from 'lucide-react'
import Link from 'next/link'

export default function DashboardPage() {
  const { assets, getPortfolioStats } = useStore()
  const stats = getPortfolioStats()

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900">
      {/* Header */}
      <header className="bg-white dark:bg-gray-800 border-b border-gray-100 dark:border-gray-700">
        <div className="px-4 py-4 flex justify-between items-center">
          <h1 className="text-xl font-bold">Carteira</h1>
          <Link
            href="/add-asset"
            className="p-2 bg-blue-500 text-white rounded-full hover:bg-blue-600 transition-colors"
          >
            <Plus className="w-5 h-5" />
          </Link>
        </div>
        <UpdateHeader />
      </header>

      {/* Content */}
      <div className="p-4 space-y-4">
        {/* Portfolio Summary */}
        {assets.length > 0 && <PortfolioSummary stats={stats} />}

        {/* Assets List */}
        {assets.length === 0 ? (
          <EmptyState />
        ) : (
          <div className="space-y-3">
            <h2 className="font-semibold text-gray-700 dark:text-gray-300">
              Seus Ativos
            </h2>
            {assets.map(asset => (
              <AssetCard key={asset.id} asset={asset} />
            ))}
          </div>
        )}

        {/* Disclaimer */}
        <Disclaimer />
      </div>
    </div>
  )
}

function EmptyState() {
  return (
    <div className="bg-white dark:bg-gray-800 rounded-xl p-8 text-center">
      <PieChart className="w-12 h-12 text-gray-300 mx-auto mb-4" />
      <h3 className="font-semibold text-lg mb-2">Nenhum ativo monitorado</h3>
      <p className="text-sm text-gray-500 mb-4">
        Adicione ativos para começar a acompanhar sua carteira
      </p>
      <Link
        href="/add-asset"
        className="inline-flex items-center gap-2 px-4 py-2 bg-blue-500 text-white rounded-lg hover:bg-blue-600 transition-colors"
      >
        <Plus className="w-4 h-4" />
        Adicionar Ativo
      </Link>
    </div>
  )
}

function Disclaimer() {
  return (
    <p className="text-xs text-gray-400 text-center px-4 py-6">
      Este aplicativo fornece informações educacionais e não constitui recomendação de investimento.
      Consulte um profissional certificado antes de tomar decisões financeiras.
    </p>
  )
}
