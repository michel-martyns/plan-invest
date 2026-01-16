'use client'

import { useState } from 'react'
import { useStore } from '@/lib/store'
import { UpdateHeader } from '@/components/update-header'
import {
  TrendingUp,
  TrendingDown,
  Minus,
  Filter,
  X
} from 'lucide-react'
import { cn, formatRelativeTime } from '@/lib/utils'
import { NewsItem, ImpactLevel, impactColors, sectorLabels } from '@/types'

const impactLabels: Record<ImpactLevel, string> = {
  'positivo': 'Positivo',
  'neutro': 'Neutro',
  'negativo': 'Negativo'
}

const impactIcons = {
  'positivo': TrendingUp,
  'neutro': Minus,
  'negativo': TrendingDown
}

export default function NewsPage() {
  const { news } = useStore()
  const [selectedImpact, setSelectedImpact] = useState<ImpactLevel | null>(null)

  const filteredNews = selectedImpact
    ? news.filter(n => n.impact === selectedImpact)
    : news

  // Calculate impact summary
  const summary = {
    total: news.length,
    positive: news.filter(n => n.impact === 'positivo').length,
    neutral: news.filter(n => n.impact === 'neutro').length,
    negative: news.filter(n => n.impact === 'negativo').length
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900">
      {/* Header */}
      <header className="bg-white dark:bg-gray-800 border-b border-gray-100 dark:border-gray-700">
        <div className="px-4 py-4">
          <h1 className="text-xl font-bold">Notícias</h1>
        </div>
        <UpdateHeader />
      </header>

      {/* Filters */}
      <div className="bg-white dark:bg-gray-800 border-b border-gray-100 dark:border-gray-700 px-4 py-3">
        <div className="flex items-center gap-2 overflow-x-auto">
          <Filter className="w-4 h-4 text-gray-400 flex-shrink-0" />
          <FilterChip
            label="Todas"
            isSelected={selectedImpact === null}
            onClick={() => setSelectedImpact(null)}
          />
          <FilterChip
            label="Positivas"
            isSelected={selectedImpact === 'positivo'}
            onClick={() => setSelectedImpact(selectedImpact === 'positivo' ? null : 'positivo')}
            color="text-green-500 bg-green-50"
          />
          <FilterChip
            label="Neutras"
            isSelected={selectedImpact === 'neutro'}
            onClick={() => setSelectedImpact(selectedImpact === 'neutro' ? null : 'neutro')}
            color="text-blue-500 bg-blue-50"
          />
          <FilterChip
            label="Negativas"
            isSelected={selectedImpact === 'negativo'}
            onClick={() => setSelectedImpact(selectedImpact === 'negativo' ? null : 'negativo')}
            color="text-red-500 bg-red-50"
          />
        </div>
      </div>

      <div className="p-4 space-y-4">
        {/* Impact Summary */}
        <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm">
          <div className="flex justify-between items-center mb-3">
            <h3 className="font-semibold">Resumo do Noticiário</h3>
            <span className="text-sm text-gray-500">{summary.total} notícias</span>
          </div>

          {/* Sentiment Bar */}
          <div className="flex h-2 rounded-full overflow-hidden mb-3">
            <div
              className="bg-green-500"
              style={{ width: `${(summary.positive / summary.total) * 100}%` }}
            />
            <div
              className="bg-blue-500"
              style={{ width: `${(summary.neutral / summary.total) * 100}%` }}
            />
            <div
              className="bg-red-500"
              style={{ width: `${(summary.negative / summary.total) * 100}%` }}
            />
          </div>

          <div className="grid grid-cols-3 text-center text-sm">
            <div>
              <p className="font-semibold text-green-500">{summary.positive}</p>
              <p className="text-xs text-gray-500">Positivas</p>
            </div>
            <div>
              <p className="font-semibold text-blue-500">{summary.neutral}</p>
              <p className="text-xs text-gray-500">Neutras</p>
            </div>
            <div>
              <p className="font-semibold text-red-500">{summary.negative}</p>
              <p className="text-xs text-gray-500">Negativas</p>
            </div>
          </div>
        </div>

        {/* News List */}
        <div className="space-y-3">
          {filteredNews.map(item => (
            <NewsCard key={item.id} item={item} />
          ))}
        </div>

        {filteredNews.length === 0 && (
          <div className="text-center py-8">
            <p className="text-gray-500">Nenhuma notícia encontrada</p>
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

function FilterChip({ label, isSelected, onClick, color }: {
  label: string
  isSelected: boolean
  onClick: () => void
  color?: string
}) {
  return (
    <button
      onClick={onClick}
      className={cn(
        'px-3 py-1.5 rounded-full text-sm font-medium whitespace-nowrap transition-colors',
        isSelected
          ? 'bg-blue-500 text-white'
          : color || 'bg-gray-100 text-gray-600 hover:bg-gray-200'
      )}
    >
      {label}
    </button>
  )
}

function NewsCard({ item }: { item: NewsItem }) {
  const ImpactIcon = impactIcons[item.impact]
  const isRecent = Date.now() - new Date(item.publishedAt).getTime() < 3600000

  return (
    <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm">
      {/* Header */}
      <div className="flex items-center gap-2 mb-2">
        <ImpactIcon className={cn('w-4 h-4', impactColors[item.impact])} />
        <span className="text-sm font-medium text-gray-600">{item.source}</span>
        <span className="flex-1" />
        {isRecent && (
          <span className="text-xs font-bold text-white bg-red-500 px-2 py-0.5 rounded-full">
            NOVO
          </span>
        )}
        <span className="text-xs text-gray-400">
          {formatRelativeTime(new Date(item.publishedAt))}
        </span>
      </div>

      {/* Title */}
      <h3 className="font-medium mb-2 leading-snug">{item.title}</h3>

      {/* Summary */}
      {item.summary && (
        <p className="text-sm text-gray-500 dark:text-gray-400 mb-3 line-clamp-2">
          {item.summary}
        </p>
      )}

      {/* Footer */}
      <div className="flex items-center gap-2 flex-wrap">
        {item.affectedSectors.slice(0, 2).map(sector => (
          <span
            key={sector}
            className="text-xs bg-gray-100 dark:bg-gray-700 text-gray-600 dark:text-gray-300 px-2 py-1 rounded"
          >
            {sectorLabels[sector]}
          </span>
        ))}
        {item.affectedSectors.length > 2 && (
          <span className="text-xs text-gray-400">
            +{item.affectedSectors.length - 2}
          </span>
        )}
      </div>
    </div>
  )
}
