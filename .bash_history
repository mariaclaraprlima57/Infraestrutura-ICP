sudo apt update
mosquitto_pub -h localhost -p 1884 -t "teste/final" -m "Ambiente reproduzido com sucesso."
sudo apt update
sudo apt install docker.io -y
sudo systemctl start docker
sudo systemctl enable docker
sudo apt install mosquitto-clients -y
mkdir ~/mosquitto_config
nano ~/mosquitto_config/mosquitto.conf
y
sudo docker run -d --name meu-mosquitto -p 1884:1883 -v ~/mosquitto_config:/mosquitto/config eclipse-mosquitto
sudo docker ps
mosquitto_sub -h localhost -p 1884 -t "teste/final"
mosquitto_pub -h localhost -p 1884 -t "drones/Drone-XYZ/comandos" -m "GOTO:-10.1844,-48.3332;DEST:Ponto_B"
mosquitto_sub -h localhost -p 1884 -t "drones/Drone-XYZ/comandos"
mosquitto_sub -h localhost -p 1884 -t "drones/#" -v
sudo tcpdump -i any -w ataque_dos.pcap port 1884
sudo apt update
sudo apt install tcpdump -y
sudo tcpdump -i any -w ataque_dos.pcap port 1884
sudo tcpdump -i any -c 200000 -w ataque_dos_limitado.pcap port 1884
mosquitto_sub -h localhost -p 1884 - t "drone/Drones-XYZ/comandos"
mosquitto_sub -h localhost -p 1884 -t "drone/Drones-XYZ/comandos"
mosquitto_pub -h localhost -p 1884 -t "status" -m "Sistema funcional."
mosquitto_pub -h localhost -p 1884 -t "status" -m "Tentativa durante o ataque..."
mosquitto_pub -h localhost -p 1884 "drones/Drones-XYZ/comandos" -m "GOTO:-10.1844,-48.3332;DEST:Ponto_B"
mosquitto_pub -h localhost -p 1884 -t "drones/Drone-XYZ/comandos" -m "GOTO:-10.1844,-48.3332;DEST:Ponto_B"
sudo docker ps
sudo docker start meu-mosquitto
sudo hping --flood --rand-source -S -p 1884 127.0.0.1
sudo apt update
sudo apt install hping3 -y
sudo hping3 --flood --rand-source -S -p 1884 127.0.0.1
mosquitto_sub -h localhost -p 1884 -t "drones/Drone-XYZ/comandos"
sudo docker ps -a
sudo docker start meu-mosquitto
mosquitto_sub -h localhost -p 1884 -t "drones/Drone-XYZ/comandos"
mosquitto_pub -h localhost -p 1884 -t "drones/Drone-XYZ/comandos" -m "GOTO:-10.2500,-48.3100;DEST:Ponto_C_Secreto"
mosquitto_pub -h localhost -p 1884 -t "drones/Drone-XYZ/comandos" -m "GOTO:-10.1844,-48.3332;DEST:Ponto_B"
mkdir -p ~/mini-pki
cd ~/mini-pki
chmod +x setup.sh
ls
chmod +x Setup.sh
find ~ -name setup.sh
nano setup.sh
sudo apt-get update
sudo apt-get install apenssl
cd ~
mkdir -p pki/{raiz-ca,ca-intermediaria,usuarios}
mkdir -p pki/raiz-ca/{private,certs,crl,newcerts}
touch pki/raiz-ca/index.txt
echo 1000 > pki/raiz-ca/serial
mkdir -p pki/ca-intermediaria/{private,certs,csr}
touch pki/ca-intermediaria/index.txt
echo 1000 > pki/ca-intermediaria/serial
mkdir -p pki/usuarios/{joao,maria,atacante}
cat << 'EOF' > pki/raiz-ca/openssl.cnf
[ ca ]
default_ca = CA_default

[ CA_default ]
dir               = ./
certs             = $dir/certs
crl_dir           = $dir/crl
new_certs_dir     = $dir/newcerts
database          = $dir/index.txt
serial            = $dir/serial
private_key       = $dir/private/raiz-ca.key
certificate       = $dir/certs/raiz-ca.crt
policy            = policy_default
default_days      = 3650
default_md        = sha256
preserve          = no
copy_extensions   = none

