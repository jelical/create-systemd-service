# Systemd Service Creator

A bash script to easily create systemd service files from arbitrary command lines.

## Features

- 🚀 Create systemd services from any command
- 🔧 Configurable user, working directory, and restart policies
- ⚡ **Pre-command support** for setup tasks (venv activation, directory creation, etc.)
- 🌍 **Environment variable** configuration
- 🐚 **Shell wrapper** mode for complex commands with pipes and operators
- 🔐 Security-focused with optional hardening settings
- 📝 Well-documented with helpful output
- ✅ Optional auto-enable and auto-start
- 🎨 Color-coded output for easy reading

## Prerequisites

- Linux system with systemd
- Root/sudo access
- Bash 4.0+

## Installation

```bash
# Download the script
curl -O https://example.com/create-systemd-service.sh

# Or if you have it locally:
chmod +x create-systemd-service.sh

# Move to a convenient location (optional)
sudo mv create-systemd-service.sh /usr/local/bin/create-systemd-service
```

## Usage

```bash
sudo ./create-systemd-service.sh -n SERVICE_NAME -c "COMMAND" [options]
```

### Required Arguments

- `-n, --name NAME` - Service name (without .service extension)
- `-c, --command "COMMAND"` - Full command to execute

### Optional Arguments

- `-d, --description "DESC"` - Service description
- `-w, --working-dir PATH` - Working directory (default: current directory)
- `-u, --user USERNAME` - User to run service as (default: root)
- `-r, --restart POLICY` - Restart policy (default: on-failure)
  - Options: `no`, `on-success`, `on-failure`, `on-abnormal`, `on-watchdog`, `on-abort`, `always`
- `-p, --pre-command "CMD"` - Command to run before main command (can be used multiple times)
- `-E, --env "KEY=VALUE"` - Environment variable (can be used multiple times)
- `--shell` - Run command through bash shell (for pipes, &&, ||, etc.)
- `-e, --enable` - Enable service to start on boot
- `-s, --start` - Start service immediately after creation
- `-h, --help` - Show help message

## Examples

### 1. Python Web Application with Virtual Environment

```bash
sudo ./create-systemd-service.sh \
  -n flask-app \
  -c "python3 app.py" \
  -u www-data \
  -w /var/www/flask-app \
  -p ". venv/bin/activate" \
  -E "FLASK_ENV=production" \
  -E "DATABASE_URL=postgresql://localhost/mydb" \
  -e -s
```

### 2. Node.js Application

```bash
sudo ./create-systemd-service.sh \
  -n nodejs-api \
  -c "/usr/bin/node server.js" \
  -u nodeuser \
  -w /opt/nodejs-api \
  -d "Node.js API Service" \
  -E "NODE_ENV=production" \
  -E "PORT=3000" \
  -r always \
  -e -s
```

### 3. Docker Container

```bash
sudo ./create-systemd-service.sh \
  -n my-container \
  -c "docker run --rm --name my-container -p 8080:80 nginx:latest" \
  -r always \
  -e
```

### 4. Service with Pre-Setup Commands

```bash
sudo ./create-systemd-service.sh \
  -n webapp \
  -c "python app.py" \
  -u www-data \
  -w /var/www/webapp \
  -p "mkdir -p /var/log/webapp" \
  -p "chown www-data:www-data /var/log/webapp" \
  -p ". venv/bin/activate" \
  -E "LOG_DIR=/var/log/webapp" \
  -r on-failure \
  -e -s
```

### 5. Complex Shell Command

```bash
sudo ./create-systemd-service.sh \
  -n backup \
  -c "cd /data && tar czf /backups/backup-\$(date +%Y%m%d).tar.gz * && aws s3 cp ..." \
  --shell \
  -r on-failure
```

### 6. Django with Gunicorn

```bash
sudo ./create-systemd-service.sh \
  -n django-app \
  -c "gunicorn myproject.wsgi:application --bind 127.0.0.1:8000 --workers 4" \
  -u www-data \
  -w /var/www/django-app \
  -p ". venv/bin/activate" \
  -E "DJANGO_SETTINGS_MODULE=myproject.settings.production" \
  -E "SECRET_KEY=your-secret-key" \
  -r always \
  -e -s
```

### 7. Monitoring Script

```bash
sudo ./create-systemd-service.sh \
  -n monitor \
  -c "/opt/scripts/monitor.sh --interval 60" \
  -w /opt/scripts \
  -u monitor \
  -r always \
  -e -s
```

### 8. Gunicorn WSGI Server

```bash
sudo ./create-systemd-service.sh \
  -n gunicorn-app \
  -c "gunicorn --bind 127.0.0.1:8000 --workers 4 wsgi:application" \
  -u www-data \
  -w /var/www/myapp \
  -p ". venv/bin/activate" \
  -E "PYTHONPATH=/var/www/myapp" \
  -r always \
  -e -s
```

## Managing Your Service

After creating the service, use these systemd commands:

```bash
# Check service status
systemctl status SERVICE_NAME.service

# Start the service
systemctl start SERVICE_NAME.service

# Stop the service
systemctl stop SERVICE_NAME.service

# Restart the service
systemctl restart SERVICE_NAME.service

# Enable on boot
systemctl enable SERVICE_NAME.service

# Disable on boot
systemctl disable SERVICE_NAME.service

# View logs (live)
journalctl -u SERVICE_NAME.service -f

# View logs (last 100 lines)
journalctl -u SERVICE_NAME.service -n 100

# Edit the service file
systemctl edit --full SERVICE_NAME.service
```

