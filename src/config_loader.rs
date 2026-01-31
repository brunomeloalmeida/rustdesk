use serde::{Deserialize, Serialize};
use std::fs;
use std::path::PathBuf;

/// Estrutura que contém todas as configurações do servidor RustDesk
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ServerConfig {
    /// Endereço do servidor rendezvous (ex: "rustdesk.example.com")
    pub rendezvous_server: String,
    
    /// Porta do servidor rendezvous (padrão: 21116)
    pub rendezvous_port: u16,
    
    /// Endereço completo do servidor relay com porta (ex: "rustdesk.example.com:21117")
    pub relay_server: String,
    
    /// URL do servidor API (ex: "https://rustdesk.example.com")
    pub api_server: String,
    
    /// Chave pública do servidor em formato Base64
    pub public_key: String,
    
    /// Token de autenticação do cliente
    pub token: String,
}

impl Default for ServerConfig {
    fn default() -> Self {
        Self {
            rendezvous_server: "hbbs.example.com".to_string(),
            rendezvous_port: 21116,
            relay_server: "hbbs.example.com:21117".to_string(),
            api_server: String::new(),
            public_key: String::new(),
            token: String::new(),
        }
    }
}

/// Obtém o caminho do arquivo de configuração seguindo a ordem de prioridade:
/// 1. Mesmo diretório do executável (.\rustdesk_config.json)
/// 2. AppData do usuário (Windows: %APPDATA%\RustDesk\rustdesk_config.json)
/// 3. Home do usuário (Linux/Mac: ~/.config/rustdesk/rustdesk_config.json)
pub fn get_config_path() -> PathBuf {
    // Prioridade 1: Diretório do executável
    let exe_dir = std::env::current_exe()
        .ok()
        .and_then(|p| p.parent().map(|p| p.to_path_buf()));
    
    if let Some(dir) = exe_dir {
        let config_path = dir.join("rustdesk_config.json");
        if config_path.exists() {
            return config_path;
        }
    }
    
    // Prioridade 2 (Windows): AppData
    #[cfg(windows)]
    {
        if let Ok(appdata) = std::env::var("APPDATA") {
            let config_dir = PathBuf::from(appdata).join("RustDesk");
            if let Ok(_) = fs::create_dir_all(&config_dir) {
                return config_dir.join("rustdesk_config.json");
            }
        }
    }
    
    // Prioridade 3 (Linux/Mac): ~/.config/rustdesk
    #[cfg(not(windows))]
    {
        if let Some(home) = std::env::var_os("HOME") {
            let config_dir = PathBuf::from(home).join(".config/rustdesk");
            if let Ok(_) = fs::create_dir_all(&config_dir) {
                return config_dir.join("rustdesk_config.json");
            }
        }
    }
    
    // Fallback: diretório atual
    PathBuf::from("rustdesk_config.json")
}

/// Valida uma chave pública em formato Base64
fn validate_base64(key: &str) -> Result<(), Box<dyn std::error::Error>> {
    if key.is_empty() {
        return Ok(()); // Chave vazia é permitida (opcional)
    }
    
    use hbb_common::sodiumoxide::base64;
    match base64::decode(key, base64::Variant::Original) {
        Ok(_) => Ok(()),
        Err(_) => Err("Chave pública não está em formato Base64 válido".into()),
    }
}

/// Valida o formato do servidor relay (deve ser "host:porta")
fn validate_relay_server(relay: &str) -> Result<(), Box<dyn std::error::Error>> {
    if relay.is_empty() {
        return Err("relay_server não pode ser vazio".into());
    }
    
    if !relay.contains(':') {
        return Err("relay_server deve estar no formato 'host:porta'".into());
    }
    
    let parts: Vec<&str> = relay.split(':').collect();
    if parts.len() != 2 {
        return Err("relay_server deve estar no formato 'host:porta'".into());
    }
    
    // Valida a porta
    if let Err(_) = parts[1].parse::<u16>() {
        return Err("Porta do relay_server inválida".into());
    }
    
    Ok(())
}

/// Valida a configuração do servidor
fn validate_config(config: &ServerConfig) -> Result<(), Box<dyn std::error::Error>> {
    // Valida rendezvous_server
    if config.rendezvous_server.is_empty() {
        return Err("❌ rendezvous_server não pode ser vazio".into());
    }
    
    // Valida rendezvous_port (u16 já garante max 65535)
    if config.rendezvous_port == 0 {
        return Err("❌ rendezvous_port não pode ser 0 (deve estar entre 1 e 65535)".into());
    }
    
    // Valida relay_server
    validate_relay_server(&config.relay_server)?;
    
    // Valida public_key se preenchida
    validate_base64(&config.public_key)?;
    
    // Valida token (mínimo 8 caracteres se preenchido)
    if !config.token.is_empty() && config.token.len() < 8 {
        return Err("❌ token deve ter no mínimo 8 caracteres".into());
    }
    
    Ok(())
}

