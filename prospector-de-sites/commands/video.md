---
description: Gera o vídeo de prévia (antes e depois, 20 s, vertical) dos leads com página nova — para enviar junto da proposta por WhatsApp
argument-hint: "[nome do cliente ou todos]"
---

Gere o vídeo de prévia seguindo a skill `video-previa`. Leia a skill ANTES de começar.

## Passos

1. **Leia** `prospector-config.json` (assinatura e domínio do provedor ativo) e `leads.md`.
2. **Determine os clientes**: `$ARGUMENTS` (um cliente ou "todos"), ou os leads com status `publicado` (ou `redesenhado`) que ainda não têm `sites/[slug]/video/previa-[slug].mp4`. Dê prioridade aos que vão receber a proposta por WhatsApp (site do zero sem e-mail). Confira cada um contra `nao-contatar.md` e pule quem estiver lá.
3. **Ferramentas**: na primeira vez, faça a "Instalação única" da skill `video-previa`.
4. **Para cada cliente**: escreva `sites/[slug]/video/dados-video.json` com os dados REAIS do lead (defeito apontado na prospecção, nota e avaliações do Google, cores da página nova), rode `preparar`, revise `antes.png` e `depois.png`, rode `previa` e confira a folha de quadros. Só então rode `renderizar`.
5. **Se o ambiente não conseguir renderizar** (sem Node, sem Chrome ou sem acesso ao site atual), deixe os `dados-video.json` prontos e peça UM duplo clique em `gerar-videos.bat` (ou `.command` no Mac). Quando o usuário avisar, revise as capturas e os quadros de cada cliente.
6. **Atualize** `leads.md` e o banco do dashboard: `obs` += "Vídeo de prévia pronto".

## Saída

1. Cards de arquivo com o MP4 de cada cliente.
2. Uma linha por cliente: o que o vídeo mostra (os 3 avisos e os 3 destaques usados).
3. Como enviar: no WhatsApp, primeiro o vídeo e depois a mensagem com o link da capa. Nunca por e-mail como anexo.
4. Próximo passo: `/proposta` (ou, se a proposta já foi, mandar o vídeo na conversa do WhatsApp do lead).
