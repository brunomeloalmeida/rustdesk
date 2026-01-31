# 🔧 RustDesk - Versão com Configuração Externa

Esta é uma versão modificada do RustDesk que **lê as configurações do servidor de um arquivo externo**, permitindo distribuição do executável **sem dados sensíveis hardcoded**.

---

## 🚀 Quick Start

### **1. Compilar**
```bash
cargo build --release
```

### **2. Primeira Execução**
```bash
./target/release/rustdesk
```
O programa cria automaticamente `rustdesk_config.json` e mostra onde está o arquivo.

### **3. Configurar**

**Opção A - Script Automático**:
```bash
# Windows
powershell -ExecutionPolicy Bypass -File configure_rustdesk.ps1

# Linux/Mac
chmod +x configure_rustdesk.sh
./configure_rustdesk.sh
```

**Opção B - Manual**:
Edite `rustdesk_config.json`:
```json
{
  "rendezvous_server": "seu-servidor.com",
  "rendezvous_port": 21116,
  "relay_server": "seu-servidor.com:21117",
  "api_server": "https://seu-servidor.com",
  "public_key": "SUA_CHAVE_BASE64_AQUI=",
  "token": "SEU_TOKEN_AQUI_123"
}
```

### **4. Executar Novamente**
```bash
./target/release/rustdesk
```
Agora conecta ao seu servidor configurado! ✅

---

## 📁 Localização do Arquivo de Configuração

O programa procura o arquivo nesta ordem:

1. `.\rustdesk_config.json` (mesma pasta do executável)
2. `%APPDATA%\RustDesk\rustdesk_config.json` (Windows)
3. `~/.config/rustdesk/rustdesk_config.json` (Linux/Mac)

---

## 📚 Documentação Completa

- **[CONFIG_EXTERNA.md](CONFIG_EXTERNA.md)** - Documentação detalhada do usuário
- **[IMPLEMENTACAO.md](IMPLEMENTACAO.md)** - Guia de implementação e distribuição
- **[rustdesk_config.json.example](rustdesk_config.json.example)** - Exemplo de configuração

---

## ✅ Funcionalidades

- ✅ Configuração externa por arquivo JSON
- ✅ Criação automática de template na primeira execução
- ✅ Validação de todos os campos
- ✅ Mensagens de erro claras
- ✅ Suporte Windows, Linux e Mac
- ✅ Scripts de configuração incluídos
- ✅ Sem dados sensíveis no código
- ✅ Arquivo protegido no .gitignore

---

## 🔐 Segurança

⚠️ **IMPORTANTE**: 
- O arquivo `rustdesk_config.json` contém dados sensíveis
- Nunca commitar este arquivo no Git
- Use tokens diferentes para cada cliente
- Distribua por canal seguro

---

## 🛠️ Campos de Configuração

| Campo | Obrigatório | Descrição |
|-------|------------|-----------|
| `rendezvous_server` | ✅ Sim | Endereço do servidor (sem porta) |
| `rendezvous_port` | ✅ Sim | Porta do servidor (1-65535) |
| `relay_server` | ✅ Sim | Servidor relay (formato: host:porta) |
| `api_server` | ❌ Não | URL da API (opcional) |
| `public_key` | ❌ Não | Chave pública Base64 (opcional) |
| `token` | ❌ Não | Token de autenticação (mín. 8 chars) |

---

## 🧪 Testes

```bash
# 1. Primeira execução (cria template)
./rustdesk

# 2. Configure o arquivo
# Edite rustdesk_config.json

# 3. Execute novamente (conecta ao servidor)
./rustdesk
```

---

## 📦 Distribuição

Para distribuir para clientes:

```bash
# 1. Compilar
cargo build --release

# 2. Criar pasta de distribuição
mkdir rustdesk-cliente
cp target/release/rustdesk rustdesk-cliente/
cp rustdesk_config.json.example rustdesk-cliente/
cp CONFIG_EXTERNA.md rustdesk-cliente/
cp configure_rustdesk.* rustdesk-cliente/

# 3. Criar arquivo de configuração
cd rustdesk-cliente
# Use o script configure_rustdesk para criar a configuração

# 4. Comprimir
tar -czf rustdesk-cliente.tar.gz rustdesk-cliente/
```

---

## 🆘 Problemas Comuns

**"Arquivo de configuração criado. Configure antes de continuar."**
→ Normal na primeira execução. Configure o arquivo e execute novamente.

**"❌ rendezvous_server não pode ser vazio"**
→ Preencha o campo `rendezvous_server` no JSON.

**"❌ relay_server deve estar no formato 'host:porta'"**
→ Adicione a porta, ex: `"servidor.com:21117"`

**"❌ token deve ter no mínimo 8 caracteres"**
→ Use um token mais longo.

---

## 📞 Suporte

Veja a documentação completa em:
- [CONFIG_EXTERNA.md](CONFIG_EXTERNA.md)
- [IMPLEMENTACAO.md](IMPLEMENTACAO.md)

---

## 📝 Arquivos Modificados

- `src/config_loader.rs` - Novo módulo de configuração
- `src/lib.rs` - Registro do módulo
- `src/common.rs` - Lazy static SERVER_CONFIG
- `src/rendezvous_mediator.rs` - Uso do token
- `src/flutter_ffi.rs` - Uso do token
- `.gitignore` - Proteção do arquivo de config

---

**✅ Pronto para uso!** Compile, configure e distribua! 🎉

---

© 2026 - RustDesk com Configuração Externa
