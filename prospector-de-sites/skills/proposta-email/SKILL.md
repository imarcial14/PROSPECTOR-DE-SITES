---
name: proposta-email
description: Esta skill deve ser usada ao escrever e enviar a proposta comercial para um lead prospectado — e-mail (ou mensagem de WhatsApp, para leads sem site e sem e-mail) de apresentação da nova versão do site ou do site criado do zero, com rapport e sem preço. Acione quando o usuário disser "enviar proposta", "e-mail para o cliente", "mandar o site para o cliente", "mensagem de WhatsApp para o lead" ou rodar /proposta ou /followup.
---

# Proposta por e-mail

O e-mail NÃO vende — ele desperta curiosidade e prova trabalho feito. O fechamento (preço, escopo, reunião) acontece na resposta. Um e-mail que parece de vendedor morre no spam; um e-mail que parece de uma pessoa que já trabalhou de graça pro destinatário é aberto e respondido.

## Princípios

1. **Rapport primeiro.** Abrir com elogio ESPECÍFICO e verificável: a nota no Google, uma avaliação real citada, uma credencial do site. Nunca elogio genérico.
2. **Uma coisa só, sem ofensa.** O e-mail aponta UM problema: o **problema principal** do lead (campo Motivo, com a Evidência ao lado, vindos da pontuação do `/prospectar`). Ele precisa passar em quatro testes: (a) o dono vê em 10 segundos no próprio celular; (b) faz perder paciente de um jeito que ele concordaria em voz alta; (c) a página nova já resolve; (d) dá para mostrar que funcionou em ~30 dias com um número que ele confia. Falhou no (d)? Escolha outro — "o site parece antigo" e "não aparece no ChatGPT" sozinhos falham. Diga como oportunidade, nunca como crítica ao profissional. Lista de problemas não vende: um problema circulado, sim.
3. **As palavras dele.** A evidência mais forte é a diferença entre o que ele promete e o que a página mostra, porque ele escreveu as duas metades: cite o anúncio dele (Biblioteca de Anúncios da Meta, Central de Transparência do Google), o perfil ("Agende online") ou o próprio site, entre aspas. Avaliação só se o problema for avaliação: a primeira linha e a data, para mostrar a lacuna, nunca para constranger.
4. **A prova antes do pedido.** O trabalho JÁ está feito e no ar. O link é a proposta.
5. **Plano de prova.** Uma frase dizendo como os dois vão saber que funcionou, com um número que ele já confia. Padrão: os botões da página nova mandam "Vim pelo site" no WhatsApp (a skill `redesign-premium` já preenche essa mensagem), então dá para contar quantos pacientes chegam por ela. Nunca prometa resultado.
6. **Zero preço.** Preço só na conversa que a resposta abre.
7. **Zero pressão.** Sem urgência falsa, sem "últimas vagas". Um único CTA: dar uma olhada e responder o que achou.
8. **Curto.** 120-180 palavras. Profissional ocupado não lê e-mail longo de desconhecido.
9. **Origem declarada e saída fácil.** O destinatário não pediu esse e-mail. Dizer de onde veio o contato e como não receber mais é obrigatório — uma linha, no fim, antes da assinatura. Isso não é formalidade jurídica enfeitando o rodapé: quem sabe de onde você veio confia mais, e quem pode sair sem esforço não clica em "marcar como spam" — que é o que de fato destrói a reputação do remetente. Transparência aqui protege a entrega dos próximos e-mails.

## Estrutura

- **Assunto**: a coisa dele, em poucas palavras, ou uma frase pessoal — ≤ 60 caracteres, sem cara de marketing. Ex.: `o WhatsApp no site da [Clínica X]`, `o site da [Clínica X] no celular`, `Preparei algo para a [Clínica X]`. Nunca "Pergunta rápida", nunca "Re:" falso.
- **Parágrafo 1**: quem você é em meia frase + elogio específico (avaliações/credencial).
- **Parágrafo 2**: a **uma coisa só**, com a evidência nas palavras dele e o que ela custa em uma frase sobre um paciente (nunca estatística, nunca "você perde R$ X").
- **Parágrafo 3**: "preparei uma nova versão, já no ar" + O ÚNICO LINK do e-mail: a página-capa (`.../proposta.html`), que mostra antes e depois lado a lado. Se a capa não existir, linkar a página nova direto.
- **Parágrafo 4**: o plano de prova em uma frase + CTA — abrir no celular, responder com a impressão.
- **Linha de origem e saída** (OBRIGATÓRIA, uma linha só, antes da assinatura): onde o contato foi encontrado + como sair. Escrever no mesmo tom humano do resto do e-mail, nunca em juridiquês nem em fonte menor. Modelos:
  - `Achei seu contato no site da [nome do negócio]. Se preferir não receber mais e-mails meus, é só responder "sair" que eu não escrevo de novo.`
  - `Cheguei até você pelo perfil da [negócio] no Google. Se não for do seu interesse, responde "sair" que eu tiro seu contato da minha lista.`
  - Diga a origem REAL: se o e-mail veio do rodapé do site, é "no site"; se veio do perfil do Maps, é "no Google". Não generalizar, não inventar.
