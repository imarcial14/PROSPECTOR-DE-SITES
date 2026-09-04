---
name: proposta-email
description: Esta skill deve ser usada ao escrever e enviar a proposta comercial por e-mail para um lead prospectado â€” e-mail de apresentaÃ§Ã£o da nova versÃ£o do site, com rapport e sem preÃ§o. Acione quando o usuÃ¡rio disser "enviar proposta", "e-mail para o cliente", "mandar o site para o cliente" ou rodar /proposta ou /followup.
---

# Proposta por e-mail

O e-mail NÃƒO vende â€” ele desperta curiosidade e prova trabalho feito. O fechamento (preÃ§o, escopo, reuniÃ£o) acontece na resposta. Um e-mail que parece de vendedor morre no spam; um e-mail que parece de uma pessoa que jÃ¡ trabalhou de graÃ§a pro destinatÃ¡rio Ã© aberto e respondido.

## PrincÃ­pios

1. **Rapport primeiro.** Abrir com elogio ESPECÃFICO e verificÃ¡vel: a nota no Google, uma avaliaÃ§Ã£o real citada, uma credencial do site. Nunca elogio genÃ©rico.
2. **A dor sem ofensa.** Apontar 1-2 defeitos objetivos do site atual como oportunidade ("notei que no celular o site fica difÃ­cil de ler"), nunca como crÃ­tica ao profissional.
3. **A prova antes do pedido.** O trabalho JÃ estÃ¡ feito e no ar. O link Ã© a proposta.
4. **Zero preÃ§o.** PreÃ§o sÃ³ na conversa que a resposta abre.
5. **Zero pressÃ£o.** Sem urgÃªncia falsa, sem "Ãºltimas vagas". Um Ãºnico CTA: dar uma olhada e responder o que achou.
6. **Curto.** 120-180 palavras. Profissional ocupado nÃ£o lÃª e-mail longo de desconhecido.
7. **Origem declarada e saÃ­da fÃ¡cil.** O destinatÃ¡rio nÃ£o pediu esse e-mail. Dizer de onde veio o contato e como nÃ£o receber mais Ã© obrigatÃ³rio â€” uma linha, no fim, antes da assinatura. Isso nÃ£o Ã© formalidade jurÃ­dica enfeitando o rodapÃ©: quem sabe de onde vocÃª veio confia mais, e quem pode sair sem esforÃ§o nÃ£o clica em "marcar como spam" â€” que Ã© o que de fato destrÃ³i a reputaÃ§Ã£o do remetente. TransparÃªncia aqui protege a entrega dos prÃ³ximos e-mails.

## Estrutura

- **Assunto**: pergunta pessoal e especÃ­fica, â‰¤ 60 caracteres, sem cara de marketing. Ex.: `Dra. [Nome], posso te mostrar uma coisa sobre seu site?` ou `Preparei algo para a [ClÃ­nica X]`.
- **ParÃ¡grafo 1**: quem encontrou + elogio especÃ­fico (avaliaÃ§Ãµes/credencial).
- **ParÃ¡grafo 2**: observaÃ§Ã£o sobre o site atual (1-2 pontos objetivos).
- **ParÃ¡grafo 3**: "preparei uma nova versÃ£o, jÃ¡ no ar" + O ÃšNICO LINK do e-mail: a pÃ¡gina-capa (`.../proposta.html`), que mostra antes e depois lado a lado. Se a capa nÃ£o existir, linkar a pÃ¡gina nova direto.
- **ParÃ¡grafo 4**: CTA â€” abrir no celular tambÃ©m, responder com a impressÃ£o.
- **Linha de origem e saÃ­da** (OBRIGATÃ“RIA, uma linha sÃ³, antes da assinatura): onde o contato foi encontrado + como sair. Escrever no mesmo tom humano do resto do e-mail, nunca em juridiquÃªs nem em fonte menor. Modelos:
  - `Achei seu contato no site da [nome do negÃ³cio]. Se preferir nÃ£o receber mais e-mails meus, Ã© sÃ³ responder "sair" que eu nÃ£o escrevo de novo.`
  - `Cheguei atÃ© vocÃª pelo perfil da [negÃ³cio] no Google. Se nÃ£o for do seu interesse, responde "sair" que eu tiro seu contato da minha lista.`
  - Diga a origem REAL: se o e-mail veio do rodapÃ© do site, Ã© "no site"; se veio do perfil do Maps, Ã© "no Google". NÃ£o generalizar, nÃ£o inventar.
