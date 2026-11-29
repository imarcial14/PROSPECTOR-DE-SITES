---
name: redesign-premium
description: Esta skill deve ser usada ao redesenhar o site de um cliente prospectado — criar uma versão nova, premium e de alta conversão da página existente, mantendo conteúdo, logo e paleta do cliente — ou ao criar do zero o site de quem não tem site próprio, a partir do perfil do Google e das redes. Acione quando o usuário disser "redesenhar site", "melhorar página", "refazer o site do cliente", "criar site para quem não tem" ou rodar /redesenhar ou /editor.
---

# Redesign premium de páginas

Criar uma NOVA VERSÃO da página do cliente — não uma página nova. O cliente precisa reconhecer o próprio negócio, só que elevado ao padrão que o faturamento dele merece.

## Regras invioláveis

1. **Nenhum FATO inventado — mas o texto deve ser APRIMORADO.** Todo serviço, credencial, número, endereço e contato vem do site original (ou do perfil do Google). Sem dados fictícios, sem depoimentos criados, sem serviços que o cliente não oferece. Porém o TEXTO não é copiado cru: reescreva com copy melhor — títulos mais fortes, frases mais claras, hierarquia de leitura — sempre dizendo a mesma verdade que o original diz.
2. **Fotos e logo originais são OBRIGATÓRIOS no site novo.** Toda foto utilizável do site existente (profissional, consultório, logo) deve constar na página nova, pelas URLs originais (colete via `img.currentSrc` no navegador, rolando a página inteira para vencer lazy-load). O cliente precisa se reconhecer na hora.
3. **Identidade preservada.** Manter logo, paleta de cores e fotos do cliente. Se a paleta original for fraca (ex.: cores puras saturadas), refinar os tons — nunca trocar a família de cores.
4. **Mais completo que o original.** O site novo deve ser MUITO mais profissional e bem estruturado. Se o original tem poucas seções, CRIE as seções relevantes que faltam — desde que preenchidas só com informação real: prova social (nota + avaliações reais do Google), "como funciona o atendimento" (se dedutível do original), localização com mapa, horários (do perfil do Maps), FAQ com dúvidas respondíveis pelo conteúdo real. Seção que exigiria inventar fato = não criar.
5. **Arquivo único.** `sites/[slug]/[slug].html` autocontido: CSS inline no `<head>`, sem build, sem dependências além de Google Fonts.
6. **Responsividade TOTAL (inegociável).** A página será vista no celular do cliente E dentro da moldura da página-capa (~1000-1500px). Ela deve ser perfeita em QUALQUER largura: 360, 375, 768, 1024, 1280 e 1440px — sem rolagem horizontal, sem texto vazando, sem imagem esticada, sem seção quebrada em nenhum desses pontos. Usar grid/flex fluidos, `clamp()` para tipografia e breakpoints testados um a um. Página que quebra em alguma largura NÃO é entregue.
7. **Editor sempre.** Todo redesign gera junto o `sites/[slug]/[slug]-editor.html` (camada de edição de `references/editor-visual.md`) — nunca entregar página sem a versão editável.
8. **Comparador sempre.** Todo lote de redesign termina com `comparar.html` na raiz da pasta conectada, gerado a partir de `references/comparador-template.html` (substituir `__CLIENTES__` pelo array JSON; mesclar com clientes já existentes). A entrega padrão de cada cliente são 3 arquivos: página + editor + aba no comparador.

## Site do zero (lead sem site próprio)

Lead com `siteAntigo` vazio e motivo `[SITE DO ZERO]`. Não há site para redesenhar: a página é a primeira presença própria do cliente, montada com o que ele JÁ mostra em público. As regras invioláveis continuam valendo, com estas adaptações:

### Coleta para site do zero (substitui a extração do site antigo)

Pelo Claude in Chrome, nesta ordem:

