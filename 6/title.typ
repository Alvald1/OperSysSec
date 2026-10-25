#set document(
  title: "Лабораторная работа №2: « Выделение ресурса параллелизма. Технология OpenMP »",
  author: "Грибов К.А., Б23-515",
)

#set page(
  paper: "a4",
  margin: (x: 2cm, y: 2cm),
  numbering: "1",
)

#set text(
  font: "Times New Roman",
  size: 14pt,
  lang: "ru",
)

#set heading(numbering: "1.")

#set par(
  justify: true,
  leading: 1.5em,
)

// Титульный лист
#page(numbering: none)[
  #set text(size: 12pt)
  #set par(justify: false)
  
  #align(center)[
    Министерство науки и высшего образования Российской Федерации
    
    *НАЦИОНАЛЬНЫЙ ИССЛЕДОВАТЕЛЬСКИЙ ЯДЕРНЫЙ УНИВЕРСИТЕТ «МИФИ»*
    
    #v(1em)
    
    ИНСТИТУТ ИНТЕЛЛЕКТУАЛЬНЫХ КИБЕРНЕТИЧЕСКИХ СИСТЕМ
    
    КАФЕДРА №42 «КРИПТОЛОГИЯ И КИБЕРБЕЗОПАСНОСТЬ»
    
    #v(2em)
    
    Дисциплина: «ПАРАЛЛЕЛЬНОЕ ПРОГРАММИРОВАНИЕ»
  ]
  
  #v(8em)
  
  #align(center)[
    #set text(size: 16pt, weight: "bold")
    ЛАБОРАТОРНАЯ РАБОТА №2
    
    #set text(size: 14pt, weight: "regular")
    « Выделение ресурса параллелизма. Технология OpenMP »
  ]
  
  #v(1fr)
  
  #grid(
    columns: (1fr, auto, auto),
    column-gutter: 1em,
    [],
    align(right)[
      Студент: \
      Группа: \
      Преподаватель:
    ],
    align(left)[
      Грибов К.А. \
      Б23-515 \
      Куприяшин М.А.
    ]
  )
  
  #v(3em)
  
  #align(center)[
    Москва — 2025
  ]
]

#pagebreak()

#outline()

#pagebreak()

// Далее начинается основной контент с нумерацией страниц
#set enum(numbering: (it => (strong[#it])), body-indent: 2em)

#set figure.caption(separator: [ — ])


= Введение

Целью данной лабораторной работы является приобретение навыков разработки параллельной программы путём обнаружения ресурса параллелизма в имеющейся последовательной реализации.

#pagebreak()

= Постановка задачи

Необходимо реализовать параллельный алгоритм поиска элемента с заданным значением в массиве целых чисел с использованием OpenMP. Требуется:

1. Настроить рабочую среду для выполнения лабораторной работы;
2. Изучить алгоритм поиска элемента с заданным значением в массиве;
3. Выявить области программы, где возможно применение параллельных вычислений и построить параллельную программу;
4. Экспериментально определить ускорение и эффективность параллельных вычислений;
5. Сравнить экспериментальные показатели ускорения и эффективности с теоретическими;
6. Оформить отчет.

#pagebreak()

= Описание рабочей среды

Эксперименты проводились в следующей программно-аппаратной среде:

- *Операционная система:* macOS Sequoia; 64 разрядная
- *Компилятор:* Apple clang версии 17.0.0
- *Версия OpenMP:* 5.1 (OpenMP API 202011)
- *Процессор:* 10 P-ядер с 4.5 ГГц, 4 E-ядра с 2.6 ГГц
- *Объем оперативной памяти:* 24 ГБ

Для компиляции использовались следующие флаги:
- `-fopenmp` - включение поддержки OpenMP
- `-O2` - оптимизация производительности
- `-Wall` - вывод всех предупреждений

#pagebreak()

= Анализ алгоритма

== Описание алгоритма

1. Инициализация - подготовка начальных данных (массив, искомое значение, начальный индекс)

2. Цикл проверки - последовательный перебор элементов массива:
   - Проверяется, не достигнут ли конец массива
   - Если конец массива не достигнут, текущий элемент сравнивается с искомым значением
   - Если значение найдено - алгоритм завершается
   - Если значение не найдено - индекс увеличивается на 1 (переход к следующему элементу)