[ policy_default ]
countryName             = supplied
stateOrProvinceName     = supplied
organizationName        = supplied
organizationalUnitName  = optional
commonName              = supplied
emailAddress            = optional

[ req ]
default_bits        = 4096
distinguished_name  = req_distinguished_name
string_mask         = utf8only
default_md          = sha256
x509_extensions     = v3_ca

[ req_distinguished_name ]
countryName                     = "BR"
stateOrProvinceName             = "Distrito Federal"
localityName                    = "Brasilia"
organizationName                = "Mini ICP-Brasil Raiz"
organizationalUnitName          = "Autoridade Certificadora Raiz"
commonName                      = "AC Raiz Mini-ICP"

[ v3_ca ]
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid:always,issuer
basicConstraints = critical, CA:true
keyUsage = critical, digitalSignature, cRLSign, keyCertSign

# Extensões para assinar a CA Intermediária
[ v3_intermediate_ca ]
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid:always,issuer
basicConstraints = critical, CA:true, pathlen:0
keyUsage = critical, digitalSignature, cRLSign, keyCertSign
EOF

# Navegue até o diretório da CA Raiz
cd pki/raiz-ca/
# Gere a chave privada (será pedida uma senha - guarde-a!)
openssl genrsa -aes256 -out private/raiz-ca.key 4096
# Gere o certificado raiz (autoassinado)
# Use a senha criada acima.
# Os dados do "Subject" (Nome, País, etc.) serão lidos do .cnf
openssl req -config openssl.cnf       -new -x509       -days 3650       -key private/raiz-ca.key       -sha256       -extensions v3_ca       -out certs/raiz-ca.crt
echo ">>> CA Raiz gerada com sucesso em certs/raiz-ca.crt"
cd ../../ # Volta para o diretório base (ex: ~/)
pwd
ls
openssl req -config openssl.cnf       -new -x509       -days 3650       -key private/raiz-ca.key       -sha256       -extensions v3_ca       -out certs/raiz-ca.crt
cd pki/raiz-ca/
openssl req -config openssl.cnf       -new -x509       -days 3650       -key private/raiz-ca.key       -sha256       -extensions v3_ca       -out certs/raiz-ca.crt
cat << 'EOF' > openssl.cnf
[ ca ]
default_ca = CA_default

[ CA_default ]
dir               = ./
certs             = $dir/certs
crl_dir           = $dir/crl
new_certs_dir     = $dir/newcerts
database          = $dir/index.txt
serial            = $dir/serial
private_key       = $dir/private/raiz-ca.key
certificate       = $dir/certs/raiz-ca.crt
policy            = policy_default
default_days      = 3650
default_md        = sha256
preserve          = no
copy_extensions   = none

[ policy_default ]
countryName             = supplied
stateOrProvinceName     = supplied
organizationName        = supplied
organizationalUnitName  = optional
commonName              = supplied
emailAddress            = optional

[ req ]
default_bits        = 4096
distinguished_name  = req_distinguished_name
string_mask         = utf8only
default_md          = sha256
x509_extensions     = v3_ca
prompt              = no 

[ req_distinguished_name ]
countryName                     = "BR"
stateOrProvinceName             = "Distrito Federal"
localityName                    = "Brasilia"
organizationName                = "Mini ICP-Brasil Raiz"
organizationalUnitName          = "Autoridade Certificadora Raiz"
commonName                      = "AC Raiz Mini-ICP"

[ v3_ca ]
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid:always,issuer
basicConstraints = critical, CA:true
keyUsage = critical, digitalSignature, cRLSign, keyCertSign

# Extensões para assinar a CA Intermediária
[ v3_intermediate_ca ]
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid:always,issuer
basicConstraints = critical, CA:true, pathlen:0
keyUsage = critical, digitalSignature, cRLSign, keyCertSign
EOF

openssl req -config openssl.cnf       -new -x509       -days 3650       -key private/raiz-ca.key       -sha256       -extensions v3_ca       -out certs/raiz-ca.crt
echo ">>> CA Raiz gerada com sucesso em certs/raiz-ca.crt"
cd ../../ # Volta para o diretório base (pki)
cat << 'EOF' > pki/ca-intermediaria/openssl.cnf
[ ca ]
default_ca = CA_default

