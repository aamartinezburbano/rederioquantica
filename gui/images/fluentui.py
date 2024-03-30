import io
import os
import sys
import mmap
import zipfile

from pathlib import Path


def create_zip(source_dir, zip_file_path):
    with zipfile.ZipFile(zip_file_path, 'w') as zipf:
        # Percorre todos os arquivos no diretório de origem
        for root, dirs, files in os.walk(source_dir):
            for file in files:
                # Caminho completo para o arquivo
                file_path = os.path.join(root, file)
                # Nome relativo do arquivo (dentro do ZIP)
                relative_path = os.path.relpath(file_path, source_dir)
                # Adiciona o arquivo ao ZIP
                zipf.write(file_path, arcname=relative_path)

#create_zip_with_memory_mapped_files("fluentui", "fluentui.zip")


def read_file_from_zip_as_memory_mapped_file(zip_file_path, file_name):
    """É importante notar que o arquivo está mapeado em memória.
    Após a sua utilização é necessário fechar o arquivo.
    Ex:
    file = read_file_from_zip_as_memory_mapped_file("zipfile.zip", "arquivo.txt")
    file.read() # conteúdo de arquivo.txt
    file.close() # fechando o arquivo (arquivo.txt)..
    """
    # Abre o arquivo ZIP em modo de leitura
    with zipfile.ZipFile(zip_file_path, 'r') as zipf:
        # Lê o conteúdo do arquivo para a memória
        with zipf.open(file_name) as file:
            file_content = file.read()
            # Cria um memory-mapped file com base no conteúdo do arquivo
            mmapped_file = mmap.mmap(-1, len(file_content), access=mmap.ACCESS_COPY)
            mmapped_file.write(file_content)
            mmapped_file.seek(0)  # Volta ao início do arquivo
    return mmapped_file


def read_file_from_zip(zip_file_path, file_name):
    # Abre o arquivo ZIP em modo de leitura
    with zipfile.ZipFile(zip_file_path, 'r') as zipf:
        # Lê o conteúdo do arquivo para a memória
        with zipf.open(file_name) as file:
            file_content = file.read()
    return file_content


def read_files_from_zip(zip_file_path, file_names):
    # Abre o arquivo ZIP em modo de leitura
    with zipfile.ZipFile(zip_file_path, 'r') as zipf:
        # Cria um dicionário com o conteúdo dos arquivos
        file_contents = {}
        for file_name in file_names:
            # Lê o conteúdo do arquivo para a memória
            with zipf.open(file_name) as file:
                file_contents[file_name] = file.read()
    return file_contents


def list_files_in_zip(zip_file_path):
    # Abre o arquivo ZIP em modo de leitura
    with zipfile.ZipFile(zip_file_path, 'r') as zipf:
        # Lista os arquivos dentro do ZIP
        file_list = zipf.namelist()
    return file_list

# lstFiles = list_files_in_zip("fluentui.zip")
# files = read_files_from_zip("fluentui.zip", lstFiles[0:2])
# for key, content in files.items():
#     print(f"{key=}")
#     print(content)


iconsFile = Path(__file__).parent / "fluentui"
icons = read_files_from_zip(iconsFile, list_files_in_zip(iconsFile))