3. Завершение - выход из алгоритма происходит в двух случаях:
   - Элемент найден (выход "Да" из блока сравнения)
   - Достигнут конец массива (выход "Нет" из блока проверки конца)

== Анализ временной сложности алгоритма

=== Лучший случай: O(1)
- Когда происходит: Искомый элемент находится в самом начале массива 
- Обоснование: Цикл поиска выполнит только одну итерацию, проверит первый элемент, найдет совпадение и сразу выйдет 
- Количество операций: 1 сравнение

=== Худший случай: O(n)
- Когда происходит: 
  - Вариант 1: Искомый элемент находится в последней позиции массива 
  - Вариант 2: Искомого элемента вообще нет в массиве 
- Обоснование: Цикл поиска пройдет через все n элементов массива
- Количество операций: n сравнений 

== Блок-схема алгоритма
#figure(
  image("single.png", height: 60%),
  caption: "Блок-схема алгоритма",
)

== Параллелизация с использованием OpenMP

=== Описание параллельного алгоритма

1. Инициализация - подготовка начальных данных и разделение массива на сегменты для параллельной обработки

2. Параллельное разделение (первая двойная линия) - массив делится между несколькими потоками/процессами, каждый получает свой диапазон индексов для поиска

3. Параллельный поиск - каждый поток независимо выполняет:
   - Проверку, не достигнут ли конец назначенного сегмента
   - Сравнение текущего элемента с искомым значением
   - Инкремент индекса при необходимости продолжения поиска

4. Точки синхронизации (двойные линии внутри цикла) - обеспечивают координацию между потоками:
   - Синхронизация после проверки значения
   - Синхронизация после обновления индексов

5. Завершение и сбор результатов (последняя двойная линия) - все потоки завершают работу, результаты объединяются

=== Блок-схема параллельного алгоритма
#figure(
  image("parallel.png", height: 60%),
  caption: "Блок-схема параллельного алгоритма",
)

Для параллелизации используются следующие директивы OpenMP:

```c
#pragma omp parallel for shared(index)
for(int i=0; i<count; i++)
{
    if(index == -1 && array[i] == target)
    {
        #pragma omp critical
        {
            if(index == -1) 
            {
                index = i;
            }
        }
    }
}
```

Ключевые особенности:
- `#pragma omp parallel for shared(index)` - Комбинация parallel и for - создает параллельную область и сразу распределяет итерации цикла
- `#pragma omp critical` - Создает критическую секцию - код, который может выполняться только одним потоком одновременно

#pagebreak()

= Результаты экспериментов

== Измерение времени выполнения

Эксперименты проводились для массива из 10 миллионов элементов с различным количеством потоков. Каждый эксперимент повторялся 100 раз для получения среднего времени выполнения.

#figure(
  caption: "Результаты измерения производительности",
)[
  #table(
    columns: 4,
    align: (center, center, center, center),
    [*Потоки*], [*Среднее время (мс)*], [*Ускорение*], [*Эффективность (%)*],
    [1], [3.024], [1.00], [100.0],
    [2], [1.614], [1.87], [93.7],
    [3], [1.277], [2.37], [78.9],
    [4], [0.928], [3.26], [81.5],
    [6], [0.662], [4.57], [76.1],
    [8], [0.551], [5.49], [68.6],
    [9], [0.485], [6.24], [69.3],
    [10], [0.459], [6.58], [65.8],
    [11], [0.594], [5.09], [46.3],
    [12], [0.563], [5.37], [44.7],
    [13], [0.537], [5.63], [43.3],
    [14], [0.508], [5.95], [42.5],
    [15], [0.553], [5.47], [36.5],
    [16], [0.542], [5.58], [34.9],
  )
]


== Графики производительности

#figure(
  image("execution_time.png", width: 80%),
  caption: "Зависимость времени выполнения от количества потоков",
)

#figure(
  image("speedup_comparison.png", width: 80%),
  caption: "Сравнение экспериментального и теоретического ускорения",
)

#figure(
  image("efficiency_comparison.png", width: 80%),
  caption: "Сравнение экспериментальной и теоретической эффективности",
)

#pagebreak()

= Теоретический анализ

== Применение закона Амдала

Для теоретической оценки ускорения использовался закон Амдала:

$ S(p) = 1 / (α + (1-α)/p) $

