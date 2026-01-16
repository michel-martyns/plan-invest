'use client'

import { useStore } from '@/lib/store'
import { UpdateHeader } from '@/components/update-header'
import {
  Sun,
  CloudSun,
  Cloud,
  CloudRain,
  TrendingUp,
  TrendingDown,
  Minus,
  AlertTriangle,
  Lightbulb,
  Percent,
  DollarSign,
  Activity,
  Globe
} from 'lucide-react'
import { cn } from '@/lib/utils'

const outlookIcons = {
  'otimista': Sun,
  'neutro': CloudSun,
  'cauteloso': Cloud,
  'pessimista': CloudRain
}

const outlookColors = {
  'otimista': 'text-green-500',
  'neutro': 'text-blue-500',
  'cauteloso': 'text-yellow-500',
  'pessimista': 'text-red-500'
}

const trendIcons = {
  'alta': TrendingUp,
  'estavel': Minus,
  'baixa': TrendingDown
}

export default function MacroPage() {
  const { macroScenario } = useStore()

  if (!macroScenario) {
    return (
      <div className="min-h-screen bg-gray-50 dark:bg-gray-900 flex items-center justify-center">
        <p className="text-gray-500">Carregando dados macroeconômicos...</p>
      </div>
    )
  }

  const OutlookIcon = outlookIcons[macroScenario.outlook]
  const TrendIcon = trendIcons[macroScenario.trend]

  const outlookLabels = {
    'otimista': 'Otimista',
    'neutro': 'Neutro',
    'cauteloso': 'Cauteloso',
    'pessimista': 'Pessimista'
  }

  const confidenceLabels = {
    'alta': '80-90%',
    'moderada': '60-80%',
    'baixa': '40-60%'
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900">
      {/* Header */}
      <header className="bg-white dark:bg-gray-800 border-b border-gray-100 dark:border-gray-700">
        <div className="px-4 py-4">
          <h1 className="text-xl font-bold">Cenário Macro</h1>
        </div>
        <UpdateHeader />
      </header>

      <div className="p-4 space-y-4">
        {/* Outlook Card */}
        <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm">
          <div className="flex items-center justify-between mb-4">
            <div className="flex items-center gap-3">
              <OutlookIcon className={cn('w-10 h-10', outlookColors[macroScenario.outlook])} />
              <div>
                <p className="text-xs text-gray-500">Perspectiva</p>
                <p className="text-xl font-semibold">{outlookLabels[macroScenario.outlook]}</p>
              </div>
            </div>
            <div className="text-right">
              <p className="text-xs text-gray-500">Confiança</p>
              <p className="font-medium">{confidenceLabels[macroScenario.confianca]}</p>
            </div>
          </div>

          <div className="border-t border-gray-100 dark:border-gray-700 pt-3 flex items-center justify-between">
            <span className="text-sm text-gray-500">Tendência</span>
            <div className="flex items-center gap-2">
              <TrendIcon className={cn('w-4 h-4', macroScenario.trend === 'alta' ? 'text-green-500' : macroScenario.trend === 'baixa' ? 'text-red-500' : 'text-blue-500')} />
              <span className="font-medium capitalize">{macroScenario.trend}</span>
            </div>
          </div>
        </div>

        {/* Main Indicators */}
        <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm">
          <h3 className="font-semibold mb-4">Indicadores Principais</h3>
          <div className="space-y-4">
            <IndicatorRow
              icon={Percent}
              label="Taxa Selic"
              value={`${macroScenario.selic.toFixed(2)}%`}
              description={macroScenario.selic > 12 ? 'Elevada - Favorece renda fixa' : macroScenario.selic > 8 ? 'Moderada' : 'Baixa - Favorece renda variável'}
            />
            <IndicatorRow
              icon={Activity}
              label="IPCA (12m)"
              value={`${macroScenario.ipca.toFixed(2)}%`}
              description={macroScenario.ipca > 6 ? 'Acima da meta' : macroScenario.ipca > 4.5 ? 'Limite superior' : 'Dentro da meta'}
            />
            <IndicatorRow
              icon={DollarSign}
              label="Câmbio (USD/BRL)"
              value={`R$ ${macroScenario.cambio.toFixed(2)}`}
              description={macroScenario.cambio > 5 ? 'Dólar elevado' : 'Dólar moderado'}
            />
          </div>
        </div>

        {/* International */}
        <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm">
          <div className="flex items-center gap-2 mb-4">
            <Globe className="w-5 h-5 text-gray-400" />
            <h3 className="font-semibold">Cenário Internacional</h3>
          </div>
          <div className="grid grid-cols-3 gap-4 text-center">
            <div>
              <p className="text-xs text-gray-500">Fed Funds</p>
              <p className="font-semibold">{macroScenario.fedFundsRate.toFixed(2)}%</p>
            </div>
            <div>
              <p className="text-xs text-gray-500">S&P 500</p>
              <p className={cn('font-semibold', macroScenario.sp500Change >= 0 ? 'text-green-500' : 'text-red-500')}>
                {macroScenario.sp500Change >= 0 ? '+' : ''}{macroScenario.sp500Change.toFixed(1)}%
              </p>
            </div>
            <div>
              <p className="text-xs text-gray-500">Risco BR</p>
              <p className="font-semibold">{macroScenario.riscoBrasil} pts</p>
            </div>
          </div>
        </div>

        {/* Projections */}
        <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm">
          <h3 className="font-semibold mb-4">Projeções</h3>
          <div className="grid grid-cols-3 gap-4 text-center">
            <ProjectionItem
              label="Selic"
              current={macroScenario.selic}
              projected={macroScenario.selicProjetada}
              suffix="%"
            />
            <ProjectionItem
              label="IPCA"
              current={macroScenario.ipca}
              projected={macroScenario.ipcaProjetado}
              suffix="%"
            />
            <ProjectionItem
              label="Câmbio"
              current={macroScenario.cambio}
              projected={macroScenario.cambioProjetado}
              prefix="R$"
            />
          </div>
        </div>

        {/* Risks & Opportunities */}
        <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm">
          {/* Risks */}
          {macroScenario.riscosPrincipais.length > 0 && (
            <div className="mb-4">
              <div className="flex items-center gap-2 mb-3">
                <AlertTriangle className="w-5 h-5 text-orange-500" />
                <h3 className="font-semibold">Riscos</h3>
              </div>
              <ul className="space-y-2">
                {macroScenario.riscosPrincipais.map((risk, i) => (
                  <li key={i} className="flex items-start gap-2 text-sm text-gray-600 dark:text-gray-300">
                    <span className="w-1.5 h-1.5 bg-orange-500 rounded-full mt-2 flex-shrink-0" />
                    {risk}
                  </li>
                ))}
              </ul>
            </div>
          )}

          {/* Opportunities */}
          {macroScenario.oportunidades.length > 0 && (
            <div className={macroScenario.riscosPrincipais.length > 0 ? 'pt-4 border-t border-gray-100 dark:border-gray-700' : ''}>
              <div className="flex items-center gap-2 mb-3">
                <Lightbulb className="w-5 h-5 text-green-500" />
                <h3 className="font-semibold">Oportunidades</h3>
              </div>
              <ul className="space-y-2">
                {macroScenario.oportunidades.map((opp, i) => (
                  <li key={i} className="flex items-start gap-2 text-sm text-gray-600 dark:text-gray-300">
                    <span className="w-1.5 h-1.5 bg-green-500 rounded-full mt-2 flex-shrink-0" />
                    {opp}
                  </li>
                ))}
              </ul>
            </div>
          )}
        </div>

        {/* Analysis */}
        <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm">
          <h3 className="font-semibold mb-3">Análise</h3>
          <p className="text-sm text-gray-600 dark:text-gray-300 leading-relaxed">
            {macroScenario.analise}
          </p>
        </div>

        {/* Disclaimer */}
        <p className="text-xs text-gray-400 text-center px-4 py-6">
          Este aplicativo fornece informações educacionais e não constitui recomendação de investimento.
        </p>
      </div>
    </div>
  )
}

