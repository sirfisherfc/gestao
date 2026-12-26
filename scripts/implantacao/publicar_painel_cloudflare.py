"""Gera o pacote estático do painel e publica no projeto Cloudflare Pages."""

import argparse
from io import BytesIO
import os
from pathlib import Path, PurePosixPath
import re
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory
from zipfile import ZipFile


RAIZ = Path(__file__).resolve().parents[2]
PROJETO = 'sirfisher-admin'
DOMINIO = 'admin.sirfisher.com.br'


def git(*args):
    return subprocess.check_output(['git', *args], cwd=RAIZ)


def preparar(revisao, destino):
    workflow = git('show', f'{revisao}:.github/workflows/deploy-pages.yml').decode('utf-8')
    bloco = re.search(r'expected_files=.*?\\\n(.*?)\)"', workflow, re.S)
    if bloco is None:
        raise ValueError('Lista oficial de arquivos da publicação não encontrada.')
    arquivos = re.findall(r'[^\s\\]+\.(?:html|css|js|png|woff2|webp)', bloco.group(1))
    if len(arquivos) != len(set(arquivos)) or not {'index.html', 'assets/auth.js'} <= set(arquivos):
        raise ValueError('Lista de arquivos inesperada.')
    for arquivo in arquivos:
        caminho = PurePosixPath(arquivo)
        if caminho.is_absolute() or any(parte.startswith('.') for parte in caminho.parts):
            raise ValueError(f'Caminho inválido na lista: {arquivo}')
        if len(caminho.parts) > 1 and caminho.parts[0] != 'assets':
            raise ValueError(f'Pasta privada na lista: {arquivo}')

    destino.mkdir(parents=True, exist_ok=True)
    if any(destino.iterdir()):
        raise ValueError('Use um diretório de saída vazio.')
    with ZipFile(BytesIO(git('archive', '--format=zip', revisao, '--', *arquivos))) as zip_git:
        entradas = [file for file in zip_git.infolist() if not file.is_dir()]
        if {file.filename for file in entradas} != set(arquivos):
            raise ValueError('O pacote difere da lista oficial de arquivos.')
        for file in entradas:
            if (file.external_attr >> 16) & 0o170000 == 0o120000:
                raise ValueError(f'Atalho simbólico não publicado: {file.filename}')
        for file in entradas:
            zip_git.extract(file, destino)

    versionador = Path(__file__).with_name('versionar_assets_pages.py')
    for pagina in ('eventos.html', 'vouchers.html'):
        subprocess.run([sys.executable, '-B', str(versionador), '--directory', str(destino),
                        '--page', pagina], cwd=RAIZ, check=True)
    (destino / '404.html').write_bytes(
        '<!doctype html><html lang="pt-BR"><meta charset="utf-8">'
        '<title>Página não encontrada</title><h1>Página não encontrada</h1>'
        '<p><a href="/">Voltar ao painel</a></p></html>\n'.encode('utf-8'))
    (destino / '_headers').write_bytes(
        b"/*\n  X-Robots-Tag: noindex\n  Referrer-Policy: strict-origin-when-cross-origin\n"
        b"  Content-Security-Policy: frame-ancestors 'self'; upgrade-insecure-requests\n")


def publicar(revisao, destino, producao):
    sys.path.insert(0, str(RAIZ / 'scripts' / 'cloudflare'))
    import cf

    token = cf.credencial('CLOUDFLARE_API_TOKEN')
    if not token:
        raise SystemExit('Credencial Cloudflare indisponível no workspace.')
    zona = cf.api('GET', '/zones/' + cf.zona_id()).get('result') or {}
    if zona.get('name') != 'sirfisher.com.br':
        raise SystemExit('Zona Cloudflare divergente.')
    conta = zona['account']['id']
    caminho = f'/accounts/{conta}/pages/projects/{PROJETO}'
    projeto = cf.api('GET', caminho).get('result') or {}
    if projeto.get('name') != PROJETO or projeto.get('production_branch') != 'main':
        raise SystemExit('Projeto ou branch de produção divergente.')
    if producao:
        remoto = git('ls-remote', '--exit-code', 'origin', 'refs/heads/main').decode().split()[0]
        dominio = cf.api('GET', f'{caminho}/domains/{DOMINIO}').get('result') or {}
        if revisao != remoto or dominio.get('status') != 'active':
            raise SystemExit('Produção exige a revisão atual de origin/main e o domínio ativo.')

    npx = shutil.which('npx.cmd' if os.name == 'nt' else 'npx')
    if not npx:
        raise SystemExit('Node.js e npx são necessários para enviar o pacote.')
    ambiente = {**os.environ, 'CLOUDFLARE_API_TOKEN': token, 'CLOUDFLARE_ACCOUNT_ID': conta,
                'WRANGLER_SEND_METRICS': 'false'}
    branch = 'main' if producao else 'validar-admin'
    subprocess.run([npx, '--prefer-offline', '--yes', 'wrangler@4.173.0', 'pages', 'deploy', str(destino),
                    f'--project-name={PROJETO}', f'--branch={branch}', f'--commit-hash={revisao}'],
                   cwd=destino.parent, env=ambiente, check=True)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    modo = parser.add_mutually_exclusive_group()
    modo.add_argument('--preparar', type=Path, help='gera o pacote local sem enviar')
    modo.add_argument('--producao', action='store_true', help='publica a main no domínio oficial')
    opcoes = parser.parse_args()
    revisao = git('rev-parse', 'HEAD').decode().strip()
    if opcoes.preparar:
        preparar(revisao, opcoes.preparar.resolve())
    else:
        with TemporaryDirectory(prefix='sirfisher-admin-') as pasta:
            destino = Path(pasta) / 'site'
            preparar(revisao, destino)
            publicar(revisao, destino, opcoes.producao)
