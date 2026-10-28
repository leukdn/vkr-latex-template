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
3. **Tempora** --- свободный шрифт, по виду близкий к Times (есть в TeX Live и Overleaf);
4. Computer Modern Unicode (запасной, есть всегда).

Какой шрифт выбран, написано в `.log` строкой `Шрифт ВКР: основной = ..., моноширинный = ...`.
Значения: `files`, `system`, `tempora`, `cmu`.

Tempora и Times New Roman имеют разную ширину букв, поэтому число страниц и разбивка
по страницам с ними будут немного отличаться. Для сдачи работы используйте
Times New Roman.
