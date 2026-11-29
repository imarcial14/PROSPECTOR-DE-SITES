---
name: prospeccao-maps
description: Esta skill deve ser usada ao prospectar clientes no Google Maps — buscar negócios bem avaliados com site ruim (oferta "redesign") ou sem site próprio (oferta "site do zero"), qualificar leads, avaliar qualidade de sites de terceiros e montar a planilha de leads. Acione quando o usuário disser "prospectar", "buscar clientes", "achar leads", "clientes com site ruim", "clientes sem site" ou rodar /prospectar.
---

# Prospecção no Google Maps

Encontrar o cliente ouro: negócio que JÁ fatura bem (nota alta, muitas avaliações) mas perde clientes na internet. Não se cria demanda — conserta-se onde o dinheiro está escapando. Ele escapa de dois jeitos, e cada um vira uma oferta:

| Oferta | Quem é | O que se oferece | Canal da proposta |
| --- | --- | --- | --- |
| **redesign** | Tem site próprio ativo, porém ruim | "Uma versão muito melhor do SEU site" | E-mail (obrigatório) |
| **site do zero** | Não tem site próprio: só Instagram, Linktree, link de WhatsApp, diretório de terceiros, ou nada | "O site que o seu perfil no Google merece" | WhatsApp (obrigatório); e-mail se houver |

As ofertas ativas vêm de `prospeccao.ofertas` no config (`["redesign", "zero"]`; se o campo não existir, use só `redesign`, o comportamento antigo). O usuário pode restringir na hora ("só sem site", "só redesign").

## Ferramentas (instalação única)

Os scripts desta skill são Python só com a biblioteca padrão (nada para instalar). Na primeira vez, copie `scripts/` desta skill para `ferramentas-prospeccao/` na raiz da pasta conectada (sobrescrevendo versões antigas) e rode-os de lá.

## De onde vem a lista

Os termos do Google proíbem raspar conteúdo do Maps com robô (extrair a lista em massa, ferramentas de scraping). Por isso há dois caminhos, nesta ordem:

1. **API do Google Places (recomendado, se houver chave).** Se `prospeccao.placesApiKey` existir no config (ou a variável `GOOGLE_PLACES_API_KEY`), rode `python3 ferramentas-prospeccao/buscar_places.py` com 2 a 4 formas de busca que um paciente usaria (`"[nicho] em [cidade]"`, `"[nicho] [bairro] [cidade]"`, o serviço principal: `"implante dentário [cidade]"`), passando a chave pela variável de ambiente. Ele devolve nota, avaliações, site, telefone e o `place_id` de cada lugar, dentro do que os termos permitem. Depois, abra no navegador só os perfis que passarem no Filtro 1, como uma pessoa faria, para ler WhatsApp, e-mail e avaliações. Onde os dados aparecerem, cite "Fonte: Google Maps".
2. **Navegador, perfil a perfil (sem chave).** O fluxo abaixo, abrindo um perfil por vez como uma pessoa olhando — nunca extraindo o painel inteiro por script.

## Fluxo (via Claude in Chrome)

1. Abrir `https://www.google.com/maps` e buscar `[nicho] em [cidade]` (ou partir do CSV da API, se houver).
2. Percorrer os resultados um a um, em ordem. Para cada estabelecimento:
   - Abrir o perfil e ler nota, nº de avaliações, link do site e telefone.
   - **Filtro 1 — potencial financeiro**: nota ≥ 4.7 E avaliações ≥ 40. Reprovou → próximo. Vale para as duas ofertas.
   - **Filtro 2 — que oferta cabe**:
     - **Site próprio ativo** (domínio do profissional ou da clínica, abre e tem conteúdo) → segue para o Filtro 3 (oferta **redesign**).
     - **Sem site próprio** → oferta **site do zero**, se estiver ativa no config. Contam como "sem site próprio": nenhum link de site; Instagram, Facebook ou Linktree no lugar do site; link de WhatsApp (`wa.me`, `wa.link`, `api.whatsapp.com`); página em diretório de terceiros (Doctoralia, Boa Consulta, localtreino, acheioprofissional e afins). Se a oferta "zero" não estiver ativa, descarte com o motivo.
     - **Site próprio fora do ar** (erro, domínio expirado, certificado inválido) → trate como **site do zero** e anote o defeito no motivo ("domínio próprio fora do ar desde…"): o cliente já quis ter site, então a oferta é forte.
   - **Filtro 3 — site ruim** (só redesign): abrir o site em nova aba e avaliar pelos critérios abaixo. Site bom → descartar. Site ativo porém ruim → candidato.
   - **Filtro 4 — contato que fecha o ciclo**: redesign exige **e-mail**; site do zero exige **WhatsApp** (celular). Ver "Coleta por lead".
