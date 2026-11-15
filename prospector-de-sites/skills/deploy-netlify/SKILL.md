---
name: deploy-netlify
description: Esta skill deve ser usada ao publicar páginas no Netlify (hospedagem grátis) — publicação pelo publicador local automático via API do Netlify, criação do site na primeira vez, controle dos créditos do plano grátis e verificação das URLs. Acione quando o config tiver publicacao.provedor = "netlify" e o usuário disser "publicar", "subir o site", "colocar no ar", "deploy", "netlify" ou rodar /publicar ou o teste de conexão do /setup.
---

# Deploy no Netlify

Publicar páginas em `https://[siteNome].netlify.app/[pastaBase]/[slug]/` (página em `index.html`, capa em `proposta.html`), sem pagar hospedagem.

## Como o Netlify funciona aqui (ler antes de publicar)

- **Um site só para todas as prévias.** Todos os clientes moram no mesmo site do Netlify, cada um na sua pasta (`/clientes/[slug]/`). O nome do site (`siteNome`) vira o endereço: `previas-seunome.netlify.app`.
- **Cada deploy é uma foto completa do site.** O publicador guarda todos os clientes já publicados na pasta `publicacao-netlify/` (na pasta conectada) e sobe o site inteiro de uma vez. Nunca apague essa pasta: um deploy sem ela tiraria do ar os clientes antigos.
- **Créditos do plano grátis.** São 300 créditos por mês e cada deploy de produção custa 15, ou seja, cerca de 20 deploys por mês (a banda também gasta créditos). Ao estourar, o Netlify pausa o site até o mês seguinte, e todos os links de proposta param de abrir. Por isso:
  - **Publique o lote inteiro num único deploy.** Monte a fila com TODOS os clientes do lote (páginas e capas) e só então dispare. Nunca publique cliente por cliente.
  - Correção pequena num cliente (um telefone, um texto) também custa um deploy inteiro. Junte as correções e publique de uma vez.
  - O publicador conta os deploys do mês em `netlify-deploys.txt` e se recusa a passar do limite `netlify.limiteDeploysMes` do config (padrão 15, deixando folga para a banda). Se bloquear, avise o usuário e não tente contornar.
- **Prévias fora do Google.** O publicador cria `_headers` (cabeçalho `noindex`) e `robots.txt` no site, para as prévias não aparecerem em buscas nem competirem com o site atual do cliente.
- **HTTPS é automático** no domínio `netlify.app`. Não há AutoSSL nem configuração de certificado.

## Credenciais

Tudo vem de `prospector-config.json`:

```json
"publicacao": { "provedor": "netlify" },
"netlify": { "siteNome": "previas-seunome", "dominio": "previas-seunome.netlify.app", "token": "", "pastaBase": "clientes", "limiteDeploysMes": "15" }
```

- **O token vive SÓ nesse arquivo, no computador do usuário.** Nunca é digitado no chat e nunca aparece em saída, log ou comando mostrado ao usuário.
- Se o token estiver vazio, oriente o usuário: Netlify → avatar → **User settings → Applications → Personal access tokens → New access token**, com validade longa. Depois ele cola o token no dashboard → aba Configurações → Conexão Netlify → Salvar. Nunca pelo chat.
- `siteNome` usa só letras minúsculas, números e hífen, e precisa ser único em todo o Netlify. Se outra conta já usar o nome, o publicador registra o erro "esse nome de site já pertence a outra conta" e o usuário escolhe outro no dashboard.
- `dominio` é `[siteNome].netlify.app`, ou um domínio próprio se o usuário apontar um depois.
- Depois do primeiro deploy, o publicador grava `netlify-site.json` com o id e a URL do site. Esse arquivo não tem segredo.

## Publicação (publicador local automático)