[ CA_default ]
dir               = ./
certs             = $dir/certs
crl_dir           = $dir/crl
new_certs_dir     = $dir/newcerts
database          = $dir/index.txt
serial            = $dir/serial
private_key       = $dir/private/ca-intermediaria.key
certificate       = $dir/certs/ca-intermediaria.crt
policy            = policy_default
default_days      = 365
default_md        = sha256
preserve          = no
# Permite que as extensões (como subjectAltName) venham do CSR
copy_extensions   = copy

[ policy_default ]
countryName             = supplied
stateOrProvinceName     = supplied
organizationName        = supplied
organizationalUnitName  = optional
commonName              = supplied
emailAddress            = optional

[ req ]
default_bits        = 4096
distinguished_name  = req_distinguished_name
string_mask         = utf8only
default_md          = sha256
x509_extensions     = v3_req
prompt              = no

[ req_distinguished_name ]
countryName                     = "BR"
stateOrProvinceName             = "Sao Paulo"
localityName                    = "Sao Paulo"
organizationName                = "Mini ICP-Brasil Intermediaria"
organizationalUnitName          = "Autoridade Certificadora Intermediaria"
commonName                      = "AC Intermediaria Mini-ICP"

[ v3_req ]
# Esta seção é usada apenas ao gerar o CSR da própria intermediária
basicConstraints = CA:true
keyUsage = digitalSignature, cRLSign, keyCertSign
EOF

# Navegue até o diretório da CA Intermediária
cd pki/ca-intermediaria/
# 1. Gere a chave privada da Intermediária (crie uma nova senha)
openssl genrsa -aes256 -out private/ca-intermediaria.key 4096
# 2. Gere o Pedido de Assinatura (CSR) da Intermediária
# Use a senha da chave intermediária que acabou de criar
openssl req -config openssl.cnf -new -sha256       -key private/ca-intermediaria.key       -out csr/ca-intermediaria.csr
# 3. Assine o CSR da Intermediária com a CA Raiz
# Navegue de volta para a CA Raiz para assinar
cd ../raiz-ca/
# Use a senha da CHAVE RAIZ
# Note o uso de "-extensions v3_intermediate_ca" do cnf da RAIZ
openssl ca -config openssl.cnf -extensions v3_intermediate_ca       -days 1825 -notext -md sha256       -in ../ca-intermediaria/csr/ca-intermediaria.csr       -out ../ca-intermediaria/certs/ca-intermediaria.crt
echo ">>> CA Intermediária gerada com sucesso em pki/ca-intermediaria/certs/ca-intermediaria.crt"
# 4. Crie a cadeia de certificados (essencial para verificação)
# (Intermediária + Raiz)
cat ../ca-intermediaria/certs/ca-intermediaria.crt       certs/raiz-ca.crt > ../ca-intermediaria/certs/ca-chain.crt
echo ">>> Cadeia de confiança criada em pki/ca-intermediaria/certs/ca-chain.crt"
# 5. Volte para o diretório base (pki)
cd ../../
cat << 'EOF' > pki/usuarios/joao/joao.cnf
[ req ]
default_bits        = 2048
distinguished_name  = req_distinguished_name
req_extensions      = v3_req
prompt              = no

[ req_distinguished_name ]
C = BR
O = Mini-ICP Usuario
CN = Joao da Silva
emailAddress = joao@example.com

[ v3_req ]
basicConstraints = CA:false
keyUsage = nonRepudiation, digitalSignature, keyEncipherment
# Aqui definimos os dados do e-CPF/e-CNPJ
subjectAltName = @alt_names

[ alt_names ]
email.1 = joao@example.com
# OID simulando o CPF na ICP-Brasil: 2.16.76.1.3.1
# O formato é OID;TYPE:Value
otherName.1 = 2.16.76.1.3.1;UTF8:12345678900
EOF

# Navegue até o diretório do João
cd pki/usuarios/joao/
# 1. Gere a chave privada do João (sem senha, para facilitar os scripts)
openssl genrsa -out joao.key 2048
# 2. Gere o CSR do João (lendo os dados do joao.cnf)
openssl req -config joao.cnf -new -sha256       -key joao.key       -out joao.csr
# 3. Assine o CSR do João com a CA Intermediária
# Navegue até a CA Intermediária para assinar
cd ../../ca-intermediaria/
# Use a senha da CHAVE INTERMEDIÁRIA
# O OpenSSL vai ler o index.txt, indexar e assinar.
openssl ca -config openssl.cnf -days 365 -notext -md sha256       -in ../usuarios/joao/joao.csr       -out ../usuarios/joao/joao.crt
echo ">>> Certificado do João gerado com sucesso em pki/usuarios/joao/joao.crt"
# 4. Volte para o diretório base (pki)
cd ../../
cat << 'EOF' > pki/assinar.sh
#!/bin/bash