- **Assinatura**: nome, apresentação e WhatsApp do config (assinatura completa humaniza e reduz suspeita).

## Checklist anti-spam (BLOQUEANTE — rodar antes de criar o rascunho)

Revise o e-mail pronto contra CADA item; se falhar em qualquer um, reescreva antes de criar o rascunho:

- [ ] **1 link só** (a página-capa). Dois links no máximo se incluir o site antigo — nunca mais que isso.
- [ ] **Sem encurtador de URL** (bit.ly e afins = spam na certa). O link é o domínio real, com `https://`.
- [ ] **Link como âncora HTML com texto visível limpo.** O Gmail embrulha TODO link em um redirect próprio (`google.com/url?q=...`) ao salvar — não dá pra impedir, e em corpo de texto puro o embrulho fica VISÍVEL, o que parece golpe. Por isso o rascunho é criado com corpo HTML e o link como âncora: `<a href="https://[dominio]/[pastaBase]/[slug]/proposta.html">https://[dominio]/[pastaBase]/[slug]/proposta.html</a>` — texto visível = a URL limpa montada a partir do config (nunca copiada de outro e-mail). O `[dominio]` vem do provedor ativo em `publicacao.provedor`: `netlify.dominio` (ex.: `previas-iran.netlify.app`) ou `hostgator.dominio`. O redirect do Google fica só no href invisível, como em qualquer e-mail do Gmail. Depois de criar, confira o rascunho: o texto visível deve começar em `https://[dominio do config]`.
- [ ] **Domínio limpo e humano.** Se o domínio do config for um subdomínio técnico/temporário (cheio de números, tipo `nome1783367206076.1711244.meusitehostgator.com.br`), PARE antes de enviar qualquer proposta: link assim parece golpe e mata a confiança que a capa constrói. Oriente o usuário a ativar o domínio próprio (grátis no plano da HostGator: cPanel → Domains, ou registro em registro.br) e atualizar o campo `dominio` nas Configurações do dashboard. Proposta só sai com domínio apresentável. No Netlify, um endereço como `previas-iran.netlify.app` é apresentável. Barre apenas nomes aleatórios gerados pelo Netlify (ex.: `sparkly-unicorn-a1b2c3.netlify.app`) ou que contenham o nome de outro cliente, e oriente o usuário a trocar o `siteNome` no dashboard antes de qualquer proposta.
- [ ] **Sem palavras-gatilho**: grátis, promoção, imperdível, oferta, desconto, clique aqui, 100%, garantido, urgente.
- [ ] **Sem CAIXA ALTA no assunto, sem "!!", sem emoji** no assunto.
- [ ] **Texto simples** — corpo HTML minimalista (só parágrafos e a âncora do link; zero cores, botões, imagens ou anexos — inclusive o vídeo de prévia da skill `video-previa`, que é só para WhatsApp) (anexo de desconhecido aumenta score de spam E medo de abrir; a capa no link substitui o preview).
- [ ] **Assunto ≤ 60 caracteres**, formulado como pergunta ou frase pessoal com o nome do negócio.
- [ ] **Primeira linha 100% personalizada** (nome + fato real das avaliações) — filtros de spam e humanos reconhecem template genérico.
- [ ] **Remetente = conta Gmail pessoal ativa do usuário** (já tem SPF/DKIM do Google). Nunca sugerir disparo em massa: os envios são 1 a 1, poucos por dia — padrão humano.
- [ ] **Linha de origem e saída presente**, antes da assinatura, dizendo onde o contato foi encontrado e como pedir para não receber mais. Sem ela, o rascunho NÃO é criado. Não vale colocar em fonte menor, em cinza claro nem depois da assinatura como rodapé jurídico — é uma frase normal do e-mail.
- [ ] **Lead conferido contra `nao-contatar.md`** (ver seção abaixo). Se o e-mail, o domínio ou o nome do negócio estiver lá, PARE: não escreva, não crie rascunho, e avise o usuário que esse lead pediu para não ser contatado.

## Para quem escrever

