# Prospector de Sites - publicacao automatica (Netlify ou HostGator)
# O provedor vem do prospector-config.json: publicacao.provedor = "netlify" ou "hostgator" (padrao: hostgator).
# Manual: duplo clique no publicar-agora.bat (mostra janela)
# Automatico: instalado pelo instalar-publicador.bat, roda a cada minuto escondido (-Auto)
param([switch]$Auto)
$ErrorActionPreference = "Stop"
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}
$pasta = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $pasta

function Fim($code){ if(-not $Auto){ pause }; exit $code }
function Log($msg,$cor="Gray"){
  if($Auto){ Add-Content "publicador-log.txt" ("[" + (Get-Date -Format "dd/MM HH:mm:ss") + "] " + $msg) }
  else { Write-Host $msg -ForegroundColor $cor }
}
function Escrever($caminho, $texto){
  # UTF-8 sem BOM (o Netlify le o _headers literalmente)
  [IO.File]::WriteAllText($caminho, $texto, (New-Object Text.UTF8Encoding $false))
}
function LerFila($arquivo){
  @(Get-Content $arquivo -Encoding UTF8 | Where-Object { $_ -match "\|" })
}

# ---------------------------------------------------------------- HostGator (FTP)
function Publicar-HostGator($cfg){
  $u = $cfg.hostgator.usuario; $p = $cfg.hostgator.senha; $srv = $cfg.hostgator.servidor
  if (-not $u -or -not $p -or -not $srv) { Log "ERRO: preencha a conexao HostGator (dashboard > Configuracoes) incluindo a senha." "Red"; Fim 1 }
  $fila = LerFila "fila-publicacao.txt"
  $ok = 0; $falha = 0
  foreach ($linha in $fila) {
    $par = $linha -split "\|", 2
    $local = $par[0].Trim(); $remoto = $par[1].Trim()
    if (-not (Test-Path $local)) { Log ("PULOU (nao existe): " + $local) "Yellow"; $falha++; continue }
    Log ("Subindo " + $local + " -> " + $remoto + " ...")
    & curl.exe -sS --connect-timeout 20 -T "$local" "ftp://$srv/$remoto" --user "${u}:${p}" --ftp-create-dirs
    if ($LASTEXITCODE -eq 0) { Log "  OK" "Green"; $ok++ } else { Log ("  FALHOU (codigo " + $LASTEXITCODE + ")") "Red"; $falha++ }
  }
  Log ("Concluido: " + $ok + " enviados, " + $falha + " falhas.") "Cyan"
  if ($falha -eq 0 -and $ok -gt 0) {
    Rename-Item "fila-publicacao.txt" ("fila-publicada-" + (Get-Date -Format "yyyyMMdd-HHmm") + ".txt") -Force
    Log "Fila concluida. Avise o Claude ('publiquei') para verificar as URLs." "Cyan"
  }
  Fim 0
}