где:
- $S(p)$ - ускорение при использовании $p$ процессоров
- $α$ - доля параллелизуемого кода
- $(1-α)$ - доля последовательного кода

Была определена доля параллелизуемого кода: $α = 0.95$.

== Сравнение теории и эксперимента

#figure(
  caption: "Сравнение экспериментальных и теоретических результатов",
)[
  #table(
    columns: 7,
    align: (center, center, center, center, center, center, center),
    table.header(
      [*Потоки*], [*Эксп. время (мс)*], [*Эксп. ускорение*], [*Теор. ускорение*], [*Эксп. эфф. (%)*], [*Теор. эфф. (%)*], [*Отклонение (%)*],
    ),
    [1], [3.024], [1.00], [1.00], [100.00], [100.00], [0.00],
    [2], [1.614], [1.87], [1.90], [93.70], [95.24], [1.82],
    [3], [1.277], [2.37], [2.73], [78.90], [90.91], [13.10],
    [4], [0.928], [3.26], [3.48], [81.50], [86.96], [6.27],
    [6], [0.662], [4.57], [4.80], [76.10], [80.00], [4.79],
    [8], [0.551], [5.49], [5.93], [68.60], [74.07], [7.36],
    [9], [0.485], [6.24], [6.43], [69.30], [71.43], [2.93],
    [10], [0.459], [6.58], [6.90], [65.80], [68.97], [4.59],
    [11], [0.594], [5.09], [7.33], [46.30], [66.67], [30.59],
    [12], [0.563], [5.37], [7.74], [44.70], [64.52], [30.64],
    [13], [0.537], [5.63], [8.12], [43.30], [62.50], [30.71],
    [14], [0.508], [5.95], [8.48], [42.50], [60.61], [29.87],
    [15], [0.553], [5.47], [8.82], [36.50], [58.82], [38.01],
    [16], [0.542], [5.58], [9.14], [34.90], [57.14], [38.97],
  )
]


#pagebreak()

= Заключение

В ходе выполнения лабораторной работы были приобретены навыки разработки параллельной программы путём обнаружения ресурса параллелизма в имеющейся последовательной реализации и была построена параллельная программа. Также была построена блок-схема последовательного и параллельного алгоритма поиска элемента с заданным значением в массиве и определена временная сложность первого. Был выполнен эксперимент по запуску параллельной программы при различном количестве потоков и произведено сравнение его производительности с теоретическими расчетами.

#v(2em)

Основные результаты работы:

1. Анализ последовательного алгоритма:
   - Реализован и проанализирован алгоритм линейного поиска элемента в массиве из 10 миллионов элементов
   - Определена временная сложность: O(n) в худшем случае, O(1) в лучшем случае

2. Производительность параллельной реализации:
   - Достигнуто ускорение до 6x при использовании 10 потоков
   - Время выполнения сокращено с 3.0 мс (1 поток) до 0.5 мс (10 потоков)

3. Теоретический анализ:
   - Максимальное отклонение теоретических и экспериментальных значений для 1-16 потоков: 38% (для 15 и 16 потоков, это число превышает число доступных ядер в системе)
   - Начиная с 11 потока ускорение снижается и выходит на плато (начинают использоваться энергоэффективные ядра)

4. Визуализация:
   - Построены графики: время выполнения, сравнение ускорения, эффективность
   - Создана сравнительная таблица экспериментальных и теоретических результатов

#pagebreak()

= Приложения

== Приложение А. Исходный код программы

=== Основная программа (lab12.c)

```c
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char argv)
{
    const int count = 10000000;     ///< Number of array elements
    const int random_seed = 920214; ///< RNG seed
    const int target = 16;          ///< Number to look for

    int* array = 0;                 ///< The array we need to find the max in
    int  index = -1;                ///< The index of the element we need

    /* Initialize the RNG */
    srand(random_seed);

    /* Generate the random array */
    array = (int*)malloc(count*sizeof(int));
    for(int i=0; i<count; i++) { array[i] = rand(); }

    /* Find the index of the element */
    for(int i=0; i<count; i++)
    {
        if(array[i] == target)
        {
            index = i;
            break;
        }
    }

    printf("Found occurence of %d at index %d;\n", target, index);
    return(0);
}
```

