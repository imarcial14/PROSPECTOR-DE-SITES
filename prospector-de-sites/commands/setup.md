---
description: Configura o plugin — assinatura, preferências e publicação (Netlify grátis ou HostGator) — roda uma vez
---

Configure o ambiente do Prospector de Sites. Siga esta ordem:

## 1. Pasta de trabalho

Verifique se há uma pasta do usuário conectada. Se não houver, peça para conectar uma pasta (ex.: "Clientes") usando a ferramenta de solicitação de pasta — tudo (config, leads e sites criados) será salvo nela para persistir entre sessões.

## 2. Verificar config existente

Procure `prospector-config.json` na pasta conectada. Se existir, mostre um resumo (sem exibir a senha nem o token) e pergunte o que o usuário quer atualizar. Se não existir, colete os dados abaixo.

## 3. Dados do usuário (perguntar via AskUserQuestion / formulário)

Colete:

- **Assinatura da proposta**: nome completo, como quer se apresentar (ex.: "Designer de páginas de alta conversão") e WhatsApp/telefone de contato.
- **Nichos padrão de prospecção**: sugira nutricionistas, psicólogos, advogados e psiquiatras como ponto de partida, mas deixe o usuário editar livremente.
- **Cidade/região padrão**.
- **Leads qualificados por busca**: padrão 10.
- **Ofertas**: quais leads buscar. Padrão: as duas — `redesign` (tem site ruim, proposta por e-mail) e `zero` (não tem site próprio, proposta por WhatsApp ou e-mail). Alternativas: só redesign, ou só site do zero.
- **Chave da API do Google Places (opcional)**: deixa a busca mais rápida e dentro dos termos do Google, que proíbem raspar o Maps com robô. Precisa de um projeto no Google Cloud com faturamento ativo e a "Places API (New)" ligada; a cota grátis mensal cobre muitas buscas. Sem chave, a prospecção segue pelo navegador, perfil a perfil. Grave em `prospeccao.placesApiKey`; nunca mostre a chave no chat.
- **Modo de envio da proposta**: padrão "criar rascunho no Gmail para revisão" (recomendado). Alternativa: enviar direto.

## 4. Onde publicar as prévias

Pergunte onde o usuário quer publicar e grave a escolha em `publicacao.provedor`:

- **Netlify (grátis, recomendado para começar)**: endereço `previas-seunome.netlify.app`, HTTPS automático e nenhum custo. Limite de cerca de 15 a 20 publicações por mês, sempre publicando o lote inteiro de uma vez.
- **HostGator (pago)**: domínio próprio e sem limite de publicações. Exige plano M ou superior.

Dá para começar no Netlify e migrar para a HostGator depois, trocando o provedor no config e publicando de novo.

### 4A. Netlify

NÃO colete o token pelo chat. Siga esta ordem:

1. **Conta**: o usuário entra em https://app.netlify.com (dá para entrar com o Google). Se o conector do Netlify estiver ligado nesta sessão, confirme a conta por ele sem expor dados.
2. **Nome do site**: pergunte no chat, porque não é segredo. Sugira `previas-[primeiro-nome]`, só com letras minúsculas, números e hífen. Explique que o nome vira o endereço que o cliente vai ver (`previas-iran.netlify.app/clientes/clinica-bella/`), por isso vale um nome limpo. Não use o nome de nenhum cliente.
3. **Token**: oriente o usuário a criar o token em Netlify → avatar → **User settings → Applications → Personal access tokens → New access token**, com validade longa. Depois ele abre o dashboard (`iniciar-dashboard.bat` ou `.command`) → aba **Configurações** → **Publicação** e preenche o nome do site e o token. O token vai do navegador direto para o `prospector-config.json`, sem passar pelo chat.
4. Peça para ele avisar quando salvar ("salvei"). Então LEIA o config, confirmando que `netlify.siteNome` e `netlify.token` estão preenchidos sem nunca exibir o token, e rode o teste da seção 5.

O site do Netlify é criado sozinho no primeiro deploy, pelo publicador. Não crie o site antes para não gastar créditos.

### 4B. HostGator

Pergunte se o usuário já contratou a hospedagem HostGator.

