#!/bin/bash

# Скрипт для компиляции отчета Typst в PDF

echo "Компиляция отчета по лабораторной работе..."

# Проверка наличия Typst
if ! command -v typst &> /dev/null; then
    echo "Ошибка: Typst не установлен!"
    echo "Установите Typst с помощью:"
    echo "  brew install typst"
    echo "или скачайте с https://github.com/typst/typst/releases"
    exit 1
fi

# Проверка наличия файла отчета
if [ ! -f "report.typ" ]; then
    echo "Ошибка: Файл report.typ не найден!"
    exit 1
fi

# Компиляция отчета
echo "Компиляция report.typ -> report.pdf"
typst compile report.typ report.pdf