## Restart Policies Explained

- `no` - Service will not be restarted
- `on-success` - Restart only when it exits cleanly (exit code 0)
- `on-failure` - Restart on unclean exit, timeout, or watchdog timeout (default)
- `on-abnormal` - Restart on timeout or watchdog timeout
- `on-watchdog` - Restart only on watchdog timeout
- `on-abort` - Restart only on unclean signal
- `always` - Always restart regardless of exit status

## Pre-Commands and Environment Variables

### Pre-Commands (`-p` flag)

Pre-commands run **before** the main command. Use them for:
- Activating virtual environments
- Creating directories
- Setting permissions
- Database migrations
- Cleanup tasks

**Example: Multiple pre-commands**
```bash
sudo ./create-systemd-service.sh \
  -n myapp \
  -c "python app.py" \
  -p "mkdir -p /var/log/myapp" \
  -p "chown myuser:myuser /var/log/myapp" \
  -p ". venv/bin/activate" \
  -e -s
```

**Generated service file:**
```ini
[Service]
ExecStartPre=mkdir -p /var/log/myapp
ExecStartPre=chown myuser:myuser /var/log/myapp
ExecStartPre=. venv/bin/activate
ExecStart=python app.py
```

### Environment Variables (`-E` flag)

Set environment variables for your service:

```bash
sudo ./create-systemd-service.sh \
  -n webapp \
  -c "python app.py" \
  -E "FLASK_ENV=production" \
  -E "DATABASE_URL=postgresql://localhost/mydb" \
  -E "SECRET_KEY=your-secret-key" \
  -e -s
```

**Generated service file:**
```ini
[Service]
Environment="FLASK_ENV=production"
Environment="DATABASE_URL=postgresql://localhost/mydb"
Environment="SECRET_KEY=your-secret-key"
ExecStart=python app.py
```

### Shell Wrapper (`--shell` flag)

For complex commands with pipes, &&, ||, or variable expansion:

```bash
sudo ./create-systemd-service.sh \
  -n backup \
  -c "cd /data && tar czf backup-\$(date +%Y%m%d).tar.gz * | gzip > /backup/file.gz" \
  --shell \
  -e
```

**Generated service file:**
```ini
[Service]
ExecStart=/bin/bash -c 'cd /data && tar czf backup-$(date +%Y%m%d).tar.gz * | gzip > /backup/file.gz'
```

### Common Use Cases

**Python Virtual Environment:**
```bash
-p ". venv/bin/activate"
```

**Conda Environment:**
```bash
-p "source /opt/conda/etc/profile.d/conda.sh" \
-p "conda activate myenv" \
--shell
```

**Node.js with NVM:**
```bash
-c "source ~/.nvm/nvm.sh && nvm use 18 && node app.js" \
--shell
```

**Database Preparation:**
```bash
-p ". venv/bin/activate" \
-p "python manage.py migrate --noinput"
```

## Security Hardening

The generated service file includes commented-out security settings. Uncomment and adjust as needed:

```ini
[Service]
# Prevent privilege escalation
NoNewPrivileges=true

# Use private /tmp
PrivateTmp=true

# Protect system directories (strict mode)
ProtectSystem=strict

# Protect /home directories
ProtectHome=true

# Allow writes only to specific paths
ReadWritePaths=/var/www/myapp
```

## Troubleshooting

### Service Won't Start

```bash
# Check detailed status
systemctl status SERVICE_NAME.service

# View recent logs
journalctl -u SERVICE_NAME.service -n 50

# Check for syntax errors
systemd-analyze verify /etc/systemd/system/SERVICE_NAME.service
```

### Permission Issues

- Ensure the user specified exists: `id USERNAME`
- Check file permissions: `ls -la /path/to/working/directory`
- Verify the command is executable: `which COMMAND`

### Service Stops Immediately

- Check if the command is a daemon or foreground process
- For background processes, use `Type=forking` instead of `Type=simple`
- Ensure paths are absolute in the command

## Advanced: Editing Service Files

After creation, you can manually edit the service file:

```bash
# Edit with systemctl (recommended)
sudo systemctl edit --full SERVICE_NAME.service

# Or edit directly
sudo nano /etc/systemd/system/SERVICE_NAME.service

# After editing, reload and restart
sudo systemctl daemon-reload
sudo systemctl restart SERVICE_NAME.service
```

## Common Service Types

For different types of applications, you may need to adjust the `Type=` directive:

- `simple` - Default, process runs in foreground
- `forking` - Process forks and parent exits (traditional daemons)
- `oneshot` - Process exits after completion (for scripts)
- `notify` - Process sends readiness notification to systemd
- `idle` - Similar to simple, but waits for other jobs to complete

## Best Practices

1. **Use absolute paths** for commands and working directories
2. **Create dedicated users** for services (non-root when possible)
3. **Set appropriate restart policies** (use `always` for critical services)
4. **Enable logging** by default (systemd handles this via journald)
5. **Test services** before enabling on boot
6. **Document your services** with good descriptions
7. **Use environment files** for configuration (`EnvironmentFile=`)
8. **Set resource limits** if needed (`LimitNOFILE=`, `MemoryMax=`, etc.)

## File Locations

- Service files: `/etc/systemd/system/`
- Systemd configuration: `/etc/systemd/`
- Unit file templates: `/lib/systemd/system/`

## License

MIT License - Feel free to use and modify as needed.

## Contributing

Suggestions and improvements welcome!
