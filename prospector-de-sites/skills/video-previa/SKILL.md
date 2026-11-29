---
name: video-previa
description: Esta skill deve ser usada ao gerar o vídeo de prévia (antes e depois, 20 s, vertical) de um lead com página nova pronta — o vídeo vai junto da proposta por WhatsApp. Usa HyperFrames (HTML renderizado em vídeo). Acione quando o usuário disser "vídeo da prévia", "vídeo antes e depois", "gerar vídeo", "vídeo para o WhatsApp" ou rodar /video.
---

# Vídeo de prévia (antes e depois)

Um vídeo vertical de 20 segundos que mostra ao dono do negócio, em sequência:

1. **Antes**: o site atual dele no celular, com 3 avisos curtos do que está ruim. No site do zero, o perfil do Google com nota e avaliações e a linha "Site: não tem".
2. **Ponte**: "E se fosse assim?" (no site do zero, "Agora imagine assim.").
3. **Depois**: a página nova rolando no celular, com 3 destaques. O primeiro destaque aparece sobre o botão de contato, que ganha um contorno.
4. **Computador**: a mesma página numa janela de navegador.
5. **Fechamento**: "Fiz uma prévia do novo site da [negócio]", o convite para responder e a assinatura.

O vídeo não substitui a página-capa nem o link. Ele existe para o WhatsApp, onde um vídeo toca sozinho na conversa e prende mais que um link.

## Onde o vídeo vai (e onde NÃO vai)

- **WhatsApp**: o usuário envia o vídeo primeiro e, em seguida, a mensagem com o link da capa (seção "Proposta por WhatsApp" da skill `proposta-email`).
- **E-mail: NUNCA como anexo.** Anexo de desconhecido aumenta o score de spam (checklist anti-spam da skill `proposta-email`). O e-mail continua com um link só.
- **Netlify: NÃO publique o MP4.** Cada visualização gasta banda, e a banda consome os créditos do plano grátis que mantêm as prévias no ar.

## Ferramentas (instalação única)

O vídeo é feito com o HyperFrames (código aberto, Apache 2.0, uso comercial livre) e precisa de Node.js 18+ e de um Chrome, que o próprio HyperFrames baixa.

1. Copie `references/ferramentas/` desta skill para `ferramentas-video/` na raiz da pasta conectada (sobrescrevendo versões antigas, mas sem apagar `ferramentas-video/node_modules/`).
2. Copie `references/ferramentas/gerar-videos.bat` e `gerar-videos.command` para a raiz da pasta conectada. É o plano B do usuário (ver "Se não der para renderizar aqui").
3. Se `ferramentas-video/node_modules/hyperframes` não existir, rode na pasta `ferramentas-video/`:
   ```bash
   npm install --no-fund --no-audit
   npx hyperframes telemetry disable
   ```
   A telemetria fica desligada: nenhum dado de uso vai para a HeyGen.

## Passos por cliente

O lead precisa estar com a página nova pronta (`sites/[slug]/[slug].html`). Depois do `/publicar` é melhor, porque a página publicada carrega as fotos reais do cliente.

### 1. Escrever `sites/[slug]/video/dados-video.json`

```json
{
  "slug": "clinica-bella",
  "modoAntes": "site",
  "urlAntiga": "https://www.clinicabella.com.br/",
  "paginaNova": "https://previas-iran.netlify.app/clientes/clinica-bella/",
  "textos": {
    "tituloAntes": "É assim que o paciente vê o seu site no celular.",
    "aviso1": "Texto cortado na tela",
    "aviso2": "Nenhum botão para agendar",
    "aviso3": "Telefone difícil de achar",
    "textoPonte": "E se fosse assim?",
    "tituloDepois": "O mesmo site, pensado para o celular.",
    "destaque1": "Agenda pelo WhatsApp em 1 toque",
    "destaque2": "Especialidades fáceis de achar",
    "destaque3": "Horários sempre à vista",
    "tituloDesktop": "E no computador também.",
    "fechamento": "Fiz uma prévia do novo site da Clínica Bella.",
    "convite": "Quer ver funcionando? É só responder esta mensagem.",
    "assinatura": "Iran · Sites para clínicas e consultórios"
  },
  "cores": { "marca": "#2f5d50", "destaque": "#c8663f" }
}
```

- **`paginaNova`**: a URL publicada (`https://[dominio]/[pastaBase]/[slug]/`). Se ainda não publicou, use o caminho local `sites/[slug]/[slug].html`. Com o caminho local, as fotos que vêm do site do cliente podem não carregar, e o `preparar` avisa.
- **`cores`**: a cor principal e a de destaque da PÁGINA NOVA (estão no `referencias.md` do cliente). O vídeo fica com a cara do site que está sendo oferecido.
- **`assinatura`**: o nome e a apresentação do `prospector-config.json`, encurtados se preciso.
- **Site do zero** (`siteAntigo` vazio, motivo `[SITE DO ZERO]`): `"modoAntes": "perfil"`, sem `urlAntiga`, com `negocio`, `notaGoogle` (ex.: `"4,9"`) e `avaliacoes` (ex.: `"87 avaliações"`) REAIS do perfil do Maps. Títulos sugeridos: `"tituloAntes": "Hoje, quem procura a [negócio] encontra isto."`, `"textoPonte": "Agora imagine assim."`, `"tituloDepois": "Um site feito para o seu perfil."`, `"fechamento": "Preparei um site para a [negócio]."`. O cartão do perfil mostra Endereço e Telefone com ✓: só use o modo perfil se o perfil do Google tiver os dois.

