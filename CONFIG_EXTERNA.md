# 🔧 Configuração Externa do Cliente RustDesk

Este cliente RustDesk foi configurado para ler as informações do servidor de um arquivo externo, garantindo que **nenhum dado sensível fique hardcoded no executável**.

---

## 📋 Arquivo de Configuração

### **Nome**: `rustdesk_config.json`

### **Localização** (em ordem de prioridade):

1. **Mesmo diretório do executável** (recomendado para distribuição)
   - Windows: `C:\Program Files\RustDesk\rustdesk_config.json`
   - Linux: `/opt/rustdesk/rustdesk_config.json`

2. **AppData do usuário** (Windows)
   - `%APPDATA%\RustDesk\rustdesk_config.json`
   - Exemplo: `C:\Users\usuario\AppData\Roaming\RustDesk\rustdesk_config.json`

3. **Config do usuário** (Linux/Mac)
   - `~/.config/rustdesk/rustdesk_config.json`
   - Exemplo: `/home/usuario/.config/rustdesk/rustdesk_config.json`

---

## 🚀 Primeira Execução

Na **primeira vez** que você executar o RustDesk após a compilação:

1. O programa cria automaticamente o arquivo `rustdesk_config.json` com valores padrão
2. Uma mensagem será exibida indicando o local do arquivo
3. O programa será encerrado, aguardando a configuração

```
╔════════════════════════════════════════════════════════════════╗
║  ⚙️  ARQUIVO DE CONFIGURAÇÃO CRIADO                            ║
╚════════════════════════════════════════════════════════════════╝

📁 Local: C:\Users\usuario\AppData\Roaming\RustDesk\rustdesk_config.json

⚠️  ATENÇÃO:
   Configure o arquivo 'rustdesk_config.json' antes de usar!
   Preencha os campos com os dados do seu servidor RustDesk.
```

---

## ✏️ Estrutura do Arquivo JSON

```json
{
  "rendezvous_server": "rustdesk.rcpconsultoria.net",
  "rendezvous_port": 21116,
  "relay_server": "rustdesk.rcpconsultoria.net:21117",
  "api_server": "https://rustdesk.rcpconsultoria.net",
  "public_key": "eljUrY++xbbrHDN+txr1MirWhhNIK5lPrQHgQW3Cykc=",
  "token": "SEU_TOKEN_AQUI_123"
}
```

### **Descrição dos Campos**:

| Campo | Tipo | Obrigatório | Descrição | Exemplo |
|-------|------|-------------|-----------|---------|
| `rendezvous_server` | String | ✅ Sim | Endereço do servidor (sem porta) | `"rustdesk.example.com"` |
| `rendezvous_port` | Number | ✅ Sim | Porta do servidor (1-65535) | `21116` |
| `relay_server` | String | ✅ Sim | Servidor relay no formato `host:porta` | `"rustdesk.example.com:21117"` |
| `api_server` | String | ❌ Não | URL da API do servidor (opcional) | `"https://rustdesk.example.com"` |
| `public_key` | String | ❌ Não | Chave pública do servidor (Base64) | `"abc123...xyz=="` |
| `token` | String | ❌ Não | Token de autenticação (mínimo 8 chars) | `"TOKEN_SECRETO_123"` |

---

## ✅ Validações Automáticas

O sistema valida automaticamente:

- ✅ `rendezvous_server` não pode ser vazio
- ✅ `rendezvous_port` deve estar entre 1 e 65535
- ✅ `relay_server` deve estar no formato `host:porta`
- ✅ `public_key` deve ser Base64 válido (se preenchido)
- ✅ `token` deve ter no mínimo 8 caracteres (se preenchido)

Se houver erro, uma mensagem clara será exibida:

```
╔════════════════════════════════════════════════════════════════╗
║  ❌ ERRO AO CARREGAR CONFIGURAÇÃO                             ║
╚════════════════════════════════════════════════════════════════╝

❌ relay_server deve estar no formato 'host:porta'

📁 Verifique o arquivo 'rustdesk_config.json'
   Local: C:\Users\usuario\AppData\Roaming\RustDesk\rustdesk_config.json
```

---

## 🔒 Segurança

### **Permissões do Arquivo** (Linux/Mac):
O arquivo é criado automaticamente com permissões `600` (somente o dono pode ler/escrever):
```bash
-rw------- 1 usuario usuario 345 Jan 30 12:00 rustdesk_config.json
```

### **Recomendações**:
- ⚠️ **Nunca commitar** este arquivo em repositórios públicos
- ⚠️ Use tokens diferentes para cada cliente/organização
- ⚠️ Rotacione os tokens periodicamente
- ⚠️ Mantenha backup seguro das configurações

---

## 🛠️ Como Usar na Prática

### **Cenário 1: Distribuição para Clientes**