function IndicatorRow({ icon: Icon, label, value, description }: {
  icon: React.ElementType
  label: string
  value: string
  description: string
}) {
  return (
    <div className="flex items-center gap-3">
      <Icon className="w-8 h-8 text-blue-500" />
      <div className="flex-1">
        <p className="text-xs text-gray-500">{label}</p>
        <p className="text-xs text-gray-400">{description}</p>
      </div>
      <p className="text-lg font-semibold">{value}</p>
    </div>
  )
}

function ProjectionItem({ label, current, projected, prefix = '', suffix = '' }: {
  label: string
  current: number
  projected: number
  prefix?: string
  suffix?: string
}) {
  const isLower = projected < current
  const isHigher = projected > current

  return (
    <div className="space-y-2">
      <p className="text-xs text-gray-500">{label}</p>
      <div className="text-xs text-gray-400">
        <span>Atual</span>
        <p className="font-medium text-gray-600">{prefix}{current.toFixed(2)}{suffix}</p>
      </div>
      {isLower ? <TrendingDown className="w-4 h-4 mx-auto text-green-500" /> :
       isHigher ? <TrendingUp className="w-4 h-4 mx-auto text-red-500" /> :
       <Minus className="w-4 h-4 mx-auto text-gray-400" />}
      <div className="text-xs text-gray-400">
        <span>Proj.</span>
        <p className="font-semibold text-gray-800 dark:text-gray-200">{prefix}{projected.toFixed(2)}{suffix}</p>
      </div>
    </div>
  )
}
