# Script de Configuração do RustDesk
# Este script ajuda a configurar o rustdesk_config.json

Write-Host ""
Write-Host "╔════════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║     🔧 CONFIGURADOR DO RUSTDESK - RCP CONSULTORIA            ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# Verifica se o arquivo já existe
$configPath = Join-Path $PSScriptRoot "rustdesk_config.json"

if (Test-Path $configPath) {
    Write-Host "⚠️  Arquivo de configuração já existe!" -ForegroundColor Yellow
    Write-Host "   Local: $configPath" -ForegroundColor Gray
    Write-Host ""
    $overwrite = Read-Host "Deseja sobrescrever? (S/N)"
    
    if ($overwrite -ne "S" -and $overwrite -ne "s") {
        Write-Host "❌ Operação cancelada." -ForegroundColor Red
        exit
    }
}

Write-Host ""
Write-Host "📋 Preencha as informações do seu servidor RustDesk:" -ForegroundColor Green
Write-Host ""

# Coleta informações
$server = Read-Host "🌐 Endereço do servidor (ex: rustdesk.example.com)"
$port = Read-Host "🔌 Porta do servidor (padrão: 21116)"
$relay = Read-Host "🔄 Servidor relay com porta (ex: rustdesk.example.com:21117)"
$api = Read-Host "🌍 URL da API (opcional, deixe vazio se não tiver)"
$pubkey = Read-Host "🔑 Chave pública do servidor (Base64)"
$token = Read-Host "🎫 Token de autenticação (mínimo 8 caracteres)"

# Define valores padrão se vazio
if ([string]::IsNullOrWhiteSpace($port)) {
    $port = 21116
}

# Validações básicas
if ([string]::IsNullOrWhiteSpace($server)) {
    Write-Host ""
    Write-Host "❌ Erro: Endereço do servidor não pode ser vazio!" -ForegroundColor Red
    exit 1
}

if ([string]::IsNullOrWhiteSpace($relay)) {
    Write-Host ""
    Write-Host "❌ Erro: Servidor relay não pode ser vazio!" -ForegroundColor Red
    exit 1
}

if (-not $relay.Contains(":")) {
    Write-Host ""
    Write-Host "❌ Erro: Servidor relay deve estar no formato 'host:porta'!" -ForegroundColor Red
    exit 1
}

if ($token.Length -lt 8 -and -not [string]::IsNullOrWhiteSpace($token)) {
    Write-Host ""
    Write-Host "❌ Erro: Token deve ter no mínimo 8 caracteres!" -ForegroundColor Red
    exit 1
}

# Cria o objeto de configuração
$config = @{
    rendezvous_server = $server
    rendezvous_port = [int]$port
    relay_server = $relay
    api_server = $api
    public_key = $pubkey
    token = $token
}

# Converte para JSON e salva
try {
    $jsonContent = $config | ConvertTo-Json -Depth 10
    $jsonContent | Out-File -FilePath $configPath -Encoding UTF8
    
    Write-Host ""
    Write-Host "╔════════════════════════════════════════════════════════════════╗" -ForegroundColor Green
    Write-Host "║  ✅ CONFIGURAÇÃO CRIADA COM SUCESSO!                          ║" -ForegroundColor Green
    Write-Host "╚════════════════════════════════════════════════════════════════╝" -ForegroundColor Green
    Write-Host ""
    Write-Host "📁 Arquivo salvo em:" -ForegroundColor Cyan
    Write-Host "   $configPath" -ForegroundColor White
    Write-Host ""
    Write-Host "🚀 Próximos passos:" -ForegroundColor Yellow
    Write-Host "   1. Verifique o arquivo gerado" -ForegroundColor White
    Write-Host "   2. Execute o RustDesk" -ForegroundColor White
    Write-Host "   3. A conexão será feita com o seu servidor!" -ForegroundColor White
    Write-Host ""
    Write-Host "📝 Configuração aplicada:" -ForegroundColor Cyan
    Write-Host "   • Servidor: $server`:$port" -ForegroundColor Gray
    Write-Host "   • Relay: $relay" -ForegroundColor Gray
    if (-not [string]::IsNullOrWhiteSpace($api)) {
        Write-Host "   • API: $api" -ForegroundColor Gray
    }
    if (-not [string]::IsNullOrWhiteSpace($token)) {
        Write-Host "   • Token: Configurado ✓" -ForegroundColor Gray
    }
    Write-Host ""
    
} catch {
    Write-Host ""
    Write-Host "❌ Erro ao criar arquivo de configuração:" -ForegroundColor Red
    Write-Host "   $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host "Pressione qualquer tecla para sair..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