# Script para assinar um documento (Padrão PKCS#7/CMS)
# Uso: ./assinar.sh <arquivo_para_assinar> <chave_privada_signer> <certificado_signer>

ARQUIVO_DADOS=$1
CHAVE_PRIVADA=$2
CERTIFICADO_SIGNER=$3
ARQUIVO_ASSINATURA="${ARQUIVO_DADOS}.assinatura"

if [ -z "$ARQUIVO_DADOS" ] || [ -z "$CHAVE_PRIVADA" ] || [ -z "$CERTIFICADO_SIGNER" ]; then
    echo "Uso: $0 <arquivo_para_assinar> <chave_privada_signer> <certificado_signer>"
    exit 1
fi

echo "Assinando '$ARQUIVO_DADOS' com '$CERTIFICADO_SIGNER'..."

openssl cms -sign \
    -in "$ARQUIVO_DADOS" \
    -out "$ARQUIVO_ASSINATURA" \
    -signer "$CERTIFICADO_SIGNER" \
    -inkey "$CHAVE_PRIVADA" \
    -binary \
    -detached # Cria assinatura destacada (o documento original não é incluído)

echo "Assinatura gerada em: $ARQUIVO_ASSINATURA"
EOF

# Dê permissão de execução
chmod +x pki/assinar.sh
cat << 'EOF' > pki/verificar.sh
#!/bin/bash

# Script para verificar uma assinatura PKCS#7/CMS
# Uso: ./verificar.sh <arquivo_original> <arquivo_assinatura> <cadeia_confianca>

ARQUIVO_DADOS=$1
ARQUIVO_ASSINATURA=$2
CADEIA_CONFIANCA=$3 # Arquivo .crt contendo a(s) CA(s) confiáveis

if [ -z "$ARQUIVO_DADOS" ] || [ -z "$ARQUIVO_ASSINATURA" ] || [ -z "$CADEIA_CONFIANCA" ]; then
    echo "Uso: $0 <arquivo_original> <arquivo_assinatura> <cadeia_confianca.crt>"
    exit 1
fi

echo "Verificando '$ARQUIVO_ASSINATURA' contra '$ARQUIVO_DADOS'..."
echo "Usando cadeia de confiança: '$CADEIA_CONFIANCA'"

# O openssl cms -verify faz tudo:
# 1. Confere o hash do ARQUIVO_DADOS com o hash dentro da ASSINATURA.
# 2. Confere a assinatura criptográfica usando a chave pública do signer.
# 3. Valida a cadeia de certificados do signer até a raiz confiável (CAfile).
openssl cms -verify \
    -in "$ARQUIVO_ASSINATURA" \
    -content "$ARQUIVO_DADOS" \
    -CAfile "$CADEIA_CONFIANCA" \
    -out /dev/null # Joga o conteúdo original verificado fora

# Captura o status de saída do OpenSSL
STATUS=$?

if [ $STATUS -eq 0 ]; then
    echo ""
    echo "----------------------------------------"
    echo "VERIFICAÇÃO BEM-SUCEDIDA"
    echo "Assinatura válida e cadeia de confiança OK."
    echo "----------------------------------------"
else
    echo ""
    echo "----------------------------------------"
    echo "FALHA NA VERIFICAÇÃO (Código: $STATUS)"
    echo "Assinatura inválida ou certificado não confiável."
    echo "----------------------------------------"
fi
EOF

# Dê permissão de execução
chmod +x pki/verificar.sh
# 1. Crie um documento de teste
echo "Este é um contrato de teste." > pki/documento.txt
# 2. Defina os caminhos dos arquivos (para facilitar)
DOC="pki/documento.txt"
CHAVE_JOAO="pki/usuarios/joao/joao.key"
CERT_JOAO="pki/usuarios/joao/joao.crt"
ASSINATURA="${DOC}.assinatura"
CADEIA_VALIDA="pki/ca-intermediaria/certs/ca-chain.crt" # Intermediária + Raiz
# 3. Assine o documento com o certificado do João
./pki/assinar.sh "$DOC" "$CHAVE_JOAO" "$CERT_JOAO"
# 4. Verifique a assinatura
# Esta verificação DEVE funcionar.
echo ""
echo "--- TESTE 1: VERIFICAÇÃO VÁLIDA ---"
./pki/verificar.sh "$DOC" "$ASSINATURA" "$CADEIA_VALIDA"
cat << 'EOF' > pki/assinar.sh
#!/bin/bash

