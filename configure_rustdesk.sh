#!/bin/bash

# Script de Configuração do RustDesk
# Este script ajuda a configurar o rustdesk_config.json

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
GRAY='\033[0;37m'
NC='\033[0m' # No Color

echo ""
echo -e "${CYAN}╔════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║     🔧 CONFIGURADOR DO RUSTDESK - RCP CONSULTORIA            ║${NC}"
echo -e "${CYAN}╚════════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Determina o caminho do arquivo de configuração
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
CONFIG_PATH="$SCRIPT_DIR/rustdesk_config.json"

# Verifica se o arquivo já existe
if [ -f "$CONFIG_PATH" ]; then
    echo -e "${YELLOW}⚠️  Arquivo de configuração já existe!${NC}"
    echo -e "${GRAY}   Local: $CONFIG_PATH${NC}"
    echo ""
    read -p "Deseja sobrescrever? (S/N): " overwrite
    
    if [ "$overwrite" != "S" ] && [ "$overwrite" != "s" ]; then
        echo -e "${RED}❌ Operação cancelada.${NC}"
        exit 0
    fi
fi

echo ""
echo -e "${GREEN}📋 Preencha as informações do seu servidor RustDesk:${NC}"
echo ""

# Coleta informações
read -p "🌐 Endereço do servidor (ex: rustdesk.example.com): " server
read -p "🔌 Porta do servidor (padrão: 21116): " port
read -p "🔄 Servidor relay com porta (ex: rustdesk.example.com:21117): " relay
read -p "🌍 URL da API (opcional, deixe vazio se não tiver): " api
read -p "🔑 Chave pública do servidor (Base64): " pubkey
read -p "🎫 Token de autenticação (mínimo 8 caracteres): " token

# Define valores padrão se vazio
if [ -z "$port" ]; then
    port=21116
fi

# Validações básicas
if [ -z "$server" ]; then
    echo ""
    echo -e "${RED}❌ Erro: Endereço do servidor não pode ser vazio!${NC}"
    exit 1
fi

if [ -z "$relay" ]; then
    echo ""
    echo -e "${RED}❌ Erro: Servidor relay não pode ser vazio!${NC}"
    exit 1
fi

if [[ ! "$relay" == *":"* ]]; then
    echo ""
    echo -e "${RED}❌ Erro: Servidor relay deve estar no formato 'host:porta'!${NC}"
    exit 1
fi

if [ ! -z "$token" ] && [ ${#token} -lt 8 ]; then
    echo ""
    echo -e "${RED}❌ Erro: Token deve ter no mínimo 8 caracteres!${NC}"
    exit 1
fi

# Cria o arquivo JSON
cat > "$CONFIG_PATH" << EOF
{
  "rendezvous_server": "$server",
  "rendezvous_port": $port,
  "relay_server": "$relay",
  "api_server": "$api",
  "public_key": "$pubkey",
  "token": "$token"
}
EOF

# Verifica se foi criado com sucesso
if [ $? -eq 0 ]; then
    # Define permissões seguras (somente dono pode ler/escrever)
    chmod 600 "$CONFIG_PATH"
    
    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║  ✅ CONFIGURAÇÃO CRIADA COM SUCESSO!                          ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${CYAN}📁 Arquivo salvo em:${NC}"
    echo -e "   ${NC}$CONFIG_PATH${NC}"
    echo ""
    echo -e "${YELLOW}🚀 Próximos passos:${NC}"
    echo -e "   ${NC}1. Verifique o arquivo gerado${NC}"
    echo -e "   ${NC}2. Execute o RustDesk${NC}"
    echo -e "   ${NC}3. A conexão será feita com o seu servidor!${NC}"
    echo ""
    echo -e "${CYAN}📝 Configuração aplicada:${NC}"
    echo -e "   ${GRAY}• Servidor: $server:$port${NC}"
    echo -e "   ${GRAY}• Relay: $relay${NC}"
    if [ ! -z "$api" ]; then
        echo -e "   ${GRAY}• API: $api${NC}"
    fi
    if [ ! -z "$token" ]; then
        echo -e "   ${GRAY}• Token: Configurado ✓${NC}"
    fi
    echo ""
    echo -e "${CYAN}🔒 Permissões: ${GRAY}rw------- (600)${NC}"
    echo ""
else
    echo ""
    echo -e "${RED}❌ Erro ao criar arquivo de configuração!${NC}"
    exit 1
fi
