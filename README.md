# Лабораторная работа по FLTK

## Вариант №2 — «Циферблат 12 часовой»

### Как определяется вариант

Вариант вычисляется по формуле:

```text
N = ДР % 12
```

где `ДР` — день месяца рождения.

Если `N = 2`, это вариант №2. Такое получается у людей, родившихся **2, 14 или 26 числа**:

```text
2  % 12 = 2
14 % 12 = 2
26 % 12 = 2
```

Например, день рождения `14.05.2000`:

```text
14 % 12 = 2  ->  вариант №2
```

---
> **Для ленивых:** быстрый чек-лист по клонированию, кастомизации и сдаче работы вынесен в [readme_lazy.md](readme_lazy.md).


## 1. Что уже есть в проекте (база)

Проект представляет собой заготовку для лабораторной работы на C++ с локально собранным FLTK.

### 1.1. FLTK

В каталоге `assets/fltk` лежит FLTK версии **1.4.4**:

```text
assets/fltk/
├── src/       # исходники FLTK
├── build/     # каталог сборки CMake
└── install/   # установленная библиотека, заголовки и утилиты
```

Нас интересуют:

```text
assets/fltk/install/bin/fltk-config
assets/fltk/install/bin/fluid
assets/fltk/install/include/
assets/fltk/install/lib/
```

Проверка версии:

```bash
./assets/fltk/install/bin/fltk-config --version
```

Ожидаемый вывод:

```text
1.4.4
```

### 1.2. Скрипт сборки FLTK

Файл `scripts/build_fltk.sh`:

- скачивает архив FLTK по URL из переменной `FLTK_SOURCES`;
- распаковывает его в `assets/fltk/src`;
- собирает FLTK через CMake;
- устанавливает результат в `assets/fltk/install`.

Скрипт нужен только для полной пересборки FLTK. Если каталог `assets/fltk/install` уже есть, запускать его не нужно.

### 1.3. Переменные окружения

В проекте есть два файла:

- `.env` — содержит `FLTK_SOURCES`;
- `.envrc` — настройка для `direnv`.

`.envrc`:

```bash
watch_file .env
dotenv .env

export fluid="${PWD}/assets/fltk/install/bin/fluid"
export FLTK_CONFIG="${PWD}/assets/fltk/install/bin/fltk-config"
export PATH="${PWD}/assets/fltk/install/bin:${PATH}"
```

Если используется `direnv`, достаточно выполнить:

```bash
direnv allow
```

Если `direnv` не используется, переменные можно выставить вручную:

```bash
export FLTK_CONFIG="$PWD/assets/fltk/install/bin/fltk-config"
export PATH="$PWD/assets/fltk/install/bin:$PATH"
```

### 1.4. Makefile

`Makefile` автоматизирует сборку:

| Цель | Что делает |
|---|---|
| `make build-fltk` | Полная пересборка FLTK из исходников |
| `make fluid-compile` | Генерирует `ui.cxx` и `ui.h` из `src/ui.fl` |
| `make compile` | Генерирует код FLUID и собирает `bin/clock` |
| `make run` | Собирает и запускает приложение |
| `make clean` | Удаляет `bin/clock`, `src/ui.cxx`, `src/ui.h` |

Основные переменные:

```make
FLTK_CONFIG ?= $(CURDIR)/assets/fltk/install/bin/fltk-config
FLUID       ?= $(CURDIR)/assets/fltk/install/bin/fluid
TARGET      := bin/clock
SRCS        := src/ui.cxx
```

### 1.5. VS Code

В `.vscode/c_cpp_properties.json` уже добавлен путь к заголовкам FLTK:

```text
${workspaceFolder}/assets/fltk/install/include
```

Это нужно для подсветки и автодополнения C++ в VS Code.

### 1.6. .gitignore

В `.gitignore` уже исключены:

```text
assets
bin
ui.h
ui.cxx
```

То есть собранный FLTK, бинарник и сгенерированные FLUID-файлы не попадают в Git.

---

## 2. Структура проекта

