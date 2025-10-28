#!/bin/bash
# Script para gerar uma Mini Infraestrutura PKI estilo ICP-Brasil (v2 - Corrigido)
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
dir               = ./pki/raiz-ca
certs             = \$dir/certs
crl_dir           = \$dir/crl
database          = \$dir/index.txt
new_certs_dir     = \$dir/certs
certificate       = \$dir/certs/raiz-ca.crt
serial            = \$dir/serial
private_key       = \$dir/private/raiz-ca.key
default_md        = sha256
policy            = policy_strict
copy_extensions   = none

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

# --- INÍCIO DA CORREÇÃO ---
# Seção que faltava: Define as regras para assinar a CA Intermediária
[ v3_intermediate_ca ]
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid:always,issuer
basicConstraints = critical, CA:true, pathlen:0
keyUsage = critical, keyCertSign, cRLSign
# --- FIM DA CORREÇÃO ---
EOF

# 1.2. Configuração da CA Intermediária (openssl-intermediaria.cnf)
echo "Gerando config da CA Intermediária..."
cat > pki/ca-intermediaria/openssl-intermediaria.cnf << EOF
[ ca ]
default_ca = CA_default

[ CA_default ]
dir               = ./pki/ca-intermediaria
certs             = \$dir/certs
crl_dir           = \$dir/crl
database          = \$dir/index.txt
new_certs_dir     = \$dir/certs
certificate       = \$dir/certs/intermediaria.crt
serial            = \$dir/serial
private_key       = \$dir/private/intermediaria.key
default_md        = sha256
policy            = policy_loose
copy_extensions   = copy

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
# Esta seção ainda é usada pelo 'openssl req' da intermediária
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
openssl req -config pki/raiz-ca/openssl-raiz.cnf \
      -key pki/raiz-ca/private/raiz-ca.key \
      -new -x509 -days 7300 -sha256 -extensions v3_ca \
      -out pki/raiz-ca/certs/raiz-ca.crt

echo "CA Raiz gerada: pki/raiz-ca/certs/raiz-ca.crt"


# --- 3. Geração da CA Intermediária ---
echo "[PASSO 2] Gerando CA Intermediária..."
# Gerar chave e CSR da Intermediária
openssl genrsa -out pki/ca-intermediaria/private/intermediaria.key 4096
chmod 400 pki/ca-intermediaria/private/intermediaria.key

openssl req -config pki/ca-intermediaria/openssl-intermediaria.cnf \
      -key pki/ca-intermediaria/private/intermediaria.key \
      -new -sha256 \
      -out pki/ca-intermediaria/csr/intermediaria.csr

# Assinar o CSR da Intermediária com a Raiz
echo "Assinando CSR da Intermediária com a Raiz..."
openssl ca -config pki/raiz-ca/openssl-raiz.cnf -batch \
      -extensions v3_intermediate_ca \
      -days 3650 -notext -md sha256 \
      -in pki/ca-intermediaria/csr/intermediaria.csr \
      -out pki/ca-intermediaria/certs/intermediaria.crt

echo "CA Intermediária gerada: pki/ca-intermediaria/certs/intermediaria.crt"

# Criar o arquivo de cadeia (chain)
cat pki/ca-intermediaria/certs/intermediaria.crt \
    pki/raiz-ca/certs/raiz-ca.crt > pki/ca-intermediaria/certs/ca-chain.crt
echo "Cadeia de certificados criada: pki/ca-intermediaria/certs/ca-chain.crt"


# --- 4. Emissão de Certificados de Usuários ---

## 4.1. Usuário "Joao" (e-CPF)
echo "[PASSO 3.1] Gerando certificado para Joao (e-CPF)..."
openssl genrsa -out pki/usuarios/joao/joao.key 2048
openssl req -new -sha256 \
      -key pki/usuarios/joao/joao.key \
      -subj "/C=BR/ST=Sao Paulo/L=Sao Paulo/O=Pessoa Fisica/CN=Joao da Silva/emailAddress=joao@example.com" \
      -out pki/usuarios/joao/joao.csr

# Assinar com a Intermediária
openssl ca -config pki/ca-intermediaria/openssl-intermediaria.cnf -batch \
      -extensions v3_user_joao \
      -days 365 -notext -md sha256 \
      -in pki/usuarios/joao/joao.csr \
      -out pki/usuarios/joao/joao.crt

## 4.2. Usuário "Maria" (e-CNPJ)
echo "[PASSO 3.2] Gerando certificado para Maria (e-CNPJ)..."
openssl genrsa -out pki/usuarios/maria/maria.key 2048
openssl req -new -sha256 \
      -key pki/usuarios/maria/maria.key \
      -subj "/C=BR/ST=Rio de Janeiro/L=Rio de Janeiro/O=Empresa XYZ/CN=Maria Gerente TI/emailAddress=maria@empresa.com" \
      -out pki/usuarios/maria/maria.csr

# Assinar com a Intermediária
openssl ca -config pki/ca-intermediaria/openssl-intermediaria.cnf -batch \
      -extensions v3_user_maria \
      -days 365 -notext -md sha256 \
      -in pki/usuarios/maria/maria.csr \
      -out pki/usuarios/maria/maria.crt

echo "Certificados de usuários gerados."


# --- 5. Geração da Infraestrutura Falsa (Atacante) ---
echo "[PASSO 4] Gerando infraestrutura falsa (Atacante)..."

# 5.1. CA Falsa
openssl genrsa -out pki/usuarios/atacante/fake-ca.key 2048
openssl req -new -x509 -sha256 -days 365 \
      -key pki/usuarios/atacante/fake-ca.key \
      -subj "/C=RU/O=Evil Corp/CN=Fake CA" \
      -out pki/usuarios/atacante/fake-ca.crt

# 5.2. Certificado do Atacante (assinado pela CA Falsa)
openssl genrsa -out pki/usuarios/atacante/atacante.key 2048
openssl req -new -sha256 \
      -key pki/usuarios/atacante/atacante.key \
      -subj "/C=BR/O=Pessoa Fisica/CN=Joao da Silva" \
      -out pki/usuarios/atacante/atacante.csr

# Assinar
openssl x509 -req -sha256 -days 365 \
      -in pki/usuarios/atacante/atacante.csr \
      -CA pki/usuarios/atacante/fake-ca.crt \
      -CAkey pki/usuarios/atacante/fake-ca.key \
      -CAcreateserial \
      -out pki/usuarios/atacante/atacante.crt

echo "Infraestrutura falsa gerada."

# --- 6. Preparar o "Repositório Confiável" (Trusted Store) ---
echo "[PASSO 5] Preparando o repositório confiável..."
# O nosso sistema SÓ confia na "Mini ICP-Brasil Raiz CA"
cp pki/raiz-ca/certs/raiz-ca.crt pki/trusted_store/

# O OpenSSL -CApath requer uma estrutura de hash dos certificados
# Verifica se o comando c_rehash existe, senão usa o método alternativo
if [ -x "$(command -v c_rehash)" ]; then
    c_rehash pki/trusted_store/
else
    echo "c_rehash não encontrado. Usando 'openssl rehash'..."
    openssl rehash pki/trusted_store/
fi

echo "--- ✅ Infraestrutura PKI concluída! ---"