/// Cria um arquivo de configuração padrão
pub fn create_default_config() -> Result<PathBuf, Box<dyn std::error::Error>> {
    let config_path = get_config_path();
    let default_config = ServerConfig::default();
    
    let json = serde_json::to_string_pretty(&default_config)?;
    
    // Escreve apenas o JSON puro no arquivo principal
    fs::write(&config_path, &json)?;
    
    // Cria um arquivo separado com as instruções
    let instructions_path = config_path.with_file_name("rustdesk_config_LEIA-ME.txt");
    let instructions = r#"
╔════════════════════════════════════════════════════════════════╗
║       📋 INSTRUÇÕES DE CONFIGURAÇÃO - RUSTDESK                ║
╚════════════════════════════════════════════════════════════════╝

Este arquivo contém as instruções para configurar o RustDesk.
O arquivo de configuração é: rustdesk_config.json (na mesma pasta)

═══════════════════════════════════════════════════════════════════

CAMPOS DO ARQUIVO JSON:

  • rendezvous_server: Endereço do servidor (sem porta)
  • rendezvous_port: Porta do servidor rendezvous (padrão: 21116)
  • relay_server: Servidor relay no formato "host:porta"
  • api_server: URL da API (opcional, ex: https://rustdesk.example.com)
  • public_key: Chave pública do servidor em Base64
  • token: Token de autenticação do cliente (mínimo 8 caracteres)

═══════════════════════════════════════════════════════════════════

EXEMPLO DE CONFIGURAÇÃO VÁLIDA:

{
  "rendezvous_server": "rustdesk.rcpconsultoria.net",
  "rendezvous_port": 21116,
  "relay_server": "rustdesk.rcpconsultoria.net:21117",
  "api_server": "https://rustdesk.rcpconsultoria.net",
  "public_key": "eljUrY++xbbrHDN+txr1MirWhhNIK5lPrQHgQW3Cykc=",
  "token": "SEU_TOKEN_AQUI_123"
}

═══════════════════════════════════════════════════════════════════

PASSOS PARA CONFIGURAR:

1. Abra o arquivo: rustdesk_config.json
2. Edite os campos com os dados do seu servidor
3. Salve o arquivo
4. Execute o RustDesk novamente

⚠️  IMPORTANTE: Configure o arquivo JSON antes de usar o RustDesk!

═══════════════════════════════════════════════════════════════════

Para mais informações, consulte: CONFIG_EXTERNA.md
"#;
    
    fs::write(&instructions_path, instructions).ok(); // Ignora erro se não conseguir criar
    
    // Define permissões seguras no arquivo (somente leitura/escrita do dono)
    #[cfg(unix)]
    {
        use std::os::unix::fs::PermissionsExt;
        let mut perms = fs::metadata(&config_path)?.permissions();
        perms.set_mode(0o600); // rw-------
        fs::set_permissions(&config_path, perms)?;
    }
    
    Ok(config_path)
}

/// Carrega a configuração do arquivo externo
pub fn load_config() -> Result<ServerConfig, Box<dyn std::error::Error>> {
    let config_path = get_config_path();
    
    // Se o arquivo não existir, cria um template
    if !config_path.exists() {
        let created_path = create_default_config()?;
        println!("\n╔════════════════════════════════════════════════════════════════╗");
        println!("║  ⚙️  ARQUIVO DE CONFIGURAÇÃO CRIADO                            ║");
        println!("╚════════════════════════════════════════════════════════════════╝");
        println!("\n📁 Local: {}", created_path.display());
        println!("\n⚠️  ATENÇÃO:");
        println!("   Configure o arquivo 'rustdesk_config.json' antes de usar!");
        println!("   Preencha os campos com os dados do seu servidor RustDesk.\n");
        
        return Err("Arquivo de configuração criado. Configure antes de continuar.".into());
    }
    
    // Lê o arquivo JSON
    let json = fs::read_to_string(&config_path)
        .map_err(|e| format!("❌ Erro ao ler arquivo de configuração: {}", e))?;
    
    // Remove comentários e linhas vazias (para suportar JSON com comentários)
    let json_clean: String = json
        .lines()
        .filter(|line| !line.trim().starts_with("//") && !line.trim().starts_with('#'))
        .collect::<Vec<_>>()
        .join("\n");
    
    // Parse do JSON
    let config: ServerConfig = serde_json::from_str(&json_clean)
        .map_err(|e| format!("❌ Erro ao processar JSON: {}", e))?;
    
    // Valida a configuração
    validate_config(&config)?;
    
    println!("✅ Configuração carregada com sucesso");
    println!("   📡 Servidor: {}:{}", config.rendezvous_server, config.rendezvous_port);
    println!("   🔄 Relay: {}", config.relay_server);
    if !config.api_server.is_empty() {
        println!("   🌐 API: {}", config.api_server);
    }
    if !config.token.is_empty() {
        println!("   🔑 Token configurado");
    }
    
    Ok(config)
}

#[cfg(test)]
mod tests {
    use super::*;
    
    #[test]
    fn test_default_config() {
        let config = ServerConfig::default();
        assert_eq!(config.rendezvous_server, "hbbs.example.com");
        assert_eq!(config.rendezvous_port, 21116);
        assert_eq!(config.relay_server, "hbbs.example.com:21117");
    }
    
    #[test]
    fn test_validate_relay_server() {
        assert!(validate_relay_server("host:21117").is_ok());
        assert!(validate_relay_server("192.168.1.1:21117").is_ok());
        assert!(validate_relay_server("").is_err());
        assert!(validate_relay_server("host").is_err());
        assert!(validate_relay_server("host:invalid").is_err());
    }
    
    #[test]
    fn test_validate_config() {
        let mut config = ServerConfig::default();
        assert!(validate_config(&config).is_ok());
        
        config.rendezvous_server = String::new();
        assert!(validate_config(&config).is_err());
        
        config.rendezvous_server = "test".to_string();
        config.rendezvous_port = 0;
        assert!(validate_config(&config).is_err());
        
        config.rendezvous_port = 21116;
        config.token = "short".to_string();
        assert!(validate_config(&config).is_err());
    }
}
