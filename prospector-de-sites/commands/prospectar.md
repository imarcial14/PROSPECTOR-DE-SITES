---
description: Busca no Google Maps negócios bem avaliados com site ruim (redesign) ou sem site próprio (site do zero) e gera a lista de leads
argument-hint: "[nicho] [cidade] [só redesign|só sem site] — opcional, usa os padrões do config"
---

Prospecte leads qualificados seguindo a skill `prospeccao-maps`.

## Preparação

1. Leia `prospector-config.json` na pasta conectada. Se não existir, oriente a rodar `/setup` primeiro.
2. Determine nicho e cidade: use os argumentos `$ARGUMENTS` se informados; senão, pergunte ao usuário qual dos nichos padrão do config usar (e confirme a cidade). O usuário SEMPRE pode trocar nicho e cidade na hora — nunca trave nos padrões.
3. Leia `leads.md` na pasta conectada (se existir) para saber quais profissionais já foram avaliados — estes devem ser EXCLUÍDOS da nova busca.
4. Leia `nao-contatar.md` (se existir). Todo negócio que aparecer lá fica FORA da busca — não entra como qualificado nem como descartado, não vai para a planilha e não aparece no dashboard. Quem pediu para sair não volta ao funil em rodada nenhuma, mesmo que o Maps devolva o perfil de novo.

## Execução

**Fonte da lista.** Se o config tiver `prospeccao.placesApiKey`, comece pela API do Google Places (`ferramentas-prospeccao/buscar_places.py`, copiado da skill na primeira vez, chave passada pela variável `GOOGLE_PLACES_API_KEY`) e depois abra no navegador só os perfis que passarem no Filtro 1. Sem chave, use o navegador perfil a perfil. Nunca extraia o painel de resultados do Maps em massa por script: os termos do Google proíbem.

Use as ferramentas do Claude in Chrome (carregue via ToolSearch se necessário) para abrir os perfis e executar o fluxo completo descrito na skill `prospeccao-maps`:

- Buscar "[nicho] em [cidade]"
- Avaliar até 25 estabelecimentos ou até atingir o número de leads qualificados do config (padrão 10), o que vier primeiro
- Ofertas ativas: `prospeccao.ofertas` do config (`redesign` e/ou `zero`; sem o campo, só `redesign`). Se `$ARGUMENTS` disser "só sem site" ou "só redesign", restrinja a busca a essa oferta
- Critério ouro, comum às duas ofertas: nota alta (≥ 4.7) + muitas avaliações (≥ 40)
  - **Redesign**: site próprio ATIVO porém ruim + e-mail público. Eliminatórios: site bom → pula; sem e-mail → pula
  - **Site do zero**: sem site próprio (nada, só Instagram/Linktree/link de WhatsApp/diretório, ou domínio próprio fora do ar) + WhatsApp (celular) público. Eliminatório: sem WhatsApp → pula. Motivo começa com `[SITE DO ZERO]` e `siteAntigo` fica vazio
  - Sempre registrar descartados com o motivo e seguir buscando até bater a meta (a meta soma as duas ofertas)
- Para cada candidato a redesign, abrir o site em nova aba e avaliar a qualidade seguindo os critérios da skill
- Coletar: nome, nota, nº de avaliações, telefone, **WhatsApp em formato 55DDDnúmero** (link wa.me no site/perfil ou celular do perfil do Maps — ver skill), e-mail, Instagram, URL do site (redesign), oferta e o motivo objetivo
- Rodar a checagem automática dos sites candidatos (`ferramentas-prospeccao/checar_sites.py`) e confirmar no celular os finalistas
- **Ranquear** pela `references/pontuacao.md` da skill: régua dos líderes, pontuação de perda (0-100), faixa A/B/C, estacionados e o **problema principal** de cada lead escrito como o dono diria, com evidência (URL, data, o que olhar). O problema principal vira o Motivo

## Saída — Google Sheets + dashboard + cópia local

1. **Google Sheets**: salve os leads numa PLANILHA DO GOOGLE via conector do Google Drive — `create_file` com `contentMimeType: text/csv` e o CSV como `textContent` (a conversão automática cria uma planilha nativa do Sheets). Título: `Leads Prospector — [nicho] [cidade]`. Colunas: #, Nome, Nota, Avaliações, Oferta, Faixa, Pontuação, E-mail, Telefone, WhatsApp, Site atual, Motivo (problema principal), Evidência, Situação (Qualificado/Estacionado/Descartado + motivo), Status, URL nova. Inclua TODOS os avaliados (qualificados, estacionados E descartados): faixa A pela pontuação, depois B, depois C, depois estacionados e descartados. Feche com a nota de fontes e suposições da skill. Se a planilha da mesma busca já existir, crie a nova com os dados acumulados e mova a anterior para a lixeira (`trash_file`, recuperável). Retorne o link da planilha ao usuário.
2. **Cópia local**: mantenha `leads.md` na pasta conectada como cópia de trabalho (o conector do Drive não edita células — os status `novo → redesenhado → publicado → proposta enviada` são atualizados no leads.md local, e a planilha do Google é regenerada com os dados acumulados ao fim de cada comando que muda status). Em rodadas novas, some os leads novos aos antigos numa planilha só, nunca duplique cliente já avaliado.
3. **Dashboard**: crie/atualize `dashboard.html` na raiz da pasta conectada seguindo a skill `dashboard-leads` (template + merge do JSON embutido) — leads novos entram com `status: novo` (com `pontuacao`, `faixa` e `evidencia`), descartados e estacionados com `status: descartado` (o motivo em `obs`; estacionado começa com "Estacionado:").

A entrega final DEVE incluir a confirmação explícita "Dashboard atualizado: [N] leads" (criando o dashboard pela skill `dashboard-leads` se a pasta não tiver um — obrigatório, nunca pule). Mostre a tabela ao usuário com o link da planilha e do `dashboard.html`: os 5 primeiros com faixa, pontuação e problema principal, quantos são de redesign e quantos de site do zero, e o vazamento mais comum da cidade. Sugira o próximo passo: `/redesenhar` para os 5+ melhores da faixa A (o comando cria os sites do zero também) e, para leads de redesign, `/auditar` quando quiser uma prova extra para a proposta ou o follow-up. Se a busca rendeu menos da metade da meta, diga isso com os números e sugira outro nicho, região maior ou um mínimo de avaliações menor.

