# PlanInvest Web

Versão web do aplicativo PlanInvest para análise financeira do mercado brasileiro.

## Tecnologias

- **Next.js 14** (App Router)
- **TypeScript**
- **Tailwind CSS**
- **Zustand** (gerenciamento de estado)
- **Recharts** (gráficos)
- **Lucide React** (ícones)
- **PWA** (instalável no iPhone)

## Instalação

```bash
cd web
npm install
```

## Desenvolvimento

```bash
npm run dev
```

Acesse [http://localhost:3000](http://localhost:3000)

## Build para Produção

```bash
npm run build
npm start
```

## Deploy

### Vercel (Recomendado)

1. Conecte o repositório ao [Vercel](https://vercel.com)
2. Configure o diretório raiz como `web`
3. Deploy automático a cada push

### Outras opções

- Netlify
- Railway
- Render
- Cloudflare Pages

## Instalar no iPhone

1. Acesse o app pelo Safari
2. Toque no botão de Compartilhar
3. Selecione "Adicionar à Tela de Início"
4. Confirme o nome e toque em "Adicionar"

O app funcionará como um app nativo, com ícone na tela inicial e sem a barra de navegação do Safari.

## Estrutura

```
web/
├── src/
│   ├── app/                    # Páginas (App Router)
│   │   ├── page.tsx            # Dashboard
│   │   ├── asset/[ticker]/     # Detalhes do ativo
│   │   ├── macro/              # Cenário macro
│   │   ├── news/               # Notícias
│   │   ├── settings/           # Configurações
│   │   └── add-asset/          # Adicionar ativo
│   ├── components/             # Componentes React
│   ├── lib/                    # Utilitários e store
│   └── types/                  # Tipos TypeScript
├── public/                     # Arquivos estáticos
│   └── manifest.json           # PWA manifest
└── package.json
```

## Funcionalidades

- ✅ Dashboard com resumo da carteira
- ✅ Cards de ativos com scores
- ✅ Detalhes do ativo com gráficos
- ✅ Cenário macroeconômico
- ✅ Feed de notícias
- ✅ Persistência local (localStorage)
- ✅ PWA (instalável)
- ✅ Design responsivo
- ✅ Modo escuro automático