1. **Perfil do Google Maps**: nome exato, categoria, descrição "Do proprietário", serviços listados, endereço, horários, telefone/WhatsApp, link de agendamento (se houver), nota e nº de avaliações.
2. **Avaliações do Google**: leia as mais relevantes e anote 3 a 6 trechos curtos e reais (com o primeiro nome do autor e o mês/ano). São a matéria-prima do texto: mostram o que os pacientes valorizam — use esses temas no copy, sempre sem inventar.
3. **Fotos do perfil do Maps**: prefira as enviadas pelo proprietário (profissional, consultório, fachada). Colete as URLs `googleusercontent.com` pelo navegador e peça tamanho grande trocando o sufixo de dimensão (ex.: `=w1200`). Abra cada URL numa aba para confirmar que carrega fora do Maps. Fotos de clientes nas avaliações NÃO entram.
4. **Instagram** (se o perfil do Google ou a bio levarem a ele): bio, especialidades, registro profissional (CRN, CRM, CRO…), e-mail se houver. NÃO use URLs de imagem do Instagram (expiram em poucos dias e quebram a página); se a melhor foto do profissional só existe lá, anote em `fontes.md` como "foto a pedir ao cliente" e use composição tipográfica.
5. **Registro profissional**: se aparecer em Doctoralia, site do conselho ou na bio, anote. Credencial só entra na página se a fonte estiver anotada.

Salve `sites/[slug]/fontes.md`: uma linha por fato usado na página (serviço, credencial, horário, citação, foto) com a fonte (`Maps`, `Avaliação de Ana, mar/2026`, `Instagram bio`, `Doctoralia`). Fato sem fonte não entra na página.

### O que muda na página

- **Logo**: quase nunca existe. Use composição tipográfica com o nome do profissional (regra já prevista) — nunca desenhe um logo. Se a foto de perfil do Instagram for um logo, anote em `fontes.md` como "logo a pedir ao cliente".
- **Paleta**: sem site, a paleta vem da identidade que existe (cores dominantes do Instagram ou da fachada nas fotos). Se não houver identidade clara, escolha uma paleta sóbria adequada ao nicho e registre a escolha e o motivo em `referencias.md`.
- **Prova social é a espinha da página**: a nota do Google é o maior ativo desse cliente. Destaque "5,0 ★ · 147 avaliações no Google" no hero ou logo abaixo, e use as citações reais coletadas.
- **Texto**: não há site para reescrever, então o copy nasce da descrição do perfil, da bio e dos temas das avaliações. Mesmo padrão de copywriting desta skill; nenhum serviço, número ou promessa que não esteja no `fontes.md`.
- **Seções**: só as que as fontes sustentam. Serviços sem descrição no perfil viram uma lista simples, sem parágrafo inventado. Sem FAQ de dúvidas inventadas.
- **Fotos**: com poucas fotos boas, prefira uma página mais tipográfica e elegante a esticar foto ruim. Nunca use banco de imagens fingindo ser o consultório do cliente.
- **Rodapé**: inclua "Informações reunidas do perfil público no Google" de forma discreta, porque é uma prévia não encomendada. Ao fechar o contrato, essa linha sai.

## Referências visuais (etapa obrigatória antes de escrever o HTML)

O visual não pode sair só do repertório do modelo, senão todas as páginas ficam parecidas. Antes de cada página, monte a referência com três fontes, nesta ordem.

### 1. Estilo-base no Refero Styles

- Abra `references/referencias-por-nicho.md` e veja os estilos indicados para o nicho do lead.
- Abra a página do estilo pelo Claude in Chrome (o sandbox pode bloquear acesso direto). Se aparecer "Style not found", procure o estilo pelo nome em https://styles.refero.design (a busca aceita marca, mood, cor, tipografia ou URL) e corrija a URL no arquivo de referências.
- Se o usuário tiver plano pago do Refero com o MCP conectado, use as ferramentas do MCP em vez do navegador.
- Escolha **um** estilo-base por cliente, pelo posicionamento (popular, intermediário, alto padrão) e pela família de cores do cliente. No mesmo lote, não repita o estilo-base entre clientes do mesmo nicho.
- **O que pegar do estilo:** par de fontes (pelos substitutos do Google Fonts que a página indica), escala tipográfica, espaçamento entre seções, largura máxima, raio de borda, regra de sombra, ritmo das seções (faixas cheias, alternância claro/escuro), tratamento de botões, rótulos e cards, e a lista "Do / Don't".
- **O que nunca pegar:** a paleta, que vem do cliente pela regra 3, nem textos, imagens, logos ou qualquer elemento que torne a página reconhecível como o site de origem. A referência dá a gramática visual, não a cara.

### 2. Fonte do logo do cliente

