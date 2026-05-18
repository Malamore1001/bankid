#!/bin/bash

# Deployment script för Amazon Linux
# Använd: bash deploy.sh

set -e

echo "=== BankID Deployment Script ==="

# Uppdatera systemet
echo "Uppdaterar systemet..."
sudo yum update -y

# Installera Python 3 och pip
echo "Installerar Python 3 och pip..."
sudo yum install -y python3 python3-pip

# Installera nginx
echo "Installerar nginx..."
sudo yum install -y nginx

# Installera git om det inte finns
echo "Kontrollerar git..."
sudo yum install -y git || true

# Identifiera användare (kan vara ec2-user eller root)
if [ -z "$SUDO_USER" ]; then
    APP_USER=$USER
else
    APP_USER=$SUDO_USER
fi

# Skapa applikationskatalog
APP_DIR="/opt/bankid"
echo "Skapar applikationskatalog: $APP_DIR"
sudo mkdir -p $APP_DIR
sudo chown $APP_USER:$APP_USER $APP_DIR

# Kopiera filer till applikationskatalogen
echo "Kopierar filer..."
cp -r . $APP_DIR/
cd $APP_DIR

# Skapa virtuell miljö
echo "Skapar Python virtuell miljö..."
python3 -m venv venv
source venv/bin/activate

# Installera Python-beroenden
echo "Installerar Python-beroenden..."
pip install --upgrade pip
pip install -r requirements.txt

# Skapa systemd service
echo "Skapar systemd service..."
sudo tee /etc/systemd/system/bankid.service > /dev/null <<EOF
[Unit]
Description=BankID Flask Application
After=network.target

[Service]
User=$APP_USER
Group=$APP_USER
WorkingDirectory=$APP_DIR
Environment="PATH=$APP_DIR/venv/bin"
Environment="PORT=5000"
ExecStart=$APP_DIR/venv/bin/python3 $APP_DIR/server.py
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

# Kopiera nginx konfiguration
echo "Konfigurerar nginx..."
sudo cp nginx.conf /etc/nginx/conf.d/bankid.conf

# Testa nginx konfiguration
echo "Testar nginx konfiguration..."
sudo nginx -t

# Starta och aktivera tjänster
echo "Startar tjänster..."
sudo systemctl daemon-reload
sudo systemctl enable bankid.service
sudo systemctl start bankid.service
sudo systemctl enable nginx
sudo systemctl restart nginx

# Visa status
echo ""
echo "=== Deployment klar! ==="
echo "Kontrollerar status..."
sudo systemctl status bankid.service --no-pager -l
sudo systemctl status nginx --no-pager -l

echo ""
echo "Applikationen körs nu på http://51.20.147.239"
echo "För att se loggar: sudo journalctl -u bankid.service -f"

