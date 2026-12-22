$Host.UI.RawUI.WindowTitle = "MINDOX - Tunel Publico HTTPS"
Write-Host "Iniciando tunel publico hacia Nakama (http://127.0.0.1:7350)..." -ForegroundColor Cyan
Write-Host "Copia el enlace https://...trycloudflare.com que aparecera abajo y pegalo en Servidor: dentro de MINDOX." -ForegroundColor Yellow
Write-Host ""
cloudflared tunnel --url http://127.0.0.1:7350
