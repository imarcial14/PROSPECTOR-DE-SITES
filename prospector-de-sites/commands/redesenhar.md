---
description: Redesenha os sites dos leads (ou cria do zero, para quem não tem site) com estética premium — lote de 5 ou mais
argument-hint: "[URLs ou nomes dos leads] — opcional, usa os 5+ melhores de leads.md"
---

Redesenhe as páginas dos leads seguindo a skill `redesign-premium`. Ela é obrigatória — leia a skill ANTES de escrever qualquer HTML.

O lote pode misturar as duas ofertas. Lead com `siteAntigo` vazio e motivo começando por `[SITE DO ZERO]` não tem site para redesenhar: a página é CRIADA a partir do perfil do Google e das redes, seguindo a seção "Site do zero" da skill `redesign-premium`.

## Seleção dos clientes

1. Leia `prospector-config.json` e `leads.md` na pasta conectada.
2. Se `$ARGUMENTS` trouxer URLs ou nomes, use-os. Senão, selecione os leads com status `novo` mais bem ranqueados — **mínimo de 5 clientes por lote** (se houver menos de 5 leads novos, use todos e avise que rodar `/prospectar` de novo aumenta o lote).
3. Confirme a lista com o usuário antes de começar.

## Para cada cliente do lote

1. **Extração** (lead de site do zero: siga a "Coleta para site do zero" da skill `redesign-premium` em vez deste passo — perfil do Maps, avaliações, fotos do perfil e bio do Instagram — e salve `sites/[slug]/fontes.md`): abra o site original no Claude in Chrome (o sandbox costuma bloquear fetch direto a esses domínios). Extraia TODO o conteúdo real: textos, serviços, formação/credenciais, endereço, telefone/WhatsApp, e-mail, redes sociais, horários, paleta de cores e — OBRIGATÓRIO — as URLs reais do logo e das fotos (via JavaScript no navegador: colete `img.currentSrc` de todas as imagens; se forem lazy-load, role a página até o fim antes de coletar). Tire um screenshot do site original para referência e, se o logo tiver texto, um recorte do logo para identificar a fonte.
2. **Referências visuais**: siga a seção "Referências visuais" da skill `redesign-premium`. Escolha o estilo-base no Refero a partir de `references/referencias-por-nicho.md`, sem repetir estilo entre clientes do mesmo nicho no lote. Tente identificar a fonte do logo e defina o par de fontes. Salve `sites/[slug]/referencias.md`. Não escreva HTML antes desta etapa.
3. **Redesign**: aplique a skill `redesign-premium` na íntegra. Regra de ouro: NADA inventado — é uma nova versão da página do cliente, não uma página nova. O logo original e as fotos originais DEVEM aparecer na página nova (se o cliente não tem site/logo, use composição tipográfica — nunca invente logo). No site do zero, todo fato da página precisa estar no `fontes.md`.
4. **Salvar** na pasta conectada, com o nome do cliente no arquivo para fácil identificação:
   - `sites/[slug]/[slug].html` — a página final (arquivo único, autocontido, responsivo)
   - `sites/[slug]/[slug]-editor.html` — a MESMA página com a camada de edição visual injetada antes de `</body>` (script completo em `references/editor-visual.md` da skill `redesign-premium`). Gere SEMPRE, sem esperar o usuário pedir.
5. **Comparador (OBRIGATÓRIO — não é opcional)**: crie/atualize `comparar.html` na RAIZ da pasta conectada usando o template pronto `references/comparador-template.html` da skill `redesign-premium`: copie o template, substitua `__CLIENTES__` pelo array JSON dos clientes (formato documentado no rodapé do próprio template). Lead de site do zero entra com `"old": null` e `"motivo"` descrevendo a presença atual sem o marcador (ex.: "Hoje: só o perfil do Google e o Instagram @fulana"). Se `comparar.html` já existir, LEIA o array atual e acrescente os novos clientes no topo — nunca perca os antigos.
6. **Atualizar** o status do lead em `leads.md` para `redesenhado` e o `dashboard.html` (skill `dashboard-leads`): `status: redesenhado`.

## Checklist de saída (bloqueante)

Antes de apresentar qualquer resultado ao usuário, confirme que TODOS estes arquivos existem — se faltar algum, gere-o agora:

- [ ] `sites/[slug]/[slug].html` para CADA cliente do lote
- [ ] `sites/[slug]/[slug]-editor.html` para CADA cliente do lote
- [ ] `sites/[slug]/referencias.md` para CADA cliente do lote
- [ ] `sites/[slug]/fontes.md` para CADA cliente de site do zero
- [ ] `comparar.html` na raiz, com abas para TODOS os clientes do lote

Um redesign sem o editor ou sem o comparador é entrega incompleta — o usuário usa o comparador na proposta e no conteúdo dele.

## Verificação do lote

Antes de encerrar, para cada página criada: renderize/revise o HTML procurando textos placeholder esquecidos, links quebrados, seções vazias e problemas de contraste. Todos os CTAs devem apontar para o WhatsApp ou contato REAL do cliente.

## Saída (TRAVADA — siga exatamente este formato)

A entrega final ao usuário DEVE conter, nesta ordem, sem exceção:

1. **Cards de arquivo apresentados no chat** (via ferramenta de apresentação de arquivos): o `comparar.html` PRIMEIRO, depois a página e o editor de cada cliente. Se você não apresentou o card do `comparar.html`, a entrega está errada — apresente antes de escrever qualquer resumo.
2. **Resumo de 1 linha por cliente** (o que melhorou — ou, no site do zero, de onde veio o conteúdo — e qual estilo-base foi usado).
3. **Confirmação do dashboard**: frase explícita "Dashboard atualizado: [N] leads com status redesenhado" após atualizar o banco/dashboard conforme a skill `dashboard-leads` (se a pasta ainda não tem dashboard, CRIE-o agora pela skill — pasta nova nunca é desculpa para pular).
4. Orientação curta: `comparar.html` = antes/depois lado a lado · `[slug]-editor.html` = editar textos/imagens · próximo passo `/publicar`.

É PROIBIDO encerrar a resposta sem os itens 1 e 3. Se qualquer arquivo do checklist não existir, gere-o antes de responder.
