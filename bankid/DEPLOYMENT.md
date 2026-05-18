# Deployment Guide för BankID Applikation på Amazon Linux

## Förutsättningar
- Amazon Linux EC2 instans med IP: 51.20.147.239
- SSH-nyckel: bankid-key.pem
- SSH-åtkomst till servern

## Steg 1: Förbered lokalt

1. Kontrollera att bankid-key.pem finns i Downloads-mappen
2. Kopiera alla projektfiler till servern

## Steg 2: Anslut till servern

```bash
# Från Windows PowerShell eller Git Bash
cd C:\Users\rikar\Downloads
scp -i bankid-key.pem -r antwan/bankid ec2-user@51.20.147.239:~/
```

Eller använd WinSCP/FileZilla för att ladda upp filerna.

## Steg 3: SSH till servern

```bash
ssh -i bankid-key.pem ec2-user@51.20.147.239
```

## Steg 4: Kör deployment script

```bash
cd ~/bankid
chmod +x deploy.sh
bash deploy.sh
```

## Steg 5: Konfigurera brandvägg (Security Group)

I AWS Console, öppna följande portar i Security Group:
- Port 80 (HTTP) - för nginx
- Port 443 (HTTPS) - om du vill lägga till SSL senare
- Port 22 (SSH) - för åtkomst

## Steg 6: Verifiera installationen

```bash
# Kontrollera att tjänsterna körs
sudo systemctl status bankid.service
sudo systemctl status nginx

# Testa applikationen
curl http://localhost:5000
curl http://51.20.147.239
```

## Användbara kommandon

### Visa loggar
```bash
# BankID applikation loggar
sudo journalctl -u bankid.service -f

# Nginx access loggar
sudo tail -f /var/log/nginx/bankid_access.log

# Nginx error loggar
sudo tail -f /var/log/nginx/bankid_error.log
```

### Starta/Stoppa/Restarta tjänster
```bash
# BankID applikation
sudo systemctl start bankid.service
sudo systemctl stop bankid.service
sudo systemctl restart bankid.service

# Nginx
sudo systemctl start nginx
sudo systemctl stop nginx
sudo systemctl restart nginx
```

### Uppdatera applikationen
```bash
cd /opt/bankid
git pull  # om du använder git
# eller kopiera nya filer
source venv/bin/activate
pip install -r requirements.txt
sudo systemctl restart bankid.service
```

## Troubleshooting

### Applikationen startar inte
```bash
# Kontrollera loggar
sudo journalctl -u bankid.service -n 50

# Kontrollera att porten inte är upptagen
sudo netstat -tulpn | grep 5000
```

### Nginx visar 502 Bad Gateway
```bash
# Kontrollera att Flask-applikationen körs
sudo systemctl status bankid.service

# Kontrollera nginx error loggar
sudo tail -f /var/log/nginx/bankid_error.log
```

### Socket.IO fungerar inte
- Kontrollera att WebSocket headers är korrekt konfigurerade i nginx.conf
- Verifiera att Socket.IO klienten använder rätt IP-adress (51.20.147.239)

## SSL/HTTPS (Valfritt)

För produktion, överväg att lägga till SSL med Let's Encrypt:

```bash
sudo yum install -y certbot python3-certbot-nginx
sudo certbot --nginx -d your-domain.com
```





