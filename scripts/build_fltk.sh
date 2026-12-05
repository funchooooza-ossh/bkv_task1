#!/usr/bin/env bash
urlencode_url() {
  local raw="$1"
  local i char out=""
  local old_lc="${LC_ALL:-}"

  # Побайтовая обработка в байтовой локали C
  export LC_ALL=C
  for (( i = 0; i < ${#raw}; i++ )); do
    char="${raw:i:1}"
    case "$char" in
      ' ')
        out+='%20'
        ;;
      [a-zA-Z0-9.~_/-] | ':' | '/' | '?' | '#' | '[' | ']' | '@' | '!' | '$' | '&' | "'" | '(' | ')' | '*' | '+' | ',' | ';' | '=' | '%')
        out+="$char"
        ;;
      *)
        out+=$(printf '%%%02X' "'$char")
        ;;
    esac
  done

  if [[ -n "$old_lc" ]]; then
    export LC_ALL="$old_lc"
  else
    unset LC_ALL
  fi

  printf '%s\n' "$out"
}


set -euo pipefail

if [[ -z "${FLTK_SOURCES:-}" ]]; then
  echo "Ошибка: переменная окружения FLTK_SOURCES не задана." >&2
  exit 1
fi

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ASSETS_DIR="${ROOT_DIR}/assets"
FLTK_ROOT="${ASSETS_DIR}/fltk"
SRC_DIR="${FLTK_ROOT}/src"
BUILD_DIR="${FLTK_ROOT}/build"
INSTALL_DIR="${FLTK_ROOT}/install"
BIN_DIR="${ROOT_DIR}/bin"
ARCHIVE_PATH="${ASSETS_DIR}/fltk.tar.bz2"

mkdir -p "$ASSETS_DIR" "$SRC_DIR" "$BUILD_DIR" "$INSTALL_DIR" "$BIN_DIR"

echo "[1/4] Скачиваем исходники из FLTK_SOURCES в ${ARCHIVE_PATH}..."
ENCODED_URL="$(urlencode_url "$FLTK_SOURCES")"
curl -fL --progress-bar "$ENCODED_URL" -o "$ARCHIVE_PATH"

echo "[2/4] Распаковываем архив в ${SRC_DIR}..."
rm -rf "${SRC_DIR:?}"/*
tar -xjf "$ARCHIVE_PATH" -C "$SRC_DIR" --strip-components=1

echo "[3/4] Конфигурируем и собираем FLTK..."
cmake -S "$SRC_DIR" -B "$BUILD_DIR" \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INSTALL_PREFIX="$INSTALL_DIR" \
  -DFLTK_BUILD_FLUID=ON \
  -DFLTK_BUILD_TEST=OFF

cmake --build "$BUILD_DIR" -j"$(nproc)"

echo "[4/4] Устанавливаем заголовки, библиотеки и fluid в ${INSTALL_DIR}..."
cmake --install "$BUILD_DIR"

echo "Готово!"
echo "fluid доступен по пути: ${INSTALL_DIR}/bin/fluid"
echo "fltk-config доступен по пути: ${INSTALL_DIR}/bin/fltk-config"