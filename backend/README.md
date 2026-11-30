# Backend Sahabat Masjid

## Jalankan

```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
.venv/bin/python manage.py makemigrations
.venv/bin/python manage.py migrate
.venv/bin/python manage.py seed_initial_data
.venv/bin/python manage.py runserver 0.0.0.0:8000
```

Konfigurasi MariaDB dan secret dapat diatur melalui environment variables dari `.env.example`.

## Endpoint utama

- `GET /api/health/`
- `POST /api/v1/auth/token/`
- `POST /api/v1/auth/token/refresh/`
- `POST /api/v1/auth/logout/` (kirim refresh token untuk mencabut sesi)
- `GET, POST /api/v1/activities/`
- `GET, POST /api/v1/donations/` (khusus staff; pembatalan melalui `POST /{id}/cancel/`)
- `GET, POST /api/v1/expenses/` (khusus staff; pembatalan melalui `POST /{id}/cancel/`)
- `GET, POST /api/v1/donation-confirmations/` (pengiriman publik, daftar untuk staff)
- `POST /api/v1/donation-confirmations/{id}/approve/`
- `POST /api/v1/donation-confirmations/{id}/reject/`
- `GET /api/v1/cash/` (saldo dan buku kas untuk staff)
- `GET, POST /api/v1/reports/`
- `GET /api/v1/reports/public/` (hanya laporan terbit)
- `POST /api/v1/reports/{id}/approve/`
- `POST /api/v1/reports/{id}/publish/`
- `GET, PUT, PATCH /api/v1/mosque-profile/`

## Tes

```bash
.venv/bin/python manage.py check --settings=config.test_settings
.venv/bin/python manage.py makemigrations --check --dry-run --settings=config.test_settings
.venv/bin/python manage.py test tests.test_health_auth tests.test_financial_workflows --settings=config.test_settings
```