```text
task_1/
├── assets/
│   └── fltk/
│       ├── src/
│       ├── build/
│       └── install/
├── bin/
│   └── clock                  # собранное приложение
├── scripts/
│   └── build_fltk.sh          # сборка FLTK
├── src/
│   ├── ui.fl                  # исходник интерфейса для FLUID
│   ├── ui.cxx                 # сгенерирован FLUID
│   └── ui.h                   # сгенерирован FLUID
├── .env
├── .envrc
├── .gitignore
├── Makefile
├── README.md
└── readme_lazy.md
```

Главный исходник интерфейса — **`src/ui.fl`**. Файлы `src/ui.cxx` и `src/ui.h` генерируются автоматически, вручную их редактировать не нужно.

---

## 3. Сборка и запуск

### Если FLTK уже собран

```bash
make run
```

Или по шагам:

```bash
make compile
./bin/clock
```

### Полная пересборка приложения

```bash
make clean
make run
```

### Пересборка только FLTK

Нужна только если повреждён или удалён каталог `assets/fltk/install`:

```bash
direnv allow
make build-fltk
```

Для этого должна быть задана переменная `FLTK_SOURCES` из `.env`.

---

## 4. Что делает программа

Программа создаёт одно квадратное окно `600×600` и рисует на нём 12-часовой циферблат.

### 4.1. Внутренний квадрат

- отступ от края окна: `75` пикселей;
- сторона внутреннего квадрата: `450` пикселей;
- координаты квадрата: от `(75, 75)` до `(525, 525)`.

Для наглядности квадрат обведён тонкой рамкой `Fl_Box` с типом `FL_BORDER_FRAME`.

### 4.2. Расположение цифр

На каждой стороне внутреннего квадрата находится по три цифры. Движение — по часовой стрелке, `12` — сверху по центру.

```text
+-----------------------------+
|  11        12        1      |
|                             |
|  10                  2      |
|                             |
|   9      Roman      3      |
|                             |
|   8                  4      |
|                             |
|   7         6        5      |
+-----------------------------+
```

Координаты кнопок:

| Час | X | Y |
|---:|---:|---:|
| 1 | 420 | 45 |
| 2 | 495 | 120 |
| 3 | 495 | 270 |
| 4 | 495 | 420 |
| 5 | 420 | 495 |
| 6 | 270 | 495 |
| 7 | 120 | 495 |
| 8 | 45 | 420 |
| 9 | 45 | 270 |
| 10 | 45 | 120 |
| 11 | 120 | 45 |
| 12 | 270 | 45 |

Размер каждой кнопки — `60×60`.

### 4.3. Кнопки часов

В `src/ui.fl` созданы 12 кнопок:

```text
Hour1, Hour2, Hour3, Hour4, Hour5, Hour6,
Hour7, Hour8, Hour9, Hour10, Hour11, Hour12
```

У каждой кнопки:

- `box(FL_NO_BOX)` — кнопка без рамки;
- `clear_visible_focus()` — без пунктирного прямоугольника фокуса;
- `labelfont(1)` — жирный шрифт Helvetica;
- `labelsize(26)` — крупные цифры;
- координаты `xywh`, заданные по периметру квадрата.

### 4.4. Переключатель Roman

В центре квадрата находится:

```text
Fl_Light_Button *SelectRome
```

Её состояние определяет, какие цифры показывать:

- выключена (`value() == 0`) — арабские `1…12`;
- включена (`value() == 1`) — римские `I…XII`.

`Fl_Light_Button` по умолчанию является toggle-кнопкой, поэтому она сохраняет состояние после нажатия.

---

## 5. Логика переключения цифр

При переключении `SelectRome` вызывается функция `select_rome_cb`.

Она определена прямо в `src/ui.fl` и после генерации попадает в `src/ui.cxx`:

```cpp
void select_rome_cb(Fl_Widget *w, void *) {
  static const char *const arabic[12] = {
    "1", "2", "3", "4", "5", "6",
    "7", "8", "9", "10", "11", "12"
  };
  static const char *const roman[12] = {
    "I", "II", "III", "IV", "V", "VI",
    "VII", "VIII", "IX", "X", "XI", "XII"
  };

  Fl_Light_Button *select = (Fl_Light_Button *)w;

  Fl_Button *hours[12] = {
    Hour1, Hour2, Hour3, Hour4, Hour5, Hour6,
    Hour7, Hour8, Hour9, Hour10, Hour11, Hour12
  };

  const char *const *labels = select->value() ? roman : arabic;

  for (int i = 0; i < 12; ++i) {
    hours[i]->label(labels[i]);
    hours[i]->redraw();
  }
}
```