# Script para assinar um documento (Padrão PKCS#7/CMS)
# Uso: ./assinar.sh <arquivo_para_assinar> <chave_privada_signer> <certificado_signer>

ARQUIVO_DADOS=$1
CHAVE_PRIVADA=$2
CERTIFICADO_SIGNER=$3
ARQUIVO_ASSINATURA="${ARQUIVO_DADOS}.assinatura"

if [ -z "$ARQUIVO_DADOS" ] || [ -z "$CHAVE_PRIVADA" ] || [ -z "$CERTIFICADO_SIGNER" ]; then
    echo "Uso: $0 <arquivo_para_assinar> <chave_privada_signer> <certificado_signer>"
    exit 1
fi

echo "Assinando '$ARQUIVO_DADOS' com '$CERTIFICADO_SIGNER'..."

openssl cms -sign \
    -in "$ARQUIVO_DADOS" \
    -out "$ARQUIVO_ASSINATURA" \
    -signer "$CERTIFICADO_SIGNER" \
    -inkey "$CHAVE_PRIVADA" \
    -md sha256 \
    -binary \
    -detached # Cria assinatura destacada (o documento original não é incluído)

echo "Assinatura gerada em: $ARQUIVO_ASSINATURA"
EOF

# (Definindo as variáveis novamente para garantir)
DOC="pki/documento.txt"
CHAVE_JOAO="pki/usuarios/joao/joao.key"
CERT_JOAO="pki/usuarios/joao/joao.crt"
ASSINATURA="${DOC}.assinatura"
CADEIA_VALIDA="pki/ca-intermediaria/certs/ca-chain.crt"
# 3. Assine o documento (com o script corrigido)
./pki/assinar.sh "$DOC" "$CHAVE_JOAO" "$CERT_JOAO"
# 4. Verifique a assinatura
echo ""
echo "--- TESTE 1: VERIFICAÇÃO VÁLIDA ---"
./pki/verificar.sh "$DOC" "$ASSINATURA" "$CADEIA_VALIDA"
sudo apt update
sudo apt install -y openssl python3 python3-pip
pip3 install cryptography
sudo apt install python3-cryptography
#!/bin/bash
# Script para gerar uma Mini Infraestrutura PKI estilo ICP-Brasil
set -e # Sai do script se qualquer comando falhar
echo "--- 🚀 Iniciando a criação da Mini PKI ---"
# --- 0. Limpeza e Estrutura de Pastas ---
echo "[PASSO 0] Limpando e criando estrutura de diretórios..."
rm -rf pki
mkdir -p pki/{raiz-ca,ca-intermediaria,usuarios,trusted_store}
# Estrutura da CA Raiz
mkdir -p pki/raiz-ca/{private,certs,crl}
chmod 700 pki/raiz-ca/private
touch pki/raiz-ca/index.txt
echo 1000 > pki/raiz-ca/serial
# Estrutura da CA Intermediária
mkdir -p pki/ca-intermediaria/{private,certs,csr}
chmod 700 pki/ca-intermediaria/private
touch pki/ca-intermediaria/index.txt
echo 1000 > pki/ca-intermediaria/serial
# Estrutura dos Usuários
mkdir -p pki/usuarios/{joao,maria,atacante}
# --- 1. Configuração do OpenSSL ---
# 1.1. Configuração da CA Raiz (openssl-raiz.cnf)
echo "Gerando config da CA Raiz..."
cat > pki/raiz-ca/openssl-raiz.cnf << EOF
[ ca ]
default_ca = CA_default

[ CA_default ]
dir               = pki/raiz-ca
certs             = \$dir/certs
crl_dir           = \$dir/crl
database          = \$dir/index.txt
new_certs_dir     = \$dir/certs
certificate       = \$dir/certs/raiz-ca.crt
serial            = \$dir/serial
private_key       = \$dir/private/raiz-ca.key
default_md        = sha256
policy            = policy_strict

