import sys
import pathlib
from cryptography.hazmat.primitives import hashes
from cryptography.hazmat.primitives.asymmetric import padding
from cryptography.hazmat.primitives.serialization import load_pem_private_key
from cryptography.exceptions import InvalidSignature

def assinar_documento(arquivo_chave_privada, arquivo_documento, arquivo_saida_assinatura):
    """
    Assina um documento usando uma chave privada.
    Simula o "cifrar o hash com a chave privada".
    """
    print(f"🔑 Carregando chave privada de: {arquivo_chave_privada}")

    # Carregar a chave privada
    try:
        pem_data = pathlib.Path(arquivo_chave_privada).read_bytes()
        # Assumindo que a chave não tem senha. 
        # Para chaves com senha, adicione o argumento password=b'sua_senha'
        chave_privada = load_pem_private_key(pem_data, password=None)
    except Exception as e:
        print(f"Erro ao carregar chave privada: {e}")
        return

    # Carregar o documento
    print(f"📄 Lendo documento: {arquivo_documento}")
    try:
        dados_documento = pathlib.Path(arquivo_documento).read_bytes()
    except Exception as e:
        print(f"Erro ao ler documento: {e}")
        return

    # 1. Calcular o hash (SHA256)
    # 2. Cifrar o hash com a chave privada (RSA private encrypt)
    #    A biblioteca 'cryptography' abstrai isso na função sign()
    #    Usaremos o padding PKCS1v15 para ser mais próximo da definição clássica.
    print("✍️  Assinando o documento (calculando hash e cifrando com chave privada)...")
    try:
        assinatura = chave_privada.sign(
            dados_documento,
            padding.PKCS1v15(), # Padding clássico (RSA-SHA256)
            hashes.SHA256()
        )

        # Salvar a assinatura
        pathlib.Path(arquivo_saida_assinatura).write_bytes(assinatura)
        print(f"✅ Assinatura salva em: {arquivo_saida_assinatura}")

    except Exception as e:
        print(f"Erro durante a assinatura: {e}")

if __name__ == "__main__":
    if len(sys.argv) != 4:
        print("Uso: python3 assinar.py <caminho_chave_privada> <documento_para_assinar> <arquivo_saida_assinatura>")
        print("Ex: python3 assinar.py pki/usuarios/joao/joao.key documento.txt documento.sig")
        sys.exit(1)

    assinar_documento(sys.argv[1], sys.argv[2], sys.argv[3])
