# 🧪 Checklist de Testes - Configuração Externa RustDesk

Use este checklist para validar a implementação antes de distribuir.

---

## ✅ TESTE 1: Primeira Execução (Criação Automática)

**Objetivo**: Verificar se o arquivo de configuração é criado automaticamente

```bash
# 1. Remover arquivo de config se existir
rm -f rustdesk_config.json
rm -rf ~/.config/rustdesk/
rm -rf $APPDATA/RustDesk/  # Windows

# 2. Executar RustDesk
./target/release/rustdesk

# 3. Verificar resultado
```

**Resultado Esperado**:
- [ ] Programa cria `rustdesk_config.json`
- [ ] Mensagem clara: "⚙️ ARQUIVO DE CONFIGURAÇÃO CRIADO"
- [ ] Mostra localização do arquivo
- [ ] Programa encerra (não continua execução)
- [ ] Arquivo contém valores padrão (hbbs.example.com)

---

## ✅ TESTE 2: Configuração Vazia

**Objetivo**: Validar tratamento de arquivo vazio

```bash
# 1. Criar arquivo vazio
echo "" > rustdesk_config.json

# 2. Executar
./target/release/rustdesk
```

**Resultado Esperado**:
- [ ] Erro claro: "❌ ERRO AO CARREGAR CONFIGURAÇÃO"
- [ ] Mensagem indica problema no JSON
- [ ] Mostra localização do arquivo
- [ ] Programa encerra com código de erro

---

## ✅ TESTE 3: Servidor Vazio

**Objetivo**: Validar campo obrigatório rendezvous_server

```bash
# 1. Criar config com servidor vazio
cat > rustdesk_config.json << EOF
{
  "rendezvous_server": "",
  "rendezvous_port": 21116,
  "relay_server": "test.com:21117",
  "api_server": "",
  "public_key": "",
  "token": ""
}
EOF

# 2. Executar
./target/release/rustdesk
```

**Resultado Esperado**:
- [ ] Erro: "❌ rendezvous_server não pode ser vazio"
- [ ] Programa encerra
- [ ] Mensagem indica onde corrigir

---

## ✅ TESTE 4: Porta Inválida

**Objetivo**: Validar validação de porta

```bash
# 1. Criar config com porta 0
cat > rustdesk_config.json << EOF
{
  "rendezvous_server": "test.com",
  "rendezvous_port": 0,
  "relay_server": "test.com:21117",
  "api_server": "",
  "public_key": "",
  "token": ""
}
EOF

# 2. Executar
./target/release/rustdesk
```

**Resultado Esperado**:
- [ ] Erro: "❌ rendezvous_port deve estar entre 1 e 65535"
- [ ] Programa encerra

---

## ✅ TESTE 5: Relay Server Sem Porta

**Objetivo**: Validar formato do relay_server

```bash
# 1. Criar config sem porta no relay
cat > rustdesk_config.json << EOF
{
  "rendezvous_server": "test.com",
  "rendezvous_port": 21116,
  "relay_server": "test.com",
  "api_server": "",
  "public_key": "",
  "token": ""
}
EOF

# 2. Executar
./target/release/rustdesk
```

**Resultado Esperado**:
- [ ] Erro: "❌ relay_server deve estar no formato 'host:porta'"
- [ ] Programa encerra

---

## ✅ TESTE 6: Token Curto

**Objetivo**: Validar tamanho mínimo do token

```bash
# 1. Criar config com token curto
cat > rustdesk_config.json << EOF
{
  "rendezvous_server": "test.com",
  "rendezvous_port": 21116,
  "relay_server": "test.com:21117",
  "api_server": "",
  "public_key": "",
  "token": "abc"
}
EOF

# 2. Executar
./target/release/rustdesk
```

**Resultado Esperado**:
- [ ] Erro: "❌ token deve ter no mínimo 8 caracteres"
- [ ] Programa encerra

---

## ✅ TESTE 7: Chave Pública Inválida

**Objetivo**: Validar formato Base64

```bash
# 1. Criar config com chave inválida
cat > rustdesk_config.json << EOF
{
  "rendezvous_server": "test.com",
  "rendezvous_port": 21116,
  "relay_server": "test.com:21117",
  "api_server": "",
  "public_key": "chave_invalida!@#$",
  "token": "token12345"
}
EOF

# 2. Executar
./target/release/rustdesk
```

