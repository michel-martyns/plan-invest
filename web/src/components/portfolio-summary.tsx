'use client'

import { CheckCircle, AlertTriangle, XOctagon } from 'lucide-react'
import { PortfolioStats } from '@/types'
import { cn, getScoreColor } from '@/lib/utils'

interface PortfolioSummaryProps {
  stats: PortfolioStats
}

export function PortfolioSummary({ stats }: PortfolioSummaryProps) {
  return (
    <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm">
      <div className="flex justify-between items-center mb-4">
        <h2 className="font-semibold text-lg">Resumo da Carteira</h2>
        <span className="text-sm text-gray-500">{stats.totalAssets} ativos</span>
      </div>

      <div className="grid grid-cols-3 gap-4 mb-4">
        <StatusIndicator
          icon={CheckCircle}
          count={stats.healthyCount}
          label="Saudáveis"
          color="text-green-500"
        />
        <StatusIndicator
          icon={AlertTriangle}
          count={stats.attentionCount}
          label="Atenção"
          color="text-yellow-500"
        />
        <StatusIndicator
          icon={XOctagon}
          count={stats.riskCount}
          label="Risco"
          color="text-red-500"
        />
      </div>

      <div className="border-t border-gray-100 dark:border-gray-700 pt-3">
        <div className="flex justify-between items-center">
          <span className="text-sm text-gray-500">Score médio</span>
          <span className={cn('font-semibold', getScoreColor(stats.averageScore))}>
            {stats.averageScore.toFixed(0)}/100
          </span>
        </div>
      </div>
    </div>
  )
}

interface StatusIndicatorProps {
  icon: React.ElementType
  count: number
  label: string
  color: string
}

function StatusIndicator({ icon: Icon, count, label, color }: StatusIndicatorProps) {
  return (
    <div className="text-center">
      <div className="flex items-center justify-center gap-1 mb-1">
        <Icon className={cn('w-4 h-4', color)} />
        <span className="text-xl font-semibold">{count}</span>
      </div>
      <span className="text-xs text-gray-500">{label}</span>
    </div>
  )
}
