# Prospector de Sites — v2.5.0

Prospecção semi-automática de clientes com sites ruins ou sem site: acha, redesenha (ou cria do zero), publica e oferta.

## O ciclo

1. `/setup` — roda uma vez: assinatura, nichos padrão, onde publicar (Netlify grátis ou HostGator), com teste de publicação.
2. `/prospectar [nicho] [cidade]` — busca no Google Maps negócios nota ≥ 4.7 com site fraco (oferta redesign) ou sem site próprio (oferta site do zero) e gera `leads.md` com contato e ranking (padrão: 10 leads). Cada lead recebe uma **pontuação de perda** (0-100, onde o paciente se perde: no WhatsApp, na escolha, na busca), uma **faixa A/B/C** (se tem fôlego para pagar) e o **problema principal** escrito como o dono diria, com evidência que qualquer um confere. Com a chave da API do Google Places (opcional), a busca fica mais rápida e dentro dos termos do Google.
3. `/auditar [cliente|todos]` — checagem técnica rápida do site atual dos leads de redesign (como o Google, as IAs e um celular veem), com 3 a 5 problemas e a evidência de cada um. Serve de prova extra na proposta e no follow-up.
4. `/redesenhar` — recria as páginas dos 5+ melhores leads com estética premium, mantendo o conteúdo, logo e paleta reais do cliente; para quem não tem site, cria a página a partir do perfil do Google e do Instagram, sem inventar nada.
5. `/editor [cliente]` — gera versão editável no navegador (textos e imagens) com exportação da página final.
6. `/publicar [cliente|todos]` — sobe no Netlify (`previas-seunome.netlify.app/clientes/[slug]/`, grátis, um deploy por lote) ou na HostGator (`dominio.com/clientes/[slug]/`), gera a página-capa de apresentação (antes/depois personalizado, `proposta.html`) e só conclui com HTTPS validado.
7. `/video [cliente|todos]` — gera um vídeo vertical de 20 s com o antes e depois de cada lead (HyperFrames): o site atual no celular, a página nova rolando e o convite para responder. É para mandar no WhatsApp antes da mensagem; nunca vai anexado em e-mail.
8. `/proposta [cliente|todos]` — escreve o e-mail sobre **uma coisa só** (o problema principal, nas palavras do próprio cliente), com o plano de prova ("Vim pelo site" no WhatsApp), sem preço; passa pela checklist anti-spam e por uma rubrica de qualidade, e cria o rascunho no Gmail com a página-capa como único link.
9. `/respostas` — verifica no Gmail quem respondeu e atualiza o dashboard sozinho (dica: agende a verificação diária).
10. `/followup [cliente]` — 3+ dias sem resposta? Gera o follow-up (1 por lead, nunca repete) com uma **prova nova** — o vídeo, uma linha da auditoria ou quem faz certo na cidade —, nunca "só passando para lembrar".
11. `/contrato [cliente]` — cliente fechou? Gera a minuta do contrato (pronta pra PDF) com os dados do negócio e deixa o rascunho no Gmail.

## Créditos

A pontuação de leads, a auditoria e o método da proposta (uma coisa só, evidência, plano de prova, rubrica) são adaptações em português do pacote [boring-marketing-skills](https://github.com/boringmarketer/boring-marketing-skills) (MIT, © 2026 Boring Marketing, LLC): skills `find-local-clients`, `site-audit` e `pitch-the-fix`. Detalhes em `NOTICE.md`.

## Manual e publicação automática

O pacote inclui `manual.html` — o manual completo do usuário, copiado pra pasta no `/setup` e **atualizado a cada versão do plugin**. A publicação é automática nos dois provedores: token do Netlify (ou senha da HostGator) preenchido uma vez no dashboard + publicador local instalado com 1 duplo clique. Sem login em painel nenhum.

## Dashboard local

O plugin mantém um painel de controle na sua pasta: `prospector.db` (banco SQLite) + `dashboard.html`. Duplo clique em `iniciar-dashboard.bat` (requer Python) abre o painel completo em http://localhost:8765 — kanban com drag & drop, edição, exclusão, funil, comparador antes/depois integrado, follow-ups, controle de contratos (pendente/enviado/assinado) e painel financeiro (recebido, a receber e MRR das manutenções), tudo salvo no banco.

## Requisitos

- Extensão Claude in Chrome conectada (prospecção no Maps e fallback de deploy)
- Conector do Gmail (rascunhos de proposta)
- Pasta conectada no Cowork (armazena config, leads e sites)
- Conta grátis no Netlify com token de acesso, ou hospedagem HostGator com acesso ao cPanel
- Para os scripts de prospecção e auditoria: Python 3 (o mesmo do dashboard)
- Opcional: chave da API do Google Places (prospecção mais rápida e dentro dos termos do Google) e chave da API PageSpeed (velocidade na auditoria)
- Para o `/video`: Node.js 18+ (o Claude instala o resto na primeira vez; se o ambiente dele não conseguir, um duplo clique em `gerar-videos.bat` gera os vídeos no seu computador)

## Onde ficam os dados

Tudo na pasta conectada: `prospector-config.json` (preferências e credenciais — o token do Netlify e a senha do cPanel ficam em texto no seu computador), `publicacao-netlify/` (cópia de tudo que está no ar no Netlify — não apague), `leads.md` (pipeline) e `sites/[slug]/` (páginas criadas; em `sites/[slug]/video/`, o vídeo de prévia; em `sites/[slug]/auditoria.md`, a checagem do site atual). Os scripts ficam em `ferramentas-prospeccao/`, `ferramentas-auditoria/` e `ferramentas-video/`.

## Como atualizar

No app do Claude: Configurações → Plugins → Prospector de sites → **Atualizar** (no Claude Code do terminal: `/plugin marketplace update prospector-iran`). Depois abra uma conversa nova. Versão certa: 2.5.0, com `/auditar` na lista de comandos.
