# Сборка LaTeX-проекта в Docker (TeX Live), Windows PowerShell
# Запуск из папки проекта:  .\build.ps1
# Другой главный файл:      .\build.ps1 -Main synopsis.tex
# Другой компилятор:        .\build.ps1 -Engine lualatex
# Очистка временных файлов: .\build.ps1 -Clean

param(
    [string]$Main   = "dissertation.tex",
    [ValidateSet("xelatex", "lualatex", "pdflatex")]
    [string]$Engine = "xelatex",
    [string]$Image  = "texlive/texlive:latest",   # позже заменить на конкретную версию, чтобы зафиксировать TeX Live
    [switch]$Clean
)

# Windows PowerShell 5.1 считает любой вывод программы в stderr ошибкой (NativeCommandError),
# а latexmk пишет туда обычные сообщения. Поэтому не используем "Stop" и вызываем docker
# через cmd /c с "2>&1": cmd сливает stderr в stdout, и PowerShell видит только обычный текст.
# Успех сборки определяем по коду возврата $LASTEXITCODE.
$ErrorActionPreference = "Continue"

function Invoke-Latexmk([string]$LatexmkArgs) {
    cmd /c "docker run --rm -v ""${PWD}:/workdir"" -w /workdir $Image latexmk $LatexmkArgs 2>&1"
}

if ($Clean) {
    Invoke-Latexmk "-C $Main"
    exit $LASTEXITCODE
}

# latexmk сам прогоняет цепочку <компилятор> -> biber -> <компилятор> -> <компилятор> столько раз, сколько нужно
Invoke-Latexmk "-$Engine -interaction=nonstopmode -halt-on-error -file-line-error $Main"

if ($LASTEXITCODE -ne 0) {
    Write-Host "Сборка упала. Смотрите лог: $([IO.Path]::ChangeExtension($Main, '.log'))" -ForegroundColor Red
    exit $LASTEXITCODE
}

Write-Host "Готово: $([IO.Path]::ChangeExtension($Main, '.pdf'))" -ForegroundColor Green
