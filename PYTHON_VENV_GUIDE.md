# Python Virtual Environment Services Guide

This guide shows different approaches for running Python applications with virtual environments as systemd services.

## Method 1: Using Pre-Command (Recommended)

This is the cleanest approach - activate the venv before running the command:

```bash
sudo ./create-systemd-service.sh \
  -n flask-app \
  -c "python3 app.py" \
  -u www-data \
  -w /var/www/flask-app \
  -p ". venv/bin/activate" \
  -e -s
```

**Generated service snippet:**
```ini
[Service]
ExecStartPre=. venv/bin/activate
ExecStart=python3 app.py
```

## Method 2: Using Direct Path to Python

Skip activation and use the venv Python directly:

```bash
sudo ./create-systemd-service.sh \
  -n flask-app \
  -c "/var/www/flask-app/venv/bin/python app.py" \
  -u www-data \
  -w /var/www/flask-app \
  -e -s
```

**Pros:** Simple, no activation needed
**Cons:** Must use absolute path

## Method 3: Shell Wrapper for Complex Setup

For complex venv setups or multiple commands:

```bash
sudo ./create-systemd-service.sh \
  -n django-app \
  -c "source venv/bin/activate && python manage.py migrate && gunicorn myproject.wsgi:application" \
  -u www-data \
  -w /var/www/django-app \
  --shell \
  -e -s
```

## Method 4: Multiple Pre-Commands

For apps needing setup steps:

```bash
sudo ./create-systemd-service.sh \
  -n webapp \
  -c "python app.py" \
  -u www-data \
  -w /var/www/webapp \
  -p ". venv/bin/activate" \
  -p "python manage.py collectstatic --noinput" \
  -p "python manage.py migrate --noinput" \
  -e -s
```

## Real-World Examples

### Flask with Gunicorn

```bash
sudo ./create-systemd-service.sh \
  -n flask-prod \
  -c "gunicorn --bind 0.0.0.0:8000 --workers 4 wsgi:app" \
  -u www-data \
  -w /var/www/flask-app \
  -p ". venv/bin/activate" \
  -E "FLASK_ENV=production" \
  -E "DATABASE_URL=postgresql://localhost/mydb" \
  -r always \
  -e -s
```

### Django with uWSGI

```bash
sudo ./create-systemd-service.sh \
  -n django-uwsgi \
  -c "uwsgi --ini uwsgi.ini" \
  -u django \
  -w /var/www/django-app \
  -p ". venv/bin/activate" \
  -E "DJANGO_SETTINGS_MODULE=myproject.settings.production" \
  -r always \
  -e -s
```

### FastAPI with Uvicorn

```bash
sudo ./create-systemd-service.sh \
  -n fastapi-app \
  -c "uvicorn main:app --host 0.0.0.0 --port 8000 --workers 4" \
  -u fastapi \
  -w /var/www/fastapi-app \
  -p ". venv/bin/activate" \
  -E "PYTHONPATH=/var/www/fastapi-app" \
  -E "ENV=production" \
  -r always \
  -e -s
```

### Celery Worker

```bash
sudo ./create-systemd-service.sh \
  -n celery-worker \
  -c "celery -A myproject worker --loglevel=info --concurrency=4" \
  -u celery \
  -w /var/www/myproject \
  -p ". venv/bin/activate" \
  -E "CELERY_BROKER_URL=redis://localhost:6379/0" \
  -E "C_FORCE_ROOT=true" \
  -r always \
  -e -s
```

### Celery Beat Scheduler

```bash
sudo ./create-systemd-service.sh \
  -n celery-beat \
  -c "celery -A myproject beat --loglevel=info" \
  -u celery \
  -w /var/www/myproject \
  -p ". venv/bin/activate" \
  -E "CELERY_BROKER_URL=redis://localhost:6379/0" \
  -r always \
  -e -s
```

### Streamlit Dashboard

```bash
sudo ./create-systemd-service.sh \
  -n streamlit-dashboard \
  -c "streamlit run dashboard.py --server.port=8501 --server.address=0.0.0.0" \
  -u streamlit \
  -w /opt/streamlit-app \
  -p ". venv/bin/activate" \
  -E "STREAMLIT_SERVER_HEADLESS=true" \
  -r always \
  -e -s
```

### Jupyter Notebook Server

