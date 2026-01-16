'use client'

import { useParams, useRouter } from 'next/navigation'
import { useStore } from '@/lib/store'
import {
  ArrowLeft,
  TrendingUp,
  TrendingDown,
  CheckCircle,
  AlertTriangle,
  XOctagon,
  Building2,
  Building,
  BarChart3,
  Banknote
} from 'lucide-react'
import { formatCurrency, formatPercent, cn, getScoreColor, getChangeColor } from '@/lib/utils'
import { statusBgColors, statusLabels, sectorLabels, assetTypeLabels } from '@/types'
import { LineChart, Line, XAxis, YAxis, ResponsiveContainer, Tooltip } from 'recharts'

const typeIcons = {
  'acao': Building2,
  'fii': Building,
  'etf': BarChart3,
  'renda-fixa': Banknote
}

const statusIcons = {
  'saudavel': CheckCircle,
  'atencao': AlertTriangle,
  'risco': XOctagon
}

export default function AssetDetailPage() {
  const params = useParams()
  const router = useRouter()
  const { getAssetByTicker } = useStore()

  const ticker = params.ticker as string
  const asset = getAssetByTicker(ticker)

  if (!asset) {
    return (
      <div className="min-h-screen bg-gray-50 dark:bg-gray-900 flex items-center justify-center">
        <p className="text-gray-500">Ativo não encontrado</p>
      </div>
    )
  }

  const TypeIcon = typeIcons[asset.type]
  const StatusIcon = statusIcons[asset.status]
  const priceChange = asset.previousClose > 0
    ? ((asset.currentPrice - asset.previousClose) / asset.previousClose) * 100
    : 0

  // Mock chart data
  const chartData = Array.from({ length: 30 }, (_, i) => ({
    day: i + 1,
    price: asset.currentPrice * (1 + (Math.random() - 0.5) * 0.1)
  }))

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900">
      {/* Header */}
      <header className="bg-white dark:bg-gray-800 border-b border-gray-100 dark:border-gray-700 sticky top-0 z-10">
        <div className="px-4 py-4 flex items-center gap-4">
          <button onClick={() => router.back()} className="p-2 -ml-2 hover:bg-gray-100 rounded-full">
            <ArrowLeft className="w-5 h-5" />
          </button>
          <h1 className="text-xl font-bold">{asset.ticker}</h1>
        </div>
      </header>

      <div className="p-4 space-y-4">
        {/* Header Card */}
        <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm">
          <div className="flex justify-between items-start mb-4">
            <div className="flex items-center gap-2">
              <h2 className="text-2xl font-bold">{asset.ticker}</h2>
              <TypeIcon className="w-5 h-5 text-gray-400" />
            </div>
            <div className={cn('flex items-center gap-1 px-3 py-1 rounded-full text-sm font-medium', statusBgColors[asset.status])}>
              <StatusIcon className="w-4 h-4" />
              {statusLabels[asset.status]}
            </div>
          </div>

          <p className="text-gray-500 dark:text-gray-400 mb-4">{asset.name}</p>

          <div className="flex justify-between items-end">
            <div>
              <p className="text-sm text-gray-500">Cotação Atual</p>
              <p className="text-3xl font-bold">{formatCurrency(asset.currentPrice)}</p>
            </div>
            <div className="text-right">
              <p className="text-sm text-gray-500">Variação</p>
              <div className={cn('flex items-center gap-1 text-xl font-semibold', getChangeColor(priceChange))}>
                {priceChange >= 0 ? <TrendingUp className="w-5 h-5" /> : <TrendingDown className="w-5 h-5" />}
                {formatPercent(priceChange, true)}
              </div>
            </div>
          </div>
        </div>

        {/* Chart */}
        <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm">
          <h3 className="font-semibold mb-4">Histórico de Preços</h3>
          <div className="h-48">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={chartData}>
                <XAxis dataKey="day" hide />
                <YAxis hide domain={['auto', 'auto']} />
                <Tooltip
                  formatter={(value: number) => [formatCurrency(value), 'Preço']}
                  labelFormatter={(label) => `Dia ${label}`}
                />
                <Line
                  type="monotone"
                  dataKey="price"
                  stroke={priceChange >= 0 ? '#22c55e' : '#ef4444'}
                  strokeWidth={2}
                  dot={false}
                />
              </LineChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* Scores */}
        <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm">
          <h3 className="font-semibold mb-4">Indicadores</h3>
          <div className="space-y-4">
            <ScoreRow label="Score Geral" score={(asset.fundamentalScore + asset.consistencyScore) / 2} />
            <ScoreRow label="Fundamentos" score={asset.fundamentalScore} />
            <ScoreRow label="Consistência" score={asset.consistencyScore} />

            <div className="border-t border-gray-100 dark:border-gray-700 pt-4 grid grid-cols-2 gap-4">
              <div>
                <p className="text-xs text-gray-500">Exposição Macro</p>
                <p className="font-medium capitalize">{asset.macroExposure}</p>
              </div>
              <div className="text-right">
                <p className="text-xs text-gray-500">Dep. Externa</p>
                <p className="font-medium capitalize">{asset.externalDependency}</p>
              </div>
            </div>
          </div>
        </div>

        {/* Analysis */}
        <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm">
          <div className="flex justify-between items-center mb-3">
            <h3 className="font-semibold">Análise</h3>
            <span className="text-xs text-gray-400 bg-gray-100 dark:bg-gray-700 px-2 py-1 rounded">
              {sectorLabels[asset.sector]}
            </span>
          </div>
          <p className="text-sm text-gray-600 dark:text-gray-300 leading-relaxed">
            {asset.analysis}
          </p>
        </div>

        {/* Fundamentals */}
        {(asset.priceToEarnings || asset.dividendYield) && (
          <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm">
            <h3 className="font-semibold mb-4">Indicadores Fundamentalistas</h3>
            <div className="grid grid-cols-3 gap-4">
              {asset.priceToEarnings && (
                <FundamentalItem label="P/L" value={asset.priceToEarnings.toFixed(1)} />
              )}
              {asset.priceToBook && (
                <FundamentalItem label="P/VP" value={asset.priceToBook.toFixed(2)} />
              )}
              {asset.dividendYield && (
                <FundamentalItem label="DY" value={`${asset.dividendYield.toFixed(1)}%`} />
              )}
              {asset.returnOnEquity && (
                <FundamentalItem label="ROE" value={`${asset.returnOnEquity.toFixed(1)}%`} />
              )}
              {asset.debtToEquity && (
                <FundamentalItem label="Dív/PL" value={`${asset.debtToEquity.toFixed(0)}%`} />
              )}
            </div>
          </div>
        )}

        {/* Disclaimer */}
        <p className="text-xs text-gray-400 text-center px-4 py-6">
          Este aplicativo fornece informações educacionais e não constitui recomendação de investimento.
        </p>
      </div>
    </div>
  )
}

function ScoreRow({ label, score }: { label: string; score: number }) {
  return (
    <div className="flex items-center gap-3">
      <span className="text-sm text-gray-500 w-24">{label}</span>
      <div className="flex-1 bg-gray-100 dark:bg-gray-700 rounded-full h-2">
        <div
          className={cn('h-2 rounded-full transition-all', score >= 70 ? 'bg-green-500' : score >= 50 ? 'bg-yellow-500' : 'bg-red-500')}
          style={{ width: `${score}%` }}
        />
      </div>
      <span className={cn('font-semibold w-12 text-right', getScoreColor(score))}>
        {score.toFixed(0)}
      </span>
    </div>
  )
}

function FundamentalItem({ label, value }: { label: string; value: string }) {
  return (
    <div className="text-center">
      <p className="text-xs text-gray-500 mb-1">{label}</p>
      <p className="font-semibold">{value}</p>
    </div>
  )
}
