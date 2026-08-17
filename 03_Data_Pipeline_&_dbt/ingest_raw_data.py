import os
from google.cloud import bigquery

# Configuração do Projeto e Dataset no GCP
PROJECT_ID = "projeto-portifolio-0001"
DATASET_NAME = "bronze_portifolio"
DATASET_ID = f"{PROJECT_ID}.{DATASET_NAME}"
DATA_FOLDER = "../01_Raw_Data"  # Pasta com os arquivos CSV brutos

# Inicializa o Cliente do BigQuery passando o ID do projeto explicitamente
client = bigquery.Client(project=PROJECT_ID)

def create_dataset_if_not_exists():
    """Verifica e cria o dataset bronze no BigQuery se ele ainda não existir."""
    dataset = bigquery.Dataset(DATASET_ID)
    dataset.location = "US"  # Ajuste para "southamerica-east1" se preferir a região de São Paulo
    dataset = client.create_dataset(dataset, exists_ok=True)
    print(f"✅ Dataset '{DATASET_ID}' verificado/pronto para receber tabelas.")

def load_csv_to_bigquery(file_path, table_name):
    """Carrega um arquivo CSV para uma tabela nativa do BigQuery com suporte a comentários multilinhas."""
    table_id = f"{DATASET_ID}.{table_name}"
    
    job_config = bigquery.LoadJobConfig(
        source_format=bigquery.SourceFormat.CSV,
        skip_leading_rows=1,
        autodetect=True,
        write_disposition=bigquery.WriteDisposition.WRITE_TRUNCATE,
        allow_quoted_newlines=True,  # PERMITE QUEBRAS DE LINHA DENTRO DOS TEXTOS
        encoding="UTF-8",             # GARANTE A LEITURA CORRETA DE CARACTERES ESPECIAIS
        ignore_unknown_values=True    # IGNORA COLUNAS EXTRAS CASO EXISTA MÁ FORMATAÇÃO
    )

    with open(file_path, "rb") as source_file:
        job = client.load_table_from_file(source_file, table_id, job_config=job_config)

    job.result()  # Aguarda a conclusão da carga
    print(f"🚀 Tabela {table_id} carregada com sucesso! Total de linhas: {job.output_rows}")

if __name__ == "__main__":
    # 1. Garante que o dataset existe
    create_dataset_if_not_exists()
    
    # 2. Varre a pasta de dados brutos e faz a ingestão
    if os.path.exists(DATA_FOLDER):
        csv_files = [f for f in os.listdir(DATA_FOLDER) if f.endswith(".csv")]
        
        if not csv_files:
            print(f"⚠️ Nenhum arquivo .csv encontrado na pasta '{DATA_FOLDER}'.")
        else:
            for file in csv_files:
                table_name = "raw_" + file.replace("_dataset.csv", "").replace(".csv", "").replace("olist_", "")
                file_path = os.path.join(DATA_FOLDER, file)
                print(f"\nIniciando upload do arquivo: {file} -> Tabela: {table_name}...")
                load_csv_to_bigquery(file_path, table_name)
    else:
        print(f"❌ Erro: A pasta '{DATA_FOLDER}' não foi encontrada. Verifique o caminho dos arquivos.")