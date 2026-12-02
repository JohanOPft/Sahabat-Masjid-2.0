#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$ROOT_DIR/backend"
FRONTEND_DIR="$ROOT_DIR/frontend"
BACKEND_PID=""

cleanup() {
  if [[ -n "$BACKEND_PID" ]] && kill -0 "$BACKEND_PID" 2>/dev/null; then
    kill "$BACKEND_PID" 2>/dev/null || true
    wait "$BACKEND_PID" 2>/dev/null || true
  fi
}
trap cleanup EXIT
trap 'exit 130' INT TERM

for command_name in python3 flutter curl; do
  if ! command -v "$command_name" >/dev/null 2>&1; then
    echo "Perintah '$command_name' belum terpasang atau tidak ada di PATH."
    exit 1
  fi
done

if [[ -f "$ROOT_DIR/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$ROOT_DIR/.env"
  set +a
fi

export DB_HOST="${DB_HOST:-127.0.0.1}"
export DB_PORT="${DB_PORT:-3306}"
export DB_NAME="${DB_NAME:-sahabat_masjid}"
export DB_USER="${DB_USER:-sahabat_app}"
export DJANGO_DEBUG="${DJANGO_DEBUG:-True}"

if [[ -z "${DB_PASSWORD:-}" ]]; then
  if [[ ! -t 0 ]]; then
    echo "DB_PASSWORD belum diisi. Isi di .env, lalu jalankan lagi."
    exit 1
  fi
  read -r -s -p "Password MariaDB untuk $DB_USER: " DB_PASSWORD
  echo
  if [[ -z "$DB_PASSWORD" ]]; then
    echo "Password tidak boleh kosong."
    exit 1
  fi
  export DB_PASSWORD
fi

if [[ ! -x "$BACKEND_DIR/.venv/bin/python" ]]; then
  echo "Menyiapkan virtual environment backend..."
  python3 -m venv "$BACKEND_DIR/.venv"
  "$BACKEND_DIR/.venv/bin/pip" install -r "$BACKEND_DIR/requirements.txt"
fi

if [[ ! -f "$FRONTEND_DIR/.dart_tool/package_config.json" ]]; then
  echo "Mengunduh dependensi Flutter..."
  (cd "$FRONTEND_DIR" && flutter pub get)
fi

echo "Memeriksa database, menerapkan migrasi, dan memastikan data awal tersedia..."
(
  cd "$BACKEND_DIR"
  .venv/bin/python manage.py migrate --noinput
  .venv/bin/python manage.py seed_initial_data
)

check_port_free() {
  local port="$1"
  if python3 - "$port" <<'PY'
import socket
import sys

with socket.socket() as sock:
    sock.settimeout(0.2)
    sys.exit(0 if sock.connect_ex(("127.0.0.1", int(sys.argv[1]))) != 0 else 1)
PY
  then
    return 0
  fi
  echo "Port $port sedang digunakan. Tutup server lama (Ctrl+C), lalu jalankan ./start.sh lagi."
  exit 1
}

check_port_free 8000
check_port_free 5000

echo "Menjalankan backend di http://localhost:8000 ..."
(cd "$BACKEND_DIR" && exec .venv/bin/python manage.py runserver 0.0.0.0:8000) &
BACKEND_PID=$!

echo "Menunggu backend siap..."
ready=false
for _ in $(seq 1 30); do
  if curl --silent --fail http://127.0.0.1:8000/api/health/ >/dev/null; then
    ready=true
    break
  fi
  if ! kill -0 "$BACKEND_PID" 2>/dev/null; then
    echo "Backend berhenti. Periksa konfigurasi MariaDB dan kredensial di .env."
    exit 1
  fi
  sleep 1
done

if [[ "$ready" != true ]]; then
  echo "Backend belum siap. Pastikan MariaDB hidup dan database dapat diakses."
  exit 1
fi

echo "Backend siap. Menjalankan aplikasi di http://localhost:5000 ..."
cd "$FRONTEND_DIR"
flutter run -d web-server \
  --web-hostname 0.0.0.0 \
  --web-port 5000 \
  --dart-define=API_BASE_URL=http://127.0.0.1:8000
