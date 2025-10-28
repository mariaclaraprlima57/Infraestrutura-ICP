#!/bin/bash
# Script para criar a estrutura da mini infraestrutura ICP-Brasil

echo "Criando estrutura de diretórios da PKI..."

mkdir -p pki/raiz-ca/{private,certs,crl}
mkdir -p pki/ca-intermediaria/{private,certs,csr}
mkdir -p pki/usuarios/{joao,maria,atacante}

echo "Estrutura criada com sucesso!"
tree pki
