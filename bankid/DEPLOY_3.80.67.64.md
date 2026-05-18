# Deployment Guide för BankID Applikation på 3.80.67.64

## Snabbstart

### Steg 1: Ladda upp filer och deploya automatiskt

Från PowerShell i `bankid` mappen:
```powershell
.\deploy_to_3.80.67.64.ps1
```

Detta script kommer att:
1. Ladda upp alla filer till servern
2. Ansluta till servern
3. Köra deployment scriptet som installerar allt

---

## Manuell Deployment

### Steg 1: Ladda upp filer

#### Alternativ A: PowerShell Script
```powershell
cd C:\Users\rikar\Downloads\antwan\bankid
.\deploy_to_3.80.67.64.ps1
```

#### Alternativ B: Manuell med scp (Git Bash)
```bash
cd /c/Users/rikar/Downloads/antwan/bankid
scp -i ~/Downloads/qalle.1.pem -r . ec2-user@3.80.67.64:~/bankid
```

#### Alternativ C: WinSCP/FileZilla
- Host: 3.80.67.64
- Username: ec2-user (eller ubuntu/root beroende på OS)
- Private key: C:\Users\rikar\Downloads\qalle.1.pem
- Remote directory: ~/bankid

### Steg 2: Anslut till servern

```bash
ssh -i C:\Users\rikar\Downloads\qalle.1.pem ec2-user@3.80.67.64
```

**OBS:** Om `ec2-user` inte fungerar, prova:
- `ubuntu` (för Ubuntu)
- `root` (för vissa Linux-distributioner)
- Kontrollera med din serverleverantör

### Steg 3: Kör deployment script

```bash
cd ~/bankid
chmod +x deploy.sh
bash deploy.sh
```

Detta kommer att installera:
- Python 3 och pip
- Nginx
- Alla Python-beroenden (Flask, Socket.IO, etc.)
- Konfigurera systemd service
- Konfigurera nginx reverse proxy
- Starta båda tjänsterna

### Steg 4: Konfigurera brandvägg (Security Group/Firewall)

Öppna följande portar:
- **Port 80** (HTTP) - för nginx
- **Port 443** (HTTPS) - om du vill lägga till SSL senare
- **Port 22** (SSH) - för åtkomst

### Steg 5: Verifiera installationen

```bash
# Kontrollera att tjänsterna körs
sudo systemctl status bankid.service
sudo systemctl status nginx

# Testa applikationen
curl http://localhost:5000
curl http://3.80.67.64
```

---

## Efter deployment

Webbplatsen är nu tillgänglig på: **http://3.80.67.64**

---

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

---

## Troubleshooting

### Applikationen startar inte
```bash
# Kontrollera loggar
sudo journalctl -u bankid.service -n 50

# Kontrollera att porten inte är upptagen
sudo netstat -tulpn | grep 5000
# eller
sudo ss -tulpn | grep 5000
```

### Nginx visar 502 Bad Gateway
```bash
# Kontrollera att Flask-applikationen körs
sudo systemctl status bankid.service

# Kontrollera nginx error loggar
sudo tail -f /var/log/nginx/bankid_error.log

# Testa Flask-applikationen direkt
curl http://localhost:5000
```

### Socket.IO fungerar inte
- Kontrollera att WebSocket headers är korrekt konfigurerade i nginx.conf
- Verifiera att nginx.conf är korrekt kopierad: `sudo cat /etc/nginx/conf.d/bankid.conf`
- Testa med: `curl http://localhost:5000/socket.io/`

### SSH-anslutning fungerar inte
- Kontrollera att IP-adressen är korrekt: `3.80.67.64`
- Kontrollera att PEM-filen har rätt behörigheter (på Linux/Mac: `chmod 400 qalle.1.pem`)
- Kontrollera att Security Group/Firewall tillåter SSH (port 22)
- Prova olika användarnamn: `ec2-user`, `ubuntu`, `root`

### Python/pip installation problem
Om `yum` inte fungerar (t.ex. på Ubuntu), använd `apt` istället:
```bash
sudo apt update
sudo apt install -y python3 python3-pip python3-venv nginx
```

---

## SSL/HTTPS (Valfritt)

För produktion, överväg att lägga till SSL med Let's Encrypt:

```bash
# För Amazon Linux/CentOS
sudo yum install -y certbot python3-certbot-nginx
sudo certbot --nginx -d your-domain.com

# För Ubuntu/Debian
sudo apt install -y certbot python3-certbot-nginx
sudo certbot --nginx -d your-domain.com
```