**Regras dos textos (as mesmas da proposta):**

- **Nada inventado.** Os avisos descrevem o que aparece na captura do site atual e o defeito apontado na prospecção. O **aviso 1 é o problema principal** do lead (campo Motivo), encurtado — é a mesma "uma coisa só" da proposta, então vídeo e mensagem contam a mesma história. Os destaques descrevem o que EXISTE na página nova (não escreva "Agenda pelo WhatsApp" se a página não tem botão de WhatsApp).
- **Dor sem ofensa:** fatos curtos ("Texto cortado na tela"), nunca "site horrível" nem "você perde pacientes".
- **Zero preço, zero urgência.**
- **Limites de tamanho** (o `preparar` recusa se passar): títulos até 60 caracteres, avisos até 30, destaques até 34, ponte até 28, fechamento até 60, convite até 72, assinatura até 48.

### 2. Preparar

Na raiz da pasta conectada:

```bash
node ferramentas-video/gerar-video.mjs preparar sites/[slug]
```

Ele abre o site atual e a página nova num celular emulado e no computador, tira as capturas, mede onde está o botão de contato e os títulos das seções e grava tudo no projeto `sites/[slug]/video/projeto/`. Leia os `AVISO:` que ele imprimir.

**Revise as capturas antes de seguir (obrigatório):** abra `video/projeto/assets/img/antes.png` e `depois.png` com a ferramenta de leitura de imagem.

- Os 3 avisos batem com o que se vê no `antes.png`? Se a captura mostra texto cortado e não letra pequena, o aviso é "Texto cortado na tela". Corrija o `dados-video.json` e rode `preparar` de novo.
- O `depois.png` carregou as fotos e o logo? Se não, troque `paginaNova` pela URL publicada.
- Se o site atual não abre daqui (o sandbox costuma bloquear sites de clientes), veja "Se não der para renderizar aqui".

### 3. Conferir os quadros

```bash
node ferramentas-video/gerar-video.mjs previa sites/[slug]
```

Ele roda a verificação do HyperFrames e gera `sites/[slug]/video/quadros/contact-sheet.jpg` com 8 momentos do vídeo. Abra a folha e confira: textos sem quebra estranha, contorno em cima do botão certo, rolagem parando em seções que fazem sentido e o nome do negócio escrito certo.

### 4. Renderizar

```bash
node ferramentas-video/gerar-video.mjs renderizar sites/[slug]
```

Gera `sites/[slug]/video/previa-[slug].mp4` (1080×1920, 20 s, sem som, ~5 MB). Leva de 1 a 6 minutos por vídeo, conforme a máquina. Para um lote, renderize um por vez ou use `node ferramentas-video/gerar-video.mjs pendentes sites` (todos os clientes com `dados-video.json` e sem MP4).

O vídeo sai sem música, de propósito: no WhatsApp ele começa a tocar sem som, e a mensagem precisa ser entendida só pela imagem.

## Se não der para renderizar aqui

Se este ambiente não tiver Node.js, não conseguir baixar o Chrome ou não alcançar o site atual do cliente, faça os passos que der (o `dados-video.json` de cada cliente) e peça ao usuário UM duplo clique em `gerar-videos.bat` (Windows) ou `gerar-videos.command` (Mac), na raiz da pasta. Ele instala as ferramentas na primeira vez (precisa do Node.js: https://nodejs.org) e gera todos os vídeos pendentes no computador dele, onde os sites abrem normalmente. Quando ele avisar que terminou, revise `antes.png`, `depois.png` e a folha de quadros de cada cliente, como nos passos 2 e 3. Se algum aviso não bater com a captura, corrija o `dados-video.json`, apague o MP4 desse cliente e peça para rodar de novo.

## Depois de gerar

1. Apresente o MP4 de cada cliente no chat (cards de arquivo).
2. Atualize `leads.md` e o banco do dashboard: `obs` += "Vídeo de prévia pronto". O status não muda.
3. Lembre o usuário de como enviar: no WhatsApp, primeiro o vídeo (anexar o arquivo `previa-[slug].mp4`), depois a mensagem com o link da capa (`/proposta`).

## O que nunca fazer

- Anexar o vídeo em e-mail de proposta ou publicá-lo no Netlify.
- Usar nota, número de avaliações, aviso ou destaque que não seja real.
- Mostrar no vídeo dado de outro cliente (cada cliente tem a sua pasta `video/`; nunca reaproveite `projeto/` de outro).
- Apagar `ferramentas-video/node_modules/` a cada uso (a instalação é única).
