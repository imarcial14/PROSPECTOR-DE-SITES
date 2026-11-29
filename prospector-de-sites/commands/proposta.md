---
description: Escreve e envia (ou cria rascunho) da proposta por e-mail via Gmail — ou prepara a mensagem de WhatsApp para leads sem e-mail
argument-hint: "[nome do cliente ou todos]"
---

Envie propostas para os leads com página publicada, seguindo a skill `proposta-email`.

## Passos

1. Leia `prospector-config.json` (assinatura e modo de envio) e `leads.md`.
2. Determine os destinatários: `$ARGUMENTS`, ou todos os leads com status `publicado` que ainda não receberam proposta. Confira cada um contra `nao-contatar.md` (e-mail, WhatsApp e nome do negócio). Defina o canal:
   - **Redesign com e-mail** e **site do zero com e-mail** → e-mail (passos 3 a 5).
   - **Site do zero sem e-mail** → WhatsApp: siga a seção "Proposta por WhatsApp" da skill `proposta-email` (mensagem curta, link `wa.me` pronto para o usuário enviar do próprio celular). Não há rascunho no Gmail. Se o lead ainda não tem `sites/[slug]/video/previa-[slug].mp4`, sugira rodar `/video` antes: o vídeo vai na conversa logo antes da mensagem.
   - **Redesign sem e-mail** (não deveria existir, a prospecção descarta) → informe e ofereça o texto adaptado para WhatsApp.
3. Para cada cliente, ache para quem escrever (`references/achar-o-dono.md` da skill) e escreva o e-mail seguindo a skill `proposta-email` na íntegra, usando os dados reais do lead: elogio baseado nas avaliações do Google, **a uma coisa só** — o problema principal do lead (campo Motivo) com a evidência nas palavras dele (site do zero: o ângulo da seção "Oferta site do zero") —, o plano de prova ("Vim pelo site") e — como ÚNICO link — a página-capa publicada (`https://[dominio]/[pastaBase]/[slug]/proposta.html`, com o domínio do provedor ativo em `publicacao.provedor`). Se a capa não foi publicada, gere e publique-a agora (template na skill `proposta-email`, upload pela skill `deploy-netlify` ou `deploy-hostgator`, conforme o provedor) antes de criar o rascunho. No Netlify, junte todas as capas pendentes num único deploy. NUNCA mencione preço.
4. **Checklist anti-spam e portão de qualidade (bloqueantes)**: valide o e-mail contra a checklist da skill `proposta-email` (1 link, sem palavras-gatilho, sem anexo, assunto ≤ 60 caracteres, primeira linha personalizada) e depois pela rubrica (`references/rubrica-email.md`: 21 de 25, nada abaixo de 4, regras de honestidade). Reescreva até passar. A nota não aparece para o usuário.
5. Envio conforme o modo do config:
   - **rascunho** (padrão): crie o rascunho pelo conector do Gmail e informe que está pronto para revisão na caixa de rascunhos.
   - **enviar direto**: se o conector do Gmail não oferecer envio direto, use o Claude in Chrome no Gmail web para enviar, ou crie o rascunho e avise o usuário.
6. Atualize `leads.md` e o banco do dashboard: status `proposta` + data de envio. Nos leads de WhatsApp, só marque `proposta` depois que o usuário confirmar que enviou, com `obs` += "Proposta via WhatsApp".

## Saída

Resuma: quantas propostas criadas/enviadas e para quem, com o link da capa de cada uma. Para os leads de WhatsApp, entregue um link `wa.me` pronto por lead (um por linha, com o nome) e, quando existir, o caminho do vídeo `sites/[slug]/video/previa-[slug].mp4`. Lembre: primeiro o vídeo (anexar o arquivo na conversa), depois a mensagem pelo link; enviar do próprio celular, poucos por dia, e avisar quando enviou. Lembre o usuário: `/respostas` verifica quem respondeu (dá pra agendar diário) e `/followup` cuida de quem está 3+ dias sem responder.
