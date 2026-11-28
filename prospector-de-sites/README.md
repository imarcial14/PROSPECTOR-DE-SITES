# Prospector de Sites — v2.4.0

Prospecção semi-automática de clientes com sites ruins ou sem site: acha, redesenha (ou cria do zero), publica e oferta.

## O ciclo

1. `/setup` — roda uma vez: assinatura, nichos padrão, onde publicar (Netlify grátis ou HostGator), com teste de publicação.
2. `/prospectar [nicho] [cidade]` — busca no Google Maps negócios nota ≥ 4.7 com site fraco (oferta redesign) ou sem site próprio (oferta site do zero) e gera `leads.md` com contato, motivo e ranking (padrão: 10 leads).
3. `/redesenhar` — recria as páginas dos 5+ melhores leads com estética premium, mantendo o conteúdo, logo e paleta reais do cliente; para quem não tem site, cria a página a partir do perfil do Google e do Instagram, sem inventar nada.
4. `/editor [cliente]` — gera versão editável no navegador (textos e imagens) com exportação da página final.
5. `/publicar [cliente|todos]` — sobe no Netlify (`previas-seunome.netlify.app/clientes/[slug]/`, grátis, um deploy por lote) ou na HostGator (`dominio.com/clientes/[slug]/`), gera a página-capa de apresentação (antes/depois personalizado, `proposta.html`) e só conclui com HTTPS validado.
6. `/video [cliente|todos]` — gera um vídeo vertical de 20 s com o antes e depois de cada lead (HyperFrames): o site atual no celular, a página nova rolando e o convite para responder. É para mandar no WhatsApp antes da mensagem; nunca vai anexado em e-mail.
7. `/proposta [cliente|todos]` — escreve o e-mail (rapport, sem preço), passa pela checklist anti-spam e cria o rascunho no Gmail com a página-capa como único link.
8. `/respostas` — verifica no Gmail quem respondeu e atualiza o dashboard sozinho (dica: agende a verificação diária).
9. `/followup [cliente]` — 3+ dias sem resposta? Gera o follow-up gentil (1 por lead, nunca repete) já checando quem respondeu antes.
10. `/contrato [cliente]` — cliente fechou? Gera a minuta do contrato (pronta pra PDF) com os dados do negócio e deixa o rascunho no Gmail.

## Manual e publicação automática

O pacote inclui `manual.html` — o manual completo do usuário, copiado pra pasta no `/setup` e **atualizado a cada versão do plugin**. A publicação é automática nos dois provedores: token do Netlify (ou senha da HostGator) preenchido uma vez no dashboard + publicador local instalado com 1 duplo clique. Sem login em painel nenhum.

## Dashboard local

O plugin mantém um painel de controle na sua pasta: `prospector.db` (banco SQLite) + `dashboard.html`. Duplo clique em `iniciar-dashboard.bat` (requer Python) abre o painel completo em http://localhost:8765 — kanban com drag & drop, edição, exclusão, funil, comparador antes/depois integrado, follow-ups, controle de contratos (pendente/enviado/assinado) e painel financeiro (recebido, a receber e MRR das manutenções), tudo salvo no banco.

## Requisitos

- Extensão Claude in Chrome conectada (prospecção no Maps e fallback de deploy)
- Conector do Gmail (rascunhos de proposta)
- Pasta conectada no Cowork (armazena config, leads e sites)
- Conta grátis no Netlify com token de acesso, ou hospedagem HostGator com acesso ao cPanel
- Para o `/video`: Node.js 18+ (o Claude instala o resto na primeira vez; se o ambiente dele não conseguir, um duplo clique em `gerar-videos.bat` gera os vídeos no seu computador)

## Onde ficam os dados

Tudo na pasta conectada: `prospector-config.json` (preferências e credenciais — o token do Netlify e a senha do cPanel ficam em texto no seu computador), `publicacao-netlify/` (cópia de tudo que está no ar no Netlify — não apague), `leads.md` (pipeline) e `sites/[slug]/` (páginas criadas e, em `sites/[slug]/video/`, o vídeo de prévia).

## Como atualizar

No chat: `/plugin marketplace update prospector-iran` e reinicie o app (versão certa: 2.4.0).
