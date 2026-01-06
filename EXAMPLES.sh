#!/bin/bash
# Examples of using create-systemd-service.sh with pre-commands and environment variables

# Example 1: Python Flask app with virtualenv
# The venv activation is handled as a pre-command
sudo ./create-systemd-service.sh \
  -n flask-app \
  -c "python3 app.py" \
  -u www-data \
  -w /var/www/flask-app \
  -p ". venv/bin/activate" \
  -E "FLASK_ENV=production" \
  -E "FLASK_APP=app.py" \
  -r on-failure \
  -e -s

# Example 2: Django app with virtualenv and database checks
sudo ./create-systemd-service.sh \
  -n django-app \
  -c "gunicorn myproject.wsgi:application --bind 127.0.0.1:8000 --workers 4" \
  -u www-data \
  -w /var/www/django-app \
  -p ". venv/bin/activate" \
  -p "python manage.py migrate --noinput" \
  -E "DJANGO_SETTINGS_MODULE=myproject.settings.production" \
  -E "SECRET_KEY=your-secret-key" \
  -r always \
  -e -s

# Example 3: Node.js app with NVM (using shell wrapper)
# Shell wrapper is needed for complex sourcing
sudo ./create-systemd-service.sh \
  -n nodejs-app \
  -c "source ~/.nvm/nvm.sh && nvm use 18 && node server.js" \
  -u nodeuser \
  -w /opt/nodejs-app \
  -E "NODE_ENV=production" \
  -E "PORT=3000" \
  --shell \
  -r always \
  -e -s

# Example 4: Service with directory creation and permission setup
sudo ./create-systemd-service.sh \
  -n myapp \
  -c "/usr/local/bin/myapp" \
  -u myappuser \
  -w /var/lib/myapp \
  -p "mkdir -p /var/log/myapp" \
  -p "mkdir -p /var/run/myapp" \
  -p "chown myappuser:myappuser /var/log/myapp /var/run/myapp" \
  -E "LOG_DIR=/var/log/myapp" \
  -E "PID_FILE=/var/run/myapp/myapp.pid" \
  -r on-failure \
  -e -s

# Example 5: Ruby on Rails with rbenv
sudo ./create-systemd-service.sh \
  -n rails-app \
  -c "bundle exec puma -C config/puma.rb" \
  -u deploy \
  -w /var/www/rails-app \
  -p "source ~/.rbenv/init" \
  -p "rbenv shell 3.2.0" \
  -E "RAILS_ENV=production" \
  -E "RACK_ENV=production" \
  --shell \
  -r always \
  -e -s

# Example 6: Python app with conda environment
sudo ./create-systemd-service.sh \
  -n ml-service \
  -c "python serve.py" \
  -u mluser \
  -w /opt/ml-service \
  -p "source /opt/conda/etc/profile.d/conda.sh" \
  -p "conda activate mlenv" \
  -E "MODEL_PATH=/opt/models" \
  --shell \
  -r on-failure \
  -e -s

# Example 7: Backup service with complex shell commands
sudo ./create-systemd-service.sh \
  -n backup-service \
  -c "cd /data && tar czf /backups/backup-\$(date +%Y%m%d-%H%M%S).tar.gz * && find /backups -mtime +7 -delete" \
  -u backup \
  -w /data \
  -p "mkdir -p /backups" \
  -E "BACKUP_DIR=/backups" \
  --shell \
  -r on-failure \
  -e

# Example 8: Service with AWS credentials setup
sudo ./create-systemd-service.sh \
  -n s3-sync \
  -c "aws s3 sync /data s3://mybucket/data --delete" \
  -u s3user \
  -w /data \
  -E "AWS_ACCESS_KEY_ID=your-key-id" \
  -E "AWS_SECRET_ACCESS_KEY=your-secret-key" \
  -E "AWS_DEFAULT_REGION=us-east-1" \
  -r on-failure \
  -e

# Example 9: Go service with environment setup
sudo ./create-systemd-service.sh \
  -n go-api \
  -c "/usr/local/bin/go-api" \
  -u gouser \
  -w /opt/go-api \
  -E "GO_ENV=production" \
  -E "DATABASE_URL=postgres://user:pass@localhost/db" \
  -E "API_KEY=secret-key" \
  -r always \
  -e -s

# Example 10: FastAPI with uvicorn in virtualenv
sudo ./create-systemd-service.sh \
  -n fastapi-app \
  -c "uvicorn main:app --host 0.0.0.0 --port 8000 --workers 4" \
  -u www-data \
  -w /var/www/fastapi-app \
  -p ". venv/bin/activate" \
  -E "PYTHONPATH=/var/www/fastapi-app" \
  -E "APP_ENV=production" \
  -r always \
  -e -s

# Example 11: Service with database wait
sudo ./create-systemd-service.sh \
  -n webapp \
  -c "python app.py" \
  -u www-data \
  -w /var/www/webapp \
  -p ". venv/bin/activate" \
  -p "python -c 'import psycopg2; conn = psycopg2.connect(\"dbname=mydb\"); conn.close()'" \
  -E "DATABASE_URL=postgresql://localhost/mydb" \
  -r on-failure \
  -e -s

# Example 12: Service with cleanup on start
sudo ./create-systemd-service.sh \
  -n worker \
  -c "python worker.py" \
  -u worker \
  -w /opt/worker \
  -p ". venv/bin/activate" \
  -p "rm -f /tmp/worker.sock" \
  -p "rm -f /var/run/worker.pid" \
  -E "WORKER_QUEUE=default" \
  -r always \
  -e -s

# Example 13: Celery worker with virtualenv
sudo ./create-systemd-service.sh \
  -n celery-worker \
  -c "celery -A myproject worker --loglevel=info" \
  -u celery \
  -w /var/www/myproject \
  -p ". venv/bin/activate" \
  -E "CELERY_BROKER_URL=redis://localhost:6379/0" \
  -E "CELERY_RESULT_BACKEND=redis://localhost:6379/0" \
  -r always \
  -e -s

# Example 14: Custom script with logging setup
sudo ./create-systemd-service.sh \
  -n monitor \
  -c "/opt/scripts/monitor.sh" \
  -u monitor \
  -w /opt/scripts \
  -p "mkdir -p /var/log/monitor" \
  -p "touch /var/log/monitor/monitor.log" \
  -p "chown monitor:monitor /var/log/monitor/monitor.log" \
  -E "LOG_FILE=/var/log/monitor/monitor.log" \
  -E "CHECK_INTERVAL=60" \
  -r always \
  -e -s

# Example 15: Streamlit app with virtualenv
sudo ./create-systemd-service.sh \
  -n streamlit-app \
  -c "streamlit run app.py --server.port=8501 --server.address=0.0.0.0" \
  -u streamlit \
  -w /var/www/streamlit-app \
  -p ". venv/bin/activate" \
  -E "STREAMLIT_SERVER_HEADLESS=true" \
  -E "STREAMLIT_SERVER_ENABLE_CORS=false" \
  -r always \
  -e -s