- **Assinatura**: nome, apresentaÃ§Ã£o e WhatsApp do config (assinatura completa humaniza e reduz suspeita).

## Checklist anti-spam (BLOQUEANTE â€” rodar antes de criar o rascunho)

Revise o e-mail pronto contra CADA item; se falhar em qualquer um, reescreva antes de criar o rascunho:

- [ ] **1 link sÃ³** (a pÃ¡gina-capa). Dois links no mÃ¡ximo se incluir o site antigo â€” nunca mais que isso.
- [ ] **Sem encurtador de URL** (bit.ly e afins = spam na certa). O link Ã© o domÃ­nio real, com `https://`.
- [ ] **Link como Ã¢ncora HTML com texto visÃ­vel limpo.** O Gmail embrulha TODO link em um redirect prÃ³prio (`google.com/url?q=...`) ao salvar â€” nÃ£o dÃ¡ pra impedir, e em corpo de texto puro o embrulho fica VISÃVEL, o que parece golpe. Por isso o rascunho Ã© criado com corpo HTML e o link como Ã¢ncora: `<a href="https://[dominio]/[pastaBase]/[slug]/proposta.html">https://[dominio]/[pastaBase]/[slug]/proposta.html</a>` â€” texto visÃ­vel = a URL limpa montada a partir do config (nunca copiada de outro e-mail). O redirect do Google fica sÃ³ no href invisÃ­vel, como em qualquer e-mail do Gmail. Depois de criar, confira o rascunho: o texto visÃ­vel deve comeÃ§ar em `https://[dominio do config]`.
- [ ] **DomÃ­nio limpo e humano.** Se o domÃ­nio do config for um subdomÃ­nio tÃ©cnico/temporÃ¡rio (cheio de nÃºmeros, tipo `nome1783367206076.1711244.meusitehostgator.com.br`), PARE antes de enviar qualquer proposta: link assim parece golpe e mata a confianÃ§a que a capa constrÃ³i. Oriente o usuÃ¡rio a ativar o domÃ­nio prÃ³prio (grÃ¡tis no plano da HostGator: cPanel â†’ Domains, ou registro em registro.br) e atualizar o campo `dominio` nas ConfiguraÃ§Ãµes do dashboard. Proposta sÃ³ sai com domÃ­nio apresentÃ¡vel.
- [ ] **Sem palavras-gatilho**: grÃ¡tis, promoÃ§Ã£o, imperdÃ­vel, oferta, desconto, clique aqui, 100%, garantido, urgente.
- [ ] **Sem CAIXA ALTA no assunto, sem "!!", sem emoji** no assunto.
- [ ] **Texto simples** â€” corpo HTML minimalista (sÃ³ parÃ¡grafos e a Ã¢ncora do link; zero cores, botÃµes, imagens ou anexos) (anexo de desconhecido aumenta score de spam E medo de abrir; a capa no link substitui o preview).
- [ ] **Assunto â‰¤ 60 caracteres**, formulado como pergunta ou frase pessoal com o nome do negÃ³cio.
- [ ] **Primeira linha 100% personalizada** (nome + fato real das avaliaÃ§Ãµes) â€” filtros de spam e humanos reconhecem template genÃ©rico.
- [ ] **Remetente = conta Gmail pessoal ativa do usuÃ¡rio** (jÃ¡ tem SPF/DKIM do Google). Nunca sugerir disparo em massa: os envios sÃ£o 1 a 1, poucos por dia â€” padrÃ£o humano.
- [ ] **Linha de origem e saÃ­da presente**, antes da assinatura, dizendo onde o contato foi encontrado e como pedir para nÃ£o receber mais. Sem ela, o rascunho NÃƒO Ã© criado. NÃ£o vale colocar em fonte menor, em cinza claro nem depois da assinatura como rodapÃ© jurÃ­dico â€” Ã© uma frase normal do e-mail.
- [ ] **Lead conferido contra `nao-contatar.md`** (ver seÃ§Ã£o abaixo). Se o e-mail, o domÃ­nio ou o nome do negÃ³cio estiver lÃ¡, PARE: nÃ£o escreva, nÃ£o crie rascunho, e avise o usuÃ¡rio que esse lead pediu para nÃ£o ser contatado.