3. Parar ao atingir a meta de leads qualificados (config, padrão 10, somando as duas ofertas) ou após avaliar 25 estabelecimentos.
4. Pular estabelecimentos que já estão em `leads.md` (avaliados em buscas anteriores) ou em `nao-contatar.md`.
5. **Checagem automática dos sites** (candidatos a redesign): grave um CSV com a coluna `site` e rode `python3 ferramentas-prospeccao/checar_sites.py candidatos.csv > sites.csv`. Ele abre cada site como um celular e aponta: fora do ar, sem HTTPS, sem layout de celular, plataforma gratuita, rodapé antigo, e se há WhatsApp, telefone tocável ou "agendar" no topo — inclusive botão flutuante de WhatsApp. É evidência objetiva para os critérios abaixo e para a pontuação. Ele lê o HTML, não a tela: confirme no celular (390 px) os finalistas antes de afirmar algo na proposta. Se o ambiente não alcançar os sites (rede bloqueada), siga só pela avaliação no navegador.
6. **Ranquear** os qualificados pela seção "Pontuação" abaixo.

## Critérios de site ruim — oferta redesign (guardar o motivo específico)

Qualifica como lead se o site (ativo) tiver 2 ou mais destes problemas:

- Layout datado (aparência de template de 10+ anos, fontes de sistema, imagens esticadas/pixeladas)
- Sem CTA claro de agendamento/contato (nenhum botão de WhatsApp ou agenda visível na primeira dobra)
- Domínio gratuito ou hospedado em plataforma alheia (Google Sites, Wix grátis, Canva, subdomínio de terceiros com marca da plataforma)
- Não responsivo (quebra no mobile)
- Conteúdo desorganizado: serviços escondidos, sem hierarquia, texto corrido sem seções
- Sem prova social (nenhuma avaliação/depoimento, apesar da nota alta no Google)

O motivo anotado deve ser objetivo e verificável — ele será citado na proposta. Ex.: "domínio redireciona para Google Sites gratuito, template básico, sem CTA de agendamento".

## Motivo — oferta site do zero

O motivo descreve a presença atual, sem julgamento, começando SEMPRE pelo marcador `[SITE DO ZERO]` (é assim que os comandos seguintes reconhecem a oferta). Ex.:

- `[SITE DO ZERO] Sem site; perfil do Google aponta para o Instagram @nutri.fulana`
- `[SITE DO ZERO] Sem site; perfil do Google só tem link de WhatsApp (wa.link)`
- `[SITE DO ZERO] Domínio próprio fulana.com.br fora do ar (certificado inválido)`

Para site do zero, o campo `siteAntigo` fica **vazio** — a presença atual (Instagram, Linktree) vai no motivo, nunca no `siteAntigo`.

## Pontuação: em que ordem atacar e qual é o problema principal

Os filtros dizem quem entra; a pontuação diz em que ordem abordar e o que dizer. Carregue `references/pontuacao.md` antes de ranquear. Em resumo, por lead qualificado:

- **A régua da cidade.** Os 3 negócios da busca com mais avaliações (sem redes nacionais nem franquias) são os líderes. Anote a mediana deles: nota, nº de avaliações e avaliações nos últimos 90 dias.
- **Pontuação de perda (0 a 100)**, pelo ponto onde o paciente se perde: *alcançado* (quis marcar e não conseguiu: site fora do ar, sem site, sem WhatsApp na primeira tela, promessa do anúncio que a página não cumpre — até 55), *escolhido* (viu e marcou com outro: ritmo de avaliações parado, avaliações sem resposta — até 40) e *encontrado* (as IAs citam os líderes e não ele — até 5).
- **Faixa A, B ou C** ("pode pagar"), por sinais visíveis: volume de avaliações, anúncio ativo, equipe ou mais de uma unidade, estrutura de clínica, vaga aberta, 5+ anos, ticket alto.
- **Estacionar** quem tem avaliações recentes reclamando do atendimento em si, unidade de rede/franquia ou negócio fechado: vai para os descartados com o motivo, sem proposta.
- **O problema principal**, escrito como o dono diria, com evidência que um estranho confere em dois minutos (URL, data, o que olhar). Ele vira o **Motivo** (no site do zero, depois de `[SITE DO ZERO]`) e é a "uma coisa só" da proposta.

As perguntas às IAs ("melhor [nicho] em [cidade]") são feitas **uma vez por busca**, não por lead, com data. Nada de inventar dinheiro: a planilha nunca diz "perde R$ X por mês".

