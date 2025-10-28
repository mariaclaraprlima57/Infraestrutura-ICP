import sys
import pathlib
import subprocess
from cryptography import x509
from cryptography.hazmat.primitives import hashes
from cryptography.hazmat.primitives.asymmetric import padding
from cryptography.hazmat.primitives.serialization import load_pem_public_key
from cryptography.exceptions import InvalidSignature

def verificar_assinatura(arquivo_documento, arquivo_assinatura, arquivo_cert_usuario):
    """
    Verifica se a assinatura digital corresponde ao documento e ao certificado.
    (Validação matemática)
    """
    print("\n--- 1. Verificação da Assinatura (Matemática) ---")
    try:
        # Carregar o certificado do usuário
        print(f"Loading Cert: {arquivo_cert_usuario}")
        cert_data = pathlib.Path(arquivo_cert_usuario).read_bytes()
        certificado = x509.load_pem_x509_certificate(cert_data)

        # Extrair a chave pública
        chave_publica = certificado.public_key()

        # Carregar dados
        dados_documento = pathlib.Path(arquivo_documento).read_bytes()
        assinatura = pathlib.Path(arquivo_assinatura).read_bytes()

        # Verificar a assinatura
        # (Decifra a assinatura com a chave pública e compara o hash)
        chave_publica.verify(
            assinatura,
            dados_documento,
            padding.PKCS1v15(),
            hashes.SHA256()
        )
        print("✅ SUCESSO: Assinatura válida. O documento NÃO foi alterado.")
        return True

    except InvalidSignature:
        print("❌ FALHA: Assinatura inválida! O documento ou a chave estão incorretos.")
        return False
    except Exception as e:
        print(f"❌ FALHA: Erro ao verificar assinatura: {e}")
        return False

def verificar_cadeia_confianca(arquivo_cert_usuario, dir_trusted_store, arquivo_cert_intermediario=None):
    """
    Verifica se o certificado do usuário é confiável, validando a cadeia
    até uma Raiz presente no diretório confiável.
    Usa o 'openssl verify'.
    """
    print("\n--- 2. Verificação da Cadeia de Confiança (Hierarquia) ---")
    print(f"Repositório Confiável: {dir_trusted_store}")

    comando = [
        'openssl', 'verify',
        '-CApath', dir_trusted_store
    ]

    # Se uma cadeia intermediária for fornecida, usa -untrusted
    # Isso permite ao OpenSSL construir a cadeia completa
    if arquivo_cert_intermediario:
        comando.extend(['-untrusted', arquivo_cert_intermediario])

    comando.append(arquivo_cert_usuario)

    print(f"Executando: {' '.join(comando)}")

    try:
        # check=True faz o Python lançar um erro se o comando retornar status != 0
        resultado = subprocess.run(comando, capture_output=True, text=True, check=True)
        print(f"Saída OpenSSL: {resultado.stdout.strip()}")
        print("✅ SUCESSO: Cadeia de confiança válida. Certificado emitido por CA confiável.")
        return True
    except subprocess.CalledProcessError as e:
        # Captura a saída de erro do OpenSSL
        print(f"Saída OpenSSL (Erro): {e.stderr.strip()}")
        print("❌ FALHA: Cadeia de confiança inválida ou certificado não confiável.")
        return False

if __name__ == "__main__":
    if len(sys.argv) not in [4, 5]:
        print("Uso: python3 verificar.py <documento> <assinatura> <cert_usuario> [cert_intermediario]")
        print("\nNota: O diretório 'pki/trusted_store/' é usado automaticamente.")
        print("Ex (Válido): python3 verificar.py documento.txt documento.sig pki/usuarios/joao/joao.crt pki/ca-intermediaria/certs/intermediaria.crt")
        print("Ex (Falso):  python3 verificar.py documento.txt documento-fake.sig pki/usuarios/atacante/atacante.crt pki/usuarios/atacante/fake-ca.crt")
        sys.exit(1)

    # Argumentos
    doc_file = sys.argv[1]
    sig_file = sys.argv[2]
    user_cert_file = sys.argv[3]
    intermediate_cert_file = sys.argv[4] if len(sys.argv) == 5 else None

    # Diretório confiável (hardcoded para este projeto)
    TRUSTED_STORE_DIR = "pki/trusted_store/"

    print(f"============================================================")
    print(f"🔎 Iniciando verificação completa para: {user_cert_file}")
    print(f"============================================================")

    # Executar as duas verificações
    assinatura_ok = verificar_assinatura(doc_file, sig_file, user_cert_file)

    if not assinatura_ok:
        print("\nResultado Final: VERIFICAÇÃO FALHOU (Assinatura Matemática Inválida)")
        sys.exit(1)

    cadeia_ok = verificar_cadeia_confianca(user_cert_file, TRUSTED_STORE_DIR, intermediate_cert_file)

    if not cadeia_ok:
        print("\nResultado Final: VERIFICAÇÃO FALHOU (Cadeia de Confiança Quebrada)")
        sys.exit(1)

    print("\n============================================================")
    print("🎉 Resultado Final: VERIFICAÇÃO BEM-SUCEDIDA")
    print("============================================================")