# ---------------------------------------------------------------- Netlify (API, deploy por ZIP)
# Cada deploy do Netlify e uma foto COMPLETA do site. Por isso todos os clientes ja publicados
# ficam guardados na pasta publicacao-netlify\ e o site inteiro sobe de uma vez, num unico deploy.
# Plano gratis: 300 creditos/mes e cada deploy de producao custa 15 -> o limite mensal abaixo protege o saldo.
function Publicar-Netlify($cfg){
  $nf = $cfg.netlify
  $token = ""; $siteNome = ""; $limite = 15
  if ($nf) {
    if ($nf.token) { $token = [string]$nf.token }
    if ($nf.siteNome) { $siteNome = ([string]$nf.siteNome).Trim().ToLower() }
    if ($nf.limiteDeploysMes) { try { $limite = [int]$nf.limiteDeploysMes } catch {} }
  }
  if (-not $token -or -not $siteNome) { Log "ERRO: preencha a conexao Netlify (dashboard > Configuracoes): nome do site e token." "Red"; Fim 1 }

  # Trava contra execucao dupla: quem conseguir renomear a fila e quem publica.
  try { Rename-Item "fila-publicacao.txt" "fila-processando.txt" -ErrorAction Stop } catch { Fim 0 }
  $fila = LerFila "fila-processando.txt"

  $api = "https://api.netlify.com/api/v1"
  if ($env:PROSPECTOR_NETLIFY_API) { $api = $env:PROSPECTOR_NETLIFY_API }
  $headers = @{ Authorization = "Bearer $token" }
  $espelho = Join-Path $pasta "publicacao-netlify"
  $hist = Join-Path $pasta "netlify-deploys.txt"
  $estado = Join-Path $pasta "netlify-site.json"

  # Limite mensal de deploys
  $mes = Get-Date -Format "yyyy-MM"
  $feitos = 0
  if (Test-Path $hist) { $feitos = @(Get-Content $hist | Where-Object { $_ -like "$mes*" }).Count }
  if ($feitos -ge $limite) {
    Rename-Item "fila-processando.txt" "fila-bloqueada-limite.txt" -Force
    Log ("BLOQUEADO: ja foram " + $feitos + " deploys neste mes (limite " + $limite + "). Cada deploy gasta 15 dos 300 creditos gratis. Aumente netlify.limiteDeploysMes no config se tiver credito sobrando.") "Red"
    Fim 1
  }

  try {
    # 1) Espelho local do site
    New-Item -ItemType Directory -Force $espelho | Out-Null
    $espelho = (Resolve-Path $espelho).ProviderPath
    $h = Join-Path $espelho "_headers"
    if (-not (Test-Path $h)) { Escrever $h "/*`n  X-Robots-Tag: noindex, nofollow`n" }
    $r = Join-Path $espelho "robots.txt"
    if (-not (Test-Path $r)) { Escrever $r "User-agent: *`nDisallow: /`n" }
    $i = Join-Path $espelho "index.html"
    if (-not (Test-Path $i)) { Escrever $i "<!doctype html><html lang=`"pt-BR`"><head><meta charset=`"utf-8`"><meta name=`"robots`" content=`"noindex`"><meta name=`"viewport`" content=`"width=device-width,initial-scale=1`"><title>Pr&eacute;vias</title></head><body style=`"font-family:system-ui,sans-serif;display:grid;place-items:center;min-height:100vh;margin:0;color:#444`"><p>Pr&eacute;vias de sites.</p></body></html>" }

    $copiados = 0
    foreach ($linha in $fila) {
      $par = $linha -split "\|", 2
      $local = $par[0].Trim()
      $remoto = ($par[1].Trim() -replace '^/+', '') -replace '^public_html/', ''
      if (-not (Test-Path $local)) { Log ("PULOU (nao existe): " + $local) "Yellow"; continue }
      $destino = Join-Path $espelho ($remoto -replace '/', '\')
      New-Item -ItemType Directory -Force (Split-Path -Parent $destino) | Out-Null
      Copy-Item $local $destino -Force
      $copiados++
    }
    if ($copiados -eq 0) { throw "nenhum arquivo da fila existe na pasta" }

    # 2) Site no Netlify (cria na primeira vez)
    $siteId = ""; $siteUrl = ""
    if (Test-Path $estado) {
      $s = Get-Content $estado -Raw -Encoding UTF8 | ConvertFrom-Json
      if ($s.nome -eq $siteNome) { $siteId = [string]$s.id; $siteUrl = [string]$s.url }
    }
    if (-not $siteId) {
      $lista = Invoke-RestMethod -Uri ("$api/sites?filter=all&name=" + [uri]::EscapeDataString($siteNome)) -Headers $headers
      $achado = $null
      foreach ($x in $lista) { if ($x.name -eq $siteNome) { $achado = $x; break } }
      if (-not $achado) {
        Log ("Criando o site " + $siteNome + " no Netlify ...")
        $achado = Invoke-RestMethod -Method Post -Uri "$api/sites" -Headers $headers -ContentType "application/json" -Body (@{ name = $siteNome } | ConvertTo-Json)
      }
      $siteId = [string]$achado.id
      $siteUrl = [string]$achado.ssl_url
      if (-not $siteUrl) { $siteUrl = "https://$siteNome.netlify.app" }
      Escrever $estado ((@{ id = $siteId; nome = $siteNome; url = $siteUrl } | ConvertTo-Json))
    }

    # 3) ZIP com barras normais (o Compress-Archive do Windows grava "\" e quebra os caminhos)
    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $zip = Join-Path $env:TEMP "prospector-netlify.zip"
    if (Test-Path $zip) { Remove-Item $zip -Force }
    $z = [System.IO.Compression.ZipFile]::Open($zip, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
      Get-ChildItem $espelho -Recurse -File | ForEach-Object {
        $rel = $_.FullName.Substring($espelho.Length + 1) -replace '\\', '/'
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($z, $_.FullName, $rel) | Out-Null
      }
    } finally { $z.Dispose() }

    # 4) Deploy de producao (um so, com todos os clientes)
    Log ("Enviando " + $copiados + " arquivo(s) novos; o site inteiro sobe num unico deploy ...")
    $dep = Invoke-RestMethod -Method Post -Uri "$api/sites/$siteId/deploys" -Headers $headers -ContentType "application/zip" -InFile $zip
    $st = $dep
    for ($n = 0; $n -lt 60 -and $st.state -ne "ready"; $n++) {
      if ($st.state -eq "error") { throw ("o Netlify recusou o deploy: " + $st.error_message) }
      Start-Sleep -Seconds 3
      $st = Invoke-RestMethod -Uri ("$api/deploys/" + $dep.id) -Headers $headers
    }
    if ($st.state -ne "ready") { throw "o deploy nao ficou pronto em 3 minutos (confira no painel do Netlify)" }

    Add-Content $hist ((Get-Date -Format "yyyy-MM-dd HH:mm") + " " + $dep.id)
    Rename-Item "fila-processando.txt" ("fila-publicada-" + (Get-Date -Format "yyyyMMdd-HHmm") + ".txt") -Force
    Log ("PUBLICADO em " + $siteUrl + " (deploy " + ($feitos + 1) + " de " + $limite + " neste mes).") "Green"
    Log "Avise o Claude ('publiquei') para verificar as URLs." "Cyan"
    Fim 0
  } catch {
    $erro = $_.Exception
    $semRede = ($erro -is [System.Net.WebException]) -and ($null -eq $erro.Response)
    if ($semRede) {
      # Sem internet: devolve a fila para tentar de novo no proximo minuto
      Rename-Item "fila-processando.txt" "fila-publicacao.txt" -Force
      Log ("Sem conexao com o Netlify, tento de novo em 1 minuto: " + $erro.Message) "Yellow"
    } else {
      $detalhe = $erro.Message
      if ($erro.Response) {
        try { $detalhe = $detalhe + " | " + (New-Object IO.StreamReader($erro.Response.GetResponseStream())).ReadToEnd() } catch {}
        $cod = [int]$erro.Response.StatusCode
        if ($cod -eq 401) { $detalhe = "token invalido ou expirado. Gere outro no Netlify e cole no dashboard. " + $detalhe }
        if ($cod -eq 422) { $detalhe = "esse nome de site ja pertence a outra conta. Troque o nome no dashboard. " + $detalhe }
      }
      if (Test-Path "fila-processando.txt") { Rename-Item "fila-processando.txt" "fila-com-erro.txt" -Force }
      Log ("ERRO na publicacao Netlify: " + $detalhe) "Red"
    }
    Fim 1
  }
}

# ---------------------------------------------------------------- inicio
if (-not (Test-Path "fila-publicacao.txt")) { if(-not $Auto){ Log "Nada na fila - peca /publicar ao Claude primeiro." "Yellow" }; Fim 0 }
try { $cfg = Get-Content "prospector-config.json" -Raw -Encoding UTF8 | ConvertFrom-Json } catch { Log "ERRO: prospector-config.json nao encontrado/invalido." "Red"; Fim 1 }
$provedor = "hostgator"
if ($cfg.publicacao -and $cfg.publicacao.provedor) { $provedor = ([string]$cfg.publicacao.provedor).ToLower() }
if ($provedor -eq "netlify") { Publicar-Netlify $cfg } else { Publicar-HostGator $cfg }
