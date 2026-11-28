@echo off
REM Prospector de Sites - gera os videos de previa pendentes (sites\*\video\dados-video.json sem MP4)
REM Duplo clique nesta pasta (a pasta conectada). Requer Node.js 18 ou mais novo.
cd /d "%~dp0"
where node >nul 2>nul || (echo Node.js nao encontrado. Instale em https://nodejs.org e rode de novo. & pause & exit /b 1)
if not exist "ferramentas-video\node_modules\hyperframes" (
  echo Instalando as ferramentas de video (so na primeira vez)...
  pushd ferramentas-video
  call npm install --no-fund --no-audit
  call npx hyperframes telemetry disable
  popd
)
node ferramentas-video\gerar-video.mjs pendentes sites
echo.
echo Pronto. Os videos ficam em sites\[cliente]\video\previa-[cliente].mp4
pause
