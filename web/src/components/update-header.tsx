'use client'

import { RefreshCw, CheckCircle, AlertCircle } from 'lucide-react'
import { formatRelativeTime, cn } from '@/lib/utils'
import { useStore } from '@/lib/store'

export function UpdateHeader() {
  const { isLoading, lastUpdated, error, refreshData } = useStore()

  const isStale = lastUpdated
    ? Date.now() - new Date(lastUpdated).getTime() > 20 * 60 * 1000
    : true

  return (
    <div className="flex items-center justify-between px-4 py-2 bg-white dark:bg-gray-800 border-b border-gray-100 dark:border-gray-700">
      <div className="flex items-center gap-2">
        {isLoading ? (
          <>
            <RefreshCw className="w-4 h-4 text-blue-500 animate-spin" />
            <span className="text-sm text-gray-500">Atualizando...</span>
          </>
        ) : error ? (
          <>
            <AlertCircle className="w-4 h-4 text-red-500" />
            <span className="text-sm text-red-500">Erro ao atualizar</span>
          </>
        ) : (
          <>
            {isStale ? (
              <AlertCircle className="w-4 h-4 text-orange-500" />
            ) : (
              <CheckCircle className="w-4 h-4 text-green-500" />
            )}
            <span className="text-sm text-gray-500">
              {lastUpdated ? `Atualizado ${formatRelativeTime(new Date(lastUpdated))}` : 'Nunca atualizado'}
            </span>
          </>
        )}
      </div>

      <button
        onClick={() => refreshData()}
        disabled={isLoading}
        className={cn(
          'p-2 rounded-full transition-colors',
          isLoading
            ? 'text-gray-300'
            : 'text-blue-500 hover:bg-blue-50 active:bg-blue-100'
        )}
      >
        <RefreshCw className={cn('w-5 h-5', isLoading && 'animate-spin')} />
      </button>
    </div>
  )
}
