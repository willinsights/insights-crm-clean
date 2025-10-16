#!/bin/bash

# Script de Deploy Completo no Railway
# Usage: ./scripts/deploy-complete.sh

echo "🚀 Deploy Completo - insights-crm no Railway"
echo "=========================================="
echo ""

# Cores para output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Verificar se Railway CLI está instalado
if ! command -v railway &> /dev/null; then
    echo -e "${RED}❌ Railway CLI não encontrado!${NC}"
    echo ""
    echo "Por favor, instale primeiro:"
    echo "  brew install railway"
    echo ""
    exit 1
fi

# Verificar se está autenticado
echo -e "${BLUE}🔐 Verificando autenticação...${NC}"
if ! railway whoami &> /dev/null; then
    echo -e "${RED}❌ Não autenticado no Railway!${NC}"
    echo ""
    echo "Execute: railway login --browserless"
    echo "Token: d9ab488c-58c4-47f8-a15b-082263e052f5"
    echo ""
    exit 1
fi

echo -e "${GREEN}✓${NC} Autenticado com sucesso"
echo ""

# Passo 1: Configurar variáveis de ambiente
echo -e "${BLUE}📝 Passo 1/4: Configurando variáveis de ambiente...${NC}"
./scripts/setup-env.sh
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Erro ao configurar variáveis${NC}"
    exit 1
fi
echo ""

# Passo 2: Deploy da aplicação
echo -e "${BLUE}🚢 Passo 2/4: Fazendo deploy da aplicação...${NC}"
railway up
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Erro no deploy${NC}"
    exit 1
fi
echo -e "${GREEN}✓${NC} Deploy realizado com sucesso"
echo ""

# Aguardar alguns segundos para o deploy estabilizar
echo -e "${YELLOW}⏳ Aguardando deploy estabilizar (30 segundos)...${NC}"
sleep 30
echo ""

# Passo 3: Executar migrations
echo -e "${BLUE}🗄️  Passo 3/4: Executando migrations do banco...${NC}"
./scripts/run-migrations.sh
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Erro ao executar migrations${NC}"
    exit 1
fi
echo ""

# Passo 4: Obter URL final
echo -e "${BLUE}🌐 Passo 4/4: Obtendo URL da aplicação...${NC}"
APP_URL=$(railway domain 2>/dev/null)

if [ -z "$APP_URL" ]; then
    echo -e "${YELLOW}⚠️  URL não encontrada. Gerando domínio Railway...${NC}"
    railway domain generate
    sleep 5
    APP_URL=$(railway domain 2>/dev/null)
fi

echo ""
echo "=========================================="
echo -e "${GREEN}✅ DEPLOY COMPLETO COM SUCESSO!${NC}"
echo "=========================================="
echo ""
echo -e "${BLUE}📊 Informações do Deploy:${NC}"
echo ""
echo "  🌐 URL da Aplicação:"
if [ -n "$APP_URL" ]; then
    echo "     $APP_URL"
else
    echo "     Execute: railway domain"
fi
echo ""
echo "  📝 Próximos Passos:"
echo "     1. Acesse a aplicação no navegador"
echo "     2. Teste o login e funcionalidades"
echo "     3. Atualize NEXTAUTH_URL se necessário:"
echo "        railway variables set NEXTAUTH_URL=\"$APP_URL\""
echo ""
echo "  🛠️  Comandos Úteis:"
echo "     - Ver logs:    railway logs"
echo "     - Ver status:  railway status"
echo "     - Reabrir app: railway open"
echo ""
echo "=========================================="