## Envio

- Modo **rascunho** (padrÃ£o): criar via conector do Gmail (`create_draft`) com destinatÃ¡rio, assunto e corpo prontos. Avisar o usuÃ¡rio para revisar antes de enviar.
- Modo **enviar direto**: se o conector nÃ£o suportar envio, abrir o Gmail web via Claude in Chrome, ou criar o rascunho e avisar.
- Nunca enviar para lead sem e-mail confirmado; nesses casos, sugerir contato via WhatsApp com a mesma mensagem adaptada.

## Lista de nÃ£o contatar (`nao-contatar.md`)

Um pedido de saÃ­da que nÃ£o Ã© respeitado Ã© pior que nÃ£o ter oferecido a saÃ­da: o destinatÃ¡rio pediu, foi ignorado, e o prÃ³ximo passo dele Ã© marcar como spam â€” que atinge a reputaÃ§Ã£o do remetente para TODOS os envios futuros, nÃ£o sÃ³ para aquele lead.

**O arquivo.** `nao-contatar.md`, na raiz da pasta conectada. Se nÃ£o existir, crie na primeira vez que for necessÃ¡rio:

```markdown
# NÃ£o contatar

Leads que pediram para nÃ£o receber mais e-mails, ou que devem ser evitados.
Este arquivo Ã© consultado antes de QUALQUER envio. NÃ£o remova linhas daqui.

| E-mail | NegÃ³cio | Data do pedido | Como pediu |
| --- | --- | --- | --- |
```

**Quando escrever nele.** Sempre que houver qualquer sinal de que a pessoa nÃ£o quer contato â€” nÃ£o exija a palavra exata "sair". Contam como pedido de saÃ­da: "sair", "remover", "nÃ£o tenho interesse", "nÃ£o me mande mais", "descadastrar", "pare de me enviar", "unsubscribe", ou qualquer resposta hostil ao contato. Na dÃºvida entre "Ã© um nÃ£o para a oferta" e "Ã© um nÃ£o para o contato", trate como pedido de saÃ­da â€” o custo de errar para o lado cauteloso Ã© um lead a menos; o custo de errar para o outro lado Ã© uma denÃºncia de spam.

**O que acontece com o lead.** Status vira `nao-contatar` no banco/`leads.md` e no dashboard. Ele sai de toda seleÃ§Ã£o futura: proposta, follow-up, nova rodada de prospecÃ§Ã£o. NÃ£o Ã© "frio" (frio pode ser retomado depois) â€” Ã© definitivo.

**ConfirmaÃ§Ã£o ao lead.** OfereÃ§a ao usuÃ¡rio criar UM rascunho curto de confirmaÃ§Ã£o, sem oferta nenhuma e sem link: `Sem problema, [nome] â€” jÃ¡ removi seu contato. Desculpa o incÃ´modo e sucesso com a [negÃ³cio].` Ã‰ o Ãºltimo e-mail, e ele fecha bem. Se o usuÃ¡rio preferir nÃ£o responder nada, tambÃ©m estÃ¡ certo â€” o que nÃ£o pode Ã© responder com mais oferta.

**TambÃ©m entram aqui**, mesmo sem pedido explÃ­cito: e-mails que voltaram (bounce) e leads que o usuÃ¡rio mandar excluir manualmente.

## PÃ¡gina-capa (o que o cliente vÃª ao clicar)

O link do e-mail leva Ã  pÃ¡gina-capa gerada no `/publicar` (template em `references/capa-proposta-template.html`): nome do cliente no topo, antes/depois lado a lado e a assinatura do usuÃ¡rio. Ela existe para dar credibilidade ao clique â€” o cliente vÃª o prÃ³prio negÃ³cio, nÃ£o um link estranho. ExigÃªncias: servida em `https://`, personalizada com dados reais, sem pedido de dado pessoal nenhum.

## Depois do envio

Registrar no banco/`leads.md` (status + data) e no dashboard. As respostas sÃ£o verificadas pelo comando `/respostas` (Gmail via conector) â€” sugira ao usuÃ¡rio agendar a verificaÃ§Ã£o diÃ¡ria. Follow-up pelo `/followup` apÃ³s 3+ dias Ãºteis sem resposta (1 Ãºnico follow-up por lead: curto, gentil, "conseguiu ver a pÃ¡gina?").