**Resultado Esperado**:
- [ ] Erro: "Chave pública não está em formato Base64 válido"
- [ ] Programa encerra

---

## ✅ TESTE 8: Configuração Válida

**Objetivo**: Verificar carregamento com sucesso

```bash
# 1. Criar config válida
cat > rustdesk_config.json << EOF
{
  "rendezvous_server": "rustdesk.rcpconsultoria.net",
  "rendezvous_port": 21116,
  "relay_server": "rustdesk.rcpconsultoria.net:21117",
  "api_server": "https://rustdesk.rcpconsultoria.net",
  "public_key": "eljUrY++xbbrHDN+txr1MirWhhNIK5lPrQHgQW3Cykc=",
  "token": "TOKEN_TESTE_123"
}
EOF

# 2. Executar
./target/release/rustdesk
```

**Resultado Esperado**:
- [ ] Mensagem: "✅ Configuração carregada com sucesso"
- [ ] Mostra: "📡 Servidor: rustdesk.rcpconsultoria.net:21116"
- [ ] Mostra: "🔄 Relay: rustdesk.rcpconsultoria.net:21117"
- [ ] Mostra: "🌐 API: https://rustdesk.rcpconsultoria.net"
- [ ] Mostra: "🔑 Token configurado"
- [ ] Programa continua execução (não encerra)

---

## ✅ TESTE 9: Alteração de Configuração

**Objetivo**: Verificar se mudanças no arquivo são aplicadas

```bash
# 1. Executar com config A
cat > rustdesk_config.json << EOF
{
  "rendezvous_server": "servidor1.com",
  "rendezvous_port": 21116,
  "relay_server": "servidor1.com:21117",
  "api_server": "",
  "public_key": "",
  "token": "token_servidor1"
}
EOF

./target/release/rustdesk
# Anotar mensagens de log

# 2. Encerrar e modificar config
cat > rustdesk_config.json << EOF
{
  "rendezvous_server": "servidor2.com",
  "rendezvous_port": 21116,
  "relay_server": "servidor2.com:21117",
  "api_server": "",
  "public_key": "",
  "token": "token_servidor2"
}
EOF

# 3. Executar novamente
./target/release/rustdesk
```

**Resultado Esperado**:
- [ ] Primeira execução: Mostra "servidor1.com"
- [ ] Segunda execução: Mostra "servidor2.com"
- [ ] Nova configuração é carregada com sucesso

---

## ✅ TESTE 10: Prioridade de Localizações

**Objetivo**: Verificar ordem de prioridade dos arquivos

```bash
# 1. Criar config em ~/.config/rustdesk/
mkdir -p ~/.config/rustdesk/
cat > ~/.config/rustdesk/rustdesk_config.json << EOF
{
  "rendezvous_server": "config-home",
  "rendezvous_port": 21116,
  "relay_server": "config-home:21117",
  "api_server": "",
  "public_key": "",
  "token": "token_home"
}
EOF

# 2. Executar do diretório diferente
cd /tmp
/caminho/para/rustdesk
# Deve carregar de ~/.config/rustdesk/

# 3. Criar config ao lado do executável
cd /caminho/para/rustdesk
cat > rustdesk_config.json << EOF
{
  "rendezvous_server": "config-local",
  "rendezvous_port": 21116,
  "relay_server": "config-local:21117",
  "api_server": "",
  "public_key": "",
  "token": "token_local"
}
EOF

# 4. Executar
./rustdesk
```

**Resultado Esperado**:
- [ ] Passo 2: Carrega de ~/.config/rustdesk/ (mostra "config-home")
- [ ] Passo 4: Carrega do diretório local (mostra "config-local")
- [ ] Prioridade funciona corretamente

---

## ✅ TESTE 11: Permissões do Arquivo (Linux/Mac)

**Objetivo**: Verificar permissões seguras

```bash
# 1. Executar para criar arquivo
./target/release/rustdesk

# 2. Verificar permissões
ls -la rustdesk_config.json
```

**Resultado Esperado**:
- [ ] Permissões: `-rw-------` (600)
- [ ] Apenas o dono pode ler/escrever

---

## ✅ TESTE 12: Token na Requisição

**Objetivo**: Verificar se o token é enviado ao servidor