- **Se ainda não contratou**: explique brevemente que ele precisa de um plano que aceite múltiplos sites (plano M ou superior) e que ganha domínio grátis ao contratar. Sugira começar pelo Netlify (4A) enquanto isso. Se ele preferir esperar, salve o config parcial e encerre.
- **Se já contratou**: NÃO colete nenhum dado da HostGator pelo chat (nem usuário, nem servidor — e JAMAIS a senha). Tudo vai num lugar só, a aba Configurações do dashboard:
  1. Instrua: abra o dashboard (`iniciar-dashboard.bat` na pasta conectada) → aba **Configurações** → seção **Conexão HostGator**.
  2. Lá ele preenche os 4 campos + senha: usuário, domínio, servidor (os três aparecem na tela inicial do cPanel, coluna "General Information") e a senha do cPanel. Clica em "Salvar conexão" → tudo vai do navegador direto pro `prospector-config.json` no computador dele, sem passar pelo chat.
  3. Peça para ele avisar quando salvar ("salvei") — aí você LÊ o config (verificando que os campos estão preenchidos, sem nunca exibir a senha) e roda o teste de conexão.

  Nunca exiba, imprima ou registre a senha em nenhuma saída. Se ele preferir, editar o `prospector-config.json` na mão também vale.

## 5. Salvar e testar

Salve tudo em `prospector-config.json` na pasta conectada, neste formato:

```json
{
  "assinatura": { "nome": "", "apresentacao": "", "whatsapp": "" },
  "prospeccao": { "nichos": ["nutricionistas", "psicologos", "advogados", "psiquiatras"], "cidade": "", "leadsPorBusca": 10, "ofertas": ["redesign", "zero"], "placesApiKey": "" },
  "envio": { "modo": "rascunho" },
  "publicacao": { "provedor": "netlify" },
  "netlify": { "siteNome": "", "dominio": "", "token": "", "pastaBase": "clientes", "limiteDeploysMes": "15" },
  "hostgator": { "usuario": "", "dominio": "", "servidor": "", "senha": "", "pastaBase": "clientes" }
}
```

`netlify.dominio` é `[siteNome].netlify.app`, e o dashboard preenche esse campo sozinho. Mantenha os dois blocos, mesmo que só um esteja em uso.

Teste a publicação com o provedor escolhido:

- **Netlify**: siga o "Teste de conexão do /setup" da skill `deploy-netlify`. Esse teste usa a instalação do publicador do item 7B, então faça o 7B antes. Avise que o teste gasta 1 dos deploys do mês.
- **HostGator**: siga a skill `deploy-hostgator`, publicando uma página `teste.html` simples.

Informe a URL pública ao usuário. Se o teste falhar, diagnostique pelo `publicador-log.txt` (credenciais, nome do site, rede) antes de concluir.

## 6. Dashboard inicial

Siga a seção "Setup" da skill `dashboard-leads`: copie `dashboard-server.py` e `iniciar-dashboard.bat` para a raiz da pasta conectada, crie o banco `prospector.db` (schema da skill) e gere o `dashboard.html` do template. Explique ao usuário: duplo clique em `iniciar-dashboard.bat` abre o painel completo em http://localhost:8765 com edição/exclusão salvando no banco (requer Python no Windows; sem ele, o dashboard.html abre no modo leitura).

## 7B. Entregar o manual e os scripts

Copie da pasta do plugin para a pasta conectada (sobrescrevendo versões antigas): `manual.html` (manual do usuário) e os arquivos do publicador conforme o sistema do usuário (skill `deploy-hostgator`, references) — Windows: `publicar-agora.ps1/.bat`, `publicador-oculto.vbs`, `instalar-publicador.bat` · Mac: `publicar-agora.command`, `instalar-publicador.command` — mais o iniciador do dashboard certo (`iniciar-dashboard.bat` ou `.command`). Peça UM duplo clique no instalador do publicador (registra o publicador automático — única vez na vida; o teste de conexão do item 5 usa esse fluxo). O mesmo publicador serve ao Netlify e à HostGator: ele lê `publicacao.provedor` no config. Apresente o `manual.html` ao usuário com a frase: "Esse é o seu manual — guarda ele que responde 90% das dúvidas."

## 7. Encerrar

Confirme o que foi salvo e explique o ciclo (guiando SEMPRE o próximo passo ao fim de cada comando): `/prospectar` → `/redesenhar` → `/publicar` → `/proposta`, com `/editor` opcional para ajustes manuais e o `dashboard.html` como painel de controle de tudo.
