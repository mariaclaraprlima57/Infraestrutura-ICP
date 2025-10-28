# Implementação de Mini Infraestrutura ICP-Brasil (Educacional)

Este projeto simula uma Infraestrutura de Chaves Públicas (PKI) de 3 níveis, inspirada na ICP-Brasil, para fins educacionais. O objetivo é criar uma CA Raiz, uma CA Intermediária e certificados de usuário final, e então usar essa infraestrutura para assinar e verificar documentos digitais, incluindo um teste de rejeição de certificados não confiáveis.

## 1. Visão Geral da Arquitetura

A infraestrutura é composta por três níveis hierárquicos:

1.  **Autoridade Certificadora Raiz (`raiz-ca`)**:
    * É o ponto de confiança de todo o sistema.
    * Autoassinada (`raiz-ca.crt`).
    * Sua única função é assinar certificados de CAs Intermediárias.
    * Extensões: `basicConstraints = CA:true`, `keyUsage = keyCertSign, cRLSign`.

2.  **Autoridade Certificadora Intermediária (`ca-intermediaria`)**:
    * Assinada pela `raiz-ca`.
    * Responsável por emitir os certificados dos usuários finais (e-CPF, e-CNPJ).
    * Extensões: `basicConstraints = CA:true, pathlen:0`. O `pathlen:0` a impede de assinar *outras* CAs.

3.  **Usuários Finais (`usuarios/joao`, `usuarios/maria`)**:
    * Certificados de entidade final assinados pela `ca-intermediaria`.
    * Extensões: `basicConstraints = CA:false`, `keyUsage = digitalSignature`.
    * **Simulação ICP-Brasil**: Usamos o `subjectAltName` (SAN) para incluir OIDs específicos da ICP-Brasil (CPF/CNPJ).

## 2. Estrutura de Diretórios
## 3. Scripts e Execução

* `gerar_pki.sh`: Script Bash (com OpenSSL) que cria toda a estrutura de pastas, arquivos de configuração, chaves privadas, CSRs e certificados, incluindo a infraestrutura falsa do atacante.
* `assinar.py`: Script Python que usa a chave privada de um usuário para gerar uma assinatura digital (RSA-SHA256 com padding PKCS1v15) de um arquivo.
* `verificar.py`: Script Python que realiza duas validações:
    1.  **Verificação Matemática**: Confirma que a assinatura corresponde ao documento usando a chave pública do certificado.
    2.  **Verificação de Cadeia**: Usa `openssl verify` para validar que o certificado do usuário foi emitido por uma hierarquia que termina em uma CA Raiz presente no `trusted_store/`.

## 4. Relatório de Testes

Os testes foram executados para validar um cenário legítimo e um cenário de ataque.

### Teste 1: Verificação Válida (Usuário João)

* **Ação**: Assinatura do `contrato.txt` com a chave `joao.key`.
* **Verificação**: `python3 verificar.py contrato.txt contrato-joao.sig pki/usuarios/joao/joao.crt pki/ca-intermediaria/certs/intermediaria.crt`
* **Resultado**: `🎉 Resultado Final: VERIFICAÇÃO BEM-SUCEDIDA`
* **Análise**: O sistema validou com sucesso a assinatura matemática e confirmou que a cadeia (`joao.crt` -> `intermediaria.crt` -> `raiz-ca.crt`) é confiável, pois `raiz-ca.crt` está no `trusted_store`.

### Teste 2: Verificação Inválida (Usuário Atacante)

* **Ação**: Assinatura do `contrato.txt` com a chave `atacante.key`.
* **Verificação**: `python3 verificar.py contrato.txt contrato-atacante.sig pki/usuarios/atacante/atacante.crt pki/usuarios/atacante/fake-ca.crt`
* **Resultado**: `❌ FALHA: Cadeia de confiança inválida ou certificado não confiável.`
* **Análise**: A verificação matemática (`SUCESSO`) passou, pois a chave e o certificado do atacante são matematicamente válidos entre si. No entanto, a verificação da cadeia de confiança (`FALHA`) falhou com o erro `unable to get local issuer certificate`. Isso ocorreu porque a CA que emitiu o certificado do atacante (`fake-ca.crt`) não é conhecida nem confiável, pois não está presente no `trusted_store/`.