## Coleta por lead

Nome, nota, nº de avaliações, telefone, WhatsApp, e-mail, URL do site (redesign), Instagram (se houver), motivo (= problema principal), pontuação, faixa e evidência.

**WHATSAPP: capture SEMPRE, separado do telefone.** Fontes, na ordem: botão/link de WhatsApp no site do lead ou no perfil do Maps (procure `wa.me/`, `wa.link`, `api.whatsapp.com` — extraia o número do link; um `wa.link` precisa ser aberto para revelar o número); telefone celular do perfil do Maps (números com 9º dígito são celular no Brasil — assuma WhatsApp); bio do Instagram. Registre no formato internacional `55 + DDD + número` (ex.: `5511999990000`), pronto pra `wa.me`.

**Contato obrigatório, por oferta:**

- **Redesign → E-MAIL É OBRIGATÓRIO.** A proposta vai por e-mail. Procure nesta ordem: site (rodapé e página de contato), links `mailto:`, home do site da clínica onde atende, busca no Google por "[nome] + email/contato". Sem e-mail: descarte, registre na lista de descartados (com o contato que existir) e continue buscando.
- **Site do zero → WHATSAPP É OBRIGATÓRIO.** Quem não tem site raramente publica e-mail; a proposta vai pelo WhatsApp, enviada pelo próprio usuário. Telefone fixo sem WhatsApp não serve: descarte com o motivo "sem WhatsApp público". Se houver e-mail (bio do Instagram, Doctoralia), registre também — ele abre a opção de proposta por e-mail.

## Saída — Google Sheets + leads.md local

Destino principal: PLANILHA DO GOOGLE (via conector do Google Drive: `create_file` com CSV em `textContent` e `contentMimeType: text/csv` — converte automaticamente para Sheets). Título `Leads Prospector — [nicho] [cidade]`; incluir qualificados e descartados. Ordem: faixa A pela pontuação (maior primeiro), depois faixa B pela pontuação, depois faixa C, e por fim estacionados e descartados com o motivo. Incluir as colunas **Oferta** (`redesign` ou `site do zero`), **Pontuação**, **Faixa** e **Evidência**. Se usou a API do Places, escreva "Fonte: Google Maps" no fim do título ou na primeira linha. O conector não substitui o conteúdo de uma planilha existente: para regenerar, crie a planilha nova com os dados acumulados e mova a anterior para a lixeira (`trash_file`, recuperável), para não ficar uma lista desatualizada no Drive. Entregar o link ao usuário.

Cópia de trabalho local `leads.md` (mesmas colunas) para controle de status, já que o conector do Drive não edita células:

```markdown
| # | Nome | Nota | Aval. | Oferta | Faixa | Pontuação | E-mail | Telefone | WhatsApp | Site atual | Motivo | Evidência | Status | URL nova |
```

No banco do dashboard, a oferta não tem coluna própria: **lead de site do zero = `siteAntigo` vazio + motivo começando com `[SITE DO ZERO]`**. Pontuação, faixa e evidência vão nos campos `pontuacao`, `faixa` e `evidencia`.

No fim da lista, uma nota curta de **fontes e suposições** (até 10 linhas): quantos negócios avaliados e de onde vieram, quantos conferidos no celular e em que data, o que não deu para checar, e o vazamento mais comum da cidade ("8 dos 10 qualificados não mostram WhatsApp na primeira tela"). Essa última frase é ouro para post, artigo ou abordagem.

Status possíveis: `novo`, `redesenhado`, `publicado`, `proposta enviada`. Quando um status mudar (redesenhar/publicar/proposta), regenerar a planilha do Google com os dados acumulados e atualizar o `dashboard.html` (skill `dashboard-leads`). Nunca sobrescrever leads antigos — apenas acrescentar e atualizar.

## Boas práticas

- Trabalhar por região dá vantagem: menos concorrência na oferta e conhecimento local.
- Em nichos pequenos (cidade média, profissional autônomo), pouca gente passa de 40 avaliações. Se a busca terminar com menos da metade da meta, reporte isso com os números e sugira: outro nicho, região maior, ou baixar o mínimo de avaliações (nunca a nota) — sem baixar por conta própria.
- Enquanto o navegador trabalha, não interromper o fluxo com perguntas — só reportar a tabela final.
- Se o Google Maps pedir login/captcha, pausar e avisar o usuário.
- Para ganhar velocidade sem raspar o Maps, use a API do Places (seção "De onde vem a lista"). No navegador, leia um perfil por vez, como uma pessoa.
- Dados de lead (nomes, telefones, pontuações) ficam só na pasta conectada — nunca na memória do assistente.