[ policy_strict ]
countryName             = supplied
stateOrProvinceName     = supplied
organizationName        = supplied
organizationalUnitName  = optional
commonName              = supplied
emailAddress            = optional

[ req ]
prompt = no
distinguished_name = req_distinguished_name
x509_extensions = v3_ca # Para autoassinado

[ req_distinguished_name ]
C  = BR
ST = Tocantins
L  = Palmas
O  = Mini ICP-Brasil
OU = Autoridade Certificadora Raiz
CN = Mini ICP-Brasil Raiz CA

[ v3_ca ]
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid:always,issuer
basicConstraints = critical, CA:true
keyUsage = critical, keyCertSign, cRLSign
EOF

# 1.2. Configuração da CA Intermediária (openssl-intermediaria.cnf)
echo "Gerando config da CA Intermediária..."
cat > pki/ca-intermediaria/openssl-intermediaria.cnf << EOF
[ ca ]
default_ca = CA_default

[ CA_default ]
dir               = pki/ca-intermediaria
certs             = \$dir/certs
crl_dir           = \$dir/crl
database          = \$dir/index.txt
new_certs_dir     = \$dir/certs
certificate       = \$dir/certs/intermediaria.crt
serial            = \$dir/serial
private_key       = \$dir/private/intermediaria.key
default_md        = sha256
policy            = policy_loose

[ policy_loose ]
countryName             = optional
stateOrProvinceName     = optional
organizationName        = optional
organizationalUnitName  = optional
commonName              = supplied
emailAddress            = optional

[ req ]
prompt = no
distinguished_name = req_distinguished_name
default_bits = 4096

[ req_distinguished_name ]
C  = BR
ST = Tocantins
O  = Mini ICP-Brasil
OU = Autoridade Certificadora Intermediaria
CN = Mini ICP-Brasil Intermediaria CA

[ v3_intermediate_ca ]
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid:always,issuer
basicConstraints = critical, CA:true, pathlen:0
keyUsage = critical, keyCertSign, cRLSign

[ v3_user_joao ]
basicConstraints = CA:false
keyUsage = critical, digitalSignature
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid:always,issuer
subjectAltName = @alt_names_joao

[ alt_names_joao ]
email = joao@example.com
otherName = 2.16.76.1.3.1;UTF8:12345678900 # OID do CPF (simulado)

[ v3_user_maria ]
basicConstraints = CA:false
keyUsage = critical, digitalSignature
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid:always,issuer
subjectAltName = @alt_names_maria

[ alt_names_maria ]
email = maria@empresa.com
otherName = 2.16.76.1.3.2;UTF8:12345678000199 # OID do CNPJ (simulado)
EOF

# --- 2. Geração da CA Raiz ---
echo "[PASSO 1] Gerando CA Raiz..."
openssl genrsa -out pki/raiz-ca/private/raiz-ca.key 4096
chmod 400 pki/raiz-ca/private/raiz-ca.key
# Gerar certificado Raiz (autoassinado)
openssl req -config pki/raiz-ca/openssl-raiz.cnf       -key pki/raiz-ca/private/raiz-ca.key       -new -x509 -days 7300 -sha256 -extensions v3_ca       -out pki/raiz-ca/certs/raiz-ca.crt
echo "CA Raiz gerada: pki/raiz-ca/certs/raiz-ca.crt"
# --- 3. Geração da CA Intermediária ---
echo "[PASSO 2] Gerando CA Intermediária..."
# Gerar chave e CSR da Intermediária
openssl genrsa -out pki/ca-intermediaria/private/intermediaria.key 4096
chmod 400 pki/ca-intermediaria/private/intermediaria.key
openssl req -config pki/ca-intermediaria/openssl-intermediaria.cnf       -key pki/ca-intermediaria/private/intermediaria.key       -new -sha256       -out pki/ca-intermediaria/csr/intermediaria.csr
# Assinar o CSR da Intermediária com a Raiz
echo "Assinando CSR da Intermediária com a Raiz..."
openssl ca -config pki/raiz-ca/openssl-raiz.cnf -batch       -extensions v3_intermediate_ca       -days 3650 -notext -md sha256       -in pki/ca-intermediaria/csr/intermediaria.csr       -out pki/ca-intermediaria/certs/intermediaria.crt