```bash
sudo ./create-systemd-service.sh \
  -n jupyter \
  -c "jupyter notebook --ip=0.0.0.0 --port=8888 --no-browser --allow-root" \
  -u jupyter \
  -w /home/jupyter/notebooks \
  -p ". /home/jupyter/venv/bin/activate" \
  -E "JUPYTER_CONFIG_DIR=/home/jupyter/.jupyter" \
  -r on-failure \
  -e -s
```

## Conda Environments

For conda environments, use shell wrapper:

```bash
sudo ./create-systemd-service.sh \
  -n ml-service \
  -c "python serve.py" \
  -u mluser \
  -w /opt/ml-service \
  -p "source /opt/conda/etc/profile.d/conda.sh" \
  -p "conda activate myenv" \
  --shell \
  -E "MODEL_PATH=/opt/models" \
  -r on-failure \
  -e -s
```

## Poetry Environments

For projects using Poetry:

```bash
sudo ./create-systemd-service.sh \
  -n poetry-app \
  -c "poetry run python app.py" \
  -u www-data \
  -w /var/www/poetry-app \
  -r always \
  -e -s
```

Or activate the Poetry venv:

```bash
sudo ./create-systemd-service.sh \
  -n poetry-app \
  -c "python app.py" \
  -u www-data \
  -w /var/www/poetry-app \
  -p ". \$(poetry env info --path)/bin/activate" \
  --shell \
  -r always \
  -e -s
```

## Pipenv Environments

```bash
sudo ./create-systemd-service.sh \
  -n pipenv-app \
  -c "pipenv run python app.py" \
  -u www-data \
  -w /var/www/pipenv-app \
  -r always \
  -e -s
```

## Common Environment Variables for Python Apps

```bash
# Flask
-E "FLASK_APP=app.py" \
-E "FLASK_ENV=production" \
-E "SECRET_KEY=your-secret-key"

# Django
-E "DJANGO_SETTINGS_MODULE=myproject.settings.production" \
-E "SECRET_KEY=your-secret-key" \
-E "ALLOWED_HOSTS=example.com,www.example.com"

# General Python
-E "PYTHONPATH=/var/www/myapp" \
-E "PYTHONUNBUFFERED=1" \
-E "PYTHON_ENV=production"

# Database
-E "DATABASE_URL=postgresql://user:pass@localhost/dbname" \
-E "REDIS_URL=redis://localhost:6379/0"

# Logging
-E "LOG_LEVEL=INFO" \
-E "LOG_FILE=/var/log/myapp/app.log"
```

## Troubleshooting

### Venv Activation Fails

If `. venv/bin/activate` doesn't work, try:
1. Use absolute path: `. /var/www/app/venv/bin/activate`
2. Use direct Python path: `/var/www/app/venv/bin/python app.py`
3. Check venv exists: `ls -la /var/www/app/venv/bin/`

### Python Not Found

```bash
# Check which python is used
ExecStartPre=/bin/bash -c 'which python'

# Or use absolute path
ExecStart=/var/www/app/venv/bin/python app.py
```

### Module Not Found

Ensure PYTHONPATH is set:
```bash
-E "PYTHONPATH=/var/www/myapp:/var/www/myapp/src"
```

### Permission Issues

```bash
# Ensure user owns the venv
sudo chown -R www-data:www-data /var/www/app/venv

# Check working directory permissions
sudo chown -R www-data:www-data /var/www/app
```

## Best Practices

1. **Use absolute paths** in commands when possible
2. **Set PYTHONUNBUFFERED=1** for real-time logging
3. **Create dedicated users** for each service
4. **Use production WSGI servers** (gunicorn, uwsgi, uvicorn) not development servers
5. **Set proper restart policies** (`always` for critical services)
6. **Configure logging** to `/var/log/` with proper rotation
7. **Use environment files** for many variables:
   ```bash
   -E "EnvironmentFile=/etc/myapp/environment"
   ```
8. **Test services** before enabling on boot
9. **Monitor logs** with `journalctl -u SERVICE_NAME -f`
10. **Keep venvs separate** - one venv per service

## Alternative: systemd Environment Files

For many environment variables, create a file:

```bash
# /etc/myapp/environment
FLASK_ENV=production
DATABASE_URL=postgresql://localhost/mydb
SECRET_KEY=your-secret-key
LOG_LEVEL=INFO
```

Then manually add to service file:
```ini
[Service]
EnvironmentFile=/etc/myapp/environment
```

Or modify the script to support `--env-file` option!
