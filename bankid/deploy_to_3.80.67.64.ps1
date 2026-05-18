# PowerShell script för att ladda upp filer till 3.80.67.64
# Använd: .\deploy_to_3.80.67.64.ps1

$PEM_FILE = "$env:USERPROFILE\Downloads\qalle.1.pem"
$SERVER_IP = "3.80.67.64"
$SERVER_USER = "ec2-user"
$LOCAL_PATH = "C:\Users\rikar\Downloads\antwan\bankid"
$REMOTE_PATH = "~/bankid"

Write-Host "=== BankID Deployment till $SERVER_IP ===" -ForegroundColor Green
Write-Host ""

# Kontrollera att PEM-filen finns
if (-not (Test-Path $PEM_FILE)) {
    Write-Host "Fel: qalle.1.pem hittades inte i Downloads-mappen!" -ForegroundColor Red
    Write-Host "Sökväg: $PEM_FILE" -ForegroundColor Yellow
    exit 1
}

Write-Host "[1/5] PEM-fil hittad: $PEM_FILE" -ForegroundColor Green

# Testa SSH-anslutning
Write-Host "[2/5] Testar SSH-anslutning..." -ForegroundColor Yellow
$testResult = ssh -i $PEM_FILE -o ConnectTimeout=10 -o StrictHostKeyChecking=no $SERVER_USER@$SERVER_IP "echo 'OK'" 2>&1

if ($LASTEXITCODE -ne 0) {
    Write-Host "SSH-anslutning misslyckades: $testResult" -ForegroundColor Red
    exit 1
}

Write-Host "[2/5] SSH-anslutning lyckades!" -ForegroundColor Green

# Ändra till lokal katalog
Set-Location $LOCAL_PATH

# Skapa remote katalog
Write-Host "[3/5] Skapar remote katalog..." -ForegroundColor Yellow
ssh -i $PEM_FILE -o ConnectTimeout=10 -o StrictHostKeyChecking=no $SERVER_USER@$SERVER_IP "mkdir -p $REMOTE_PATH" 2>&1 | Out-Null

# Ladda upp filer
Write-Host "[4/5] Laddar upp filer (detta kan ta några minuter)..." -ForegroundColor Yellow
$uploadResult = scp -i $PEM_FILE -o ConnectTimeout=30 -o StrictHostKeyChecking=no -r "${LOCAL_PATH}\*" "${SERVER_USER}@${SERVER_IP}:${REMOTE_PATH}/" 2>&1

if ($LASTEXITCODE -ne 0) {
    Write-Host "Upload misslyckades: $uploadResult" -ForegroundColor Red
    exit 1
}

Write-Host "[4/5] Filerna är uppladdade!" -ForegroundColor Green

# Kör deployment på servern (med nohup så det körs även om anslutningen bryts)
Write-Host "[5/5] Startar deployment på servern..." -ForegroundColor Yellow
Write-Host "Detta kan ta 5-10 minuter (installerar Python, pip, nginx, etc.)" -ForegroundColor Cyan
Write-Host ""

# Kör deployment i bakgrunden och följ loggen
$deployCommand = "cd $REMOTE_PATH && chmod +x deploy.sh && nohup bash deploy.sh > deploy.log 2>&1 & echo `$!"
$pid = ssh -i $PEM_FILE -o ConnectTimeout=10 -o StrictHostKeyChecking=no $SERVER_USER@$SERVER_IP $deployCommand 2>&1

Write-Host "Deployment startad (PID: $pid)" -ForegroundColor Green
Write-Host ""
Write-Host "Deployment körs nu i bakgrunden på servern." -ForegroundColor Cyan
Write-Host "Du kan kontrollera status med:" -ForegroundColor Yellow
Write-Host "  ssh -i $PEM_FILE $SERVER_USER@$SERVER_IP 'tail -f ~/bankid/deploy.log'" -ForegroundColor White
Write-Host ""
Write-Host "Eller kontrollera om tjänsterna körs med:" -ForegroundColor Yellow
Write-Host "  ssh -i $PEM_FILE $SERVER_USER@$SERVER_IP 'sudo systemctl status bankid.service'" -ForegroundColor White
Write-Host ""
Write-Host "Webbplatsen kommer vara tillgänglig på: http://$SERVER_IP när deployment är klar" -ForegroundColor Green