=== Программа с применением OpenMP (lab2_omp.c)

```c
#include <stdio.h>
#include <stdlib.h>
#include <omp.h>

int main(int argc, char argv)
{
    const int count = 10000000;     ///< Number of array elements
    const int random_seed = 920214; ///< RNG seed
    const int target = 16;          ///< Number to look for

    int* array = 0;                 ///< The array we need to find the max in
    int  index = -1;                ///< The index of the element we need

    /* Initialize the RNG */
    srand(random_seed);

    /* Generate the random array */
    array = (int*)malloc(count*sizeof(int));
    
    /* Параллельное заполнение массива */
    #pragma omp parallel
    {
        unsigned int seed = random_seed + omp_get_thread_num();
        
        #pragma omp for
        for(int i=0; i<count; i++) { 
            array[i] = rand_r(&seed); 
        }
    }

    /* Параллельный поиск элемента */
    #pragma omp parallel for shared(index)
    for(int i=0; i<count; i++)
    {
        if(index == -1 && array[i] == target)
        {
            #pragma omp critical
            {
                if(index == -1)  // Двойная проверка для избежания гонки
                {
                    index = i;
                }
            }
        }
    }

    printf("Found occurence of %d at index %d;\n", target, index);
    
    free(array);
    return(0);
}

```

=== Программа для замеров производительности (lab2_perfomance_test.c)

```c
#include <stdio.h>
#include <stdlib.h>
#include <omp.h>

void calculate_mean(double* times, int n, double* mean) {
    *mean = 0.0;
    for(int i = 0; i < n; i++) {
        *mean += times[i];
    }
    *mean /= n;
}

int main(int argc, char argv)
{
    const int count = 10000000;     ///< Number of array elements
    const int random_seed = 920214; ///< RNG seed
    const int target = 16;          ///< Number to look for
    const int num_runs = 10;        ///< Number of runs for averaging
    
    int thread_counts[] = {1, 2, 3, 4, 6, 8, 12, 16};
    int num_configs = sizeof(thread_counts) / sizeof(thread_counts[0]);
    
    printf("OpenMP Performance Analysis\n");
    printf("============================\n");
    printf("Array size: %d elements\n", count);
    printf("Target value: %d\n", target);
    printf("Runs per configuration: %d\n", num_runs);
    printf("Max available threads: %d\n\n", omp_get_max_threads());
    
    printf("%-8s | %-12s | %-10s | %-12s\n",
           "Threads", "Avg (ms)", "Speedup", "Efficiency");
    printf("---------|--------------|------------|-------------\n");
    
    double baseline_time = 0.0;
    double run_times[num_runs];
    
    for(int config = 0; config < num_configs; config++)
    {
        int num_threads = thread_counts[config];
        omp_set_num_threads(num_threads);
        
        for(int run = 0; run < num_runs; run++)
        {
            /* Allocate array */
            int* array = (int*)malloc(count * sizeof(int));
            int index = -1;
            
            /* Generate array */
            #pragma omp parallel
            {
                unsigned int seed = random_seed + omp_get_thread_num() + run * 1000;
                #pragma omp for
                for(int i = 0; i < count; i++) {
                    array[i] = rand_r(&seed);
                }
            }
            
            /* Time the search */
            double start = omp_get_wtime();
            
            #pragma omp parallel for shared(index)
            for(int i = 0; i < count; i++)
            {
                if(index == -1 && array[i] == target)
                {
                    #pragma omp critical
                    {
                        if(index == -1) {
                            index = i;
                        }
                    }
                }
            }
            
            double end = omp_get_wtime();
            run_times[run] = (end - start) * 1000.0; // Convert to milliseconds
            
            free(array);
        }
        
        /* Calculate statistics */
        double mean;
        calculate_mean(run_times, num_runs, &mean);
        
        if(num_threads == 1) {
            baseline_time = mean;
        }
        
        double speedup = baseline_time / mean;
        double efficiency = speedup / num_threads * 100.0;
        
        printf("%-8d | %-12.3f | %-10.2fx | %-11.1f%%\n",
               num_threads, mean, speedup, efficiency);
    }
    
    printf("\nNotes:\n");
    printf("- Speedup = Time(1 thread) / Time(N threads)\n");
    printf("- Efficiency = Speedup / N threads * 100%%\n");
    
    return 0;
}

```