Почему сделано именно так:

- `Fl_Light_Button` хранит состояние в `value()`;
- `Fl_Button::label(const char *)` не копирует строку, а запоминает указатель;
- массивы `arabic` и `roman` статические, поэтому строки живут всё время работы программы;
- если бы подписи создавались динамически, нужно было бы использовать `copy_label()`.

---

## 6. Почему используется FLUID

По заданию интерфейс должен быть сделан через FLTK, а в проекте используется именно FLUID-файл `src/ui.fl`.

Рабочий процесс:

1. Открыть `src/ui.fl` в FLUID:

   ```bash
   ./assets/fltk/install/bin/fluid src/ui.fl
   ```

2. Изменить интерфейс в визуальном редакторе.
3. Сохранить `.fl`.
4. Выполнить:

   ```bash
   make compile
   ```

FLUID заново создаст `src/ui.cxx` и `src/ui.h`.

Преимущества такого подхода:

- интерфейс хранится в одном `.fl`-файле;
- координаты и свойства виджетов видно в одном месте;
- не нужно вручную писать создание 12 кнопок;
- проще менять внешний вид перед сдачей.

---

## 7. Соответствие заданию

| Требование | Реализация |
|---|---|
| Графический интерфейс | FLTK 1.4.4 |
| Однооконное приложение | Одно `Fl_Double_Window` |
| Квадратное окно | `600×600`, фиксированный размер |
| 12 кнопок `Fl_Button` | `Hour1`…`Hour12` |
| Кнопки без рамок | `box(FL_NO_BOX)` |
| Цифры по периметру малого квадрата | Внутренний квадрат `450×450`, по 3 цифры на сторону |
| Арабские цифры `1…12` | Массив `arabic` |
| Римские цифры `I…XII` | Массив `roman` |
| Переключатель `Fl_Light_Button *SelectRome` | `SelectRome` в центре |
| Использование FLUID | Интерфейс создаётся из `src/ui.fl` |

---

## 8. Проверка работоспособности

Сборка:

```bash
make clean
make compile
```

Запуск:

```bash
make run
```

Что проверить:

1. Окно квадратное.
2. Внутри виден малый квадрат.
3. По периметру стоят 12 цифр.
4. У кнопок нет рамок.
5. `12` находится сверху по центру.
6. `3` справа, `6` снизу, `9` слева.
7. Нажатие на `Roman` переключает цифры на `I…XII`.
8. Повторное нажатие возвращает `1…12`.
9. Окно не должно изменять размер: он зафиксирован через `size_range`.

---

## 9. Частые проблемы

### `fluid: command not found`

Makefile использует FLUID по абсолютному пути:

```make
FLUID ?= $(CURDIR)/assets/fltk/install/bin/fluid
```

Поэтому `make compile` должен работать даже без `direnv`. Если запускается `fluid` вручную, используйте полный путь:

```bash
./assets/fltk/install/bin/fluid src/ui.fl
```

### `fltk-config: command not found`

Скорее всего, не выполнен `direnv allow` или отсутствует `assets/fltk/install`.

Проверьте:

```bash
ls assets/fltk/install/bin/fltk-config
```

Если файла нет — соберите FLTK:

```bash
direnv allow
make build-fltk
```

### `src/ui.cxx: No such file or directory`

Сначала нужно сгенерировать код из `.fl`:

```bash
make fluid-compile
```

Или сразу:

```bash
make compile
```

### Изменения в `src/ui.cxx` пропали

Так и должно быть. `src/ui.cxx` — генерируемый файл. Все изменения нужно делать в `src/ui.fl`, после чего выполнять `make compile`.

### Окно не появляется

Проверьте, что программа запускается в графической сессии. На Linux должны быть доступны `DISPLAY` или `WAYLAND_DISPLAY`.

---

## 10. Полезные ссылки по коду

- `src/ui.fl` — интерфейс и callback.
- `Makefile` — сборка.
- `scripts/build_fltk.sh` — сборка FLTK.
- `readme_lazy.md` — быстрые способы изменить внешний вид работы.
