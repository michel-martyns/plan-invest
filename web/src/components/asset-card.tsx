'use client'

import Link from 'next/link'
import {
  Building2,
  Building,
  BarChart3,
  Banknote,
  TrendingUp,
  TrendingDown,
  CheckCircle,
  AlertTriangle,
  XOctagon
} from 'lucide-react'
import { Asset, statusBgColors, statusLabels, sectorLabels, assetTypeLabels } from '@/types'
import { formatCurrency, formatPercent, cn, getChangeColor, getScoreColor } from '@/lib/utils'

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

interface AssetCardProps {
  asset: Asset
}

export function AssetCard({ asset }: AssetCardProps) {
  const TypeIcon = typeIcons[asset.type]
  const StatusIcon = statusIcons[asset.status]
  const priceChange = asset.previousClose > 0
    ? ((asset.currentPrice - asset.previousClose) / asset.previousClose) * 100
    : 0

  return (
    <Link href={`/asset/${asset.ticker}`}>
      <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm hover:shadow-md transition-shadow">
        {/* Header */}
        <div className="flex justify-between items-start mb-3">
          <div className="flex items-center gap-2">
            <span className="font-bold text-lg">{asset.ticker}</span>
            <TypeIcon className="w-4 h-4 text-gray-400" />
          </div>
          <div className={cn('flex items-center gap-1 px-2 py-1 rounded-full text-xs font-medium', statusBgColors[asset.status])}>
            <StatusIcon className="w-3 h-3" />
            {statusLabels[asset.status]}
          </div>
        </div>

        <p className="text-sm text-gray-500 dark:text-gray-400 mb-3 truncate">{asset.name}</p>

        {/* Price */}
        <div className="flex justify-between items-end mb-3">
          <div>
            <p className="text-xl font-semibold">{formatCurrency(asset.currentPrice)}</p>
            <div className={cn('flex items-center gap-1 text-sm', getChangeColor(priceChange))}>
              {priceChange >= 0 ? <TrendingUp className="w-4 h-4" /> : <TrendingDown className="w-4 h-4" />}
              {formatPercent(priceChange, true)}
            </div>
          </div>

          {/* Scores */}
          <div className="text-right text-sm">
            <div className="flex items-center gap-2 justify-end">
              <span className="text-gray-500">Fund.</span>
              <span className={cn('font-medium', getScoreColor(asset.fundamentalScore))}>
                {asset.fundamentalScore}
              </span>
            </div>
            <div className="flex items-center gap-2 justify-end">
              <span className="text-gray-500">Cons.</span>
              <span className={cn('font-medium', getScoreColor(asset.consistencyScore))}>
                {asset.consistencyScore}
              </span>
            </div>
          </div>
        </div>

        {/* Analysis preview */}
        {asset.analysis && (
          <p className="text-xs text-gray-500 dark:text-gray-400 line-clamp-2 mb-2">
            {asset.analysis}
          </p>
        )}

        {/* Footer */}
        <div className="flex justify-between items-center text-xs text-gray-400">
          <span>{sectorLabels[asset.sector]}</span>
          <span>Atualizado há pouco</span>
        </div>
      </div>
    </Link>
  )
}
