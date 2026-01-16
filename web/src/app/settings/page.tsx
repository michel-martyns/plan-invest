'use client'

import { useState } from 'react'
import Link from 'next/link'
import {
  RefreshCw,
  Bell,
  Brain,
  BookOpen,
  FileText,
  Shield,
  Trash2,
  ChevronRight,
  Check
} from 'lucide-react'
import { useStore } from '@/lib/store'
import { cn } from '@/lib/utils'

export default function SettingsPage() {
  const { refreshData, lastUpdated } = useStore()
  const [autoUpdate, setAutoUpdate] = useState(true)
  const [notifications, setNotifications] = useState(true)
  const [structuralOnly, setStructuralOnly] = useState(true)

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900">
      {/* Header */}
      <header className="bg-white dark:bg-gray-800 border-b border-gray-100 dark:border-gray-700">
        <div className="px-4 py-4">
          <h1 className="text-xl font-bold">Ajustes</h1>
        </div>
      </header>

      <div className="p-4 space-y-4">
        {/* Update Settings */}
        <div className="bg-white dark:bg-gray-800 rounded-xl shadow-sm overflow-hidden">
          <div className="px-4 py-3 bg-gray-50 dark:bg-gray-700/50">
            <h3 className="text-sm font-medium text-gray-500 dark:text-gray-400">
              Atualização de Dados
            </h3>
          </div>

          <div className="divide-y divide-gray-100 dark:divide-gray-700">
            <ToggleRow
              icon={RefreshCw}
              label="Atualização Automática"
              description="Atualiza dados a cada 10 minutos"
              value={autoUpdate}
              onChange={setAutoUpdate}
            />

            <div className="px-4 py-3 flex items-center justify-between">
              <div className="flex items-center gap-3">
                <div className="w-8 h-8 bg-gray-100 dark:bg-gray-700 rounded-lg flex items-center justify-center">
                  <RefreshCw className="w-4 h-4 text-gray-500" />
                </div>
                <div>
                  <p className="font-medium">Última atualização</p>
                </div>
              </div>
              <span className="text-sm text-gray-500">
                {lastUpdated ? new Date(lastUpdated).toLocaleString('pt-BR') : 'Nunca'}
              </span>
            </div>
          </div>
        </div>

        {/* Notification Settings */}
        <div className="bg-white dark:bg-gray-800 rounded-xl shadow-sm overflow-hidden">
          <div className="px-4 py-3 bg-gray-50 dark:bg-gray-700/50">
            <h3 className="text-sm font-medium text-gray-500 dark:text-gray-400">
              Notificações
            </h3>
          </div>

          <div className="divide-y divide-gray-100 dark:divide-gray-700">
            <ToggleRow
              icon={Bell}
              label="Notificações"
              description="Receber alertas sobre seus ativos"
              value={notifications}
              onChange={setNotifications}
            />

            {notifications && (
              <ToggleRow
                icon={Bell}
                label="Apenas Mudanças Estruturais"
                description="Ignora volatilidade normal"
                value={structuralOnly}
                onChange={setStructuralOnly}
              />
            )}
          </div>
        </div>

        {/* About Section */}
        <div className="bg-white dark:bg-gray-800 rounded-xl shadow-sm overflow-hidden">
          <div className="px-4 py-3 bg-gray-50 dark:bg-gray-700/50">
            <h3 className="text-sm font-medium text-gray-500 dark:text-gray-400">
              Sobre
            </h3>
          </div>

          <div className="divide-y divide-gray-100 dark:divide-gray-700">
            <LinkRow icon={Brain} label="Filosofia de Análise" href="/settings/philosophy" />
            <LinkRow icon={BookOpen} label="Metodologia" href="/settings/methodology" />
          </div>
        </div>

        {/* Data Section */}
        <div className="bg-white dark:bg-gray-800 rounded-xl shadow-sm overflow-hidden">
          <div className="px-4 py-3 bg-gray-50 dark:bg-gray-700/50">
            <h3 className="text-sm font-medium text-gray-500 dark:text-gray-400">
              Dados
            </h3>
          </div>

          <button
            onClick={() => {
              localStorage.clear()
              window.location.reload()
            }}
            className="w-full px-4 py-3 flex items-center gap-3 hover:bg-gray-50 dark:hover:bg-gray-700/50 transition-colors"
          >
            <div className="w-8 h-8 bg-red-100 dark:bg-red-900/30 rounded-lg flex items-center justify-center">
              <Trash2 className="w-4 h-4 text-red-500" />
            </div>
            <span className="font-medium text-red-500">Limpar Dados Locais</span>
          </button>
        </div>

        {/* Legal Section */}
        <div className="bg-white dark:bg-gray-800 rounded-xl shadow-sm overflow-hidden">
          <div className="px-4 py-3 bg-gray-50 dark:bg-gray-700/50">
            <h3 className="text-sm font-medium text-gray-500 dark:text-gray-400">
              Legal
            </h3>
          </div>

          <div className="divide-y divide-gray-100 dark:divide-gray-700">
            <LinkRow icon={FileText} label="Aviso Legal" href="/settings/legal" />
            <LinkRow icon={Shield} label="Política de Privacidade" href="/settings/privacy" />
          </div>
        </div>

        {/* App Info */}
        <div className="bg-white dark:bg-gray-800 rounded-xl shadow-sm overflow-hidden">
          <div className="px-4 py-3 bg-gray-50 dark:bg-gray-700/50">
            <h3 className="text-sm font-medium text-gray-500 dark:text-gray-400">
              Aplicativo
            </h3>
          </div>

          <div className="divide-y divide-gray-100 dark:divide-gray-700">
            <div className="px-4 py-3 flex justify-between">
              <span className="text-gray-600 dark:text-gray-300">Versão</span>
              <span className="text-gray-500">1.0.0</span>
            </div>
            <div className="px-4 py-3 flex justify-between">
              <span className="text-gray-600 dark:text-gray-300">Build</span>
              <span className="text-gray-500">Web</span>
            </div>
          </div>
        </div>

        {/* Install PWA hint */}
        <div className="bg-blue-50 dark:bg-blue-900/20 rounded-xl p-4 text-center">
          <p className="text-sm text-blue-600 dark:text-blue-400">
            💡 Adicione à tela inicial para usar como app nativo
          </p>
          <p className="text-xs text-blue-500 dark:text-blue-500 mt-1">
            Safari: Compartilhar → Adicionar à Tela de Início
          </p>
        </div>
      </div>
    </div>
  )
}

