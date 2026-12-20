"""Сборка комплекта в отдельной копии. Требуются Docker и PyMuPDF."""
import argparse
import json
from pathlib import Path
import re
import shutil
import subprocess

import pymupdf


def build(work, engine, source, name):
    script = (
        f'mkdir -p /tmp/result /work/results/{name}; '
        f'latexmk -{engine} -outdir=/tmp/result -jobname={name} '
        f'-interaction=nonstopmode -halt-on-error {source} '
        f'> /work/results/{name}/console 2>&1; '
        'result=$?; '
        f'cp /tmp/result/* /work/results/{name}/; exit $result'
    )
    subprocess.run([
        'docker', 'run', '--rm', '--pull=never', '--tmpfs', '/tmp:exec',
        '-v', f'{work.resolve()}:/work', '-w', '/work',
        'prokudintema/texlive:TL2026', 'sh', '-c', script,
    ], check=True)
    result = work / 'results' / name
    log = (result / f'{name}.log').read_text(errors='replace')
    issues = re.findall(
        r'^!.*|Missing character:.*|LaTeX Font Warning:.*|'
        r'.*undefined references.*|Overfull .*', log, re.MULTILINE,
    )
    with pymupdf.open(result / f'{name}.pdf') as pdf:
        if any('??' in page.get_text() for page in pdf):
            issues.append('В PDF найдены неопределённые ссылки ??')
        pages = len(pdf)
    if issues:
        raise RuntimeError('\n'.join(issues))
    return result, pages, log


def read_counts(aux, document):
    source = aux.read_text(errors='replace')
    counts = {}
    for kind in ('fig', 'tab', 'eq', 'app'):
        match = re.search(
            r'\\csgdef\{doc@' + document + r'@n' + kind + r'\}\{(\d+)\}',
            source,
        )
        if match is None:
            raise ValueError(f'Нет итогового счётчика {document}/{kind}: {aux}')
        counts[kind] = int(match.group(1))
    return counts


def restore_document_links(work, result, included):
    titles = {'tz': 'Техническое задание', 'rsp': 'Руководство системного программиста'}
    restored = {}
    with pymupdf.open(result / 'full.pdf') as full:
        toc = full.get_toc()
        for name in included:
            entries = [row for row in toc if row[1].startswith('Приложение')
                       and row[1].endswith(titles[name])]
            if len(entries) != 1:
                raise ValueError(f'Неоднозначная позиция документа {name}')
            # Закладка указывает на разделитель. Следующая страница — начало PDF.
            offset = entries[0][2]
            restored[name] = 0
            with pymupdf.open(work / 'kit-input' / f'{name}.pdf') as source:
                for index, page in enumerate(source):
                    target = full[offset + index]
                    scale = pymupdf.Matrix(target.rect.width / page.rect.width,
                                           target.rect.height / page.rect.height)
                    for original in page.get_links():
                        link = {key: value for key, value in original.items()
                                if key not in ('xref', 'id')}
                        link['from'] = link['from'] * scale
                        if link['kind'] == pymupdf.LINK_GOTO:
                            destination = link['page']
                            if not 0 <= destination < len(source):
                                raise ValueError(f'Неопределённая ссылка в {name}')
                            destination_scale = pymupdf.Matrix(
                                full[offset + destination].rect.width / source[destination].rect.width,
                                full[offset + destination].rect.height / source[destination].rect.height,
                            )
                            link['page'] = offset + destination
                            link['to'] = link['to'] * destination_scale
                        target.insert_link(link)
                        restored[name] += 1
        full.save(result / 'full-linked.pdf')
    return restored


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--project', type=Path, required=True)
    parser.add_argument('--documents', type=Path, required=True,
                        help='Каталог с результатами tz/tz.pdf, rsp/rsp.pdf и .aux')
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--engine', choices=('xelatex', 'lualatex'), required=True)
    args = parser.parse_args()
    work = args.output.resolve()
    if work.exists():
        raise ValueError('Выберите новый каталог результата, старые файлы сохраняются')
    shutil.copytree(args.project, work, ignore=shutil.ignore_patterns(
        '.git', 'build', 'dev', '.vscode', 'probe-fonts.tex', 'vkr-draft',
        '.env*', '*.key', '*.pem', '.aws', '.codex', '.agents',
    ))
    inputs = work / 'kit-input'
    inputs.mkdir()
    document_counts = {}
    for name in ('tz', 'rsp'):
        source = args.documents / name
        shutil.copy2(source / f'{name}.pdf', inputs / f'{name}.pdf')
        document_counts[name] = read_counts(source / f'{name}.aux', name)
    full, pages, log = build(work, args.engine, 'sys/full.tex', 'full')
    recorded_inputs = (full / 'full.fls').read_text(errors='replace')
    document_counts = {
        name: counts for name, counts in document_counts.items()
        if f'kit-input/{name}.pdf' in recorded_inputs
    }
    restored_links = restore_document_links(work, full, document_counts)
    document_counts['pz'] = read_counts(full / 'full.aux', 'pz')
    totals = {
        kind: sum(counts[kind] for counts in document_counts.values())
        for kind in ('fig', 'tab', 'eq')
    }
    totals['pages'] = pages
    # Верхние приложения ПЗ отдельно от внутренних приложений ТЗ и РСП.
    totals['app'] = document_counts['pz']['app']
    totals['app_internal'] = sum(
        counts['app'] for name, counts in document_counts.items() if name != 'pz'
    )
    totals['app_total'] = totals['app'] + totals['app_internal']
    commands = {'Pages': 'pages', 'Figures': 'fig', 'Tables': 'tab',
                'Equations': 'eq', 'Appendices': 'app',
                'InternalAppendices': 'app_internal', 'TotalAppendices': 'app_total'}
    (inputs / 'statistics.tex').write_text(''.join(
        f'\\newcommand{{\\Kit{command}}}{{{totals[key]}}}\n'
        for command, key in commands.items()
    ), encoding='utf8')
    annotation, annotation_pages, annotation_log = build(
        work, args.engine, 'sys/annotation.tex', 'annotation',
    )
    with pymupdf.open(annotation / 'annotation.pdf') as pdf:
        annotation_has_placeholders = any(
            span['color'] == 0xFF0000
            for page in pdf
            for block in page.get_text('dict')['blocks']
            for line in block.get('lines', [])
            for span in line['spans']
        )
    report = {
        'engine': args.engine, 'totals': totals,
        'full_pdf': 'results/full/full-linked.pdf',
        'restored_links': restored_links,
        'documents': document_counts, 'annotation_pages': annotation_pages,
        'missing_antiplagiat': 'images/antiplagiat.pdf' not in recorded_inputs,
        'annotation_has_placeholders': annotation_has_placeholders,
        'author_review_required': True,
        'annotation_in_page_limit': 1 <= annotation_pages <= 2,
        'numbered_equations_only': True,
    }
    (work / 'manifest.json').write_text(
        json.dumps(report, ensure_ascii=False, indent=2), encoding='utf8',
    )
    print(json.dumps(report, ensure_ascii=False))


if __name__ == '__main__':
    main()
