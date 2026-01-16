'use client'

import { useRouter } from 'next/navigation'
import { ArrowLeft } from 'lucide-react'

export default function LegalPage() {
  const router = useRouter()

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900">
      <header className="bg-white dark:bg-gray-800 border-b border-gray-100 dark:border-gray-700 sticky top-0 z-10">
        <div className="px-4 py-4 flex items-center gap-4">
          <button onClick={() => router.back()} className="p-2 -ml-2 hover:bg-gray-100 rounded-full">
            <ArrowLeft className="w-5 h-5" />
          </button>
          <h1 className="text-xl font-bold">Aviso Legal</h1>
        </div>
      </header>

      <div className="p-4">
        <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm">
          <div className="prose prose-sm dark:prose-invert max-w-none">
            <p>
              Este aplicativo fornece informações educacionais sobre o mercado financeiro
              e não constitui recomendação de investimento, consultoria financeira, ou
              qualquer forma de aconselhamento profissional.
            </p>

            <p>
              As análises apresentadas são baseadas em dados públicos e metodologias
              próprias, podendo conter imprecisões ou estar desatualizadas.
            </p>

            <p>
              Rentabilidade passada não é garantia de rentabilidade futura. Todo
              investimento envolve riscos, incluindo a possível perda do capital investido.
            </p>

            <p>
              Antes de tomar qualquer decisão de investimento, consulte um profissional
              certificado (CPA, CFP, AAI) que possa avaliar sua situação financeira
              individual, objetivos e tolerância a risco.
            </p>

            <p>
              O desenvolvedor não se responsabiliza por decisões tomadas com base nas
              informações apresentadas neste aplicativo.
            </p>
          </div>
        </div>
      </div>
    </div>
  )
}
