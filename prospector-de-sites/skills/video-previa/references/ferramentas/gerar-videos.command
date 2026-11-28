#!/bin/bash
# Prospector de Sites - gera os vídeos de prévia pendentes. Requer Node.js 18+.
cd "$(dirname "$0")"
command -v node >/dev/null || { echo "Node.js não encontrado. Instale em https://nodejs.org"; read -r; exit 1; }
if [ ! -d ferramentas-video/node_modules/hyperframes ]; then
  echo "Instalando as ferramentas de vídeo (só na primeira vez)..."
  (cd ferramentas-video && npm install --no-fund --no-audit && npx hyperframes telemetry disable)
fi
node ferramentas-video/gerar-video.mjs pendentes sites
echo; echo "Pronto. Os vídeos ficam em sites/[cliente]/video/previa-[cliente].mp4"
read -r
