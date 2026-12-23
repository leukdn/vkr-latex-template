# Шрифты Times New Roman и Courier New

ГОСТ требует Times New Roman. Файлы этих шрифтов принадлежат Microsoft и не
распространяются вместе с шаблоном, поэтому `*.ttf` не хранятся в git
(они указаны в `.gitignore`). Скопируйте их сюда сами:

| Файл в `sys/fonts/` | Откуда взять в Windows (`C:\Windows\Fonts\`) | Что это |
|---|---|---|
| `times.ttf`   | `times.ttf`   | Times New Roman, обычный |
| `timesbd.ttf` | `timesbd.ttf` | Times New Roman, полужирный |
| `timesi.ttf`  | `timesi.ttf`  | Times New Roman, курсив |
| `timesbi.ttf` | `timesbi.ttf` | Times New Roman, полужирный курсив |
| `cour.ttf`    | `cour.ttf`    | Courier New, обычный (для листингов) |
| `courbd.ttf`  | `courbd.ttf`  | Courier New, полужирный |
| `couri.ttf`   | `couri.ttf`   | Courier New, курсив |
| `courbi.ttf`  | `courbi.ttf`  | Courier New, полужирный курсив |

Нужны все четыре файла Times New Roman; файлы Courier New по желанию (но тоже
все четыре).

## Что будет, если файлов нет

Сборка не падает, шаблон сам выбирает шрифт по порядку:

1. файлы из этой папки;
2. Times New Roman, установленный в системе (Windows, macOS);
3. **Tinos** --- свободный шрифт, метрически совместимый с Times New Roman (те же ширины
   букв, значит, те же переносы и число страниц); входит в TeX Live;
4. **Tempora** --- свободный шрифт, по виду близкий к Times, но с другой шириной букв;
5. Computer Modern Unicode (запасной, есть всегда).

Какой шрифт выбран, написано в `.log` строкой `Шрифт ВКР: основной = ..., моноширинный = ...`.
Значения: `files`, `system`, `tinos`, `tempora`, `cmu`.

С Tinos число страниц то же, что с Times New Roman; с Tempora и CMU оно немного отличается.
Для сдачи работы используйте Times New Roman (файлы из таблицы выше).

Листинги используют моноширинный шрифт 14bp: файлы Courier New, затем системный
Courier New, иначе CMU Typewriter. Обычное и курсивное начертания поддерживают
кириллицу. Моноширинное начертание не является Times New Roman; основной текст
и подписи сохраняют собственные настройки.

## Настоящий Times New Roman в Overleaf

В приватный проект загрузите четыре файла с точными именами:
sys/fonts/times.ttf, sys/fonts/timesi.ttf, sys/fonts/timesbd.ttf,
sys/fonts/timesbi.ttf. Системное имя Times New Roman используется, только
если полного файлового комплекта нет. Системное наличие TNR на сервере
нужно проверять отдельно.

Выберите XeLaTeX или LuaLaTeX. В журнале режим files подтверждает выбор
локального комплекта. Затем скачайте PDF и проверьте фактические шрифты
основного текста: TimesNewRomanPSMT и соответствующие начертания.
Режим Tinos/Tempora/CMU является запасным и не подтверждает Times New Roman.
Математические знаки в текущем варианте остаются Computer Modern.

TTF не входят в публичный Git. При замене sys/ сохраните приватный комплект
шрифтов из прежней папки и верните его в новую sys/fonts/.
Серверная сборка нового кандидата в этой проверке не выполнялась.
