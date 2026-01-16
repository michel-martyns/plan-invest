'use client'

import { useRouter } from 'next/navigation'
import { ArrowLeft } from 'lucide-react'
import { cn, getScoreColor } from '@/lib/utils'

export default function MethodologyPage() {
  const router = useRouter()

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900">
      <header className="bg-white dark:bg-gray-800 border-b border-gray-100 dark:border-gray-700 sticky top-0 z-10">
        <div className="px-4 py-4 flex items-center gap-4">
          <button onClick={() => router.back()} className="p-2 -ml-2 hover:bg-gray-100 rounded-full">
            <ArrowLeft className="w-5 h-5" />
          </button>
          <h1 className="text-xl font-bold">Metodologia</h1>
        </div>
      </header>

      <div className="p-4 space-y-4">
        <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm space-y-4">
          <h2 className="font-semibold text-lg">Cálculo do Score</h2>
          <p className="text-sm text-gray-500">
            O score geral de cada ativo é calculado considerando múltiplos fatores:
          </p>

          <div className="space-y-3">
            <WeightItem factor="Fundamentos" weight="40%" description="P/L, P/VP, DY, ROE, Dívida/PL" />
            <WeightItem factor="Consistência" weight="30%" description="Volatilidade histórica e tendência" />
            <WeightItem factor="Exposição Macro" weight="20%" description="Sensibilidade a juros, câmbio, inflação" />
            <WeightItem factor="Momentum" weight="10%" description="Tendência recente de preços" />
          </div>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm space-y-4">
          <h2 className="font-semibold text-lg">Classificação de Status</h2>

          <StatusExplanation
            status="Saudável"
            range="70-100"
            color="green"
            description="Fundamentos sólidos, tendência positiva, exposição controlada"
          />

          <StatusExplanation
            status="Atenção"
            range="50-69"
            color="yellow"
            description="Alguns indicadores merecem monitoramento, mas sem risco imediato"
          />

          <StatusExplanation
            status="Risco"
            range="0-49"
            color="red"
            description="Deterioração significativa dos fundamentos ou exposição elevada"
          />
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm space-y-4">
          <h2 className="font-semibold text-lg">Indicadores Analisados</h2>

          <div className="space-y-2 text-sm">
            <IndicatorItem label="P/L (Preço/Lucro)" description="Quanto o mercado paga por cada real de lucro" />
            <IndicatorItem label="P/VP (Preço/Valor Patrimonial)" description="Relação entre preço e patrimônio" />
            <IndicatorItem label="DY (Dividend Yield)" description="Retorno em dividendos sobre o preço" />
            <IndicatorItem label="ROE (Return on Equity)" description="Rentabilidade sobre o patrimônio" />
            <IndicatorItem label="Dívida/PL" description="Nível de endividamento da empresa" />
          </div>
        </div>
      </div>
    </div>
  )
}

function WeightItem({ factor, weight, description }: {
  factor: string
  weight: string
  description: string
}) {
  return (
    <div className="flex items-center justify-between p-3 bg-gray-50 dark:bg-gray-700/50 rounded-lg">
      <div>
        <p className="font-medium">{factor}</p>
        <p className="text-xs text-gray-500">{description}</p>
      </div>
      <span className="text-blue-500 font-semibold">{weight}</span>
    </div>
  )
}

function StatusExplanation({ status, range, color, description }: {
  status: string
  range: string
  color: 'green' | 'yellow' | 'red'
  description: string
}) {
  const colorClasses = {
    green: 'bg-green-100 text-green-600 dark:bg-green-900/30 dark:text-green-400',
    yellow: 'bg-yellow-100 text-yellow-600 dark:bg-yellow-900/30 dark:text-yellow-400',
    red: 'bg-red-100 text-red-600 dark:bg-red-900/30 dark:text-red-400'
  }

  return (
    <div className="flex items-start gap-3">
      <div className={cn('px-3 py-1 rounded-full text-sm font-medium', colorClasses[color])}>
        {status}
      </div>
      <div>
        <p className="text-sm font-medium">Score: {range}</p>
        <p className="text-xs text-gray-500">{description}</p>
      </div>
    </div>
  )
}

function IndicatorItem({ label, description }: { label: string; description: string }) {
  return (
    <div className="p-2 border-l-2 border-blue-500 pl-3">
      <p className="font-medium">{label}</p>
      <p className="text-xs text-gray-500">{description}</p>
    </div>
  )
}