Antes de escrever para um lead de faixa A ou B, carregue `references/achar-o-dono.md`: o dono (ou quem assina as respostas no Google), com a confiança anotada — confirmado, provável ou palpite. Palpite vira "Olá," sem nome. O contato é sempre um que o negócio publicou; nunca um e-mail adivinhado.

## Portão de qualidade (silencioso — rodar depois da checklist anti-spam)

Carregue `references/rubrica-email.md` antes da primeira nota da sessão. Dê nota de 1 a 5 em cinco dimensões — específico, evidência, uma coisa só, prova, simples — e só crie o rascunho com **21 de 25 e nada abaixo de 4**. Abaixo disso, reescreva a mais fraca e dê nota de novo, até 3 vezes. O usuário vê só o e-mail aprovado, sem as notas. As regras de honestidade da rubrica (nada de fingir ser paciente ou indicação, nada de resultado emprestado, só o que se confere) são passa-ou-não-passa: falhou em uma, não há rascunho.

## Oferta "site do zero" (lead sem site próprio)

Lead com `siteAntigo` vazio e motivo `[SITE DO ZERO]`. Os princípios acima valem igual; mudam o ângulo e, muitas vezes, o canal.

**O ângulo.** Não há site para criticar. A observação do parágrafo 2 vira a oportunidade, dita sem ofensa e com fato verificável: "quem procura [especialidade] em [cidade] encontra seu perfil com [N] avaliações nota [X] — mas não encontra um site para conhecer seu trabalho ou agendar". O link é a capa de site novo (`proposta.html` gerada de `references/capa-site-novo-template.html`). Nunca diga que o Instagram "não basta" ou que o profissional "perde pacientes": isso é suposição. Diga o que existe e o que foi preparado.

**O canal, nesta ordem:**

1. **E-mail**, se o lead tiver e-mail público: mesmo fluxo, estrutura e checklist anti-spam deste arquivo, com o ângulo acima. A linha de origem diz de onde veio o e-mail (ex.: "achei seu e-mail na bio do seu Instagram").
2. **WhatsApp**, se não houver e-mail. O Claude NÃO envia WhatsApp: ele prepara a mensagem e o usuário envia do próprio celular, um contato por vez.

### Proposta por WhatsApp

- **Texto curto**: 3 blocos de 1-2 linhas, no máximo ~600 caracteres. Quem sou (nome e o que faço) + elogio específico (nota e avaliações) → o que preparei, com o link da capa (`https://[dominio]/[pastaBase]/[slug]/proposta.html`, único link) → pergunta leve ("posso te contar como funciona?").
- **Origem e saída** (obrigatória, uma linha, no fim): "Vi seu perfil no Google. Se não fizer sentido pra você, é só me avisar que não te chamo mais."
- **Sem**: áudio, figurinha, emoji em excesso, CAIXA ALTA, preço, urgência, "promoção", lista de transmissão ou ferramenta de disparo.
- **Vídeo de prévia (recomendado)**: se existir `sites/[slug]/video/previa-[slug].mp4` (skill `video-previa`, comando `/video`), o usuário envia o vídeo PRIMEIRO, anexando o arquivo na conversa, e em seguida a mensagem com o link. O vídeo toca sozinho no WhatsApp e mostra o antes e depois em 20 segundos. Na mensagem, troque "preparei uma nova versão" por "o vídeo acima mostra a prévia; ela está no ar aqui:" + o link. O vídeo é só para WhatsApp: no e-mail ele seria um anexo, e anexo está proibido pela checklist anti-spam.
- **Entrega ao usuário**: salve o texto em `sites/[slug]/mensagem-whatsapp.txt` e entregue, por lead, o link pronto `https://wa.me/[WhatsApp do lead]?text=[mensagem URL-encoded]`. Ao clicar, o WhatsApp do usuário abre com a mensagem preenchida; ele revisa e envia.
- **Volume**: poucos por dia, do número pessoal do usuário (no máximo ~10 contatos novos por dia). Número denunciado como spam é bloqueado pelo WhatsApp — o cuidado aqui vale tanto quanto a reputação do Gmail.
- **Depois**: status `proposta`, `dataProposta` = data em que o usuário confirmar o envio, e `obs` += "Proposta via WhatsApp". Respostas por WhatsApp não chegam ao `/respostas` (que lê só o Gmail): o usuário conta o que aconteceu ou move o card no dashboard. Pedido de saída por WhatsApp entra no `nao-contatar.md` com o número.

## Envio

