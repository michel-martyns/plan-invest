'use client'

import { useRouter } from 'next/navigation'
import { ArrowLeft } from 'lucide-react'

export default function PrivacyPage() {
  const router = useRouter()

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900">
      <header className="bg-white dark:bg-gray-800 border-b border-gray-100 dark:border-gray-700 sticky top-0 z-10">
        <div className="px-4 py-4 flex items-center gap-4">
          <button onClick={() => router.back()} className="p-2 -ml-2 hover:bg-gray-100 rounded-full">
            <ArrowLeft className="w-5 h-5" />
          </button>
          <h1 className="text-xl font-bold">Política de Privacidade</h1>
        </div>
      </header>

      <div className="p-4">
        <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm">
          <div className="prose prose-sm dark:prose-invert max-w-none space-y-4">
            <div>
              <h3 className="font-semibold text-base mb-2">Coleta de Dados</h3>
              <p className="text-sm text-gray-600 dark:text-gray-300">
                Este aplicativo coleta apenas os dados necessários para seu funcionamento,
                incluindo os ativos que você escolhe monitorar.
              </p>
            </div>

            <div>
              <h3 className="font-semibold text-base mb-2">Armazenamento</h3>
              <p className="text-sm text-gray-600 dark:text-gray-300">
                Todos os dados são armazenados localmente no seu dispositivo (localStorage).
                Não enviamos seus dados pessoais para servidores externos.
              </p>
            </div>

            <div>
              <h3 className="font-semibold text-base mb-2">Dados de Mercado</h3>
              <p className="text-sm text-gray-600 dark:text-gray-300">
                As cotações e informações financeiras são dados públicos obtidos de
                fontes abertas.
              </p>
            </div>

            <div>
              <h3 className="font-semibold text-base mb-2">Compartilhamento</h3>
              <p className="text-sm text-gray-600 dark:text-gray-300">
                Não compartilhamos, vendemos ou transferimos seus dados pessoais para terceiros.
              </p>
            </div>

            <div>
              <h3 className="font-semibold text-base mb-2">Seus Direitos</h3>
              <p className="text-sm text-gray-600 dark:text-gray-300">
                Você pode excluir todos os seus dados a qualquer momento através das
                configurações do aplicativo (Limpar Dados Locais).
              </p>
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}