function ToggleRow({ icon: Icon, label, description, value, onChange }: {
  icon: React.ElementType
  label: string
  description?: string
  value: boolean
  onChange: (value: boolean) => void
}) {
  return (
    <div className="px-4 py-3 flex items-center justify-between">
      <div className="flex items-center gap-3">
        <div className="w-8 h-8 bg-gray-100 dark:bg-gray-700 rounded-lg flex items-center justify-center">
          <Icon className="w-4 h-4 text-gray-500" />
        </div>
        <div>
          <p className="font-medium">{label}</p>
          {description && (
            <p className="text-xs text-gray-500">{description}</p>
          )}
        </div>
      </div>
      <button
        onClick={() => onChange(!value)}
        className={cn(
          'w-12 h-7 rounded-full transition-colors relative',
          value ? 'bg-blue-500' : 'bg-gray-300 dark:bg-gray-600'
        )}
      >
        <div
          className={cn(
            'absolute top-1 w-5 h-5 bg-white rounded-full shadow transition-transform',
            value ? 'translate-x-6' : 'translate-x-1'
          )}
        />
      </button>
    </div>
  )
}

function LinkRow({ icon: Icon, label, href }: {
  icon: React.ElementType
  label: string
  href: string
}) {
  return (
    <Link
      href={href}
      className="px-4 py-3 flex items-center justify-between hover:bg-gray-50 dark:hover:bg-gray-700/50 transition-colors"
    >
      <div className="flex items-center gap-3">
        <div className="w-8 h-8 bg-gray-100 dark:bg-gray-700 rounded-lg flex items-center justify-center">
          <Icon className="w-4 h-4 text-gray-500" />
        </div>
        <span className="font-medium">{label}</span>
      </div>
      <ChevronRight className="w-5 h-5 text-gray-400" />
    </Link>
  )
}