- Modo **rascunho** (padrão): criar via conector do Gmail (`create_draft`) com destinatário, assunto e corpo prontos. Avisar o usuário para revisar antes de enviar.
- Modo **enviar direto**: se o conector não suportar envio, abrir o Gmail web via Claude in Chrome, ou criar o rascunho e avisar.
- Nunca enviar para lead sem e-mail confirmado; nesses casos, sugerir contato via WhatsApp com a mesma mensagem adaptada.

## Lista de não contatar (`nao-contatar.md`)

Um pedido de saída que não é respeitado é pior que não ter oferecido a saída: o destinatário pediu, foi ignorado, e o próximo passo dele é marcar como spam — que atinge a reputação do remetente para TODOS os envios futuros, não só para aquele lead.

**O arquivo.** `nao-contatar.md`, na raiz da pasta conectada. Se não existir, crie na primeira vez que for necessário:

```markdown
# Não contatar

Leads que pediram para não receber mais e-mails ou mensagens, ou que devem ser evitados.
Este arquivo é consultado antes de QUALQUER envio. Não remova linhas daqui.

| E-mail ou WhatsApp | Negócio | Data do pedido | Como pediu |
| --- | --- | --- | --- |
```

A conferência vale para os dois canais: antes de preparar uma mensagem de WhatsApp, confira o número, o e-mail e o nome do negócio.

**Quando escrever nele.** Sempre que houver qualquer sinal de que a pessoa não quer contato — não exija a palavra exata "sair". Contam como pedido de saída: "sair", "remover", "não tenho interesse", "não me mande mais", "descadastrar", "pare de me enviar", "unsubscribe", ou qualquer resposta hostil ao contato. Na dúvida entre "é um não para a oferta" e "é um não para o contato", trate como pedido de saída — o custo de errar para o lado cauteloso é um lead a menos; o custo de errar para o outro lado é uma denúncia de spam.

**O que acontece com o lead.** Status vira `nao-contatar` no banco/`leads.md` e no dashboard. Ele sai de toda seleção futura: proposta, follow-up, nova rodada de prospecção. Não é "frio" (frio pode ser retomado depois) — é definitivo.

**Confirmação ao lead.** Ofereça ao usuário criar UM rascunho curto de confirmação, sem oferta nenhuma e sem link: `Sem problema, [nome] — já removi seu contato. Desculpa o incômodo e sucesso com a [negócio].` É o último e-mail, e ele fecha bem. Se o usuário preferir não responder nada, também está certo — o que não pode é responder com mais oferta.

**Também entram aqui**, mesmo sem pedido explícito: e-mails que voltaram (bounce) e leads que o usuário mandar excluir manualmente.

## Página-capa (o que o cliente vê ao clicar)

O link do e-mail leva à página-capa gerada no `/publicar`: `references/capa-proposta-template.html` para redesign (nome do cliente no topo, antes/depois lado a lado e a assinatura do usuário) ou `references/capa-site-novo-template.html` para site do zero (nome, nota e avaliações do Google, a página nova e a assinatura). Ela existe para dar credibilidade ao clique — o cliente vê o próprio negócio, não um link estranho. Exigências: servida em `https://`, personalizada com dados reais, sem pedido de dado pessoal nenhum.

## Depois do envio

Registrar no banco/`leads.md` (status + data) e no dashboard. As respostas são verificadas pelo comando `/respostas` (Gmail via conector) — sugira ao usuário agendar a verificação diária. Follow-up pelo `/followup` após 3+ dias úteis sem resposta.

## O follow-up traz uma prova nova

Um único follow-up por lead (regra do plugin) — e ele nunca é "só passando para lembrar". Ele acrescenta **uma evidência nova**, em 2 a 4 linhas, com o mesmo link da capa:

- **O vídeo de prévia** (`/video`), se ainda não foi mandado — no WhatsApp, anexado; no e-mail, não (anexo é proibido): aí use uma das outras.
- **Uma linha da auditoria** (`/auditar`): "rodei uma checagem rápida no site atual: o link de agendamento do menu dá erro." Só o que foi conferido.
- **Quem faz certo, sem falar mal**: "a [outra clínica da cidade] mostra o WhatsApp logo no topo" — fato, nunca crítica ao concorrente nem ao fornecedor atual dele.

## Quando ele responder

- **"Quanto custa?"** — o preço (o do usuário), o escopo e o plano de prova, em uma linha cada.
- **"Quem é você?"** — uma linha sobre com quem você trabalha e um resultado real, se houver. Nunca um emprestado.
- **"Já tenho alguém que cuida disso."** — agradecer e oferecer mandar a prévia para essa pessoa. Nunca criticar o fornecedor.
- **"O que mais você faz?"** — carregue `references/cardapio-correcoes.md` e ofereça **um** item, o mais perto do WhatsApp, com o número de antes e o de depois.