- Se o logo do cliente tem texto, tente identificar a fonte: pelo Font in Logo (https://fontinlogo.com) quando for marca conhecida, ou por comparação visual com o Google Fonts.
- Se a fonte existir no Google Fonts e combinar com o estilo-base, use-a nos títulos, para a página falar com a mesma voz do logo. Se não existir, use a mais próxima do Google Fonts.
- O logo continua sendo a imagem original (regra 2). A fonte nunca serve para redesenhar ou "limpar" o logo.
- Se o logo é só símbolo, ou a fonte não pode ser identificada com segurança, fique com o par de fontes do estilo-base.

### 3. Ícones

- Use Lucide (https://lucide.dev), copiando o SVG inline no HTML. Nada de script ou CDN, para manter o arquivo único (regra 5).
- **Licença:** o Lucide permite uso comercial (licença ISC; alguns ícones herdados do Feather são MIT). As duas licenças pedem que o aviso de copyright acompanhe as cópias, e o SVG inline é uma cópia entregue a quem abre a página. Por isso, coloque no `<head>` um comentário HTML com o aviso completo da licença, copiado do arquivo `LICENSE` do repositório lucide-icons/lucide. Não é preciso crédito visível na página.
- Uma família só, com a mesma espessura de traço (`stroke-width`) e o mesmo tamanho na página inteira. O ícone acompanha o texto e nunca substitui informação.
- Não use emoji como ícone de serviço.

### Registro

Salve `sites/[slug]/referencias.md` com quatro itens:
1. Estilo-base (nome e URL).
2. Fonte do logo identificada, ou "não identificada".
3. Par de fontes final.
4. Toda decisão que diverge do estilo-base ou do padrão estético, com o motivo.

Com isso dá para repetir o que funcionou e explicar a escolha se o cliente perguntar. Se o estilo-base funcionou bem, acrescente o nicho e o cliente em `references/referencias-por-nicho.md`.

### Precedência

Regras invioláveis > estilo-base > padrão estético (abaixo).

Quando o estilo-base pede algo que quebra uma regra, a regra vence e a referência se adapta. Exemplos: fonte paga sem substituto no Google Fonts, 3 ou mais famílias, layout que estoura no celular, contraste abaixo de AA, estilo sem cor de marca.

## Estrutura da página (adaptar à profissão)

1. **Hero**: nome + especialidade, promessa clara em 1 linha, CTA primário (WhatsApp) visível sem rolar, foto do profissional/clínica.
2. **Prova social**: nota do Google em destaque ("5.0 ★ · 121 avaliações no Google") — é real e verificável. Citar 2-3 trechos de avaliações reais do Google Maps se coletados.
3. **Serviços/áreas de atuação**: cards clicáveis — cada card leva à âncora da seção detalhada ou direto ao WhatsApp com mensagem pré-preenchida (`https://wa.me/55DDDNUMERO?text=Olá! Vim pelo site e quero saber sobre [serviço]`).
4. **Sobre**: formação e credenciais reais (geram autoridade — nunca cortar).
5. **Oferta estruturada** (quando fizer sentido): transformar "agende uma consulta" em opções de engajamento (ex.: sessão pontual, acompanhamento 90 dias, plano semestral) — SEM preços, apenas nomes e o que incluem, todos levando ao WhatsApp. Só criar planos que sejam agrupamento óbvio do serviço já oferecido.
6. **Localização e contato**: endereço, mapa (iframe do Google Maps), horários, telefone, redes.
7. **Rodapé**: dados do profissional (registro de classe se existir no original).

## Copywriting (aprimorar sem inventar — reescrever é obrigatório)

O texto do site novo NUNCA é o texto do site velho colado. Reescreva tudo com técnica, dizendo apenas o que o cliente já diz/oferece:

- **Headline do hero = benefício, não rótulo.** "Nutrição esportiva em SP" é rótulo; "Seu treino merece resultados que aparecem" é headline (com o rótulo virando kicker/subtítulo pra SEO).
- **Estrutura PAS suave** ao longo da página: toque na dor real do público, mostre o caminho, apresente o serviço como solução — no tom do nicho, sem agressividade de lançamento.
- **Escaneabilidade**: ninguém lê parágrafo de 8 linhas. Quebre em blocos de 2-3 linhas, bullets com verbo, subtítulos que contam a história sozinhos (quem só lê os títulos entende a página).
- **1 CTA por dobra**, sempre orientado à ação e ao benefício ("Quero minha avaliação" > "Clique aqui"), todos pro WhatsApp com mensagem pré-preenchida contextual. **Toda mensagem pré-preenchida começa com "Olá! Vim pelo site"** — é o que permite à clínica contar quantos pacientes chegam pela página, e é o plano de prova citado na proposta.
- **Prova social costurada**, não empilhada: nota do Google perto do CTA, citação real perto da seção a que se refere.
- **Microcopy**: legendas sob botões ("resposta em poucos minutos"), rótulos humanos em formulários e seções.
- Proibido: clichês vazios ("qualidade e compromisso", "excelência no atendimento") sem fato que os sustente; superlativos inventados; promessas de resultado que o cliente não faz.

## Barra de qualidade estrutural (o "profissional de verdade")

A página pronta deve parecer feita por um estúdio de design — teste honesto: colocada ao lado de um template premium do nicho (clínicas/consultórios de alto padrão) e da página do estilo-base no Refero, ela não pode dever nada. Isso significa: grid consistente (mesmo espaçamento entre TODAS as seções), alinhamento impecável, alternância de ritmo entre seções (fundo claro/escuro/acento, largura cheia/contida), imagens com tratamento coerente (mesmo raio de borda, mesma temperatura), tipografia com no máximo 2 famílias e escala harmônica, e nenhuma seção "órfã" que pareça colada de outro site.

## Padrão estético

**Itens fixos (valem sempre, com ou sem estilo-base):**
- Hierarquia forte: h1 ≥ 40px desktop / 30px mobile. No máximo 2 famílias de fonte, ambas do Google Fonts.
- Paleta: 1 cor da marca do cliente + neutros + 1 tom de destaque para CTA. Contraste AA no mínimo.
- Botão de WhatsApp flutuante fixo no canto inferior direito.
- Sem carrosséis, sem animações pesadas, sem JS além do essencial.
- Velocidade: a página deve abrir instantânea, sem bibliotecas.

**Padrões (usados só quando o estilo-base não define o item):**
- Tipografia: uma serifada elegante para títulos (Playfair Display, Fraunces, Lora) + uma sans limpa para corpo (Inter, Sora, DM Sans), pesos 400/600.
- Espaçamento generoso: seções com 80-120px de respiro vertical desktop; nada encostado.
- Micro-toques: bordas 12-16px, sombras suaves, transições de 0.2s em hovers. Se o estilo-base pede raio 0 ou nenhuma sombra, siga o estilo-base.

## Checklist final (obrigatório antes de entregar)

- [ ] Zero texto placeholder / lorem ipsum
- [ ] Todos os links e CTAs apontam para contato REAL do cliente
- [ ] Número do WhatsApp no formato wa.me correto (55 + DDD + número)
- [ ] Toda mensagem pré-preenchida do WhatsApp começa com "Olá! Vim pelo site"
- [ ] Responsivo verificado em 360, 375, 768, 1024, 1280 e 1440px — zero rolagem horizontal e zero quebra em TODAS
- [ ] Título e meta description preenchidos com nome + especialidade + cidade
- [ ] Comparação com o original: todo conteúdo importante do site antigo está presente (site do zero: todo fato da página consta no `fontes.md`)
- [ ] Logo e fotos ORIGINAIS do cliente presentes na página nova (site do zero: fotos do perfil do Maps testadas fora do Maps; nenhuma URL do Instagram)
- [ ] Estilo-base do Refero aplicado sem copiar paleta, textos, imagens ou marca de terceiros, e `sites/[slug]/referencias.md` salvo
- [ ] No máximo 2 famílias de fonte, ambas do Google Fonts
- [ ] Ícones em SVG inline de uma única família, sem script ou CDN, com o aviso de licença num comentário no `<head>`
- [ ] `[slug]-editor.html` gerado e `comparar.html` atualizado

## Editor visual e comparador

A camada de edição visual (para gerar `[slug]-editor.html`) está em `references/editor-visual.md` — injetar o script exatamente como documentado lá. O comparador antes/depois está em `references/comparador-template.html` — substituir `__CLIENTES__` pelo array JSON e salvar como `comparar.html` na raiz da pasta conectada (mesclando com clientes existentes).