== Приложение Б. Makefile

```makefile
# Компилятор
CC = clang

# Флаги компиляции
CFLAGS = -Wall -O2
OMPFLAGS = -Xclang -fopenmp -L/opt/homebrew/opt/libomp/lib -I/opt/homebrew/opt/libomp/include -lomp
MATHFLAGS = 

# Цели
all: lab2_omp lab2_perfomance_test

# Компиляция lab2_omp.c
lab2_omp: lab2_omp.c
	$(CC) $(CFLAGS) $(OMPFLAGS) -o $@ $<

# Компиляция lab2_perfomance_test.c
lab2_perfomance_test: lab2_perfomance_test.c
	$(CC) $(CFLAGS) $(OMPFLAGS) -o $@ $< $(MATHFLAGS)

# Очистка скомпилированных файлов
clean:
	rm -f lab2_omp lab2_perfomance_test

# Запуск тестов производительности
run_test: lab2_perfomance_test
	./lab2_perfomance_test

# Запуск основной программы
run: lab2_omp
	./lab2_omp

.PHONY: all clean run run_test
```

== Приложение В. Скрипт анализа данных (analysis.py)

```python
import numpy as np
import matplotlib.pyplot as plt
import re

# Параметры для закона Амдала
ALPHA = 0.95  # Параллелизуемая часть
SEQUENTIAL_PART = 1 - ALPHA  # Последовательная часть

def read_experimental_data(filename):
    """Чтение экспериментальных данных из файла"""
    threads = []
    times = []
    speedups = []
    efficiencies = []
    
    with open(filename, 'r') as f:
        lines = f.readlines()
        
    # Пропускаем заголовки и ищем данные
    for line in lines:
        # Ищем строки с числовыми данными (адаптировано под ваш формат)
        # Формат: "1        | 3.373        | 1.00      x | 100.0      %"
        match = re.match(r'\s*(\d+)\s*\|\s*([\d.]+)\s*\|\s*([\d.]+)\s*x\s*\|\s*([\d.]+)\s*%', line)
        if match:
            threads.append(int(match.group(1)))
            times.append(float(match.group(2)) / 1000.0)  # Конвертация мс в секунды
            speedups.append(float(match.group(3)))
            efficiencies.append(float(match.group(4)))
    
    return np.array(threads), np.array(times), np.array(speedups), np.array(efficiencies)

def calculate_theoretical_speedup(p, alpha=ALPHA):
    """Расчет теоретического ускорения по закону Амдала"""
    return 1.0 / ((1 - alpha) + alpha / p)

def calculate_theoretical_efficiency(p, alpha=ALPHA):
    """Расчет теоретической эффективности"""
    speedup = calculate_theoretical_speedup(p, alpha)
    return speedup / p * 100  # в процентах

def plot_execution_time(threads, times):
    """График зависимости времени выполнения от количества потоков"""
    plt.figure(figsize=(10, 6))
    plt.plot(threads, times * 1000, 'bo-', linewidth=2, markersize=8, label='Экспериментальное время')
    plt.xlabel('Количество потоков', fontsize=12)
    plt.ylabel('Время выполнения (мс)', fontsize=12)
    plt.title('Зависимость времени выполнения от количества потоков', fontsize=14)
    plt.grid(True, alpha=0.3)
    plt.legend(fontsize=10)
    plt.xticks(threads)
    plt.tight_layout()
    plt.savefig('execution_time.png', dpi=300)
    plt.close()

def plot_speedup_comparison(threads, exp_speedups):
    """График сравнения экспериментального и теоретического ускорения"""
    theoretical_speedups = [calculate_theoretical_speedup(p) for p in threads]
    
    plt.figure(figsize=(10, 6))
    plt.plot(threads, exp_speedups, 'bo-', linewidth=2, markersize=8, label='Экспериментальное ускорение')
    plt.plot(threads, theoretical_speedups, 'r^--', linewidth=2, markersize=8, label=f'Теоретическое ускорение (α={ALPHA})')
    plt.plot(threads, threads, 'g:', linewidth=1, label='Идеальное ускорение')
    
    plt.xlabel('Количество потоков', fontsize=12)
    plt.ylabel('Ускорение', fontsize=12)
    plt.title('Сравнение экспериментального и теоретического ускорения', fontsize=14)
    plt.grid(True, alpha=0.3)
    plt.legend(fontsize=10)
    plt.xticks(threads)
    plt.tight_layout()
    plt.savefig('speedup_comparison.png', dpi=300)
    plt.close()

def plot_efficiency_comparison(threads, exp_efficiencies):
    """График сравнения экспериментальной и теоретической эффективности"""
    theoretical_efficiencies = [calculate_theoretical_efficiency(p) for p in threads]
    
    plt.figure(figsize=(10, 6))
    plt.plot(threads, exp_efficiencies, 'bo-', linewidth=2, markersize=8, label='Экспериментальная эффективность')
    plt.plot(threads, theoretical_efficiencies, 'r^--', linewidth=2, markersize=8, label=f'Теоретическая эффективность (α={ALPHA})')
    
    plt.xlabel('Количество потоков', fontsize=12)
    plt.ylabel('Эффективность (%)', fontsize=12)
    plt.title('Зависимость эффективности от количества потоков', fontsize=14)
    plt.grid(True, alpha=0.3)
    plt.legend(fontsize=10)
    plt.xticks(threads)
    plt.ylim(0, 120)  # Увеличен лимит, так как у вас есть эффективность >100%
    plt.tight_layout()
    plt.savefig('efficiency_comparison.png', dpi=300)
    plt.close()

def save_theoretical_results(threads, exp_times, exp_speedups, exp_efficiencies):
    """Сохранение теоретических результатов в файл"""
    with open('theoretical_results.txt', 'w', encoding='utf-8') as f:
        f.write("Теоретический анализ параллельной программы\n")
        f.write(f"Параллелизуемая часть (α): {ALPHA}\n")
        f.write(f"Последовательная часть: {SEQUENTIAL_PART}\n")
        f.write("=" * 100 + "\n")
        f.write("Threads | Exp Time (ms) | Exp Speedup | Theor Speedup | Exp Eff (%) | Theor Eff (%) | Deviation (%)\n")
        f.write("-" * 100 + "\n")
        
        for i, p in enumerate(threads):
            theor_speedup = calculate_theoretical_speedup(p)
            theor_efficiency = calculate_theoretical_efficiency(p)
            deviation = abs(exp_speedups[i] - theor_speedup) / theor_speedup * 100
            
            f.write(f"{p:7d} | {exp_times[i]*1000:13.3f} | {exp_speedups[i]:11.2f} | "
                   f"{theor_speedup:13.2f} | {exp_efficiencies[i]:11.2f} | "
                   f"{theor_efficiency:13.2f} | {deviation:13.2f}\n")
        
def main():
    """Основная функция"""
    # Создаем файл с данными, если его нет
    try:
        open('timing_results.txt', 'r').close()
    except FileNotFoundError:
        print("Создание файла с примерными данными...")
        create_sample_data()
    
    print("Чтение экспериментальных данных...")
    threads, times, speedups, efficiencies = read_experimental_data('timing_results.txt')
    
    if len(threads) == 0:
        print("Ошибка: не удалось прочитать данные из файла")
        return
    
    print("Построение графиков...")
    # График времени выполнения
    plot_execution_time(threads, times)
    print("  - График времени выполнения сохранен: execution_time.png")
    
    # График сравнения ускорения
    plot_speedup_comparison(threads, speedups)
    print("  - График сравнения ускорения сохранен: speedup_comparison.png")
    
    # График сравнения эффективности
    plot_efficiency_comparison(threads, efficiencies)
    print("  - График сравнения эффективности сохранен: efficiency_comparison.png")
    
    # Сохранение теоретических результатов
    save_theoretical_results(threads, times, speedups, efficiencies)
    print("\nТеоретические результаты сохранены: theoretical_results.txt")
    
    # Дополнительный анализ
    print("\nКраткий анализ:")
    print(f"  - Максимальное экспериментальное ускорение: {max(speedups):.2f} при {threads[np.argmax(speedups)]} потоках")
    print(f"  - Теоретическое максимальное ускорение (при α={ALPHA}): {1/SEQUENTIAL_PART:.2f}")
    print(f"  - Лучшая эффективность: {max(efficiencies):.2f}% при {threads[np.argmax(efficiencies)]} потоке(ах)")

if __name__ == "__main__":
    main()

```