1. Compile o executável RustDesk
2. Crie o arquivo `rustdesk_config.json` no mesmo diretório do .exe
3. Preencha com os dados do seu servidor
4. Distribua a pasta inteira (executável + config)

```
📁 rustdesk-windows/
   ├── rustdesk.exe
   └── rustdesk_config.json
```

### **Cenário 2: Instalação por Usuário**

1. Execute o RustDesk pela primeira vez
2. O arquivo é criado em `%APPDATA%\RustDesk\` (Windows) ou `~/.config/rustdesk/` (Linux/Mac)
3. Edite o arquivo com os dados do servidor
4. Execute novamente

### **Cenário 3: Múltiplos Servidores**

Crie diferentes executáveis em pastas separadas, cada um com seu próprio `rustdesk_config.json`:

```
📁 clientes/
   ├── cliente_a/
   │   ├── rustdesk.exe
   │   └── rustdesk_config.json  (servidor A)
   ├── cliente_b/
   │   ├── rustdesk.exe
   │   └── rustdesk_config.json  (servidor B)
```

---

## 🔍 Troubleshooting

### **Problema**: "Arquivo de configuração não encontrado"
**Solução**: Execute o programa uma vez para criar o arquivo automaticamente, ou crie manualmente seguindo o modelo acima.

### **Problema**: "❌ rendezvous_server não pode ser vazio"
**Solução**: Preencha o campo `rendezvous_server` com o endereço do seu servidor.

### **Problema**: "❌ relay_server deve estar no formato 'host:porta'"
**Solução**: Certifique-se de incluir a porta, exemplo: `"servidor.com:21117"`

### **Problema**: "❌ token deve ter no mínimo 8 caracteres"
**Solução**: Use um token mais longo e seguro.

### **Problema**: "Chave pública não está em formato Base64 válido"
**Solução**: Verifique se copiou corretamente a chave do servidor (incluindo `=` no final).

---

## 📝 Logs

O sistema imprime mensagens claras no console/log:

```
✅ Configuração carregada com sucesso
   📡 Servidor: rustdesk.example.com:21116
   🔄 Relay: rustdesk.example.com:21117
   🌐 API: https://rustdesk.example.com
   🔑 Token configurado
```

---

## 🔄 Alterando a Configuração

Para alterar as configurações:

1. Edite o arquivo `rustdesk_config.json`
2. Salve as alterações
3. **Reinicie o RustDesk**

A nova configuração será carregada automaticamente na próxima inicialização.

---

## 🧪 Testes

Lista de verificação para testar o sistema:

- [ ] Executar sem arquivo config → cria template com sucesso
- [ ] Executar com arquivo vazio → erro claro exibido
- [ ] Executar com servidor inválido → erro claro exibido
- [ ] Executar com config válida → conecta ao servidor
- [ ] Modificar config e reiniciar → usa nova configuração
- [ ] Token é enviado nas requisições de autenticação

---

## 📚 Arquivos Modificados

Esta implementação envolveu os seguintes arquivos:

1. **`src/config_loader.rs`** (NOVO)
   - Módulo principal de carregamento de configuração
   - Validações e criação automática do arquivo

2. **`src/lib.rs`**
   - Adição do módulo `config_loader`

3. **`src/common.rs`**
   - Lazy static `SERVER_CONFIG`
   - Função `apply_server_config()`
   - Função `get_auth_token()`

4. **`src/rendezvous_mediator.rs`**
   - Uso do token do arquivo no `AuthRequest`

5. **`src/flutter_ffi.rs`**
   - Uso do token do arquivo no `AuthRequest`

---

## 📦 Compilação

Para compilar o projeto:

```bash
# Windows
cargo build --release

# Linux
cargo build --release

# Gerar executável otimizado
cargo build --release --features flutter
```

O executável estará em: `target/release/rustdesk` (ou `rustdesk.exe` no Windows)

---

## ⚙️ Valores Padrão

Se o arquivo não existir, ele é criado com:

```json
{
  "rendezvous_server": "hbbs.example.com",
  "rendezvous_port": 21116,
  "relay_server": "hbbs.example.com:21117",
  "api_server": "",
  "public_key": "",
  "token": ""
}
```

**⚠️ ATENÇÃO**: Estes são apenas exemplos! Configure com seus dados reais antes de usar.

---

## 🤝 Suporte

Para dúvidas ou problemas:

1. Verifique os logs do RustDesk
2. Valide o JSON no https://jsonlint.com/
3. Teste a conexão com o servidor manualmente
4. Verifique firewall/portas abertas

---

## 📄 Licença

Este código segue a mesma licença do projeto RustDesk original.

---

**✅ Implementado com sucesso!**

Agora seu cliente RustDesk está pronto para uso em produção, sem dados sensíveis hardcoded no código! 🎉