```bash
# 1. Configurar com token específico
cat > rustdesk_config.json << EOF
{
  "rendezvous_server": "localhost",
  "rendezvous_port": 21116,
  "relay_server": "localhost:21117",
  "api_server": "",
  "public_key": "",
  "token": "TOKEN_TESTE_UNICO_999"
}
EOF

# 2. Iniciar servidor de teste (se disponível)
# Verificar logs do servidor

# 3. Executar cliente
./target/release/rustdesk
```

**Resultado Esperado**:
- [ ] Logs do servidor mostram: "TOKEN_TESTE_UNICO_999"
- [ ] AuthRequest contém o token correto

---

## ✅ TESTE 13: Comentários no JSON

**Objetivo**: Verificar suporte a comentários

```bash
# 1. Criar config com comentários
cat > rustdesk_config.json << EOF
// Este é um comentário
{
  "rendezvous_server": "test.com",
  "rendezvous_port": 21116,
  // Comentário inline
  "relay_server": "test.com:21117",
  # Outro tipo de comentário
  "api_server": "",
  "public_key": "",
  "token": "token12345"
}
EOF

# 2. Executar
./target/release/rustdesk
```

**Resultado Esperado**:
- [ ] Comentários são ignorados
- [ ] JSON é parseado com sucesso
- [ ] Configuração carrega corretamente

---

## ✅ TESTE 14: Scripts de Configuração

**Objetivo**: Verificar scripts auxiliares

### Windows:
```powershell
# Executar script
powershell -ExecutionPolicy Bypass -File configure_rustdesk.ps1

# Preencher dados quando solicitado
```

**Resultado Esperado**:
- [ ] Script solicita informações
- [ ] Cria rustdesk_config.json
- [ ] JSON é válido
- [ ] Mensagem de sucesso é exibida

### Linux/Mac:
```bash
# Dar permissão e executar
chmod +x configure_rustdesk.sh
./configure_rustdesk.sh

# Preencher dados quando solicitado
```

**Resultado Esperado**:
- [ ] Script solicita informações
- [ ] Cria rustdesk_config.json
- [ ] Define permissões 600
- [ ] Mensagem de sucesso é exibida

---

## ✅ TESTE 15: Arquivo no .gitignore

**Objetivo**: Garantir que arquivo sensível não vai para o Git

```bash
# 1. Criar config
cat > rustdesk_config.json << EOF
{
  "rendezvous_server": "test.com",
  "rendezvous_port": 21116,
  "relay_server": "test.com:21117",
  "api_server": "",
  "public_key": "",
  "token": "SEGREDO_NAO_COMMITAR"
}
EOF

# 2. Verificar status do Git
git status
```

**Resultado Esperado**:
- [ ] `rustdesk_config.json` NÃO aparece na lista de arquivos não rastreados
- [ ] Arquivo está no .gitignore
- [ ] Git ignora o arquivo corretamente

---

## 📊 RESUMO DOS TESTES

| # | Teste | Status | Observações |
|---|-------|--------|-------------|
| 1 | Criação automática | ⬜ |  |
| 2 | Arquivo vazio | ⬜ |  |
| 3 | Servidor vazio | ⬜ |  |
| 4 | Porta inválida | ⬜ |  |
| 5 | Relay sem porta | ⬜ |  |
| 6 | Token curto | ⬜ |  |
| 7 | Chave inválida | ⬜ |  |
| 8 | Config válida | ⬜ |  |
| 9 | Alteração de config | ⬜ |  |
| 10 | Prioridade de localização | ⬜ |  |
| 11 | Permissões Linux/Mac | ⬜ |  |
| 12 | Token na requisição | ⬜ |  |
| 13 | Comentários no JSON | ⬜ |  |
| 14 | Scripts de configuração | ⬜ |  |
| 15 | .gitignore | ⬜ |  |

**Legenda**: ⬜ Não testado | ✅ Passou | ❌ Falhou

---

## 🐛 Registro de Problemas

Use esta seção para anotar problemas encontrados:

```
[Data] [Teste #] [Problema]
[  ] [  ] Descrição do problema e como reproduzir

[Data] [Teste #] [Solução]
[  ] [  ] Como foi corrigido
```

---

## ✅ Aprovação Final

- [ ] Todos os testes passaram
- [ ] Nenhum dado sensível no código
- [ ] Documentação completa
- [ ] Scripts funcionam
- [ ] .gitignore configurado
- [ ] Pronto para distribuição

**Assinatura**: _______________  
**Data**: _______________

---

**🎉 Testes Completos!**
