---
description: Busca no Google Maps negÃ³cios bem avaliados com sites ruins e gera a lista de leads
argument-hint: "[nicho] [cidade] â€” opcional, usa os padrÃµes do config"
---

Prospecte leads qualificados seguindo a skill `prospeccao-maps`.

## PreparaÃ§Ã£o

1. Leia `prospector-config.json` na pasta conectada. Se nÃ£o existir, oriente a rodar `/setup` primeiro.
2. Determine nicho e cidade: use os argumentos `$ARGUMENTS` se informados; senÃ£o, pergunte ao usuÃ¡rio qual dos nichos padrÃ£o do config usar (e confirme a cidade). O usuÃ¡rio SEMPRE pode trocar nicho e cidade na hora â€” nunca trave nos padrÃµes.
3. Leia `leads.md` na pasta conectada (se existir) para saber quais profissionais jÃ¡ foram avaliados â€” estes devem ser EXCLUÃDOS da nova busca.
4. Leia `nao-contatar.md` (se existir). Todo negÃ³cio que aparecer lÃ¡ fica FORA da busca â€” nÃ£o entra como qualificado nem como descartado, nÃ£o vai para a planilha e nÃ£o aparece no dashboard. Quem pediu para sair nÃ£o volta ao funil em rodada nenhuma, mesmo que o Maps devolva o perfil de novo.

## ExecuÃ§Ã£o

Use as ferramentas do Claude in Chrome (carregue via ToolSearch se necessÃ¡rio) para abrir o Google Maps e executar o fluxo completo descrito na skill `prospeccao-maps`:

- Buscar "[nicho] em [cidade]"
- Avaliar atÃ© 25 estabelecimentos ou atÃ© atingir o nÃºmero de leads qualificados do config (padrÃ£o 10), o que vier primeiro
- CritÃ©rio ouro: nota alta (â‰¥ 4.7) + muitas avaliaÃ§Ãµes (â‰¥ 40) + site ATIVO porÃ©m ruim + e-mail pÃºblico. Os trÃªs eliminatÃ³rios: sem site (ou site fora do ar/diretÃ³rio de terceiros) â†’ pula; site bom â†’ pula; sem e-mail â†’ pula. Sempre registrar descartados com o motivo e seguir buscando atÃ© bater a meta
- Para cada candidato, abrir o site em nova aba e avaliar a qualidade seguindo os critÃ©rios da skill
- Coletar: nome, nota, nÂº de avaliaÃ§Ãµes, telefone, **WhatsApp em formato 55DDDnÃºmero** (link wa.me no site ou celular do perfil do Maps â€” ver skill), e-mail, URL do site e o motivo objetivo pelo qual o site Ã© ruim

## SaÃ­da â€” Google Sheets + dashboard + cÃ³pia local

1. **Google Sheets**: salve os leads numa PLANILHA DO GOOGLE via conector do Google Drive â€” `create_file` com `contentMimeType: text/csv` e o CSV como `textContent` (a conversÃ£o automÃ¡tica cria uma planilha nativa do Sheets). TÃ­tulo: `Leads Prospector â€” [nicho] [cidade]`. Colunas: #, Nome, Nota, AvaliaÃ§Ãµes, E-mail, Telefone, Site atual, Motivo, SituaÃ§Ã£o (Qualificado/Descartado + motivo), Status, URL nova. Inclua TODOS os avaliados (qualificados E descartados), ranqueados por potencial (melhor nota + pior site primeiro). Retorne o link da planilha ao usuÃ¡rio.
2. **CÃ³pia local**: mantenha `leads.md` na pasta conectada como cÃ³pia de trabalho (o conector do Drive nÃ£o edita cÃ©lulas â€” os status `novo â†’ redesenhado â†’ publicado â†’ proposta enviada` sÃ£o atualizados no leads.md local, e a planilha do Google Ã© regenerada com os dados acumulados ao fim de cada comando que muda status). Em rodadas novas, some os leads novos aos antigos numa planilha sÃ³, nunca duplique cliente jÃ¡ avaliado.
3. **Dashboard**: crie/atualize `dashboard.html` na raiz da pasta conectada seguindo a skill `dashboard-leads` (template + merge do JSON embutido) â€” leads novos entram com `status: novo`, descartados com `status: descartado`.

A entrega final DEVE incluir a confirmaÃ§Ã£o explÃ­cita "Dashboard atualizado: [N] leads" (criando o dashboard pela skill `dashboard-leads` se a pasta nÃ£o tiver um â€” obrigatÃ³rio, nunca pule). Mostre a tabela ao usuÃ¡rio com o link da planilha e do `dashboard.html`, e sugira o prÃ³ximo passo: `/redesenhar` para os 5+ melhores leads.