A rede do sandbox do Cowork costuma bloquear a API do Netlify. Por isso a publicação roda no computador do usuário, pelo mesmo publicador da HostGator: os scripts ficam em `references/` da skill `deploy-hostgator` e servem aos dois provedores. Eles leem `publicacao.provedor` no config e escolhem sozinhos.

1. **Garanta os arquivos do publicador na pasta conectada** (copie de `skills/deploy-hostgator/references/`, sobrescrevendo versões antigas):
   - **Windows:** `publicar-agora.ps1`, `publicar-agora.bat`, `publicador-oculto.vbs` e `instalar-publicador.bat`.
   - **Mac:** `publicar-agora.command` e `instalar-publicador.command`. No Mac, o publicador precisa do Python 3, que o dashboard também usa.
2. **Primeira vez:** peça UM duplo clique no instalador (`instalar-publicador.bat` ou `.command`). É a mesma instalação única descrita na skill `deploy-hostgator`.
3. **Monte a fila** `fila-publicacao.txt` na raiz da pasta conectada, com uma linha por arquivo, para TODOS os clientes do lote:
   ```
   sites/[slug]/[slug].html|[pastaBase]/[slug]/index.html
   sites/[slug]/proposta.html|[pastaBase]/[slug]/proposta.html
   ```
   O caminho da direita é relativo à raiz do site. Um `public_html/` no começo é ignorado, então filas antigas da HostGator também funcionam.
4. **Aguarde ~2 minutos e confira** (o deploy leva alguns segundos depois que o publicador acorda):
   - `fila-publicada-[data].txt` → publicou. Leia a última linha de `publicador-log.txt`, que traz a URL do site e quantos deploys já foram usados no mês.
   - `fila-publicacao.txt` ainda existe → o publicador não rodou ou ficou sem internet e tenta de novo a cada minuto. Se a tarefa ainda não foi instalada, peça o duplo clique no instalador ou, como plano B, no `publicar-agora.bat` / `.command`.
   - `fila-com-erro.txt` → leia o erro no `publicador-log.txt`. Os casos comuns são token inválido (gerar outro) e nome de site já em uso (trocar o `siteNome`). Corrija com o usuário, renomeie de volta para `fila-publicacao.txt` e aguarde.
   - `fila-bloqueada-limite.txt` → acabou a cota de deploys do mês. Avise o usuário e não renomeie para forçar.

## Tentativa direta do sandbox (opcional, silenciosa)

Antes de esperar o publicador local, teste uma vez se o sandbox alcança a API:

```bash
curl -s -o /dev/null -w "%{http_code}" https://api.netlify.com/api/v1/
```

- **Respondeu 401 ou 200:** a rede passa. Rode o mesmo publicador daqui, com `bash publicar-agora.command --auto` na pasta conectada. Ele lê o token do arquivo sem exibi-lo e usa a mesma fila, o mesmo espelho e o mesmo contador.
- **Qualquer outro resultado (403, timeout):** deixe a fila para o publicador local, SEM DRAMA e sem novas tentativas.

## Verificação (obrigatória)

1. Abra `https://[dominio]/[pastaBase]/[slug]/` e `.../proposta.html` de cada cliente e confirme que carregam com o conteúdo certo e o cadeado.
2. Atualize `leads.md` e o dashboard com status `publicado` e a URL.
3. Informe ao usuário quantos deploys do mês já foram usados (está no log).

## Teste de conexão do /setup

Coloque na fila um `teste.html` simples ("Funcionou!") apontando para `[pastaBase]/teste/index.html` e peça a instalação do publicador. O primeiro deploy cria o site no Netlify e já valida token e nome. Esse teste gasta 1 dos deploys do mês. Diga isso ao usuário.

## O que nunca fazer

- Publicar um cliente por vez quando há um lote.
- Apagar `publicacao-netlify/`, `netlify-deploys.txt` ou `netlify-site.json`.
- Mostrar o token, pedir o token no chat ou colocá-lo em URL.
- Forçar deploy depois do bloqueio de limite.
