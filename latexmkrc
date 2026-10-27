# -*- mode: perl; -*-
# Настройки latexmk для шаблона ВКР. Студенту этот файл править не нужно.

# Класс vkr и системные файлы лежат в папке sys/. Каталог добавляется в путь поиска
# TeX (TEXINPUTS; "//" означает «включая вложенные папки»), поэтому в документах
# достаточно написать \documentclass[tz]{vkr}. Работает в Docker (build.ps1),
# в VS Code (LaTeX Workshop запускает latexmk) и в Overleaf (он читает latexmkrc).
ensure_path('TEXINPUTS', './sys//');

# Максимальное число прогонов (компилятор -> biber -> компилятор -> ...)
$max_repeat = 7;

# Записывать список прочитанных файлов (нужен latexmk для отслеживания изменений)
$recorder = 1;

# Библиография собирается biber (BibLaTeX)
$biber = 'biber %O %S';

# Удалять сгенерированный .bbl при очистке (latexmk -C)
$bibtex_use = 2;

# Расширения вспомогательных файлов для очистки (latexmk -c и -C)
$clean_ext = '%R.bbl %R.aux %R.lof %R.log %R.lot %R.fls %R.out %R.toc %R.run.xml %R.xdv %R.nls %R.nlo';
$clean_full_ext = '%R.bbl %R.bcf %R.blg %R.aux %R.lof %R.log %R.lot %R.fls %R.out %R.toc %R.run.xml %R.xdv %R.nls %R.nlo';

# Список обозначений (пакет nomencl): из .nlo делаем .nls программой makeindex.
# Убрать вместе с пакетом nomencl, если список обозначений не понадобится.
add_cus_dep('nlo', 'nls', 0, 'makenlo2nls');
sub makenlo2nls {
    system("makeindex -s nomencl.ist -o \"$_[0].nls\" \"$_[0].nlo\"");
}
