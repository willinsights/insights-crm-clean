#!/bin/bash

# Script de Configuração de Variáveis de Ambiente
# Usage: ./scripts/setup-env.sh

echo "🔧 Configurando Variáveis de Ambiente no Railway..."
echo ""

# Cores para output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Verificar se Railway CLI está instalado
if ! command -v railway &> /dev/null; then
    echo -e "${RED}❌ Railway CLI não encontrado!${NC}"
    echo "Por favor, instale primeiro: brew install railway"
    exit 1
fi

# Verificar se está autenticado
if ! railway whoami &> /dev/null; then
    echo -e "${RED}❌ Não autenticado no Railway!${NC}"
    echo "Execute: railway login --browserless"
    exit 1
fi

echo -e "${BLUE}📝 Configurando variáveis...${NC}"
echo ""

# NEXTAUTH_SECRET
echo -e "${GREEN}✓${NC} Configurando NEXTAUTH_SECRET..."
railway variables set NEXTAUTH_SECRET="8f3a9b2c7d1e6f4a5b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7d8e9f0"

# NEXTAUTH_URL (temporário - deve ser atualizado após obter URL do Railway)
echo -e "${GREEN}✓${NC} Configurando NEXTAUTH_URL temporária..."
railway variables set NEXTAUTH_URL="https://painel.in-sights.pt"

# NODE_ENV
echo -e "${GREEN}✓${NC} Configurando NODE_ENV..."
railway variables set NODE_ENV="production"

echo ""
echo -e "${GREEN}✅ Variáveis configuradas com sucesso!${NC}"
echo ""
echo -e "${BLUE}📋 Variáveis atuais:${NC}"
railway variables

echo ""
echo -e "${BLUE}⚠️  IMPORTANTE:${NC} Após obter a URL do Railway, atualize NEXTAUTH_URL:"
echo "   railway variables set NEXTAUTH_URL=\"https://sua-url.railway.app\""
