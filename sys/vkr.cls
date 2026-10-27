%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%% КЛАСС ВКР кафедры ПОАС (системный файл, студент не трогает)           %%%%
%%%% Использование:  \documentclass[tz]{vkr}                               %%%%
%%%% Опция --- какой документ комплекта собирается: pz, tz, tp, rd, ro, rsp %%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Класс (.cls) --- это «шаблон документа»: он подключает пакеты, задаёт оформление
% и команды. Благодаря ему каждый документ начинается одной строкой \documentclass.
% Сейчас класс только подключает прежние файлы из common/ (поведение не изменилось);
% дальше их содержимое переносится сюда.
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{vkr}[2026/10/27 Шаблон ВКР кафедры ПОАС ВолгГТУ]

% В логе будут рекомендации по правильному использованию пакетов (должен идти
% раньше загрузки базового класса)
\RequirePackage[l2tabu,orthodox]{nag}

% \DeclareOption{имя}{код} объявляет опцию класса. \vkr@doc --- какой документ собираем.
% \makeatletter не нужен: в файлах классов @ в именах команд разрешён.
\newcommand{\vkr@doc}{pz}
\DeclareOption{pz}{\renewcommand{\vkr@doc}{pz}}
\DeclareOption{tz}{\renewcommand{\vkr@doc}{tz}}
\DeclareOption{tp}{\renewcommand{\vkr@doc}{tp}}
\DeclareOption{rd}{\renewcommand{\vkr@doc}{rd}}
\DeclareOption{ro}{\renewcommand{\vkr@doc}{ro}}
\DeclareOption{rsp}{\renewcommand{\vkr@doc}{rsp}}
\DeclareOption*{\ClassWarning{vkr}{Неизвестная опция `\CurrentOption'. Допустимы: pz, tz, tp, rd, ro, rsp}}
\ProcessOptions\relax

% Базовый класс memoir: А4, 14pt (ГОСТ Р 7.0.11-2011, 5.3.6)
\LoadClass[a4paper,14pt,oneside,openany]{memoir}

\input{common/preamble}          % общая преамбула и данные студента (common/data.tex)
% Файлы common/ заканчиваются \makeatother (символ @ снова «не буква»). В классе
% он должен быть буквой, чтобы имя \vkr@doc читалось целиком.
\makeatletter
\DocSetRoot{\vkr@doc}            % главный документ сборки

% \DocInit (переименования разделов, справка в лог) нужно вызвать сразу после
% \begin{document}; \AtBeginDocument делает это автоматически.
\AtBeginDocument{\DocInit}
