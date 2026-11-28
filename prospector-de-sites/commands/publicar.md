---
description: Publica as páginas redesenhadas (Netlify grátis ou HostGator) e retorna as URLs públicas
argument-hint: "[nome do cliente ou todos]"
---

Publique as páginas no provedor configurado em `prospector-config.json` → `publicacao.provedor`:

- `netlify` → skill `deploy-netlify`
- `hostgator`, ou campo ausente → skill `deploy-hostgator`

## Passos

1. **Leia o config.** Confira se a conexão do provedor está preenchida, sem nunca exibir senha ou token:
   - **Netlify**: `netlify.siteNome` e `netlify.token`.
   - **HostGator**: usuário, domínio, servidor e senha.

   Se faltar algo, oriente o usuário a preencher no dashboard → Configurações (nunca pelo chat) e não prossiga sem isso.
2. **Determine o que publicar**: `$ARGUMENTS` (um cliente ou "todos"), ou liste as páginas com status `redesenhado` em `leads.md` e pergunte.
   - **No Netlify, publique o lote inteiro de uma vez.** Cada deploy gasta créditos do plano grátis. Se o usuário pediu um cliente só e há outros redesenhados esperando, sugira incluir todos no mesmo deploy.
3. **Gere a página-capa de cada cliente** com o template da skill `proposta-email` que corresponde à oferta: `references/capa-proposta-template.html` (redesign, antes/depois) ou `references/capa-site-novo-template.html` (site do zero: `siteAntigo` vazio e motivo `[SITE DO ZERO]`). Preencha com os dados do lead e a assinatura do config e salve como `sites/[slug]/proposta.html`. É ela que vai no e-mail de proposta. A `__URL_NOVA__` é `https://[dominio]/[pastaBase]/[slug]/`, com o domínio do provedor ativo.
4. **Publique seguindo a skill do provedor.** Monte UMA `fila-publicacao.txt` com página (`index.html`) e capa (`proposta.html`) de TODOS os clientes do lote. O publicador automático local sobe tudo sozinho.
   - **Netlify**: caminho remoto `[pastaBase]/[slug]/index.html`. Aguarde ~2 minutos e confira a fila renomeada e o `publicador-log.txt`.
   - **HostGator**: caminho remoto `public_html/[pastaBase]/[slug]/index.html`. Aguarde ~90s.
   - Se a tarefa agendada ainda não foi instalada, peça o duplo clique único no `instalar-publicador.bat` (ou `.command` no Mac).
5. **Verificação HTTPS (bloqueante)**: abra cada URL com `https://` e confirme que carrega com cadeado válido.
   - **Netlify**: o HTTPS é automático.
   - **HostGator**: se o HTTPS falhar, siga a seção "HTTPS obrigatório" da skill `deploy-hostgator` (AutoSSL no cPanel).
   - Link `http://` NUNCA vai para cliente.
6. **Atualize** `leads.md` e o banco do dashboard: status `publicado` + URL pública nova.

## Saída

1. Liste, por cliente, a URL da página nova e a URL da capa (`.../proposta.html`), ambas testadas em https.
2. **No Netlify**, informe também quantos deploys do mês já foram usados (está no `publicador-log.txt`).
3. Sugira os próximos passos: `/video` para gerar o vídeo de prévia (antes e depois) dos leads que vão receber a proposta por WhatsApp, e `/proposta` para enviar os e-mails e as mensagens.
