# Разработка шаблона ВКР ПОАС (только для разработчика)

Тема дипломной работы: «Автоматизация форматирования выпускных квалификационных работ кафедры ПОАС с использованием языка LaTeX». Цель — шаблон ВКР бакалавра (09.03.04), который студенты заполняют своими данными и текстом.

## Ветки и remote

| Ветка | Что это | Куда отправляется |
|-------|---------|-------------------|
| `template` | шаблон | GitHub (`github`, ветка `main`) и Overleaf «Шаблон ВКР ПОАС» (`ov-template`, ветка `main`) |
| `master` | моя ВКР (Сало) | только Overleaf «ВКР Сало» (`origin`, ветка `main`) |

- `github` — публичный репозиторий. **Ветка `master` туда не уходит никогда** (там мои данные). Защита: `remote.github.push = refs/heads/template:refs/heads/main`; перед push проверять `git remote -v` и `git branch -vv`.
- Дополнительно стоит hook `.git/hooks/pre-push` (в репозиторий не попадает; при новом клоне создать заново): он блокирует push на GitHub всего, что не входит в `template`, даже при явной команде `git push github master`.
- Overleaf принимает только ветку `main`: `git push ov-template template:main`, `git push origin master:main`.
- `core.longpaths true` (длинные пути Windows).

## Правила

1. **Шаблон правится только в `template`.** После выпуска версии — только в `sys/` (класс, титульники, данные кафедры) и в служебных файлах. Каркасы документов (`pz.tex`, `tz.tex`, `rsp.tex`, `settings.tex`, `common.tex`) после выпуска меняются только если студентам нужно новое поле/подсказка.
2. **Текст ВКР пишется только в `master`**: `pz.tex`, `tz.tex`, `rsp.tex`, `settings.tex`, `common.tex`, `literature.bib`, `images/`. Правки `sys/` в `master` не делаются.
3. Нельзя вливать `master` в `template`.

## Выпуск новой версии шаблона

    git checkout template
    # правки, обновить sys/version.def
    .\dev\build.ps1 -Main pz.tex ; .\dev\build.ps1 -Main tz.tex ; .\dev\build.ps1 -Main rsp.tex   # и то же с -Engine lualatex
    git commit -am "..."
    git tag vX.Y
    git push github            # template -> GitHub main (настроено в config)
    git push github vX.Y
    git push ov-template template:main

Ветка `template` проверяется только сборкой `pz`, `tz`, `rsp` через `dev/build.ps1` (XeLaTeX и LuaLaTeX): код возврата 0, в логах нет ошибок и `undefined`. `ol.py check` для `template` не годится: он всегда сверяется с `origin/main` (проект ВКР) и отвечает OUTDATED. Скилл (`ol.py check`, `ol.py push`) используется только на `master`. В `template` push делается вручную, как выше.

## Перенос обновления шаблона в мою ВКР

    git checkout master
    git merge template
    # конфликты: sys/ — версия template; settings.tex и тексты — мои
    ol.py check          # только на master; скилл настроен на master: xelatex, pz.tex, TeX Live 2026
    git push origin master:main

## Сборка

- LaTeX не установлен локально. Сборка в Docker (`texlive/texlive`), PowerShell из корня:

      .\dev\build.ps1                      # pz.tex, XeLaTeX
      .\dev\build.ps1 -Main tz.tex         # tz.tex или rsp.tex
      .\dev\build.ps1 -Engine lualatex
      .\dev\build.ps1 -Clean

- PDF и временные файлы идут в `build/`. `latexmkrc` не задаёт `$out_dir`: Overleaf и `ol.py` передают свой `-outdir`.
- Основной компилятор XeLaTeX, обязательно проверять и LuaLaTeX. Библиография BibLaTeX + Biber.
- Готово, только если все три документа собираются без ошибок и без `undefined`/`??`. Проверять код возврата и строки `file:line: ... Error` (с `-file-line-error`), а не только `! `.
- В логе должна быть строка «Шаблон ВКР ПОАС, версия N».

## Состав комплекта

ПЗ (`pz.tex`) + приложения: А — справка о заимствованиях (`images/antiplagiat.pdf`), Б — ТЗ (`tz.tex`, ГОСТ 19.201), В — РСП (`rsp.tex`, ГОСТ 19.503). Состав задаёт `\PZAppendices` в `settings.tex`. ТП, РД, РО и магистерские работы удалены в версии 1.1.

## Принципы шаблона

1. Системные файлы (`sys/`) студент не трогает.
2. `settings.tex` — единственное место с данными студента; нужны падежные формы.
3. Числа страниц, рисунков, таблиц, приложений считаются автоматически.
4. ГОСТ 2.105 и ГОСТ 7.32: поля, шрифт, интервалы и абзацный отступ по методичке (значения будут зафиксированы отдельно); «Введение» и «Заключение» без номера; в приложениях своя нумерация (Рисунок А.1).
5. Эталон внешнего вида — старый шаблон кафедры (класс `G2-105`), организации проекта — шаблон Акиньшина (остатки удалены). Не переносить: формулы про «онтологию отходов», `\graphviz`, `listings/*.ttl`.

## Правила работы с Claude

- Отвечать и писать комментарии на русском; перед крупными изменениями — план; файлы без подтверждения не удалять.
- Новые LaTeX-конструкции коротко объяснять: автор только изучает LaTeX.
- В коммиты и pull request'ы не добавлять `Co-Authored-By` и упоминания Claude.

## Известные ограничения

- **Шрифт формул.** Формулы набираются Computer Modern, а не Times (требование ФОР-02, методичка стр. 52). Проверено 2026-11-21 в Docker (`texlive/texlive`, TeX Live 2026): подключение `unicode-math` с `STIX Two Math` или `XITS Math` после основного шрифта в `sys/vkr.cls` (с отключённым `upgreek`) зависает на старте документа в XeLaTeX (сборка не заканчивается за 2,5 минуты, при `STIX Two Math` — свыше 7 минут). Причина не найдена (лимит времени 15 минут). Если вернуться к вопросу: проверить пакеты `mathtools`/`siunitx`/`amssymb`, пробовать `newtxmath` (Times-совместимые формулы, без `unicode-math`) и проверять LuaLaTeX отдельно. Кириллица в формулах (`\text{мин}`) набирается Times.
