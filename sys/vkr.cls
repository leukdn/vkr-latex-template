%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%% КЛАСС ВКР кафедры ПОАС (системный файл, студент не трогает)           %%%%
%%%% Использование:  \documentclass[tz]{vkr}                               %%%%
%%%% Опция --- какой документ комплекта собирается: pz, tz, rsp %%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Класс (.cls) --- это <<шаблон документа>>: он подключает пакеты, задаёт оформление
% и команды. Благодаря ему каждый документ начинается одной строкой \documentclass.
% Здесь собрано всё содержимое прежних файлов common/ (кроме данных студента и
% титульных листов: они подключаются отдельно). Разделы помечены строками <<=====>>.
% Отдельные файлы: vkr-titles.sty (титулы), vkr-names.def (названия разделов).
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{vkr}[2026/10/27 Шаблон ВКР кафедры ПОАС ВолгГТУ]

% Номер версии шаблона (sys/version.def) и строка о нём в логе сборки
\input{version.def}
\typeout{Шаблон ВКР ПОАС, версия \vkrTemplateVersion}

% В логе будут рекомендации по правильному использованию пакетов (должен идти
% раньше загрузки базового класса)
\RequirePackage[l2tabu,orthodox]{nag}

% \DeclareOption{имя}{код} объявляет опцию класса. \vkr@doc --- какой документ собираем.
% \makeatletter не нужен: в файлах классов @ в именах команд разрешён.
\newcommand{\vkr@doc}{pz}
\DeclareOption{pz}{\renewcommand{\vkr@doc}{pz}}
\DeclareOption{tz}{\renewcommand{\vkr@doc}{tz}}
\DeclareOption{rsp}{\renewcommand{\vkr@doc}{rsp}}
\DeclareOption*{\ClassWarning{vkr}{Неизвестная опция `\CurrentOption'. Допустимы: pz, tz, rsp}}
\ProcessOptions\relax

% Базовый класс memoir: А4, 14pt (ГОСТ Р 7.0.11-2011, 5.3.6)
\RequirePackage{fix-cm}
\LoadClass[a4paper,14pt,oneside,openany]{memoir}

%%%% ===== НАСТРОЙКИ (бывший common/setup.tex) ===== %%%%

% Выбор шрифта (Times New Roman и запасные) --- в разделе <<ШРИФТЫ>> ниже.
% Библиография --- в разделе <<БИБЛИОГРАФИЯ>> (BibLaTeX + Biber).

% Переключатели <<Листов>> (taskSheetPages, luinsheets) теперь в sys/dept.def.


%%%% ===== ПАКЕТЫ (бывший common/packages.tex) ===== %%%%
%%% Проверка используемого TeX-движка %%%
\newif\ifxetexorluatex   % определяем новый условный оператор (http://tex.stackexchange.com/a/47579)
\ifxetex
    \xetexorluatextrue
\else
    \ifluatex
        \xetexorluatextrue
    \else
        \xetexorluatexfalse
    \fi
\fi

\usepackage{etoolbox}[2015/08/02]   % Для продвинутой проверки разных условий

\usepackage{comment}    % Позволяет убирать блоки текста (добавляет
                        % окружение comment и команду \excludecomment)

%%% Поля и разметка страницы %%%
\usepackage{pdflscape}  % Для включения альбомных страниц
\usepackage{geometry}   % Для последующего задания полей

%%% Математические пакеты %%%
\usepackage{amsthm,amsmath,amscd}   % Математические дополнения от AMS
\usepackage{amsfonts,amssymb}       % Математические дополнения от AMS
\usepackage{mathtools}              % Добавляет окружение multlined
\usepackage{xfrac}                  % Красивые дроби
\usepackage[
    locale = DE,
    list-separator       = {;\,},
    list-final-separator = {;\,},
    list-pair-separator  = {;\,},
    list-units           = single,
    range-units          = single,
    range-phrase={\text{\ensuremath{-}}},
    % quotient-mode        = fraction, % красивые дроби могут не соответствовать ГОСТ
    fraction-function    = \sfrac,
    separate-uncertainty,
    ]{siunitx}[=v2]                 % Размерности SI
\sisetup{inter-unit-product = \ensuremath{{}\cdot{}}}

% Кириллица в нумерации subequations
% Для правильной работы требуется выполнение сразу после загрузки пакетов
\patchcmd{\subequations}{\def\theequation{\theparentequation\alph{equation}}}
{\def\theequation{\theparentequation\asbuk{equation}}}
{\typeout{subequations patched}}{\typeout{subequations not patched}}

%%%% Установки для размера шрифта 14 pt %%%%
%% Формирование переменных и констант для сравнения (один раз для всех подключаемых файлов)%%
%% должно располагаться до вызова пакета fontspec или polyglossia, потому что они сбивают его работу
\newlength{\curtextsize}
\newlength{\bigtextsize}
\setlength{\bigtextsize}{13.9pt}

%\show\f@size    % неплохо для отслеживания, но вызывает стопорение процесса,
                 % если документ компилируется без команды  -interaction=nonstopmode
\setlength{\curtextsize}{\f@size pt}

%%% Кодировки и шрифты %%%
\ifxetexorluatex
    \PassOptionsToPackage{no-math}{fontspec}    % https://tex.stackexchange.com/a/26295/104425
    \usepackage{polyglossia}[2014/05/21]        % Поддержка многоязычности
                                        % (fontspec подгружается автоматически)
\else
    \ClassError{vkr}{Нужен XeLaTeX или LuaLaTeX}{Шаблон собирается только компиляторами XeLaTeX и LuaLaTeX (build.ps1 -Engine xelatex|lualatex).}
\fi

%%% Оформление абзацев %%%
\indentafterchapter     % Красная строка после заголовков типа chapter
\usepackage{indentfirst}

%%% Цвета %%%
\usepackage[dvipsnames, table, hyperref]{xcolor} % Совместимо с tikz

%%% Таблицы %%%
\usepackage{longtable} % Длинные таблицы
\usepackage{multirow,makecell}   % Улучшенное форматирование таблиц
\usepackage{tabulary,tabularray} % Таблицы с автоматически подбирающейся
                                 % шириной столбцов
\UseTblrLibrary{booktabs}
\ExplSyntaxOn% define \IfTokenListEmpty to use \captionof with tabularray
\prg_generate_conditional_variant:Nnn \tl_if_empty:n { e } { TF }
\let \IfTokenListEmpty = \tl_if_empty:eTF
\ExplSyntaxOff

\usepackage{threeparttable}      % автоматический подгон ширины подписи таблицы

%%% Общее форматирование
\usepackage{refcount}% Номера страниц меток как числа (подсчёт листов документа)
\usepackage{icomma}  % Запятая в десятичных дробях

%%% Оптимизация расстановки переносов и длины последней строки абзаца
\IfFileExists{impnattypo.sty}{% проверка установленности пакета impnattypo
    \ifluatex
        \usepackage[hyphenation, lastparline, nosingleletter]{impnattypo}
    \else
        \usepackage[hyphenation, lastparline]{impnattypo}
    \fi
}{}


%%% Гиперссылки %%%
\ifxetexorluatex
    \let\CYRDZE\relax
\fi
\usepackage{hyperref}[2012/11/06]

%%% Изображения %%%
\usepackage{graphicx}[2014/04/25]   % Подключаем пакет работы с графикой
\usepackage{caption}                % Подписи рисунков и таблиц
\usepackage{subcaption}             % Подписи подрисунков и подтаблиц
\usepackage{pdfpages}               % Добавление внешних pdf файлов

%%% Счётчики %%%
\usepackage{aliascnt}
\usepackage[figure,table]{totalcount}   % Счётчик рисунков и таблиц
\usepackage{totcount}   % Пакет создания счётчиков на основе последнего номера
                        % подсчитываемого элемента (может требовать дважды
                        % компилировать документ)
\usepackage{totpages}   % Счётчик страниц, совместимый с hyperref (ссылается
                        % на номер последней страницы). Желательно ставить
                        % последним пакетом в преамбуле

%%% Продвинутое управление групповыми ссылками (пока только формулами) %%%
\usepackage[russian]{cleveref} % cleveref имеет сложности со считыванием
% языка из babel. Такое решение русификации вывода выбрано вместо
% определения в documentclass из опасности что-то лишнее передать во все
% остальные пакеты, включая библиографию.

% Добавление возможности использования пробелов в \labelcref
% https://tex.stackexchange.com/a/340502/104425
\usepackage{kvsetkeys}
\let\org@@cref\@cref
\renewcommand*{\@cref}[2]{%
    \edef\process@me{%
        \noexpand\org@@cref{#1}{\zap@space#2 \@empty}%
    }\process@me
}

\usepackage{placeins} % для \FloatBarrier



%%%% ===== БЫВШИЙ common/packages-doc.tex ===== %%%%
%%% Прикладные пакеты %%%
%\usepackage{calc}               % Пакет для расчётов параметров, например длины

%%% Для добавления Стр. над номерами страниц в оглавлении
%%% http://tex.stackexchange.com/a/306950
\usepackage{afterpage}

%%% Списки %%%
\usepackage{enumitem}



%%%% ===== БЫВШИЙ common/userpackages.tex ===== %%%%
% Листинги с исходным кодом программ
\usepackage{fancyvrb}
\usepackage{listings}
\lccode`\~=0\relax %Без этого хака из-за особенностей пакета listings перестают работать конструкции с \MakeLowercase и т. п. в (xe|lua)latex

% Русская традиция начертания греческих букв
\usepackage{upgreek} % прямые греческие ради русской традиции

%%% Микротипографика
%\ifnumequal{\value{draft}}{0}{% Только если у нас режим чистовика
%    \usepackage[final, babel, shrink=45]{microtype}[2016/05/14] % улучшает представление букв и слов в строках, может помочь при наличии отдельно висящих слов
%}{}



%%%% ===== БЫВШИЙ common/layout.tex ===== %%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%% Файл упрощённых настроек шаблона диссертации %%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%% Инициализирование переменных, не трогать!  %%%
\newcounter{intvl}
\newcounter{otstup}
\newcounter{contnumeq}
\newcounter{contnumfig}
\newcounter{contnumtab}
\newcounter{pgnum}
\newcounter{chapstyle}
\newcounter{headingdelim}
\newcounter{headingalign}
\newcounter{headingsize}
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%% Область упрощённого управления оформлением %%%

%% Интервал между заголовками и между заголовком и текстом %%
% Заголовки отделяют от текста сверху и снизу
% тремя интервалами (ГОСТ Р 7.0.11-2011, 5.3.5)
\setcounter{intvl}{3}               % Коэффициент кратности к размеру шрифта

%% Отступы у заголовков в тексте %%
\setcounter{otstup}{1}              % 0 --- без отступа; 1 --- абзацный отступ (методичка, п. 12: с абзацного отступа)

%% Нумерация формул, таблиц и рисунков %%
% Нумерация формул
\setcounter{contnumeq}{0}   % 0 --- пораздельно (во введении подряд,
                            %       без номера раздела);
                            % 1 --- сквозная нумерация по всей диссертации
% Нумерация рисунков
\setcounter{contnumfig}{0}  % 0 --- пораздельно (во введении подряд,
                            %       без номера раздела);
                            % 1 --- сквозная нумерация по всей диссертации
% Нумерация таблиц
\setcounter{contnumtab}{0}  % 0 --- пораздельно: <<Таблица 3.1>> (как в образце ВКР);
                            % 1 --- сквозная нумерация по всей работе

%% Оглавление %%
\setcounter{pgnum}{0}       % шапка <<Стр.>> убрана (в образце её нет); 0 --- номера страниц никак не обозначены;
                            % 1 --- Стр. над номерами страниц (дважды
                            %       компилировать после изменения настройки)
\settocdepth{subsubsection}    % до какого уровня подразделов выносить в оглавление
\setsecnumdepth{subsubsection} % до какого уровня нумеровать (1.1.1.1 --- четвёртый уровень, методичка п. 13); в содержание выносятся все именованные уровни


%% Текст и форматирование заголовков %%
\setcounter{chapstyle}{0}     % 0 --- разделы только под номером (методичка: слово
                              %       <<Глава>> или <<Раздел>> в заголовках не пишется);
                              % 1 --- разделы с названием "Глава" перед номером
\setcounter{headingdelim}{0}  % 0 --- номер отделен пропуском в 1em или \quad
                              %       (как в образце ВКР: <<1 Название>>);
                              % 1 --- номера разделов и приложений отделены
                              %       точкой с пробелом, подразделы пропуском
                              %       без точки;
                              % 2 --- номера разделов, подразделов и приложений
                              %       отделены точкой с пробелом.

%% Выравнивание заголовков в тексте %%
\setcounter{headingalign}{1}  % 0 --- по центру;
                              % 1 --- по левому краю

%% Размеры заголовков в тексте %%
\setcounter{headingsize}{0}   % 0 --- по ГОСТ, все всегда 14 пт;
                              % 1 --- пропорционально изменяющийся размер
                              %       в зависимости от базового шрифта

%% Подпись таблиц %%

% Смещение строк подписи после первой строки
\newcommand{\tabindent}{0cm}

% Тип форматирования заголовка таблицы:
% plain --- название и текст в одной строке
% split --- название и текст в разных строках
\newcommand{\tabformat}{plain}

%%% Настройки форматирования таблицы `plain`

% Выравнивание по центру подписи, состоящей из одной строки:
% true  --- выравнивать
% false --- не выравнивать
\newcommand{\tabsinglecenter}{false}

% Выравнивание подписи таблиц:
% justified   --- выравнивать как обычный текст (<<по ширине>>)
% centering   --- выравнивать по центру
% centerlast  --- выравнивать по центру только последнюю строку
% centerfirst --- выравнивать по центру только первую строку (не рекомендуется)
% raggedleft  --- выравнивать по правому краю
% raggedright --- выравнивать по левому краю
\newcommand{\tabjust}{justified}

% Разделитель записи <<Таблица #>> и названия таблицы
\newcommand{\tablabelsep}{~--\ }   % Двойной дефис печатает en dash; \cyrdash давал два тире подряд.

%%% Настройки форматирования таблицы `split`

% Положение названия таблицы:
% \centering   --- выравнивать по центру
% \raggedleft  --- выравнивать по правому краю
% \raggedright --- выравнивать по левому краю
\newcommand{\splitformatlabel}{\raggedleft}

% Положение текста подписи:
% \centering   --- выравнивать по центру
% \raggedleft  --- выравнивать по правому краю
% \raggedright --- выравнивать по левому краю
\newcommand{\splitformattext}{\raggedright}

%% Подпись рисунков %%
%Разделитель записи <<Рисунок #>> и названия рисунка
\newcommand{\figlabelsep}{~--\ }  % (ГОСТ 2.105, 4.3.1); одно короткое тире <<-->>, как в методичке
                                        % "--- здесь не работает

%%% Цвета гиперссылок %%%
% Latex color definitions: http://latexcolor.com/
\definecolor{linkcolor}{rgb}{0.9,0,0}
\definecolor{citecolor}{rgb}{0,0.6,0}
\definecolor{urlcolor}{rgb}{0,0,1}
%\definecolor{linkcolor}{rgb}{0,0,0} %black
%\definecolor{citecolor}{rgb}{0,0,0} %black
%\definecolor{urlcolor}{rgb}{0,0,0} %black


%%%% ===== БЫВШИЙ common/newnames.tex ===== %%%%
% Новые переменные, которые могут использоваться во всём проекте
% ГОСТ 7.0.11-2011
% 9.2 Оформление текста автореферата диссертации
% 9.2.1 Общая характеристика работы включает в себя следующие основные структурные
% элементы:
% актуальность темы исследования;
\newcommand{\actualityTXT}{Актуальность темы.}
% степень ее разработанности;
\newcommand{\progressTXT}{Степень разработанности темы.}
% цели и задачи;
\newcommand{\aimTXT}{Целью}
\newcommand{\tasksTXT}{задачи}
% научную новизну;
\newcommand{\noveltyTXT}{Научная новизна:}
% теоретическую и практическую значимость работы;
%\newcommand{\influenceTXT}{Теоретическая и практическая значимость}
% или чаще используют просто
\newcommand{\influenceTXT}{Практическая значимость}
% методологию и методы исследования;
\newcommand{\methodsTXT}{Методология и методы исследования.}
% положения, выносимые на защиту;
\newcommand{\defpositionsTXT}{Основные положения, выносимые на~защиту:}
% степень достоверности и апробацию результатов.
\newcommand{\reliabilityTXT}{Достоверность}
\newcommand{\probationTXT}{Апробация работы.}

\newcommand{\contributionTXT}{Личный вклад.}
\newcommand{\publicationsTXT}{Публикации.}


%%% Заголовки библиографии:

% для автореферата:
\newcommand{\bibtitleauthor}{Публикации автора по теме диссертации}

% для стиля библиографии `\insertbiblioauthorgrouped`
\newcommand{\bibtitleauthorvak}{В изданиях из списка ВАК РФ}
\newcommand{\bibtitleauthorscopus}{В изданиях, входящих в международную базу цитирования Scopus}
\newcommand{\bibtitleauthorwos}{В изданиях, входящих в международную базу цитирования Web of Science}
\newcommand{\bibtitleauthorother}{В прочих изданиях}
\newcommand{\bibtitleauthorconf}{В сборниках трудов конференций}
\newcommand{\bibtitleauthorpatent}{Зарегистрированные патенты}
\newcommand{\bibtitleauthorprogram}{Зарегистрированные программы для ЭВМ}

% для стиля библиографии `\insertbiblioauthorimportant`:
\newcommand{\bibtitleauthorimportant}{Наиболее значимые \protect\MakeLowercase\bibtitleauthor}

% для списка литературы в диссертации и списка чужих работ в автореферате:
\newcommand{\bibtitlefull}{Список использованных источников} % методичка кафедры, п. 2.1.3


%%%% ===== БЫВШИЙ common/kit.tex (состав комплекта, буквы приложений) ===== %%%%
% \makeatletter разрешает символ @ в именах команд (нужно для внутренних команд).

%%% Буквы приложений по номеру позиции (ГОСТ 2.105: без Ё, З, Й, О, Ч, Ь, Ы, Ъ) %%%
\csdef{kit@L@1}{А}   \csdef{kit@L@2}{Б}   \csdef{kit@L@3}{В}   \csdef{kit@L@4}{Г}
\csdef{kit@L@5}{Д}   \csdef{kit@L@6}{Е}   \csdef{kit@L@7}{Ж}   \csdef{kit@L@8}{И}
\csdef{kit@L@9}{К}   \csdef{kit@L@10}{Л}  \csdef{kit@L@11}{М}  \csdef{kit@L@12}{Н}
\csdef{kit@L@13}{П}  \csdef{kit@L@14}{Р}  \csdef{kit@L@15}{С}  \csdef{kit@L@16}{Т}
\csdef{kit@L@17}{У}  \csdef{kit@L@18}{Ф}  \csdef{kit@L@19}{Х}  \csdef{kit@L@20}{Ц}
\csdef{kit@L@21}{Ш}  \csdef{kit@L@22}{Щ}  \csdef{kit@L@23}{Э}  \csdef{kit@L@24}{Ю}
\csdef{kit@L@25}{Я}
% Буква по номеру: \KitLetter{2} --- Б. \csname имя\endcsname --- команда по имени.
\newcommand{\KitLetter}[1]{\csname kit@L@#1\endcsname}

\newcounter{kitpos}     % номер текущей позиции при разборе списка

%%% Приложения пояснительной записки по порядку %%%
% \PZAppendices{antiplagiat, tz, rsp, listings}
% Элементы списка:
%   antiplagiat --- справка о проверке на заимствования (файл images/antiplagiat.pdf,
%                   если его нет --- страница-заглушка);
%   tz, rsp --- документы комплекта (с титульными листами и текстом);
%   любое другое имя (например, listings) --- обычное приложение студента:
%                   файл PZ/<имя>.tex с текстом приложения.
% Буквы назначаются по порядку: А, Б, В, ...
% \kit@pzlist хранит сам список (его читает вложение приложений в ПЗ);
% \csedef --- присвоить команде значение, раскрыв его (\thekitpos становится числом);
% \forcsvlist --- команда etoolbox: вызывает обработчик для каждого элемента списка.
\newcommand{\kit@pzlist}{}
\newcommand{\kit@regpos}[1]{\stepcounter{kitpos}\csedef{kit@pos@#1}{\thekitpos}}
\newcommand{\PZAppendices}[1]{%
  \renewcommand{\kit@pzlist}{#1}%
  \setcounter{kitpos}{0}%
  \forcsvlist{\kit@regpos}{#1}%
}

%%% Буква приложения для документа #1 с учётом состава комплекта %%%
%  - документ есть в списке \PZAppendices --- буква по порядку в списке;
%  - иначе (например, документ собирается отдельно) --- А.
% \ifcsname ... \endcsname --- <<существует ли команда с таким именем>>: раскрываемая
% проверка, поэтому \DocLetter можно использовать в \typeout и в номерах рисунков.
\newcommand{\DocLetter}[1]{%
  \ifcsname kit@pos@#1\endcsname\KitLetter{\csname kit@pos@#1\endcsname}\else А\fi
}


\RequirePackage{vkr-appendices}

%%%% ===== ДАННЫЕ СТУДЕНТА И КАФЕДРЫ ===== %%%%
% settings.tex и common.tex читаются как обычный пользовательский текст: символ @
% в них не буква. Явное расширение .tex нужно, чтобы не спутать common.tex с папкой common/.
% sys/dept.def (данные кафедры) идёт ПОСЛЕ них: его \providecommand не перетирают
% значения, которые студент задал сам.
% Отмечаем и прежнее ручное подключение пользовательского файла.
\newif\ifvkr@userpackagesloaded
\AddToHook{file/userpackages.tex/after}{\global\vkr@userpackagesloadedtrue}
\makeatother
\input{settings.tex}            % ДАННЫЕ СТУДЕНТА И СВОИ ПАКЕТЫ
\input{common.tex}              % ОБЩИЕ ФРАЗЫ ДЛЯ ВСЕХ ДОКУМЕНТОВ
\makeatletter
\input{dept.def}                % ДАННЫЕ КАФЕДРЫ (sys/dept.def)

% Название направления берётся из таблицы направлений (sys/dept.def) по коду
% \directionCode из settings.tex; если кода в таблице нет, выводится красная
% пометка. \ifcsname --- <<существует ли команда с таким именем>>.
\newcommand{\directionName}{%
  \ifcsname dir@\directionCode @name\endcsname
    \csuse{dir@\directionCode @name}%
  \else
    \fixme{нет направления \directionCode\ в sys/dept.def}%
  \fi}


%%%% ===== ШРИФТЫ ===== %%%%
% Основной шрифт --- Times New Roman (ГОСТ). Если его нет, сборка НЕ падает, а
% берёт следующий по списку:
%   files   --- файлы Times New Roman в папке sys/fonts/ (times.ttf, timesbd.ttf,
%               timesi.ttf, timesbi.ttf; к ним по желанию cour*.ttf --- Courier New);
%   system  --- Times New Roman, установленный в системе (Windows, macOS);
%   tinos   --- Tinos (входит в TeX Live): свободный шрифт, метрически совместимый
%               с Times New Roman (те же ширины букв, поэтому те же переносы и
%               число страниц);
%   tempora --- Tempora (входит в TeX Live), по виду близка к Times, но ширина
%               букв другая;
%   cmu     --- Computer Modern Unicode: последний вариант, всегда есть в TeX Live.
% Какой шрифт выбран, пишется в .log строкой <<Шрифт ВКР: ...>>.
% \IfFileExists{файл}{да}{нет} проверяет, есть ли файл (путь от корня проекта).
% \IfFontExistsTF{название}{да}{нет} (пакет fontspec) проверяет, найден ли шрифт.
\ifxetexorluatex
    % Язык по-умолчанию русский с поддержкой приятных команд пакета babel
    \setmainlanguage[babelshorthands=true]{russian}
    % Дополнительный язык = английский (в американской вариации по-умолчанию)
    \setotherlanguage{english}

    \newcommand{\vkr@font}{cmu}
    \newcommand{\vkr@monofont}{cmu}
    % Проверки идут от худшего к лучшему: каждая следующая перекрывает предыдущую.
    \IfFontExistsTF{Tempora}{\renewcommand{\vkr@font}{tempora}}{}
    \IfFontExistsTF{Tinos}{\renewcommand{\vkr@font}{tinos}}{}
    \IfFontExistsTF{Times New Roman}{\renewcommand{\vkr@font}{system}}{}
    \IfFileExists{sys/fonts/times.ttf}{%
      \IfFileExists{sys/fonts/timesbd.ttf}{%
        \IfFileExists{sys/fonts/timesi.ttf}{%
          \IfFileExists{sys/fonts/timesbi.ttf}{\renewcommand{\vkr@font}{files}}{}}{}}{}}{}
    % Моноширинный шрифт (листинги): Courier New из файлов, из системы или CMU Typewriter
    \IfFontExistsTF{Courier New}{\renewcommand{\vkr@monofont}{system}}{}
    \IfFileExists{sys/fonts/cour.ttf}{%
      \IfFileExists{sys/fonts/courbd.ttf}{%
        \IfFileExists{sys/fonts/couri.ttf}{%
          \IfFileExists{sys/fonts/courbi.ttf}{\renewcommand{\vkr@monofont}{files}}{}}{}}{}}{}
    \ClassInfo{vkr}{Шрифт ВКР: основной = \vkr@font, моноширинный = \vkr@monofont}
    \typeout{Шрифт ВКР: основной = \vkr@font, моноширинный = \vkr@monofont}

    % Как подключается каждый вариант. \expandafter\newcommand\csname имя\endcsname
    % создаёт команду с именем, склеенным из частей; потом нужная вызывается по
    % значению \vkr@font / \vkr@monofont. \cyrillicfont... --- шрифты для кириллицы
    % (их использует polyglossia).
    % CMU Sans (запасной шрифт без засечек) нужен всем вариантам, кроме system.
    \newcommand{\vkr@sans@cmu}{%
      \setsansfont[BoldFont={cmunsx.otf},ItalicFont={cmunsi.otf},BoldItalicFont={cmunso.otf}]{cmunss.otf}%
      \newfontfamily\cyrillicfontsf[BoldFont={cmunsx.otf},ItalicFont={cmunsi.otf},BoldItalicFont={cmunso.otf}]{cmunss.otf}}
    % --- моноширинный ---
    \expandafter\newcommand\csname vkr@setmono@files\endcsname{%
      \setmonofont[Path=sys/fonts/,BoldFont=courbd.ttf,ItalicFont=couri.ttf,BoldItalicFont=courbi.ttf]{cour.ttf}%
      \newfontfamily\cyrillicfonttt[Path=sys/fonts/,BoldFont=courbd.ttf,ItalicFont=couri.ttf,BoldItalicFont=courbi.ttf]{cour.ttf}}
    \expandafter\newcommand\csname vkr@setmono@system\endcsname{%
      \setmonofont{Courier New}%
      \newfontfamily\cyrillicfonttt{Courier New}}
    \expandafter\newcommand\csname vkr@setmono@cmu\endcsname{%
      \setmonofont[BoldFont={cmuntb.otf},ItalicFont={cmunit.otf},BoldItalicFont={cmuntx.otf}]{cmuntt.otf}%
      \newfontfamily\cyrillicfonttt[BoldFont={cmuntb.otf},ItalicFont={cmunit.otf},BoldItalicFont={cmuntx.otf}]{cmuntt.otf}}
    % --- с засечками (основной) ---
    \expandafter\newcommand\csname vkr@setmain@files\endcsname{%
      \setmainfont[Path=sys/fonts/,BoldFont=timesbd.ttf,ItalicFont=timesi.ttf,BoldItalicFont=timesbi.ttf]{times.ttf}%
      \newfontfamily\cyrillicfont[Path=sys/fonts/,BoldFont=timesbd.ttf,ItalicFont=timesi.ttf,BoldItalicFont=timesbi.ttf]{times.ttf}%
      \vkr@sans@cmu}
    \expandafter\newcommand\csname vkr@setmain@system\endcsname{%
      \setmainfont{Times New Roman}%
      \newfontfamily\cyrillicfont{Times New Roman}%
      \setsansfont{Arial}%
      \newfontfamily\cyrillicfontsf{Arial}}
    \expandafter\newcommand\csname vkr@setmain@tinos\endcsname{%
      \setmainfont[BoldFont={Tinos-Bold.ttf},ItalicFont={Tinos-Italic.ttf},BoldItalicFont={Tinos-BoldItalic.ttf}]{Tinos-Regular.ttf}%
      \newfontfamily\cyrillicfont[BoldFont={Tinos-Bold.ttf},ItalicFont={Tinos-Italic.ttf},BoldItalicFont={Tinos-BoldItalic.ttf}]{Tinos-Regular.ttf}%
      \vkr@sans@cmu}
    \expandafter\newcommand\csname vkr@setmain@tempora\endcsname{%
      \setmainfont[BoldFont={Tempora-Bold.otf},ItalicFont={Tempora-Italic.otf},BoldItalicFont={Tempora-BoldItalic.otf}]{Tempora-Regular.otf}%
      \newfontfamily\cyrillicfont[BoldFont={Tempora-Bold.otf},ItalicFont={Tempora-Italic.otf},BoldItalicFont={Tempora-BoldItalic.otf}]{Tempora-Regular.otf}%
      \vkr@sans@cmu}
    \expandafter\newcommand\csname vkr@setmain@cmu\endcsname{%
      \setmainfont[SlantedFont={cmunsl.otf},BoldSlantedFont={cmunbl.otf},BoldFont={cmunbx.otf},ItalicFont={cmunti.otf},BoldItalicFont={cmunbi.otf}]{cmunrm.otf}%
      \newfontfamily\cyrillicfont[SlantedFont={cmunsl.otf},BoldSlantedFont={cmunbl.otf},BoldFont={cmunbx.otf},ItalicFont={cmunti.otf},BoldItalicFont={cmunbi.otf}]{cmunrm.otf}%
      \vkr@sans@cmu}

    % Порядок важен: сначала моноширинный, затем лигатуры по умолчанию (чтобы в
    % коде программ не заменялись дефисы), затем основной.
    \csname vkr@setmono@\vkr@monofont\endcsname
    \defaultfontfeatures{Ligatures=TeX}   % стандартные лигатуры TeX, замена нескольких дефисов на тире и т. п.
    \csname vkr@setmain@\vkr@font\endcsname
\fi


%%%% ===== БЫВШИЙ common/styles.tex ===== %%%%
%%% Шаблон %%%
%%% Заглушки \fixme и режим чистовика %%%
% \fixme{текст} --- красная заглушка, которую нужно заменить своим текстом.
% Режим чистовика задаётся в settings.tex: \newcommand{\finalMode}{true} (по умолчанию
% false, см. sys/dept.def). Когда он включён, \fixme не красит текст, а останавливает
% сборку ошибкой: в итоговой работе заглушек быть не должно.
% \DeclareRobustCommand --- <<устойчивая>> команда: не ломается внутри \MakeUppercase
% (http://tex.stackexchange.com/a/187930) и других местах, где текст раскрывается.
% \detokenize --- превращает текст заглушки в обычные символы, чтобы его можно было
% безопасно вставить в сообщение об ошибке. \ClassError{класс}{сообщение}{подсказка} ---
% ошибка, которую видно и в логе, и в Overleaf.
\newcommand{\vkr@fixme}[1]{%
  \ifdefstring{\finalMode}{true}{%
    \ClassError{vkr}{Осталась незаполненная заглушка: \detokenize{#1}}%
      {Режим чистовика (\string\finalMode=true в settings.tex): замените заглушку своим текстом или поставьте false.}%
    #1%
  }{%
    \textcolor{red}{#1}%
  }%
}
\DeclareRobustCommand{\fixme}[1]{\vkr@fixme{#1}}
% \howto{текст} --- краткое пояснение к учебному примеру, выделенное синим курсивом.
% Как и \fixme, в режиме чистовика останавливает сборку
% ошибкой: перед сдачей все памятки нужно удалить вместе с примерами.
% (в тексте памятки нельзя писать \verb; команды печатаются через \texttt{\textbackslash имя}).
\newcommand{\howto}[1]{%
  \ifdefstring{\finalMode}{true}{%
    \ClassError{vkr}{Осталась памятка \string\howto: \detokenize{#1}}%
      {Режим чистовика (\string\finalMode=true в settings.tex): удалите пример и памятку или поставьте false.}%
  }{}%
  \begingroup\itshape\textcolor{blue}{#1}\endgroup}
\AtBeginDocument{%
    \setlength{\parindent}{1.25cm}                  % Абзацный отступ 1,25 см (методичка, приложение А, п. 7, стр. 45)
}

%%% Таблицы %%%
\DeclareCaptionLabelSeparator{tabsep}{\tablabelsep} % нумерация таблиц
\DeclareCaptionFormat{split}{\splitformatlabel#1\par\splitformattext#3}

\captionsetup[table]{
        format=\tabformat,                % формат подписи (plain|hang)
        font=normal,                      % нормальные размер, цвет, стиль шрифта
        skip=.0pt,                        % отбивка под подписью
        parskip=.0pt,                     % отбивка между параграфами подписи
        position=above,                   % положение подписи
        justification=\tabjust,           % центровка
        indent=\tabindent,                % смещение строк после первой
        labelsep=tabsep,                  % разделитель
        singlelinecheck=\tabsinglecenter, % не выравнивать по центру, если умещается в одну строку
}

%%% Рисунки %%%
\DeclareCaptionLabelSeparator{figsep}{\figlabelsep} % нумерация рисунков

\captionsetup[figure]{
        format=plain,                     % формат подписи (plain|hang)
        font=normal,                      % нормальные размер, цвет, стиль шрифта
        skip=.0pt,                        % отбивка под подписью
        parskip=.0pt,                     % отбивка между параграфами подписи
        position=below,                   % положение подписи
        singlelinecheck=true,             % выравнивание по центру, если умещается в одну строку
        justification=centerlast,         % центровка
        labelsep=figsep,                  % разделитель
}

%%% Подписи подрисунков %%%
\DeclareCaptionSubType{figure}
\renewcommand\thesubfigure{\asbuk{subfigure}} % нумерация подрисунков
\DeclareCaptionFont{norm}{\fontsize{14bp}{\f@baselineskip}\selectfont}
\newcommand{\subfigureskip}{0.pt}

\captionsetup[subfloat]{
        labelfont=norm,                 % нормальный размер подписей подрисунков
        textfont=norm,                  % нормальный размер подписей подрисунков
        labelsep=space,                 % разделитель
        labelformat=brace,              % одна скобка справа от номера
        justification=centering,        % центровка
        singlelinecheck=true,           % выравнивание по центру, если умещается в одну строку
        skip=\subfigureskip,            % отбивка над подписью
        parskip=.0pt,                   % отбивка между параграфами подписи
        position=below,                 % положение подписи
}

%%% Настройки ссылок на рисунки, таблицы и др. %%%
% Фикс проблемы со ссылками \subcaptionref в необновлённом TeXLive 2025 и memoir
\@ifclasslater{memoir}{2025/09/22}{%
% Считаем, что версии memoir новее будут взаимодействовать с amsmath и label корректнее
}{
  \@ifclasslater{memoir}{2025/03/10}{%
  % Эта версия memoir некорректно взаимодействует с обновлённым amsmath
    \renewcommand{\memsubfig@captionpar}[2]{%
      \parbox[t]{#1}{\let\label=\memsub@label\@subcapsize\@contsubcstyle #2}}
  }{}
}
% Фикс проблемы со ссылками пакета subcaption и обновлённого amsmath
\@ifpackagelater{amsmath}{2025/01/11}{
% https://tex.stackexchange.com/a/746030
  \patchcmd\caption@subtypehook{\let\label\subcaption@label}
    {\let\label\subcaption@label\let\ltx@label\subcaption@label}{}{\fail}
}{}

% команды \cref...format отвечают за форматирование при помощи команды \cref
% команды \labelcref...format отвечают за форматирование при помощи команды \labelcref

\crefdefaultlabelformat{#2#1#3}

% Уравнение
\crefformat{equation}{(#2#1#3)} % одиночная ссылка с приставкой
\labelcrefformat{equation}{(#2#1#3)} % одиночная ссылка без приставки
\crefrangeformat{equation}{(#3#1#4) \cyrdash~(#5#2#6)} % диапазон ссылок с приставкой
\labelcrefrangeformat{equation}{(#3#1#4) \cyrdash~(#5#2#6)} % диапазон ссылок без приставки
\crefmultiformat{equation}{(#2#1#3)}{ и~(#2#1#3)}{, (#2#1#3)}{ и~(#2#1#3)} % перечисление ссылок с приставкой
\labelcrefmultiformat{equation}{(#2#1#3)}{ и~(#2#1#3)}{, (#2#1#3)}{ и~(#2#1#3)} % перечисление без приставки

% Подуравнение
\crefformat{subequation}{(#2#1#3)} % одиночная ссылка с приставкой
\labelcrefformat{subequation}{(#2#1#3)} % одиночная ссылка без приставки
\crefrangeformat{subequation}{(#3#1#4) \cyrdash~(#5#2#6)} % диапазон ссылок с приставкой
\labelcrefrangeformat{subequation}{(#3#1#4) \cyrdash~(#5#2#6)} % диапазон ссылок без приставки
\crefmultiformat{subequation}{(#2#1#3)}{ и~(#2#1#3)}{, (#2#1#3)}{ и~(#2#1#3)} % перечисление ссылок с приставкой
\labelcrefmultiformat{subequation}{(#2#1#3)}{ и~(#2#1#3)}{, (#2#1#3)}{ и~(#2#1#3)} % перечисление без приставки

% Глава
\crefformat{chapter}{#2#1#3} % одиночная ссылка с приставкой
\labelcrefformat{chapter}{#2#1#3} % одиночная ссылка без приставки
\crefrangeformat{chapter}{#3#1#4 \cyrdash~#5#2#6} % диапазон ссылок с приставкой
\labelcrefrangeformat{chapter}{#3#1#4 \cyrdash~#5#2#6} % диапазон ссылок без приставки
\crefmultiformat{chapter}{#2#1#3}{ и~#2#1#3}{, #2#1#3}{ и~#2#1#3} % перечисление ссылок с приставкой
\labelcrefmultiformat{chapter}{#2#1#3}{ и~#2#1#3}{, #2#1#3}{ и~#2#1#3} % перечисление без приставки

% Параграф
\crefformat{section}{#2#1#3} % одиночная ссылка с приставкой
\labelcrefformat{section}{#2#1#3} % одиночная ссылка без приставки
\crefrangeformat{section}{#3#1#4 \cyrdash~#5#2#6} % диапазон ссылок с приставкой
\labelcrefrangeformat{section}{#3#1#4 \cyrdash~#5#2#6} % диапазон ссылок без приставки
\crefmultiformat{section}{#2#1#3}{ и~#2#1#3}{, #2#1#3}{ и~#2#1#3} % перечисление ссылок с приставкой
\labelcrefmultiformat{section}{#2#1#3}{ и~#2#1#3}{, #2#1#3}{ и~#2#1#3} % перечисление без приставки

% Приложение
\crefformat{appendix}{#2#1#3} % одиночная ссылка с приставкой
\labelcrefformat{appendix}{#2#1#3} % одиночная ссылка без приставки
\crefrangeformat{appendix}{#3#1#4 \cyrdash~#5#2#6} % диапазон ссылок с приставкой
\labelcrefrangeformat{appendix}{#3#1#4 \cyrdash~#5#2#6} % диапазон ссылок без приставки
\crefmultiformat{appendix}{#2#1#3}{ и~#2#1#3}{, #2#1#3}{ и~#2#1#3} % перечисление ссылок с приставкой
\labelcrefmultiformat{appendix}{#2#1#3}{ и~#2#1#3}{, #2#1#3}{ и~#2#1#3} % перечисление без приставки

% Рисунок
\crefformat{figure}{#2#1#3} % одиночная ссылка с приставкой
\labelcrefformat{figure}{#2#1#3} % одиночная ссылка без приставки
\crefrangeformat{figure}{#3#1#4 \cyrdash~#5#2#6} % диапазон ссылок с приставкой
\labelcrefrangeformat{figure}{#3#1#4 \cyrdash~#5#2#6} % диапазон ссылок без приставки
\crefmultiformat{figure}{#2#1#3}{ и~#2#1#3}{, #2#1#3}{ и~#2#1#3} % перечисление ссылок с приставкой
\labelcrefmultiformat{figure}{#2#1#3}{ и~#2#1#3}{, #2#1#3}{ и~#2#1#3} % перечисление без приставки

% Таблица
\crefformat{table}{#2#1#3} % одиночная ссылка с приставкой
\labelcrefformat{table}{#2#1#3} % одиночная ссылка без приставки
\crefrangeformat{table}{#3#1#4 \cyrdash~#5#2#6} % диапазон ссылок с приставкой
\labelcrefrangeformat{table}{#3#1#4 \cyrdash~#5#2#6} % диапазон ссылок без приставки
\crefmultiformat{table}{#2#1#3}{ и~#2#1#3}{, #2#1#3}{ и~#2#1#3} % перечисление ссылок с приставкой
\labelcrefmultiformat{table}{#2#1#3}{ и~#2#1#3}{, #2#1#3}{ и~#2#1#3} % перечисление без приставки

% Листинг
\crefformat{lstlisting}{#2#1#3} % одиночная ссылка с приставкой
\labelcrefformat{lstlisting}{#2#1#3} % одиночная ссылка без приставки
\crefrangeformat{lstlisting}{#3#1#4 \cyrdash~#5#2#6} % диапазон ссылок с приставкой
\labelcrefrangeformat{lstlisting}{#3#1#4 \cyrdash~#5#2#6} % диапазон ссылок без приставки
\crefmultiformat{lstlisting}{#2#1#3}{ и~#2#1#3}{, #2#1#3}{ и~#2#1#3} % перечисление ссылок с приставкой
\labelcrefmultiformat{lstlisting}{#2#1#3}{ и~#2#1#3}{, #2#1#3}{ и~#2#1#3} % перечисление без приставки

% Листинг
\crefformat{ListingEnv}{#2#1#3} % одиночная ссылка с приставкой
\labelcrefformat{ListingEnv}{#2#1#3} % одиночная ссылка без приставки
\crefrangeformat{ListingEnv}{#3#1#4 \cyrdash~#5#2#6} % диапазон ссылок с приставкой
\labelcrefrangeformat{ListingEnv}{#3#1#4 \cyrdash~#5#2#6} % диапазон ссылок без приставки
\crefmultiformat{ListingEnv}{#2#1#3}{ и~#2#1#3}{, #2#1#3}{ и~#2#1#3} % перечисление ссылок с приставкой
\labelcrefmultiformat{ListingEnv}{#2#1#3}{ и~#2#1#3}{, #2#1#3}{ и~#2#1#3} % перечисление без приставки

%%% Настройки гиперссылок %%%
\ifluatex
    \hypersetup{
        unicode,                % Unicode encoded PDF strings
    }
\fi

\hypersetup{
    linktocpage=true,           % ссылки с номера страницы в оглавлении, списке таблиц и списке рисунков
%    linktoc=all,                % both the section and page part are links
%    pdfpagelabels=false,        % set PDF page labels (true|false)
    plainpages=false,           % Forces page anchors to be named by the Arabic form  of the page number, rather than the formatted form
    colorlinks,                 % ссылки отображаются раскрашенным текстом, а не раскрашенным прямоугольником, вокруг текста
    linkcolor={linkcolor},      % цвет ссылок типа ref, eqref и подобных
    citecolor={citecolor},      % цвет ссылок-цитат
    urlcolor={urlcolor},        % цвет гиперссылок
%    hidelinks,                  % Hide links (removing color and border)
    pdftitle={\workTitle},      % Заголовок
    pdfauthor={\studentFio},    % Автор
    pdfsubject={\directionName},% Тема
%    pdfcreator={Создатель},     % Создатель, Приложение
%    pdfproducer={Производитель},% Производитель, Производитель PDF
    pdfkeywords={\keywords},    % Ключевые слова
    pdflang={ru},
}
%%% Списки %%%
% Используем короткое тире (endash) для ненумерованных списков (ГОСТ 2.105-95, пункт 4.1.7, требует дефиса, но так лучше смотрится)
\renewcommand{\labelitemi}{\normalfont\bfseries{--}}

% Перечисление строчными буквами латинского алфавита (ГОСТ 2.105-95, 4.1.7)
%\renewcommand{\theenumi}{\alph{enumi}}
%\renewcommand{\labelenumi}{\theenumi)}

% Перечисление строчными буквами русского алфавита (ГОСТ 2.105-95, 4.1.7)
\AddEnumerateCounter{\asbuk}{\russian@alph}{щ}      % Управляем списками/перечислениями через пакет enumitem, а он 'не знает' про asbuk, потому 'учим' его
%\renewcommand{\theenumi}{\asbuk{enumi}} %первый уровень нумерации
%\renewcommand{\labelenumi}{\theenumi)} %первый уровень нумерации
\renewcommand{\labelenumi}{\theenumi)} % первый уровень: <<1)>> (методичка п. 17: <<1)>>, <<а)>>)
\renewcommand{\theenumii}{\asbuk{enumii}} %второй уровень нумерации
\renewcommand{\labelenumii}{\theenumii)} %второй уровень нумерации
\renewcommand{\theenumiii}{\arabic{enumiii}} %третий уровень нумерации
\renewcommand{\labelenumiii}{\theenumiii)} %третий уровень нумерации

\setlist{nosep,%                                    % Единый стиль для всех списков (пакет enumitem), без дополнительных интервалов.
    labelindent=\parindent,leftmargin=*%            % Каждый пункт, подпункт и перечисление записывают с абзацного отступа (ГОСТ 2.105-95, 4.1.8)
}

%%% Правильная нумерация приложений, рисунков и формул %%%
%% По ГОСТ 2.105, п. 4.3.8 Приложения обозначают заглавными буквами русского алфавита,
%% начиная с А, за исключением букв Ё, З, Й, О, Ч, Ь, Ы, Ъ.
%% Здесь также переделаны все нумерации русскими буквами.
\ifxetexorluatex
    \def\russian@Alph#1{\ifcase#1\or
       А\or Б\or В\or Г\or Д\or Е\or Ж\or
       И\or К\or Л\or М\or Н\or
       П\or Р\or С\or Т\or У\or Ф\or Х\or
       Ц\or Ш\or Щ\or Э\or Ю\or Я\else\xpg@ill@value{#1}{russian@Alph}\fi}
    \def\russian@alph#1{\ifcase#1\or
       а\or б\or в\or г\or д\or е\or ж\or
       и\or к\or л\or м\or н\or
       п\or р\or с\or т\or у\or ф\or х\or
       ц\or ш\or щ\or э\or ю\or я\else\xpg@ill@value{#1}{russian@alph}\fi}
    \def\cyr@Alph#1{\ifcase#1\or
        А\or Б\or В\or Г\or Д\or Е\or Ж\or
        И\or К\or Л\or М\or Н\or
        П\or Р\or С\or Т\or У\or Ф\or Х\or
        Ц\or Ш\or Щ\or Э\or Ю\or Я\else\xpg@ill@value{#1}{cyr@Alph}\fi}
    \def\cyr@alph#1{\ifcase#1\or
        а\or б\or в\or г\or д\or е\or ж\or
        и\or к\or л\or м\or н\or
        п\or р\or с\or т\or у\or ф\or х\or
        ц\or ш\or щ\or э\or ю\or я\else\xpg@ill@value{#1}{cyr@alph}\fi}
\fi


%%http://www.linux.org.ru/forum/general/6993203#comment-6994589 (используется totcount)
\def\formtotal#1#2#3#4#5{%
    \newcount\@c
    \@c\totvalue{#1}\relax
    \newcount\@last
    \newcount\@pnul
    \@last\@c\relax
    \divide\@last 10
    \@pnul\@last\relax
    \divide\@pnul 10
    \multiply\@pnul-10
    \advance\@pnul\@last
    \multiply\@last-10
    \advance\@last\@c
    #2%
    \ifnum\@pnul=1#5\else%
    \ifcase\@last#5\or#3\or#4\or#4\or#4\else#5\fi
    \fi
}

\newcommand{\formbytotal}[5]{\total{#1}~\formtotal{#1}{#2}{#3}{#4}{#5}}




%%%% ===== БЫВШИЙ common/styles-doc.tex ===== %%%%
%%% Переопределение именований, если иначе не сработает %%%
%\gappto\captionsrussian{
%    \renewcommand{\chaptername}{Глава}
%    \renewcommand{\appendixname}{Приложение} % (ГОСТ Р 7.0.11-2011, 5.7)
%}

%%% Изображения %%%
\graphicspath{{images/}} % Пути к изображениям

%%% Интервалы %%%
%% По ГОСТ Р 7.0.11-2011, пункту 5.3.6 требуется полуторный интервал
%% Поправка для фактических метрик Times New Roman 14bp, проверенная по Word.
%% Звёздочка сохраняет распространение выбранного режима на плавающие объекты.
\RequirePackage{vkr-spacing}
%\DoubleSpacing*     % Двойной интервал
\OnehalfSpacing*    % Полуторный интервал

%%% Макет страницы %%%
% Поля по методичке кафедры (приложение А, п. 6, стр. 45): левое 3 см, правое 1,5 см, верхнее и нижнее 2 см
\geometry{a4paper, top=2cm, bottom=2cm, left=3cm, right=1.5cm, nofoot, nomarginpar} %, heightrounded, showframe
\setlength{\topskip}{0pt}   %размер дополнительного верхнего поля
\setlength{\footskip}{12.3pt} % снимет warning, согласно https://tex.stackexchange.com/a/334346

%%% Выравнивание и переносы %%%
%% http://tex.stackexchange.com/questions/241343/what-is-the-meaning-of-fussy-sloppy-emergencystretch-tolerance-hbadness
%% http://www.latex-community.org/forum/viewtopic.php?p=70342#p70342
\tolerance 1414
\hbadness 1414
\emergencystretch 1.5em % В случае проблем регулировать в первую очередь
\hfuzz 0.3pt
\vfuzz \hfuzz
%\raggedbottom
%\sloppy                 % Избавляемся от переполнений
\clubpenalty=10000      % Запрещаем разрыв страницы после первой строки абзаца
\widowpenalty=10000     % Запрещаем разрыв страницы после последней строки абзаца
\brokenpenalty=4991     % Ограничение на разрыв страницы, если строка заканчивается переносом

%%% Блок управления параметрами для выравнивания заголовков в тексте %%%
\setlength{\parindent}{1.25cm}  % сразу, чтобы отступ заголовков (ниже) считался от 1,25 см, а не от значения по умолчанию
\newlength{\otstuplen}
\setlength{\otstuplen}{\theotstup\parindent}
\ifnumequal{\value{headingalign}}{0}{% выравнивание заголовков в тексте
    \newcommand{\hdngalign}{\centering}                % по центру
    \newcommand{\hdngaligni}{}% по центру
    \setlength{\otstuplen}{0pt}
}{%
    \newcommand{\hdngalign}{}                 % по левому краю
    \newcommand{\hdngaligni}{\hspace{\otstuplen}}      % по левому краю
} % В обоих случаях вроде бы без переноса, как и надо (ГОСТ Р 7.0.11-2011, 5.3.5)

%%% Оглавление %%%
% Рис. 12 методички: одноуровневый список, без отточий и пустых строк.
\renewcommand{\cftchapterdotsep}{\cftnodots}
\renewcommand{\cftsectiondotsep}{\cftnodots}
\renewcommand{\cftsubsectiondotsep}{\cftnodots}
\renewcommand{\cftsubsubsectiondotsep}{\cftnodots}
\cftsetindents{chapter}{0pt}{1.2em}
\cftsetindents{section}{0pt}{2em}
\cftsetindents{subsection}{0pt}{2.8em}
\cftsetindents{subsubsection}{0pt}{3.6em}
\setlength{\cftbeforechapterskip}{0pt}
\setlength{\cftbeforesectionskip}{0pt}
\setlength{\cftbeforesubsectionskip}{0pt}
\setlength{\cftbeforesubsubsectionskip}{0pt}

%% Переносить слова в заголовке не допускается (ГОСТ Р 7.0.11-2011, 5.3.5). Заголовки в оглавлении должны точно повторять заголовки в тексте (ГОСТ Р 7.0.11-2011, 5.2.3). Прямого указания на запрет переносов в оглавлении нет, но по той же логике невнесения искажений в смысл, лучше в оглавлении не переносить:
\setrmarg{2.55em plus1fil}                             %To have the (sectional) titles in the ToC, etc., typeset ragged right with no hyphenation
\renewcommand{\cftchapterpagefont}{\normalfont}        % нежирные номера страниц у глав в оглавлении
\renewcommand{\cftchapterleader}{\cftdotfill{\cftchapterdotsep}}% нежирные точки до номеров страниц у глав в оглавлении
\renewcommand{\cftchapterfont}{\normalfont}              % нежирные названия глав в оглавлении (методичка, п. 19: простой стиль)

\ifnumgreater{\value{headingdelim}}{0}{%
    \renewcommand\cftchapteraftersnum{.\space}       % добавляет точку с пробелом после номера раздела в оглавлении
}{}
\ifnumgreater{\value{headingdelim}}{1}{%
    \renewcommand\cftsectionaftersnum{.\space}       % добавляет точку с пробелом после номера подраздела в оглавлении
    \renewcommand\cftsubsectionaftersnum{.\space}    % добавляет точку с пробелом после номера подподраздела в оглавлении
    \renewcommand\cftsubsubsectionaftersnum{.\space} % добавляет точку с пробелом после номера подподподраздела в оглавлении
    \AfterEndPreamble{% без этого polyglossia сама всё переопределяет
        \setsecnumformat{\csname the#1\endcsname.\space}
    }
}{%
    \AfterEndPreamble{% без этого polyglossia сама всё переопределяет
        \setsecnumformat{\csname the#1\endcsname\quad}
    }
}

\renewcommand*{\cftappendixname}{\appendixname\space} % Слово Приложение в оглавлении

%%% Колонтитулы %%%
% Колонтитулы по образцу ВКР кафедры: вверху по центру код документа комплекта
% (\DocHeader, см. common/docs.tex), внизу по центру номер страницы
\makeevenhead{plain}{}{\DocHeader}{}
\makeoddhead{plain}{}{\DocHeader}{}
\makeevenfoot{plain}{}{\rmfamily\thepage}{}
\makeoddfoot{plain}{}{\rmfamily\thepage}{}
\pagestyle{plain}

%%% добавить Стр. над номерами страниц в оглавлении
%%% http://tex.stackexchange.com/a/306950
\newif\ifendTOC

\newcommand*{\tocheader}{
\ifnumequal{\value{pgnum}}{1}{%
    \ifendTOC\else\hbox to \linewidth%
      {\noindent{}~\hfill{Стр.}}\par%
      \ifnumless{\value{page}}{3}{}{%
        \vspace{0.5\onelineskip}
      }
      \afterpage{\tocheader}
    \fi%
}{}%
}%

%%% Оформление заголовков глав, разделов, подразделов %%%
%% Работа должна быть выполнена ... размером шрифта 12-14 пунктов (ГОСТ Р 7.0.11-2011, 5.3.8). То есть не должно быть надписей шрифтом более 14. Так и поставим.
%% Эти установки будут давать одинаковый результат независимо от выбора базовым шрифтом 12 пт или 14 пт
% <<Интервал>> (\vkrIntvl) --- высота одной строки текста (шаг строк с учётом межстрочного
% интервала). В нём измеряются отбивки у заголовков (см. ниже). Точное значение
% берётся в начале документа, когда известны шрифт и межстрочный интервал.
\newlength{\vkrIntvl}
\setlength{\vkrIntvl}{21pt}
% \hyphenpenalty и \exhyphenpenalty = 10000 запрещают переносы слов (методичка п. 12); \raggedright
% (выравнивание по левому краю) включается, если headingalign=1, чтобы без переносов
% не растягивались пробелы.
\newcommand{\basegostsectionfont}{\fontsize{14bp}{\f@baselineskip}\selectfont\hyphenpenalty=10000 \exhyphenpenalty=10000 \ifnumequal{\value{headingalign}}{1}{\raggedright}{}}  % заголовки обычным (не жирным) шрифтом, как в образце ПЗ кафедры

\makechapterstyle{thesisgost}{%
    \chapterstyle{default}
    \setlength{\beforechapskip}{0pt}
    \setlength{\midchapskip}{0pt}
    \setlength{\afterchapskip}{2\vkrIntvl}
    \renewcommand*{\chapnamefont}{\basegostsectionfont}
    \renewcommand*{\chapnumfont}{\basegostsectionfont}
    \renewcommand*{\chaptitlefont}{\basegostsectionfont}
    \renewcommand*{\chapterheadstart}{\addvspace{2\vkrIntvl}}
    \ifnumgreater{\value{headingdelim}}{0}{%
        \renewcommand*{\afterchapternum}{.\space}   % добавляет точку с пробелом после номера раздела
    }{%
        \renewcommand*{\afterchapternum}{\quad}     % добавляет \quad после номера раздела
    }
    \renewcommand*{\printchapternum}{\hdngaligni\hdngalign\chapnumfont \thechapter}
    \renewcommand*{\printchaptername}{}
    \renewcommand*{\printchapternonum}{\hdngaligni\hdngalign}
}

\makechapterstyle{thesisgostchapname}{%
    \chapterstyle{thesisgost}
    \renewcommand*{\printchapternum}{\chapnumfont \thechapter}
    \renewcommand*{\printchaptername}{\hdngaligni\hdngalign\chapnamefont \@chapapp} %
}

\chapterstyle{thesisgost}

\setsecheadstyle{\basegostsectionfont\hdngalign}
\setsecindent{\otstuplen}

\setsubsecheadstyle{\basegostsectionfont\hdngalign}
\setsubsecindent{\otstuplen}

\setsubsubsecheadstyle{\basegostsectionfont\hdngalign}
\setsubsubsecindent{\otstuplen}

\sethangfrom{\noindent #1} %все заголовки подразделов центрируются с учетом номера, как block

\ifnumequal{\value{chapstyle}}{1}{%
    \chapterstyle{thesisgostchapname}
    \renewcommand*{\cftchaptername}{\chaptername\space} % будет вписано слово Глава перед каждым номером раздела в оглавлении
}{}%

%%% Интервалы между заголовками
% Интервалы у заголовков по методичке (стр. 46, п. 12) и образцу ПЗ кафедры:
% два интервала до заголовка и два после него (до текста), а между заголовком
% раздела и сразу идущим за ним подзаголовком --- один интервал.
% <<Интервал>> --- шаг обычного текста при принятом штатном OnehalfSpacing*.
% Отбивку ДО подзаголовка делает \vkrHeadGap (ниже), а <<до>>-интервалы memoir обнулены:
%  - после текста \vkrHeadGap добавляет 2 интервала;
%  - сразу после другого заголовка (раздела) он вычитает один интервал из <<после>>-интервала
%    раздела, и между ними остаётся один интервал.
% Признак <<только что был заголовок>> --- флаг \ifvkr@ah: его включает \@afterheading
% (команда LaTeX после любого заголовка), выключает начало любого абзаца (хук para/begin).
% \lastskip для этого не годится: заголовок к этому моменту уже ушёл на страницу.
\setbeforesecskip{0pt}
\setbeforesubsecskip{0pt}
\setbeforesubsubsecskip{0pt}
% \baselineskip после \normalsize --- шаг строк основного текста (межстрочный интервал уже учтён).
\AtBeginDocument{%
  \normalsize\setlength{\vkrIntvl}{\baselineskip}%
  \setaftersecskip{2\vkrIntvl}%
  \setaftersubsecskip{2\vkrIntvl}%
  \setaftersubsubsecskip{2\vkrIntvl}%
  \setlength{\afterchapskip}{2\vkrIntvl}%
  % Один интервал вокруг рисунков, таблиц и формул (методичка пп. 14--16): отбивка
  % плавающих объектов от текста и формул от текста. Значения по умолчанию (14--20 pt)
  % были меньше интервала (около 25 pt).
  \setlength{\intextsep}{\vkrIntvl}\setlength{\floatsep}{\vkrIntvl}\setlength{\textfloatsep}{\vkrIntvl}%
  \setlength{\abovedisplayskip}{\vkrIntvl}\setlength{\belowdisplayskip}{\vkrIntvl}%
  \setlength{\abovedisplayshortskip}{\vkrIntvl}\setlength{\belowdisplayshortskip}{\vkrIntvl}%
}
\newif\ifvkr@ah
\newif\ifvkr@leadparagraph
\pretocmd{\@afterheading}{\global\vkr@ahtrue}{}{\PackageWarning{vkr}{не удалось подправить \string\@afterheading}}
\AddToHook{para/begin}{%
  % Помним, был ли этот абзац первым после заголовка. Признак нужен и после
  % конца короткой вводной строки, когда следом начинается список.
  \ifvkr@ah\global\vkr@leadparagraphtrue\else\global\vkr@leadparagraphfalse\fi
  \global\vkr@ahfalse}
% В ТЗ не отрываем список от первого абзаца после заголовка. Меняем только
% штраф разрыва перед списком, локально внутри окружения; интервалы и размеры
% не меняются. Сам список может переноситься после начала первого пункта.
% В сочетании со штатным \@afterheading это удерживает цепочку заголовков,
% вводную строку и начало списка вместе, без фиксированного запаса высоты.
\newcommand{\vkr@keepleadlist}{%
  \ifdefstring{\vkr@doc}{tz}{%
    \ifvkr@ah\@beginparpenalty\@M
    \else\ifvkr@leadparagraph\@beginparpenalty\@M\fi\fi
  }{}%
}
\AtBeginEnvironment{itemize}{\vkr@keepleadlist}
\AtBeginEnvironment{enumerate}{\vkr@keepleadlist}
\AtBeginEnvironment{description}{\vkr@keepleadlist}
%%% Чистовик: всё чёрное (\finalMode = true) %%%
% В итоговой работе цвет не допускается (методичка, приложение А, п. 8). Цвета ссылок
% и листингов переопределяются на чёрный в начале документа, когда настройки уже
% прочитаны. \definecolor --- задать цвет по имени; прежние имена (linkcolor и др.)
% остаются, меняется только их значение.
\AtBeginDocument{%
  \ifdefstring{\finalMode}{true}{%
    \definecolor{linkcolor}{rgb}{0,0,0}%
    \definecolor{citecolor}{rgb}{0,0,0}%
    \definecolor{urlcolor}{rgb}{0,0,0}%
    \definecolor{ForestGreen}{rgb}{0,0,0}%
    \definecolor{Mahogany}{rgb}{0,0,0}%
    \definecolor{Gray}{rgb}{0,0,0}%
    \typeout{Режим чистовика включён: цвет отключён, заглушки \string\fixme дают ошибку}%
  }{}%
}
\newcommand{\vkrHeadGap}{\ifvkr@ah\vskip-1\vkrIntvl\else\vskip2\vkrIntvl\fi}
\pretocmd{\section}{\vkrHeadGap}{}{\PackageWarning{vkr}{не удалось подправить \string\section}}
\pretocmd{\subsection}{\vkrHeadGap}{}{\PackageWarning{vkr}{не удалось подправить \string\subsection}}
\pretocmd{\subsubsection}{\vkrHeadGap}{}{\PackageWarning{vkr}{не удалось подправить \string\subsubsection}}
% В ТЗ обычные разделы могут продолжаться на той же странице (уточнение
% нормоконтролёра). Звёздочные главы, в том числе аннотация и содержание,
% сохраняют прежние разрывы. Не группируем вызов: memoir должен сохранить
% \@afterheading, запрещающий отрыв заголовка от первых строк абзаца.
% Два необязательных аргумента \chapter memoir также сохраняются.
\NewDocumentCommand{\vkr@tzchapter}{s o o m}{%
  \IfBooleanTF{#1}{%
    \IfNoValueTF{#2}{\vkr@pagechapter*{#4}}{\vkr@pagechapter*[#2]{#4}}%
  }{%
    \let\vkr@savedclearforchapter\clearforchapter
    \renewcommand{\clearforchapter}{\par\addpenalty{-300}}%
    % Якорь создаётся в строке заголовка, а не до возможного переноса страницы.
    % \phantomsection не меняет номер раздела, но обновляет цель \label и содержания.
    \let\vkr@savedprintchaptertitle\printchaptertitle
    \renewcommand{\printchaptertitle}[1]{%
      \leavevmode\phantomsection\vkr@savedprintchaptertitle{##1}}%
    \IfNoValueTF{#2}{\vkr@pagechapter{#4}}{%
      \IfNoValueTF{#3}{\vkr@pagechapter[#2]{#4}}{\vkr@pagechapter[#2][#3]{#4}}}%
    \let\clearforchapter\vkr@savedclearforchapter
    \let\printchaptertitle\vkr@savedprintchaptertitle
  }%
}
\AtBeginDocument{%
  \ifdefstring{\vkr@doc}{tz}{%
    \NewCommandCopy{\vkr@pagechapter}{\chapter}%
    \let\chapter\vkr@tzchapter
    % Печатное оформление ссылок не скрывает содержательные \fixme.
    \hypersetup{hidelinks}%
  }{\ifdefstring{\chapterNewPage}{true}{}{\renewcommand{\clearforchapter}{}}}%
}

%%% Вертикальные интервалы глав (\chapter) в оглавлении как и у заголовков
% раскомментировать следующие 2
% \setlength{\cftbeforechapterskip}{0pt plus 0pt}   % ИЛИ эти 2 строки из учебника
% \renewcommand*{\insertchapterspace}{}
% или эту
% \renewcommand*{\cftbeforechapterskip}{0em}


%%% Блок дополнительного управления размерами заголовков
\ifnumequal{\value{headingsize}}{1}{% Пропорциональные заголовки и базовый шрифт 14 пт
    \renewcommand{\basegostsectionfont}{\large\bfseries}
    \renewcommand*{\chapnamefont}{\Large\bfseries}
    \renewcommand*{\chapnumfont}{\Large\bfseries}
    \renewcommand*{\chaptitlefont}{\Large\bfseries}
}{}

%%% Счётчики %%%

%% Упрощённые настройки шаблона диссертации: нумерация формул, таблиц, рисунков
\ifnumequal{\value{contnumeq}}{1}{%
    \counterwithout{equation}{chapter} % Убираем связанность номера формулы с номером главы/раздела
}{}
\ifnumequal{\value{contnumfig}}{1}{%
    \counterwithout{figure}{chapter}   % Убираем связанность номера рисунка с номером главы/раздела
}{}
\ifnumequal{\value{contnumtab}}{1}{%
    \counterwithout{table}{chapter}    % Убираем связанность номера таблицы с номером главы/раздела
}{}

\AfterEndPreamble{
%% регистрируем счётчики в системе totcounter
    \regtotcounter{totalcount@figure}
    \regtotcounter{totalcount@table}       % Если иным способом поставить в преамбуле то ошибка в числе таблиц
    \regtotcounter{TotPages}               % Если иным способом поставить в преамбуле то ошибка в числе страниц
    \newtotcounter{totalappendix}
    \newtotcounter{totalchapter}
}


%%%% ===== БЫВШИЙ common/userstyles.tex ===== %%%%
% для вертикального центрирования ячеек в tabulary
\def\zz{\ifx\[$\else\aftergroup\zzz\fi}
%$ \] % <-- чиним подсветку синтаксиса в некоторых редакторах
\def\zzz{\setbox0\lastbox
\dimen0\dimexpr\extrarowheight + \ht0-\dp0\relax
\setbox0\hbox{\raise-.5\dimen0\box0}%
\ht0=\dimexpr\ht0+\extrarowheight\relax
\dp0=\dimexpr\dp0+\extrarowheight\relax
\box0
}

% В Unicode-движках кириллица передаётся listings по кодам Unicode, без перекодировки.
% Программные знаки печатаются без типографских замен и увеличения звёздочки.
% Записи ^^^^hhhh -- символы лексера listings, а не команды оформления текста.
\ifxetexorluatex
% Только отображение знаков: лексер по-прежнему распознаёт /* ... */ и --.
\lst@AddToHook{Init}{%
    \def\textasteriskcentered{\char42\relax}%
    \def\textminus{\char45\relax}%
}
\lstset{extendedchars=true,keepspaces=true,literate=
    {^^^^00ab}{{\char"00AB}}1
    {^^^^00bb}{{\char"00BB}}1
    {^^^^2013}{{\char"2013}}1
    {^^^^2014}{{\char"2014}}1
    {А}{{\char"0410}}1
    {Б}{{\char"0411}}1
    {В}{{\char"0412}}1
    {Г}{{\char"0413}}1
    {Д}{{\char"0414}}1
    {Е}{{\char"0415}}1
    {Ж}{{\char"0416}}1
    {З}{{\char"0417}}1
    {И}{{\char"0418}}1
    {Й}{{\char"0419}}1
    {К}{{\char"041A}}1
    {Л}{{\char"041B}}1
    {М}{{\char"041C}}1
    {Н}{{\char"041D}}1
    {О}{{\char"041E}}1
    {П}{{\char"041F}}1
    {Р}{{\char"0420}}1
    {С}{{\char"0421}}1
    {Т}{{\char"0422}}1
    {У}{{\char"0423}}1
    {Ф}{{\char"0424}}1
    {Х}{{\char"0425}}1
    {Ц}{{\char"0426}}1
    {Ч}{{\char"0427}}1
    {Ш}{{\char"0428}}1
    {Щ}{{\char"0429}}1
    {Ъ}{{\char"042A}}1
    {Ы}{{\char"042B}}1
    {Ь}{{\char"042C}}1
    {Э}{{\char"042D}}1
    {Ю}{{\char"042E}}1
    {Я}{{\char"042F}}1
    {а}{{\char"0430}}1
    {б}{{\char"0431}}1
    {в}{{\char"0432}}1
    {г}{{\char"0433}}1
    {д}{{\char"0434}}1
    {е}{{\char"0435}}1
    {ж}{{\char"0436}}1
    {з}{{\char"0437}}1
    {и}{{\char"0438}}1
    {й}{{\char"0439}}1
    {к}{{\char"043A}}1
    {л}{{\char"043B}}1
    {м}{{\char"043C}}1
    {н}{{\char"043D}}1
    {о}{{\char"043E}}1
    {п}{{\char"043F}}1
    {р}{{\char"0440}}1
    {с}{{\char"0441}}1
    {т}{{\char"0442}}1
    {у}{{\char"0443}}1
    {ф}{{\char"0444}}1
    {х}{{\char"0445}}1
    {ц}{{\char"0446}}1
    {ч}{{\char"0447}}1
    {ш}{{\char"0448}}1
    {щ}{{\char"0449}}1
    {ъ}{{\char"044A}}1
    {ы}{{\char"044B}}1
    {ь}{{\char"044C}}1
    {э}{{\char"044D}}1
    {ю}{{\char"044E}}1
    {я}{{\char"044F}}1
    {Ё}{{\char"0401}}1
    {ё}{{\char"0451}}1
}
\else
% Кириллица для pdflatex: https://tex.stackexchange.com/a/103712
\lstset{extendedchars=true,keepspaces=true,literate={Ö}{{\"O}}1
    {Ä}{{\"A}}1
    {Ü}{{\"U}}1
    {ß}{{\ss}}1
    {ü}{{\"u}}1
    {ä}{{\"a}}1
    {ö}{{\"o}}1
    {~}{{\textasciitilde}}1
    {а}{{\selectfont\char224}}1
    {б}{{\selectfont\char225}}1
    {в}{{\selectfont\char226}}1
    {г}{{\selectfont\char227}}1
    {д}{{\selectfont\char228}}1
    {е}{{\selectfont\char229}}1
    {ё}{{\"e}}1
    {ж}{{\selectfont\char230}}1
    {з}{{\selectfont\char231}}1
    {и}{{\selectfont\char232}}1
    {й}{{\selectfont\char233}}1
    {к}{{\selectfont\char234}}1
    {л}{{\selectfont\char235}}1
    {м}{{\selectfont\char236}}1
    {н}{{\selectfont\char237}}1
    {о}{{\selectfont\char238}}1
    {п}{{\selectfont\char239}}1
    {р}{{\selectfont\char240}}1
    {с}{{\selectfont\char241}}1
    {т}{{\selectfont\char242}}1
    {у}{{\selectfont\char243}}1
    {ф}{{\selectfont\char244}}1
    {х}{{\selectfont\char245}}1
    {ц}{{\selectfont\char246}}1
    {ч}{{\selectfont\char247}}1
    {ш}{{\selectfont\char248}}1
    {щ}{{\selectfont\char249}}1
    {ъ}{{\selectfont\char250}}1
    {ы}{{\selectfont\char251}}1
    {ь}{{\selectfont\char252}}1
    {э}{{\selectfont\char253}}1
    {ю}{{\selectfont\char254}}1
    {я}{{\selectfont\char255}}1
    {А}{{\selectfont\char192}}1
    {Б}{{\selectfont\char193}}1
    {В}{{\selectfont\char194}}1
    {Г}{{\selectfont\char195}}1
    {Д}{{\selectfont\char196}}1
    {Е}{{\selectfont\char197}}1
    {Ё}{{\"E}}1
    {Ж}{{\selectfont\char198}}1
    {З}{{\selectfont\char199}}1
    {И}{{\selectfont\char200}}1
    {Й}{{\selectfont\char201}}1
    {К}{{\selectfont\char202}}1
    {Л}{{\selectfont\char203}}1
    {М}{{\selectfont\char204}}1
    {Н}{{\selectfont\char205}}1
    {О}{{\selectfont\char206}}1
    {П}{{\selectfont\char207}}1
    {Р}{{\selectfont\char208}}1
    {С}{{\selectfont\char209}}1
    {Т}{{\selectfont\char210}}1
    {У}{{\selectfont\char211}}1
    {Ф}{{\selectfont\char212}}1
    {Х}{{\selectfont\char213}}1
    {Ц}{{\selectfont\char214}}1
    {Ч}{{\selectfont\char215}}1
    {Ш}{{\selectfont\char216}}1
    {Щ}{{\selectfont\char217}}1
    {Ъ}{{\selectfont\char218}}1
    {Ы}{{\selectfont\char219}}1
    {Ь}{{\selectfont\char220}}1
    {Э}{{\selectfont\char221}}1
    {Ю}{{\selectfont\char222}}1
    {Я}{{\selectfont\char223}}1
    {і}{{\selectfont\char105}}1
    {ї}{{\selectfont\char168}}1
    {є}{{\selectfont\char185}}1
    {ґ}{{\selectfont\char160}}1
    {І}{{\selectfont\char73}}1
    {Ї}{{\selectfont\char136}}1
    {Є}{{\selectfont\char153}}1
    {Ґ}{{\selectfont\char128}}1
}
\fi

% Ширина текста минус ширина надписи 999
\newlength{\twless}
\newlength{\lmarg}
\setlength{\lmarg}{\widthof{\fontsize{14bp}{\f@baselineskip}\selectfont\ttfamily999}} % место для трёх моноширинных цифр
\setlength{\twless}{\textwidth-\lmarg}

\lstset{ %
%    language=R,                     %  Язык указать здесь, если во всех листингах преимущественно один язык, в результате часть настроек может пойти только для этого языка
    numbers=left,                   % where to put the line-numbers
    numberstyle=\fontsize{14bp}{\f@baselineskip}\selectfont\ttfamily\color{Gray},  % the style that is used for the line-numbers
    firstnumber=1,                  % в этой и следующей строках задаётся поведение нумерации 5, 10, 15...
    stepnumber=5,                   % the step between two line-numbers. If it's 1, each line will be numbered
    numbersep=5pt,                  % how far the line-numbers are from the code
    backgroundcolor=\color{white},  % choose the background color. You must add \usepackage{color}
    showspaces=false,               % show spaces adding particular underscores
    showstringspaces=false,         % underline spaces within strings
    showtabs=false,                 % show tabs within strings adding particular underscores
    frame=leftline,                 % adds a frame of different types around the code
    rulecolor=\color{black},        % if not set, the frame-color may be changed on line-breaks within not-black text (e.g. commens (green here))
    tabsize=2,                      % sets default tabsize to 2 spaces
    captionpos=t,                   % sets the caption-position to top
    breaklines=true,                % sets automatic line breaking
    breakatwhitespace=false,        % sets if automatic breaks should only happen at whitespace
%    title=\lstname,                 % show the filename of files included with \lstinputlisting;
    % also try caption instead of title
    basicstyle=\fontsize{14bp}{\f@baselineskip}\selectfont\ttfamily,% моноширинный шрифт с кириллицей, выбранный в разделе шрифтов
%    keywordstyle=\color{blue},      % keyword style
    commentstyle=\color{ForestGreen}\emph,% comment style
    stringstyle=\color{Mahogany},   % string literal style
    escapeinside={\%*}{*)},         % if you want to add a comment within your code
    morekeywords={*,...},           % if you want to add more keywords to the set
    inputencoding=utf8,             % кодировка кода
    xleftmargin={\lmarg},           % Чтобы весь код и полоска с номерами строк была смещена влево, так чтобы цифры не вылезали за пределы текста слева
}

%http://tex.stackexchange.com/questions/26872/smaller-frame-with-listings
% Окружение, чтобы листинг был компактнее обведен рамкой, если она задается, а не на всю ширину текста
\newenvironment{SmallListing}[1][]
{\lstset{#1}\VerbatimEnvironment\begin{VerbatimOut}{VerbEnv.tmp}}
{\end{VerbatimOut}\settowidth\@tempdima{%
        \lstinputlisting{VerbEnv.tmp}}
    \minipage{\@tempdima}\lstinputlisting{VerbEnv.tmp}\endminipage}

\DefineVerbatimEnvironment% с шрифтом 12 пт
{Verb}{Verbatim}
{fontsize=\fontsize{12pt}{14pt}\selectfont}

\newfloat[chapter]{ListingEnv}{lol}{Листинг}

\renewcommand{\lstlistingname}{Листинг}
% Название листинга: <<Листинг 4.1 -- Название>> (тире, как у рисунков и таблиц, а не
% двоеточие), слева. Перед листингом резервируется место, чтобы название не оторвалось
% от кода на предыдущую страницу (\needspace --- команда memoir: <<если до конца страницы
% меньше указанного места, начать новую страницу>>).
\captionsetup[lstlisting]{labelsep=figsep,justification=justified,singlelinecheck=false}
\BeforeBeginEnvironment{lstlisting}{\needspace{8\baselineskip}}

%Общие счётчики окружений листингов
%http://tex.stackexchange.com/questions/145546/how-to-make-figure-and-listing-share-their-counter
% Если смешивать плавающие и не плавающие окружения, то могут быть проблемы с нумерацией
\AfterEndPreamble{% https://tex.stackexchange.com/a/252682
    \let\c@ListingEnv\relax % drop existing counter "ListingEnv"
    \newaliascnt{ListingEnv}{lstlisting} % команда требует пакет aliascnt
    \let\ftype@lstlisting\ftype@ListingEnv % give the floats the same precedence
}

% значок С++ -- используйте команду \cpp
\newcommand{\cpp}{%
    C\nolinebreak\hspace{-.05em}%
    \raisebox{.2ex}{+}\nolinebreak\hspace{-.10em}%
    \raisebox{.2ex}{+}%
}

%%% Ради примера во второй главе
\let\originalepsilon\epsilon
\let\originalphi\phi
\let\originalkappa\kappa
\let\originalle\le
\let\originalleq\leq
\let\originalge\ge
\let\originalgeq\geq
\let\originalemptyset\emptyset
\let\originaltan\tan
\let\originalcot\cot
\let\originalcsc\csc

%%% Русская традиция начертания математических знаков
\renewcommand{\le}{\ensuremath{\leqslant}}
\renewcommand{\leq}{\ensuremath{\leqslant}}
\renewcommand{\ge}{\ensuremath{\geqslant}}
\renewcommand{\geq}{\ensuremath{\geqslant}}
\renewcommand{\emptyset}{\varnothing}

%%% Русская традиция начертания математических функций (на случай копирования из зарубежных источников)
\renewcommand{\tan}{\operatorname{tg}}
\renewcommand{\cot}{\operatorname{ctg}}
\renewcommand{\csc}{\operatorname{cosec}}

%%% Русская традиция начертания греческих букв (греческие буквы вертикальные, через пакет upgreek)
\renewcommand{\epsilon}{\ensuremath{\upvarepsilon}}   %  русская традиция записи
\renewcommand{\phi}{\ensuremath{\upvarphi}}
%\renewcommand{\kappa}{\ensuremath{\varkappa}}
\renewcommand{\alpha}{\upalpha}
\renewcommand{\beta}{\upbeta}
\renewcommand{\gamma}{\upgamma}
\renewcommand{\delta}{\updelta}
\renewcommand{\varepsilon}{\upvarepsilon}
\renewcommand{\zeta}{\upzeta}
\renewcommand{\eta}{\upeta}
\renewcommand{\theta}{\uptheta}
\renewcommand{\vartheta}{\upvartheta}
\renewcommand{\iota}{\upiota}
\renewcommand{\kappa}{\upkappa}
\renewcommand{\lambda}{\uplambda}
\renewcommand{\mu}{\upmu}
\renewcommand{\nu}{\upnu}
\renewcommand{\xi}{\upxi}
\renewcommand{\pi}{\uppi}
\renewcommand{\varpi}{\upvarpi}
\renewcommand{\rho}{\uprho}
%\renewcommand{\varrho}{\upvarrho}
\renewcommand{\sigma}{\upsigma}
%\renewcommand{\varsigma}{\upvarsigma}
\renewcommand{\tau}{\uptau}
\renewcommand{\upsilon}{\upupsilon}
\renewcommand{\varphi}{\upvarphi}
\renewcommand{\chi}{\upchi}
\renewcommand{\psi}{\uppsi}
\renewcommand{\omega}{\upomega}


%%%% ===== ПАПКИ С ТЕКСТОМ ДОКУМЕНТОВ ===== %%%%
% Справочник документов (названия, коды) и виды работ теперь в sys/dept.def.

% Папки с текстом документов (рядом с главными файлами)
\csdef{doc@pz@dir}{PZ}
\csdef{doc@tz@dir}{TZ}
\csdef{doc@rsp@dir}{RSP}

%%%% ===== БЫВШИЙ common/docs.tex ===== %%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%% МАКРОСЫ КОМПЛЕКТА ДОКУМЕНТОВ (системный файл, студент не трогает)     %%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%% Доступ к справочнику документов (см. sys/dept.def) %%%
% \DocInfo{tz}{name} --- <<Техническое задание>>; поля: abbr, name, caps,
% suffix, sa, inpz, inrd, lu, dir.
% \csuse{имя} --- команда etoolbox: подставляет макрос с именем <<имя>>
\newcommand{\DocInfo}[2]{\csuse{doc@#1@#2}}

% Код документа: общий код работы + суффикс документа (ВКРБ--09.03.04--10.19-04--19-91)
\newcommand{\DocCode}[1]{\workCode\textendash{}\DocInfo{#1}{suffix}}

%%% Вид работы, направление и код работы, собираемые из полей settings.tex %%%
% Код вида (ВКРБ / МД) и падежные формы берутся из таблицы видов (sys/dept.def);
% их можно заменить своими: \workTypeDatOverride и \workTypeAccOverride в settings.tex.
% \ifdefined проверяет, определена ли команда.
% Название направления (\directionName) определено сразу после загрузки данных,
% выше: его раскрывает hypersetup при загрузке.
\newcommand{\workKindCode}{\csuse{wk@\workKind @code}}
\newcommand{\workTypeDat}{\ifdefined\workTypeDatOverride\workTypeDatOverride\else\csuse{wk@\workKind @dat}\fi}
\newcommand{\workTypeAcc}{\ifdefined\workTypeAccOverride\workTypeAccOverride\else\csuse{wk@\workKind @acc}\fi}
% Код работы: ВКРБ--09.03.04--10.19--05--26 (вид--направление--кафедра--номер студента--год)
% Незаполненные номер и год обозначения оставляют место без демонстрационных цифр.
% Старый \fixme в этих двух полях также означает отсутствие значения; остальные
% заглушки не меняются. Заполненное значение (в том числе команда сервера) печатается.
\newcommand{\vkr@CodeField}[1]{%
  \begingroup\let\fixme\@gobble
  \protected@edef\vkr@codevalue{#1}%
  \expandafter\ifblank\expandafter{\vkr@codevalue}%
    {\makebox[1cm]{}}{#1}%
  \endgroup
}
\newcommand{\workCode}{\workKindCode\textendash{}\directionCode\textendash{}\departmentCode\textendash{}\vkr@CodeField{\studentNumber}\textendash{}\vkr@CodeField{\workYear}}

% Приказ одной строкой: № 346-ст от 11 марта 2020 года
\newcommand{\workOrder}{%
  \ifdefstring{\vkr@doc}{tz}{%
    №~\TitleDateField{1.6cm}{\orderNumber}\ от
    <<\TitleDateField{1cm}{\orderDay}>>\ \TitleDateField{2.5cm}{\orderMonth}\ \orderYear~года%
  }{№~\orderNumber\ от \orderDay~\orderMonth~\orderYear~года}%
}

%%% Какой документ собирается %%%
% \DocRoot --- главный документ сборки: pz, tz, rsp (для full.tex --- pz).
% \CurrentDoc --- документ, текст которого обрабатывается сейчас (совпадает с
% \DocRoot: документы больше не вкладываются друг в друга).
\newcommand{\DocRoot}{pz}
\newcommand{\CurrentDoc}{pz}
\newcommand{\DocSetRoot}[1]{%
  \csdef{doc@isroot@#1}{}% отметка <<этот документ --- главный>> (для \DocLetter)
  \renewcommand{\DocRoot}{#1}%
  \renewcommand{\CurrentDoc}{#1}%
}

%%% Буква приложения документа --- \DocLetter, см. common/kit.tex %%%

%%% Начало документа: переименования и справка в лог сборки %%%
% Вызывается сразу после \begin{document}.
\newcommand{\DocInit}{%
  % Переименования типовых разделов
  % https://tex.stackexchange.com/a/156050
  \gappto\captionsrussian{\input{vkr-names.def}} % for polyglossia and babel
  \input{vkr-names.def}
  \typeout{Document: \DocInfo{\DocRoot}{abbr} (\DocInfo{\DocRoot}{name}); appendix letters: tz=\DocLetter{tz} rsp=\DocLetter{rsp}}%
}

%%% Верхний колонтитул: код документа, которому принадлежит страница %%%
% Номер страницы стоит внизу по центру. Используется в стиле plain (common/styles-doc.tex).
% Документы не вкладываются друг в друга, поэтому на всех страницах документа
% стоит код этого документа (определяется опцией класса: \documentclass[tz]{vkr}).
\newcommand{\DocHeader}{\mdseries\rmfamily\DocCode{\DocRoot}}

%%% Число листов документа #1: от метки первой страницы до метки последней %%%
% Метки ставят \DocTitle (начало) и \DocFinish (конец). Значение появляется
% после второго прогона latexmk, до этого выводится 0.
% Лист утверждения (ТЗ, ТП) входит в число листов при счётчике luinsheets = 1 (как в
% образце), при 0 --- вычитается. Двусторонний лист задания ПЗ считается по
% счётчику taskSheetPages (common/titles.tex). Оба переключателя --- в sys/dept.def.
% \ifnumequal{\value{счётчик}}{число} --- сравнение значения счётчика (etoolbox).
% \getpagerefnumber (пакет refcount) --- номер страницы метки как число.
% \KitLUSub{id} даёт 1, если лист утверждения надо вычесть, иначе 0. Условия здесь
% <<классические>> (\ifnum, \ifx), потому что \number\numexpr раскрывает всё внутри себя,
% а условия etoolbox с фигурными скобками для этого не годятся.
\def\kit@yes{yes}
\newcommand{\KitLUSub}[1]{%
  \ifnum\value{luinsheets}=0 \expandafter\ifx\csname doc@#1@lu\endcsname\kit@yes 1\else0\fi\else0\fi}
\newcommand{\DocSheets}[1]{%
  \ifcsname r@doc:#1:last\endcsname
    \number\numexpr\getpagerefnumber{doc:#1:last}-\getpagerefnumber{doc:#1:first}+1-\KitLUSub{#1}\relax
  \else
    0%
  \fi
}
% \DocFinish пишет метку конца прямо в .aux, а не через \label: \label, поставленная
% на пустой последней странице (после \include или \clearpage), терялась, и в
% <<Листов>> получался 0. После \clearpage счётчик page указывает на следующую
% страницу, поэтому последняя страница документа --- page-1. Так же метка работает,
% когда документ вложен в другой (приложение в ПЗ), где за ним идёт ещё текст.
\newcommand{\KitWriteCount}[2]{%
  \immediate\write\@auxout{\string\csgdef{doc@#1@n#2}{\csuse{kit@n#2@#1}}}}
\newcommand{\DocFinish}[1]{%
  \clearpage
  \immediate\write\@auxout{\string\newlabel{doc:#1:last}{{}{\the\numexpr\value{page}-1\relax}{}{}{}}}%
  % Итоги для аннотации: сколько рисунков, таблиц и приложений в документе
  \KitWriteCount{#1}{fig}\KitWriteCount{#1}{tab}\KitWriteCount{#1}{eq}\KitWriteCount{#1}{app}%
}

%%% Подсчёт рисунков, таблиц и приложений документа (для аннотации) %%%
% Каждое окружение figure/table и каждый \dappendix увеличивает счётчик ТЕКУЩЕГО
% документа (\CurrentDoc), поэтому у ТЗ, вложенного в ПЗ, свои числа. \DocFinish
% пишет итог в .aux командой \csgdef (читается на следующем прогоне), а
% \DocCount{id}{fig|tab|app} его достаёт; пока итога нет (первый прогон) --- 0.
% \csxdef --- глобальное присваивание с раскрытием значения; \numexpr --- арифметика.
% Считаются плавающие figure и table (в т.ч. со звёздочкой); longtable не считается.
\newcommand{\KitInitCount}[1]{%
  \csgdef{kit@nfig@#1}{0}\csgdef{kit@ntab@#1}{0}\csgdef{kit@neq@#1}{0}\csgdef{kit@napp@#1}{0}}
\newcommand{\KitBump}[1]{%
  \csxdef{kit@n#1@\CurrentDoc}{\number\numexpr\csuse{kit@n#1@\CurrentDoc}+1\relax}}
\AtBeginEnvironment{figure}{\KitBump{fig}}
\AtBeginEnvironment{figure*}{\KitBump{fig}}
\AtBeginEnvironment{table}{\KitBump{tab}}
\AtBeginEnvironment{table*}{\KitBump{tab}}
% Нумерованные формулы, включая отдельные строки align. Пробный проход
% amsmath (измерение ширины) не является формулой в итоговом документе.
\newcommand{\KitCountedRefstepcounter}[1]{%
  \ifstrequal{#1}{equation}{\ifmeasuring@\else\KitBump{eq}\fi}{}%
  \KitOriginalRefstepcounter{#1}}
\AddToHook{begindocument/end}{%
  \let\KitOriginalRefstepcounter\refstepcounter
  \let\refstepcounter\KitCountedRefstepcounter}
\newcommand{\DocCount}[2]{\ifcsname doc@#1@n#2\endcsname\csuse{doc@#1@n#2}\else0\fi}
% Единственный рисунок или таблица основной части нумеруется просто <<1>>
% (методичка, стр. 48, 51). В приложениях \dappendix задаёт свой префикс.
\AtBeginDocument{%
  \let\KitSectionFigure\thefigure
  \let\KitSectionTable\thetable
  \renewcommand{\thefigure}{%
    \ifnum\DocCount{\CurrentDoc}{fig}=1\relax\arabic{figure}\else\KitSectionFigure\fi}%
  \renewcommand{\thetable}{%
    \ifnum\DocCount{\CurrentDoc}{tab}=1\relax\arabic{table}\else\KitSectionTable\fi}%
}
% Строка <<страниц --- N, рисунков --- M, ...>> для аннотации (нулевые пункты не выводятся)
\newcommand{\KitStatItem}[3]{\ifnum\DocCount{#1}{#2}>0 , #3~--~\DocCount{#1}{#2}\fi}
\newcommand{\DocStats}[1]{%
  страниц~--~\KitStatsSheets{#1}%
  \KitStatItem{#1}{fig}{рисунков}\KitStatItem{#1}{tab}{таблиц}\KitStatItem{#1}{eq}{формул}\KitStatItem{#1}{app}{приложений}}
% Для объёма основной ПЗ используем конец перед первым приложением.
% Число листов на титуле по-прежнему включает весь документ.
\newcommand{\KitStatsSheets}[1]{%
  \ifstrequal{#1}{pz}{%
    \ifcsname r@doc:pz:bodylast\endcsname
      \number\numexpr\getpagerefnumber{doc:pz:bodylast}-\getpagerefnumber{doc:pz:first}+1\relax
    \else\DocSheets{#1}\fi
  }{\DocSheets{#1}}}

%%% Оглавление документа (так же, как в PZ/contents.tex) %%%
\newcommand{\DocContents}{%
  \ifdefmacro{\microtypesetup}{\microtypesetup{protrusion=false}}{}
  \tableofcontents*
  \addtocontents{toc}{\protect\tocheader}
  \endTOCtrue
  \ifdefmacro{\microtypesetup}{\microtypesetup{protrusion=true}}{}
}

%%% Выводы в конце раздела ПЗ (методичка: в разделах 2--4) %%%
% Печатает заголовок <<Выводы>> без номера и вносит его в содержание.
\newcommand{\Conclusions}{\section*{Выводы}\addcontentsline{toc}{section}{Выводы}}

%%% Команды для текста документа %%%
% В начале документа (сразу после \begin{document}):
%   \MakeTitle     --- титульные листы этого документа (для ТЗ и лист утверждения);
%   \MakeContents  --- оглавление на отдельной странице (после аннотации).
% Конец документа (метка для подсчёта <<Листов>> и числа рисунков, таблиц)
% ставится сам, вручную ничего писать не нужно.
% \DocTitle сравнивает свой аргумент со строкой <<pz>> (\ifstrequal), а \ifstrequal не
% раскрывает команды: из-за этого \DocRoot никогда не равнялся <<pz>>, и обложка с заданием
% не печатались. \edef раскрывает \DocRoot в обычный текст (<<pz>>) заранее, \expandafter
% передаёт в \DocTitle уже готовое значение.
\newcommand{\MakeTitle}{%
  \edef\vkr@titleroot{\DocRoot}%
  \expandafter\DocTitle\expandafter{\vkr@titleroot}}
\newcommand{\MakeContents}{\clearpage\DocContents\clearpage}
\AtEndDocument{\DocFinish{\DocRoot}}

%%% Собственные приложения документа: \dappendix{Название} %%%
% В ТЗ, ТП, РСП есть свои приложения (в образце ТЗ --- <<Приложение Б.1>>, <<Б.2>>, ...).
% Здесь Б --- буква документа в комплекте (\DocLetter), 1 --- номер приложения.
% Рисунки, таблицы и формулы внутри нумеруются с этим префиксом: Рисунок Б.1.1,
% Таблица Б.1.2. Счётчики рисунков, таблиц и формул в начале приложения обнуляются.
% \refstepcounter --- увеличить счётчик так, чтобы на приложение можно было ссылаться
% через \label/\ref; \addcontentsline --- добавить строку в оглавление.
\newcounter{dapp}
\renewcommand{\thedapp}{\DocLetter{\CurrentDoc}.\arabic{dapp}}
\newcommand{\dappendix}[1]{%
  \clearpage
  \refstepcounter{dapp}\KitBump{app}%
  \setcounter{figure}{0}\setcounter{table}{0}\setcounter{equation}{0}%
  \renewcommand{\thefigure}{\thedapp.\arabic{figure}}%
  \renewcommand{\thetable}{\thedapp.\arabic{table}}%
  \renewcommand{\theequation}{\thedapp.\arabic{equation}}%
  \addcontentsline{toc}{chapter}{Приложение~\thedapp\ -- #1}%
  % <<Приложение Б.1>> --- справа вверху, название --- отдельной строкой по центру
  % (методичка, стр. 59, п. 24)
  {\basegostsectionfont\raggedleft Приложение~\thedapp\par}%
  \nobreak\vskip\vkrIntvl
  {\basegostsectionfont\centering #1\par}%
  \nobreak\vskip2\vkrIntvl
  \@afterindenttrue\@afterheading% запрещаем отрыв заголовка от текста
}

%%% Приложения ПЗ по списку \PZAppendices: \PZAppendixList %%%
% Для каждого элемента списка (antiplagiat, tz, rsp, ...) \PZAppendixPage{имя}
% печатает лист-разделитель <<Приложение А>> + название (по центру, как в образце
% ВКР кафедры) и вносит его в содержание. Тексты ТЗ и РСП в ПЗ не вставляются:
% это отдельные документы (tz.tex, rsp.tex), в ПЗ для них только разделитель.
% У antiplagiat после разделителя вставляется PDF справки (если \antiplagiatPDF = true).
\csdef{kit@title@antiplagiat}{Справка о результатах проверки выпускной квалификационной работы на наличие заимствований}
% Название приложения: для документа комплекта --- его название из sys/dept.def,
% для antiplagiat --- строка выше, для любого другого имени --- само имя.
\newcommand{\KitAppTitle}[1]{%
  \ifcsname kit@title@#1\endcsname\csuse{kit@title@#1}%
  \else\ifcsname doc@#1@name\endcsname\csuse{doc@#1@name}\else #1\fi\fi}
% \vspace*{\stretch{1}} --- пружина: два таких отступа ставят текст по вертикали посередине.
% \thispagestyle{plain} --- колонтитул с кодом документа и номером страницы.
\newcommand{\PZAppendixPage}[1]{%
  \clearpage
  \KitBump{app}%
  \phantomsection% отдельная цель ссылки для каждого листа-разделителя
  \addcontentsline{toc}{chapter}{Приложение~\DocLetter{#1}\ -- \KitAppTitle{#1}}%
  \thispagestyle{plain}%
  \vspace*{\stretch{1}}%
  \begin{center}
    Приложение~\DocLetter{#1}\par
    \KitAppTitle{#1}\par
  \end{center}%
  \vspace*{\stretch{1}}%
  \clearpage
  \ifstrequal{#1}{antiplagiat}{\KitInsertAntiplagiat}{}%
}
% Вставка PDF справки. \IfFileExists --- <<есть ли такой файл>>. \includepdf (pdfpages)
% вставляет страницы PDF как страницы документа (счётчик страниц увеличивается, поэтому
% они входят в <<Листов>>). scale=0.85 уменьшает страницу справки, чтобы колонтитул
% (код документа сверху, номер снизу) не налезал на её текст; pages=- --- все страницы.
\newcommand{\KitInsertAntiplagiat}{%
  \ifdefstring{\antiplagiatPDF}{true}{%
    \IfFileExists{images/antiplagiat.pdf}{%
      \includepdf[pages=-,scale=0.85,pagecommand={\thispagestyle{plain}}]{images/antiplagiat.pdf}%
    }{%
      \thispagestyle{plain}%
      \fixme{Вставьте справку: images/antiplagiat.pdf}\clearpage
    }%
  }{}%
}
\newcommand{\PZAppendixList}{%
  \clearpage
  \immediate\write\@auxout{\string\newlabel{doc:pz:bodylast}{{}{\the\numexpr\value{page}-1\relax}{}{}{}}}%
  \expandafter\forcsvlist\expandafter\PZAppendixPage\expandafter{\kit@pzlist}%
}


%%%% ===== КОМАНДЫ ДЛЯ ТЕКСТА (примеры использования --- в pz.tex) ===== %%%%

%%% <<где>> после формулы (методичка, п. 16) %%%
% Окружение where: первая строка начинается со слова <<где>> (без двоеточия), значение
% каждого символа --- с новой строки. Пункты пишутся командой \item (в окружении она
% переопределена: первый \item печатает <<где>>, остальные начинают новую строку).
% \newif создаёт переключатель <<да/нет>>; \renewcommand{\item} меняет \item только
% внутри окружения (изменение действует до его конца).
\newif\ifvkr@wherefirst
\newenvironment{where}
  {\par\noindent\vkr@wherefirsttrue
   \renewcommand{\item}{\ifvkr@wherefirst\vkr@wherefirstfalse где~\else\par\noindent\fi\ignorespaces}%
   \ignorespaces}
  {\par}

%%% Подрисуночный текст (методичка, п. 14) %%%
% \figtext{пояснение} --- пояснительные данные под рисунком шрифтом 12 пт, по ширине,
% без абзацного отступа. Ставится ПЕРЕД \caption (название идёт после пояснений).
% minipage --- <<вставка-абзац>> заданной ширины: внутри неё центрирование \centering
% из окружения figure не действует, и текст выравнивается по ширине.
\newcommand{\figtext}[1]{%
  \par\smallskip
  \begin{minipage}{\linewidth}%
    \SingleSpacing\fontsize{12bp}{14pt}\selectfont\setlength{\parindent}{0pt}\noindent #1%
  \end{minipage}\par\smallskip}

%%% Рисунок на нескольких листах: <<Лист 1>>, <<Лист 2>> (методичка, п. 14, рис. 4) %%%
% Каждая часть --- отдельное окружение figure. В первой части обычный \caption, в
% остальных перед \caption стоит \figcontinued (тот же номер рисунка), после \caption
% каждой части --- \figsheet{номер листа}. \ContinuedFloat --- команда пакета caption:
% не увеличивает счётчик рисунков. \KitDrop убирает лишнюю единицу из подсчёта рисунков
% для аннотации (окружение figure считает каждую часть как рисунок).
\newcommand{\KitDrop}[1]{%
  \csxdef{kit@n#1@\CurrentDoc}{\number\numexpr\csuse{kit@n#1@\CurrentDoc}-1\relax}}
\newcommand{\figcontinued}{\ContinuedFloat\KitDrop{fig}}
\newcommand{\figsheet}[1]{\par\vskip\vkrIntvl{\centering Лист~#1\par}}

%%% Длинная таблица с <<Продолжение таблицы>> (методичка, п. 15) %%%
% longtable переносит таблицу на следующую страницу. \LongTableHead{название}{число
% столбцов}{строка заголовка} печатает название над таблицей и заголовок столбцов, а
% на следующих страницах --- <<Продолжение таблицы N>> и заголовок столбцов. Название
% может содержать \label{...}. \endfirsthead и \endhead --- команды longtable:
% <<шапка первой страницы>> и <<шапка остальных страниц>>.
\newcommand{\LongTableHead}[3]{%
  \caption{#1}\\
  \hline #3 \\ \hline
  \endfirsthead
  \multicolumn{#2}{@{}l}{Продолжение таблицы~\thetable}\\
  \hline #3 \\ \hline
  \endhead}
% Название длинной таблицы --- слева на всю ширину текста (по умолчанию longtable
% ограничивает подпись 4 дюймами). Длинные таблицы тоже считаются в аннотации.
\AtBeginDocument{\setlength{\LTcapwidth}{\textwidth}}
\AtBeginEnvironment{longtable}{\KitBump{tab}}

%%% Альбомная страница (методичка, п. 21) %%%
% \begin{landscapepage} ... \end{landscapepage} --- одна альбомная страница с широким
% рисунком или таблицей. Пакет pdflscape поворачивает всю страницу, но колонтитулы
% memoir при этом оставались в книжной ориентации (боком по краям). Поэтому на этой
% странице стандартные колонтитулы отключены, а код документа сверху и номер страницы
% снизу печатаются внутри повёрнутого текста. Содержимое должно уместиться на одной
% странице (с учётом двух строк колонтитулов).
\newenvironment{landscapepage}
  {\begin{landscape}\thispagestyle{empty}%
   \noindent\makebox[\linewidth]{\DocHeader}\par\vspace{0.5\vkrIntvl}}
  {\par\vfill\noindent\makebox[\linewidth]{\rmfamily\thepage}\par\end{landscape}}


%%%% ===== ТИТУЛЬНЫЕ ЛИСТЫ ===== %%%%
\RequirePackage{vkr-titles}     % бывший common/titles.tex (sys/vkr-titles.sty)

%%%% ===== БИБЛИОГРАФИЯ ===== %%%%
% BibLaTeX + Biber, стиль ГОСТ (biblatex-gost). Литература --- ОДИН файл
% literature.bib в корне проекта; список литературы печатается только в pz.tex.
% (Раньше эта настройка лежала в biblio/biblatex.tex; из неё убраны списки
% собственных публикаций, ВАК/Scopus/WoS, патентов и программ, нужные для
% диссертации и автореферата.)
\usepackage{csquotes} % biblatex рекомендует его подключать: оформление цитат и кавычек
\usepackage[%
backend=biber,% движок
bibencoding=utf8,% кодировка bib файла
sorting=none,% порядок источников --- по первому упоминанию в тексте
bibstyle=gost-numeric,% стиль списка литературы (по ГОСТ)
citestyle=numeric,% стиль ссылок в тексте: [1, 2, 3] через запятую (gost-numeric брал numeric-comp, он склеивал подряд идущие номера в диапазон [1--3], а методичка, стр. 55, требует запятые)
language=autobib,% язык записи берётся из babel/polyglossia
autolang=other,% многоязычная библиография
clearlang=true,% сбрасывать поле language, если оно совпадает с языком документа
defernumbers=true,% нумерация проставляется после двух компиляций (нужна для ссылок на номера источников)
sortcites=true,% сортировать номера при цитировании нескольких источников [1, 2, 5]
doi=false,% не показывать ссылки на DOI
isbn=false,% не показывать ISBN, ISSN, ISRN
]{biblatex}[2016/09/17]
\ltx@iffilelater{biblatex-gost.def}{2017/05/03}%
{\toggletrue{bbx:gostbibliography}%
\renewcommand*{\revsdnamepunct}{\addcomma}}{}

\addbibresource{literature.bib}

%%% Преобразование полей bib-файла перед обработкой biblatex %%%
% (записи, скопированные из Google Scholar, eLibrary и т. п., часто имеют поля
% в <<чужом>> формате; здесь они приводятся к тому, что понимает biblatex)
\DeclareSourcemap{
    \maps{
        \map{% значение language переносим в langid, которым пользуется biblatex
            \step[fieldsource=language, fieldset=langid, origfieldval, final]
            \step[fieldset=language, null]
        }
        \map{% numpages -> pagetotal
            \step[fieldsource=numpages, fieldset=pagetotal, origfieldval, final]
            \step[fieldset=numpages, null]
        }
        \map{% pagestotal -> pagetotal
            \step[fieldsource=pagestotal, fieldset=pagetotal, origfieldval, final]
            \step[fieldset=pagestotal, null]
        }
        \map[overwrite]{% shortjournal, если есть, заменяет journal
            \step[fieldsource=shortjournal, final]
            \step[fieldset=journal, origfieldval]
            \step[fieldset=shortjournal, null]
        }
        \map[overwrite]{% shortbooktitle, если есть, заменяет booktitle
            \step[fieldsource=shortbooktitle, final]
            \step[fieldset=booktitle, origfieldval]
            \step[fieldset=shortbooktitle, null]
        }
        \map{% medium = <<Электронный ресурс>> -> media = eresource
            \step[fieldsource=medium,
            match=\regexp{Электронный\s+ресурс},
            final]
            \step[fieldset=media, fieldvalue=eresource]
            \step[fieldset=medium, null]
        }
        \map[overwrite]{% поля issn не выводим
            \step[fieldset=issn, null]
        }
        \map[overwrite]{% поля abstract не используем
            \step[fieldsource=abstract]
            \step[fieldset=abstract,null]
        }
        \map[overwrite]{% дата обращения ДД.ММ.ГГГГ -> ГГГГ-ММ-ДД
            \step[fieldsource=urldate,
            match=\regexp{([0-9]{2})\.([0-9]{2})\.([0-9]{4})},
            replace={$3-$2-$1$4}, % $4 нужен ради нормальной работы некоторых программ подсветки
            final]
        }
        \map[overwrite]{% ключевые слова записей не используются
            \step[fieldsource=keywords]
            \step[fieldset=keywords,null]
        }
        \map[overwrite]{% howpublished -> organization для электронных ресурсов
            \step[typesource=online, typetarget=online, final]
            \step[fieldsource=howpublished, fieldset=organization, origfieldval]
            \step[fieldset=howpublished, null]
        }
    }
}

% Если у записи не указано поле media, считаем её печатным текстом и выводим
% [Текст] --- так в списке у всех источников указан тип, как требует ГОСТ.
\DeclareSourcemap{
    \maps{%
        \map{% у электронных ресурсов (@online) без поля medium/media --- <<[Электронный ресурс]>>
            \pertype{online}
            \step[fieldset=media, fieldvalue=eresource]
        }
        \map{
            \step[fieldset=media, fieldvalue=text]
        }
    }
}

%%% Типографика списка литературы %%%
% Разделитель блоков записи: точка и тире (ГОСТ 7.0.5)
\renewcommand*{\newblockpunct}{\addperiod\addnbspace--\space\bibsentence}   % Двойной дефис печатает en dash; \cyrdash давал два тире подряд.
% Сведения об электронной форме и дате обращения --- по ГОСТ Р 7.0.100 на русском
% независимо от языка записи (иначе у langid=english печаталось <<visited on>>, <<[Text]>>,
% дата 09/15/2026). Английский язык в biblatex-gost представлен тремя вариантами.
\newcommand*{\vkr@defstr}[1]{%
  \DefineBibliographyStrings{#1}{%
    urlseen = {дата обращения},
    mediatext = {текст},
    mediaeresource = {электронный ресурс}}}
\vkr@defstr{english}
\vkr@defstr{american}
\vkr@defstr{british}
% <<(дата обращения: ДД.ММ.ГГГГ)>> у всех записей (по умолчанию --- без двоеточия, а у русских --- <<дата обр.>>)
\DefineBibliographyStrings{russian}{urlseen = {дата обращения}}
\DeclareFieldFormat{urldate}{\mkbibparens{\bibstring{urlseen}\addcolon\space#1}}
\DefineBibliographyStrings{english}{%
    pages = {p\adddot} % заглавность буквы по месту определяет сам biblatex
}
% дата обращения в виде ДД.ММ.ГГГГ (у английского по умолчанию ММ/ДД/ГГГГ)
\newcommand*{\vkr@bibdate}{%
  \protected\def\mkbibdateshort##1##2##3{%
    \iffieldundef{##3}{}{\mkdayzeros{\thefield{##3}}\iffieldundef{##2}{}{.}}%
    \iffieldundef{##2}{}{\mkmonthzeros{\thefield{##2}}\iffieldundef{##1}{}{.}}%
    \iffieldbibstring{##1}{\bibstring{\thefield{##1}}}{\dateeraprintpre{##1}\mkyearzeros{\thefield{##1}}}}}
\DefineBibliographyExtras{english}{\vkr@bibdate}
\DefineBibliographyExtras{american}{\vkr@bibdate}
\DefineBibliographyExtras{british}{\vkr@bibdate}
% Адреса (URL) разрешено переносить в любом месте, и пробелы между словами не растягиваются
\setcounter{biburlnumpenalty}{100}
\setcounter{biburlucpenalty}{100}
\setcounter{biburllcpenalty}{100}
\Urlmuskip=0mu plus 1mu
% Диапазоны страниц и дат: двойной дефис печатает en dash; разрыв строки ограничен.
\DefineBibliographyExtras{russian}{%
  \protected\def\bibrangedash{%
    --\penalty\value{abbrvpenalty}}%
  \protected\def\bibdaterangesep{\bibrangedash}%
}
\DefineBibliographyExtras{english}{%
  \protected\def\bibrangedash{%
    --\penalty\value{abbrvpenalty}}%
  \protected\def\bibdaterangesep{\bibrangedash}%
}
\setcounter{abbrvpenalty}{10000}   % не переносить числа, даты и диапазоны страниц
\setcounter{highnamepenalty}{10000} % не разрывать строку внутри имён
\setcounter{lownamepenalty}{10000}

%%% Подсчёт источников и вывод списка %%%
% citenum --- число фактически выведенных источников. Повторный невидимый
% printbibliography создавал пустую страницу на границе заполненного листа.
\newtotcounter{citenum}
\newbool{vkr@countbib}
\AtEveryBibitem{\ifbool{vkr@countbib}{\stepcounter{citenum}}{}}
% \insertbibliofull --- напечатать список литературы (вызывается в pz.tex)
\newcommand*{\insertbibliofull}{%
    \setcounter{citenum}{0}%
    \booltrue{vkr@countbib}%
    \printbibliography[title=\bibtitlefull]%
    \boolfalse{vkr@countbib}%
}

% Вывести информацию о выбранных опциях в лог сборки
\typeout{Selected options:}
% Вывести информацию о версиях используемых библиотек в лог сборки
\listfiles

%%%% ===== ГЛАВНЫЙ ДОКУМЕНТ СБОРКИ ===== %%%%
\DocSetRoot{\vkr@doc}

% \DocInit (переименования разделов, справка в лог) нужно вызвать сразу после
% \begin{document}; \AtBeginDocument делает это автоматически.
\AtBeginDocument{\DocInit}

\RequirePackage{vkr-fonts}
% mem14.clo при normalsize восстанавливает свои отбивки формул.
% Повторно назначаем установленный интервал после каждого normalsize.
\apptocmd{\normalsize}{%
  \setlength{\abovedisplayskip}{\vkrIntvl}%
  \setlength{\belowdisplayskip}{\vkrIntvl}%
  \setlength{\abovedisplayshortskip}{\vkrIntvl}%
  \setlength{\belowdisplayshortskip}{\vkrIntvl}%
}{}{\ClassError{vkr}{Cannot preserve display spacing}{Check normalsize}}


\VKRInstallAppendices

% Все системные пакеты уже загружены. Файл пользователя необязателен.
\ifvkr@userpackagesloaded\else
  \InputIfFileExists{userpackages.tex}{}{}
\fi
