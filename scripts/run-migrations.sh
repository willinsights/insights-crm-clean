#!/bin/bash

# Script de Execução de Migrations Prisma
# Usage: ./scripts/run-migrations.sh

echo "🗄️  Executando Migrations Prisma no Railway..."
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
    echo "Por favor, instale primeiro: brew install railway"
    exit 1
fi

# Verificar se está autenticado
if ! railway whoami &> /dev/null; then
    echo -e "${RED}❌ Não autenticado no Railway!${NC}"
    echo "Execute: railway login --browserless"
    exit 1
fi

# Verificar se DATABASE_URL existe
echo -e "${BLUE}🔍 Verificando configuração do banco...${NC}"
if ! railway variables | grep -q "DATABASE_URL"; then
    echo -e "${RED}❌ DATABASE_URL não encontrada!${NC}"
    echo "Adicione PostgreSQL primeiro: railway add --database postgresql"
    exit 1
fi

echo -e "${GREEN}✓${NC} DATABASE_URL encontrada"
echo ""

# Gerar Prisma Client
echo -e "${BLUE}🔨 Gerando Prisma Client...${NC}"
railway run npx prisma generate

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Erro ao gerar Prisma Client${NC}"
    exit 1
fi

echo -e "${GREEN}✓${NC} Prisma Client gerado"
echo ""

# Executar Migrations
echo -e "${BLUE}🚀 Executando migrations...${NC}"
railway run npx prisma migrate deploy

if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}✅ Migrations executadas com sucesso!${NC}"
    echo ""
    echo -e "${BLUE}📊 Status do banco de dados:${NC}"
    railway run npx prisma migrate status
else
    echo ""
    echo -e "${RED}❌ Erro ao executar migrations${NC}"
    echo ""
    echo -e "${YELLOW}💡 Tentando alternativa com db push...${NC}"
    railway run npx prisma db push
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ Schema sincronizado com sucesso!${NC}"
    else
        echo -e "${RED}❌ Erro ao sincronizar schema${NC}"
        exit 1
    fi
fi

echo ""
echo -e "${GREEN}🎉 Banco de dados configurado e pronto para uso!${NC}"
