'use client'

import { useRouter } from 'next/navigation'
import { ArrowLeft, CheckCircle, XCircle } from 'lucide-react'

export default function PhilosophyPage() {
  const router = useRouter()

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900">
      <header className="bg-white dark:bg-gray-800 border-b border-gray-100 dark:border-gray-700 sticky top-0 z-10">
        <div className="px-4 py-4 flex items-center gap-4">
          <button onClick={() => router.back()} className="p-2 -ml-2 hover:bg-gray-100 rounded-full">
            <ArrowLeft className="w-5 h-5" />
          </button>
          <h1 className="text-xl font-bold">Filosofia de Análise</h1>
        </div>
      </header>

      <div className="p-4 space-y-6">
        <p className="text-gray-600 dark:text-gray-300">
          O PlanInvest foi desenvolvido com uma filosofia de investimento conservadora,
          focada no longo prazo e na manutenção de ativos sólidos.
        </p>

        <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm space-y-4">
          <h2 className="font-semibold text-lg">Princípios Fundamentais</h2>

          <PrincipleItem
            title="Manutenção de Bons Ativos"
            description="Nunca recomendamos troca de um ativo apenas por volatilidade. Mantemos a recomendação enquanto os fundamentos forem sólidos."
          />

          <PrincipleItem
            title="Alertas Responsáveis"
            description="Alertamos apenas para mudanças estruturais reais, não para ruídos de mercado ou correções normais."
          />

          <PrincipleItem
            title="Explicações Claras"
            description="Toda análise vem com justificativa clara e objetiva, sem termos exagerados ou promessas irreais."
          />

          <PrincipleItem
            title="Visão de Longo Prazo"
            description="Focamos em tendências de médio e longo prazo, não em movimentos de curto prazo."
          />
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm space-y-4">
          <h2 className="font-semibold text-lg">O que NÃO Fazemos</h2>

          <ProhibitionItem text="Recomendar trocas frequentes de ativos" />
          <ProhibitionItem text="Alertar por volatilidade normal de mercado" />
          <ProhibitionItem text="Usar linguagem alarmista ou sensacionalista" />
          <ProhibitionItem text="Prometer retornos ou garantir resultados" />
        </div>
      </div>
    </div>
  )
}

function PrincipleItem({ title, description }: { title: string; description: string }) {
  return (
    <div className="flex gap-3">
      <CheckCircle className="w-5 h-5 text-green-500 flex-shrink-0 mt-0.5" />
      <div>
        <h3 className="font-medium">{title}</h3>
        <p className="text-sm text-gray-500 dark:text-gray-400">{description}</p>
      </div>
    </div>
  )
}

function ProhibitionItem({ text }: { text: string }) {
  return (
    <div className="flex items-center gap-3">
      <XCircle className="w-5 h-5 text-red-500 flex-shrink-0" />
      <span className="text-gray-600 dark:text-gray-300">{text}</span>
    </div>
  )
}
