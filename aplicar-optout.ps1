<#
.SYNOPSIS
  Aplica no fork do PROSPECTOR-DE-SITES as mudancas de transparencia:
  linha de origem/saida no e-mail da proposta + lista de nao contatar
  respeitada em /proposta, /followup e /prospectar.

.USAGE
  .\aplicar-optout.ps1
  .\aplicar-optout.ps1 -RepoPath "D:\outro\caminho\PROSPECTOR-DE-SITES"

.NOTES
  Faz backup dos arquivos originais em .backup-optout\ antes de sobrescrever.
#>

param(
    [string]$RepoPath = "$env:USERPROFILE\Documents\PROSPECTOR-DE-SITES"
)

$ErrorActionPreference = "Stop"

function Fail($msg) {
    Write-Host ""
    Write-Host "[ERRO] $msg" -ForegroundColor Red
    exit 1
}

Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host " Prospector - aplicar transparencia (origem + saida)"
Write-Host " Repo: $RepoPath"
Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host ""

# Confere se o caminho e mesmo o repo certo
$PluginRoot = Join-Path $RepoPath "prospector-de-sites"
if (-not (Test-Path $PluginRoot)) {
    Fail "Nao achei a pasta 'prospector-de-sites' dentro de ${RepoPath}.`nConfirme o caminho do repositorio e rode de novo com:`n  .\aplicar-optout.ps1 -RepoPath `"C:\caminho\certo`""
}

# Backup do que ja existe
$BackupDir = Join-Path $RepoPath ".backup-optout"
New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null
Write-Host "[1/2] Fazendo backup dos originais em .backup-optout\ ..." -ForegroundColor Yellow

$applied = @()
Write-Host ""
Write-Host "[2/2] Escrevendo os arquivos..." -ForegroundColor Yellow

# ---------- commands/followup.md ----------
$dest = Join-Path $PluginRoot "commands\\followup.md"
$destDir = Split-Path $dest -Parent
New-Item -ItemType Directory -Force -Path $destDir | Out-Null
if (Test-Path $dest) {
    $bkName = "commands__followup.md"
    Copy-Item $dest (Join-Path $BackupDir $bkName) -Force
    Write-Host "      backup: commands/followup.md"
}
$f0 = @'
---
description: Gera follow-up para propostas sem resposta há 3+ dias (1 por lead, nunca repete)
argument-hint: "[nome do cliente] — opcional, padrão: todos os elegíveis"
---

Gere follow-ups educados para propostas paradas, seguindo a skill `proposta-email`.

## Passos

1. **Verifique respostas ANTES**: rode a lógica do `/respostas` (busca no Gmail via conector) para não fazer follow-up de quem já respondeu — quem respondeu vira status `respondeu` e sai da lista.
2. **Filtre a lista de não contatar ANTES de qualquer outra coisa**: leia `nao-contatar.md` na pasta conectada e remova da seleção todo lead cujo e-mail, domínio ou nome de negócio apareça lá. Leads com status `nao-contatar` também saem. Follow-up em quem pediu para sair é a forma mais rápida de virar spam — e é o único erro deste fluxo que não tem conserto.
3. Selecione os elegíveis: leads com status `proposta`, data de envio há **3+ dias**, e SEM follow-up registrado (procure "follow-up" no campo `obs` do banco/`leads.md`). Se `$ARGUMENTS` indicar um cliente, restrinja a ele (mas respeite a regra de nunca repetir follow-up **e a lista de não contatar — que vale mesmo se o usuário pedir o lead pelo nome**; nesse caso, avise que o lead pediu para não ser contatado e não gere o rascunho).
4. Para cada elegível, escreva o follow-up — máximo 4 linhas, tom de quem lembra com gentileza, nunca cobra:
   - Referência leve ao primeiro e-mail ("te escrevi semana passada sobre o site").
   - Pergunta única: "conseguiu ver a página que preparei?" + o mesmo link da capa (único link).
   - Sem preço, sem urgência, sem "última chance". Passar pela checklist anti-spam da skill.
5. Crie os rascunhos no Gmail (mesmo modo do config). **1 follow-up por lead, para sempre** — se não responder ao follow-up, o lead é marcado como frio manualmente pelo usuário no dashboard.
6. Registre em cada lead: `obs` += "Follow-up enviado em [data]" (no banco via API do dashboard se estiver rodando, senão direto no SQLite/`leads.md`).

## Saída

Liste: follow-ups criados, leads que responderam nesse meio-tempo (celebre!), e leads sem resposta que já receberam follow-up (sugerir marcar como frio ou tentar WhatsApp). Ofereça agendar `/respostas` + `/followup` como verificação diária automática.

'@
Set-Content -Path $dest -Value $f0 -Encoding UTF8
$applied += "commands/followup.md"

# ---------- commands/prospectar.md ----------
$dest = Join-Path $PluginRoot "commands\\prospectar.md"
$destDir = Split-Path $dest -Parent
New-Item -ItemType Directory -Force -Path $destDir | Out-Null
if (Test-Path $dest) {
    $bkName = "commands__prospectar.md"
    Copy-Item $dest (Join-Path $BackupDir $bkName) -Force
    Write-Host "      backup: commands/prospectar.md"
}
$f1 = @'
---
description: Busca no Google Maps negócios bem avaliados com sites ruins e gera a lista de leads
argument-hint: "[nicho] [cidade] — opcional, usa os padrões do config"
---

Prospecte leads qualificados seguindo a skill `prospeccao-maps`.

## Preparação

1. Leia `prospector-config.json` na pasta conectada. Se não existir, oriente a rodar `/setup` primeiro.
2. Determine nicho e cidade: use os argumentos `$ARGUMENTS` se informados; senão, pergunte ao usuário qual dos nichos padrão do config usar (e confirme a cidade). O usuário SEMPRE pode trocar nicho e cidade na hora — nunca trave nos padrões.
3. Leia `leads.md` na pasta conectada (se existir) para saber quais profissionais já foram avaliados — estes devem ser EXCLUÍDOS da nova busca.
4. Leia `nao-contatar.md` (se existir). Todo negócio que aparecer lá fica FORA da busca — não entra como qualificado nem como descartado, não vai para a planilha e não aparece no dashboard. Quem pediu para sair não volta ao funil em rodada nenhuma, mesmo que o Maps devolva o perfil de novo.

## Execução

Use as ferramentas do Claude in Chrome (carregue via ToolSearch se necessário) para abrir o Google Maps e executar o fluxo completo descrito na skill `prospeccao-maps`:

- Buscar "[nicho] em [cidade]"
- Avaliar até 25 estabelecimentos ou até atingir o número de leads qualificados do config (padrão 10), o que vier primeiro
- Critério ouro: nota alta (≥ 4.7) + muitas avaliações (≥ 40) + site ATIVO porém ruim + e-mail público. Os três eliminatórios: sem site (ou site fora do ar/diretório de terceiros) → pula; site bom → pula; sem e-mail → pula. Sempre registrar descartados com o motivo e seguir buscando até bater a meta
- Para cada candidato, abrir o site em nova aba e avaliar a qualidade seguindo os critérios da skill
- Coletar: nome, nota, nº de avaliações, telefone, **WhatsApp em formato 55DDDnúmero** (link wa.me no site ou celular do perfil do Maps — ver skill), e-mail, URL do site e o motivo objetivo pelo qual o site é ruim

## Saída — Google Sheets + dashboard + cópia local

1. **Google Sheets**: salve os leads numa PLANILHA DO GOOGLE via conector do Google Drive — `create_file` com `contentMimeType: text/csv` e o CSV como `textContent` (a conversão automática cria uma planilha nativa do Sheets). Título: `Leads Prospector — [nicho] [cidade]`. Colunas: #, Nome, Nota, Avaliações, E-mail, Telefone, Site atual, Motivo, Situação (Qualificado/Descartado + motivo), Status, URL nova. Inclua TODOS os avaliados (qualificados E descartados), ranqueados por potencial (melhor nota + pior site primeiro). Retorne o link da planilha ao usuário.
2. **Cópia local**: mantenha `leads.md` na pasta conectada como cópia de trabalho (o conector do Drive não edita células — os status `novo → redesenhado → publicado → proposta enviada` são atualizados no leads.md local, e a planilha do Google é regenerada com os dados acumulados ao fim de cada comando que muda status). Em rodadas novas, some os leads novos aos antigos numa planilha só, nunca duplique cliente já avaliado.
3. **Dashboard**: crie/atualize `dashboard.html` na raiz da pasta conectada seguindo a skill `dashboard-leads` (template + merge do JSON embutido) — leads novos entram com `status: novo`, descartados com `status: descartado`.

A entrega final DEVE incluir a confirmação explícita "Dashboard atualizado: [N] leads" (criando o dashboard pela skill `dashboard-leads` se a pasta não tiver um — obrigatório, nunca pule). Mostre a tabela ao usuário com o link da planilha e do `dashboard.html`, e sugira o próximo passo: `/redesenhar` para os 5+ melhores leads.

'@
Set-Content -Path $dest -Value $f1 -Encoding UTF8
$applied += "commands/prospectar.md"

# ---------- commands/respostas.md ----------
$dest = Join-Path $PluginRoot "commands\\respostas.md"
$destDir = Split-Path $dest -Parent
New-Item -ItemType Directory -Force -Path $destDir | Out-Null
if (Test-Path $dest) {
    $bkName = "commands__respostas.md"
    Copy-Item $dest (Join-Path $BackupDir $bkName) -Force
    Write-Host "      backup: commands/respostas.md"
}
$f2 = @'
---
description: Verifica no Gmail se os clientes responderam as propostas e atualiza o dashboard
argument-hint: "[nome do cliente] — opcional, padrão verifica todos com proposta na rua"
---

Verifique respostas às propostas enviadas e atualize o pipeline.

## Passos

1. Leia o banco `prospector.db` (ou `leads.md` como fallback): selecione os leads com status `proposta` (ou o cliente de `$ARGUMENTS`).
2. Para cada lead, busque no Gmail via conector (`search_threads`) por conversas com o e-mail do lead a partir da `dataProposta` — query típica: `from:[email do lead] after:[dataProposta]` e também a thread da proposta original (`to:[email] [primeiras palavras do assunto]`).
3. Classifique:
   - **Pediu para sair** (checar SEMPRE primeiro, antes de classificar como resposta comum): a mensagem contém "sair", "remover", "descadastrar", "não tenho interesse", "não me mande mais", "pare de enviar", "unsubscribe", ou qualquer recusa ao contato em si → siga a seção "Lista de não contatar" da skill `proposta-email`: registre em `nao-contatar.md`, marque `status='nao-contatar'` no banco e no dashboard, e NÃO trate como lead ativo. Na dúvida entre recusa da oferta e recusa do contato, trate como pedido de saída.
   - **Respondeu**: existe mensagem DO lead na thread → atualize o banco (`status='respondeu'`, resumo curto da resposta em `obs`, ex.: "Respondeu 09/07: gostou, pediu valores").
   - **Sem resposta**: mantenha `proposta` (o dashboard cuida do alerta de follow-up).
   - **E-mail voltou (bounce)**: mensagem de erro de entrega (mailer-daemon, "endereço não encontrado") → registre em `nao-contatar.md` com motivo "bounce" e marque `status='nao-contatar'`. Insistir em endereço inválido piora a reputação do remetente.
4. Atualize conforme a skill `dashboard-leads` (upsert no banco + regenerar o snapshot do `dashboard.html`) e regenere a planilha do Google se houver mudanças.
5. Resuma para o usuário: quem respondeu (com a essência de cada resposta), quem segue sem resposta e há quantos dias, e sugira as ações (responder o cliente, follow-up dos parados).

## Automação (sugerir na primeira execução)

Ofereça deixar isso automático com uma tarefa agendada do Cowork: "quer que eu verifique as respostas todo dia de manhã e deixe o dashboard atualizado?" — se aceitar, crie a tarefa agendada diária que executa este comando.

## Regras

- NUNCA marque `fechado` sozinho — fechamento envolve preço/acordo; apenas o usuário confirma (aí registre `valor`).
- Não responda e-mails automaticamente: leitura e classificação apenas. Se o usuário quiser, ofereça rascunho de resposta.
- **Pedido de saída é definitivo e nunca é revertido por conta própria.** Um lead em `nao-contatar` não volta para o funil em nenhuma rodada futura, nem se aparecer de novo numa busca do Maps. Só o próprio usuário pode reverter, manualmente, e apenas se o lead retomar o contato por iniciativa dele.
- Ao resumir para o usuário, informe quem pediu para sair — sem enquadrar como perda nem sugerir uma nova tentativa por outro canal. Quem pediu para sair do e-mail não deve receber WhatsApp em seguida.

'@
Set-Content -Path $dest -Value $f2 -Encoding UTF8
$applied += "commands/respostas.md"

# ---------- skills/proposta-email/SKILL.md ----------
$dest = Join-Path $PluginRoot "skills\\proposta-email\\SKILL.md"
$destDir = Split-Path $dest -Parent
New-Item -ItemType Directory -Force -Path $destDir | Out-Null
if (Test-Path $dest) {
    $bkName = "skills__proposta-email__SKILL.md"
    Copy-Item $dest (Join-Path $BackupDir $bkName) -Force
    Write-Host "      backup: skills/proposta-email/SKILL.md"
}
$f3 = @'
---
name: proposta-email
description: Esta skill deve ser usada ao escrever e enviar a proposta comercial por e-mail para um lead prospectado — e-mail de apresentação da nova versão do site, com rapport e sem preço. Acione quando o usuário disser "enviar proposta", "e-mail para o cliente", "mandar o site para o cliente" ou rodar /proposta ou /followup.
---

# Proposta por e-mail

O e-mail NÃO vende — ele desperta curiosidade e prova trabalho feito. O fechamento (preço, escopo, reunião) acontece na resposta. Um e-mail que parece de vendedor morre no spam; um e-mail que parece de uma pessoa que já trabalhou de graça pro destinatário é aberto e respondido.

## Princípios

1. **Rapport primeiro.** Abrir com elogio ESPECÍFICO e verificável: a nota no Google, uma avaliação real citada, uma credencial do site. Nunca elogio genérico.
2. **A dor sem ofensa.** Apontar 1-2 defeitos objetivos do site atual como oportunidade ("notei que no celular o site fica difícil de ler"), nunca como crítica ao profissional.
3. **A prova antes do pedido.** O trabalho JÁ está feito e no ar. O link é a proposta.
4. **Zero preço.** Preço só na conversa que a resposta abre.
5. **Zero pressão.** Sem urgência falsa, sem "últimas vagas". Um único CTA: dar uma olhada e responder o que achou.
6. **Curto.** 120-180 palavras. Profissional ocupado não lê e-mail longo de desconhecido.
7. **Origem declarada e saída fácil.** O destinatário não pediu esse e-mail. Dizer de onde veio o contato e como não receber mais é obrigatório — uma linha, no fim, antes da assinatura. Isso não é formalidade jurídica enfeitando o rodapé: quem sabe de onde você veio confia mais, e quem pode sair sem esforço não clica em "marcar como spam" — que é o que de fato destrói a reputação do remetente. Transparência aqui protege a entrega dos próximos e-mails.

## Estrutura

- **Assunto**: pergunta pessoal e específica, ≤ 60 caracteres, sem cara de marketing. Ex.: `Dra. [Nome], posso te mostrar uma coisa sobre seu site?` ou `Preparei algo para a [Clínica X]`.
- **Parágrafo 1**: quem encontrou + elogio específico (avaliações/credencial).
- **Parágrafo 2**: observação sobre o site atual (1-2 pontos objetivos).
- **Parágrafo 3**: "preparei uma nova versão, já no ar" + O ÚNICO LINK do e-mail: a página-capa (`.../proposta.html`), que mostra antes e depois lado a lado. Se a capa não existir, linkar a página nova direto.
- **Parágrafo 4**: CTA — abrir no celular também, responder com a impressão.
- **Linha de origem e saída** (OBRIGATÓRIA, uma linha só, antes da assinatura): onde o contato foi encontrado + como sair. Escrever no mesmo tom humano do resto do e-mail, nunca em juridiquês nem em fonte menor. Modelos:
  - `Achei seu contato no site da [nome do negócio]. Se preferir não receber mais e-mails meus, é só responder "sair" que eu não escrevo de novo.`
  - `Cheguei até você pelo perfil da [negócio] no Google. Se não for do seu interesse, responde "sair" que eu tiro seu contato da minha lista.`
  - Diga a origem REAL: se o e-mail veio do rodapé do site, é "no site"; se veio do perfil do Maps, é "no Google". Não generalizar, não inventar.
- **Assinatura**: nome, apresentação e WhatsApp do config (assinatura completa humaniza e reduz suspeita).

## Checklist anti-spam (BLOQUEANTE — rodar antes de criar o rascunho)

Revise o e-mail pronto contra CADA item; se falhar em qualquer um, reescreva antes de criar o rascunho:

- [ ] **1 link só** (a página-capa). Dois links no máximo se incluir o site antigo — nunca mais que isso.
- [ ] **Sem encurtador de URL** (bit.ly e afins = spam na certa). O link é o domínio real, com `https://`.
- [ ] **Link como âncora HTML com texto visível limpo.** O Gmail embrulha TODO link em um redirect próprio (`google.com/url?q=...`) ao salvar — não dá pra impedir, e em corpo de texto puro o embrulho fica VISÍVEL, o que parece golpe. Por isso o rascunho é criado com corpo HTML e o link como âncora: `<a href="https://[dominio]/[pastaBase]/[slug]/proposta.html">https://[dominio]/[pastaBase]/[slug]/proposta.html</a>` — texto visível = a URL limpa montada a partir do config (nunca copiada de outro e-mail). O redirect do Google fica só no href invisível, como em qualquer e-mail do Gmail. Depois de criar, confira o rascunho: o texto visível deve começar em `https://[dominio do config]`.
- [ ] **Domínio limpo e humano.** Se o domínio do config for um subdomínio técnico/temporário (cheio de números, tipo `nome1783367206076.1711244.meusitehostgator.com.br`), PARE antes de enviar qualquer proposta: link assim parece golpe e mata a confiança que a capa constrói. Oriente o usuário a ativar o domínio próprio (grátis no plano da HostGator: cPanel → Domains, ou registro em registro.br) e atualizar o campo `dominio` nas Configurações do dashboard. Proposta só sai com domínio apresentável.
- [ ] **Sem palavras-gatilho**: grátis, promoção, imperdível, oferta, desconto, clique aqui, 100%, garantido, urgente.
- [ ] **Sem CAIXA ALTA no assunto, sem "!!", sem emoji** no assunto.
- [ ] **Texto simples** — corpo HTML minimalista (só parágrafos e a âncora do link; zero cores, botões, imagens ou anexos) (anexo de desconhecido aumenta score de spam E medo de abrir; a capa no link substitui o preview).
- [ ] **Assunto ≤ 60 caracteres**, formulado como pergunta ou frase pessoal com o nome do negócio.
- [ ] **Primeira linha 100% personalizada** (nome + fato real das avaliações) — filtros de spam e humanos reconhecem template genérico.
- [ ] **Remetente = conta Gmail pessoal ativa do usuário** (já tem SPF/DKIM do Google). Nunca sugerir disparo em massa: os envios são 1 a 1, poucos por dia — padrão humano.
- [ ] **Linha de origem e saída presente**, antes da assinatura, dizendo onde o contato foi encontrado e como pedir para não receber mais. Sem ela, o rascunho NÃO é criado. Não vale colocar em fonte menor, em cinza claro nem depois da assinatura como rodapé jurídico — é uma frase normal do e-mail.
- [ ] **Lead conferido contra `nao-contatar.md`** (ver seção abaixo). Se o e-mail, o domínio ou o nome do negócio estiver lá, PARE: não escreva, não crie rascunho, e avise o usuário que esse lead pediu para não ser contatado.

## Envio

- Modo **rascunho** (padrão): criar via conector do Gmail (`create_draft`) com destinatário, assunto e corpo prontos. Avisar o usuário para revisar antes de enviar.
- Modo **enviar direto**: se o conector não suportar envio, abrir o Gmail web via Claude in Chrome, ou criar o rascunho e avisar.
- Nunca enviar para lead sem e-mail confirmado; nesses casos, sugerir contato via WhatsApp com a mesma mensagem adaptada.

## Lista de não contatar (`nao-contatar.md`)

Um pedido de saída que não é respeitado é pior que não ter oferecido a saída: o destinatário pediu, foi ignorado, e o próximo passo dele é marcar como spam — que atinge a reputação do remetente para TODOS os envios futuros, não só para aquele lead.

**O arquivo.** `nao-contatar.md`, na raiz da pasta conectada. Se não existir, crie na primeira vez que for necessário:

```markdown
# Não contatar

Leads que pediram para não receber mais e-mails, ou que devem ser evitados.
Este arquivo é consultado antes de QUALQUER envio. Não remova linhas daqui.

| E-mail | Negócio | Data do pedido | Como pediu |
| --- | --- | --- | --- |
```

**Quando escrever nele.** Sempre que houver qualquer sinal de que a pessoa não quer contato — não exija a palavra exata "sair". Contam como pedido de saída: "sair", "remover", "não tenho interesse", "não me mande mais", "descadastrar", "pare de me enviar", "unsubscribe", ou qualquer resposta hostil ao contato. Na dúvida entre "é um não para a oferta" e "é um não para o contato", trate como pedido de saída — o custo de errar para o lado cauteloso é um lead a menos; o custo de errar para o outro lado é uma denúncia de spam.

**O que acontece com o lead.** Status vira `nao-contatar` no banco/`leads.md` e no dashboard. Ele sai de toda seleção futura: proposta, follow-up, nova rodada de prospecção. Não é "frio" (frio pode ser retomado depois) — é definitivo.

**Confirmação ao lead.** Ofereça ao usuário criar UM rascunho curto de confirmação, sem oferta nenhuma e sem link: `Sem problema, [nome] — já removi seu contato. Desculpa o incômodo e sucesso com a [negócio].` É o último e-mail, e ele fecha bem. Se o usuário preferir não responder nada, também está certo — o que não pode é responder com mais oferta.

**Também entram aqui**, mesmo sem pedido explícito: e-mails que voltaram (bounce) e leads que o usuário mandar excluir manualmente.

## Página-capa (o que o cliente vê ao clicar)

O link do e-mail leva à página-capa gerada no `/publicar` (template em `references/capa-proposta-template.html`): nome do cliente no topo, antes/depois lado a lado e a assinatura do usuário. Ela existe para dar credibilidade ao clique — o cliente vê o próprio negócio, não um link estranho. Exigências: servida em `https://`, personalizada com dados reais, sem pedido de dado pessoal nenhum.

## Depois do envio

Registrar no banco/`leads.md` (status + data) e no dashboard. As respostas são verificadas pelo comando `/respostas` (Gmail via conector) — sugira ao usuário agendar a verificação diária. Follow-up pelo `/followup` após 3+ dias úteis sem resposta (1 único follow-up por lead: curto, gentil, "conseguiu ver a página?").

'@
Set-Content -Path $dest -Value $f3 -Encoding UTF8
$applied += "skills/proposta-email/SKILL.md"

# ---------- skills/proposta-email/references/nao-contatar-template.md ----------
$dest = Join-Path $PluginRoot "skills\\proposta-email\\references\\nao-contatar-template.md"
$destDir = Split-Path $dest -Parent
New-Item -ItemType Directory -Force -Path $destDir | Out-Null
if (Test-Path $dest) {
    $bkName = "skills__proposta-email__references__nao-contatar-template.md"
    Copy-Item $dest (Join-Path $BackupDir $bkName) -Force
    Write-Host "      backup: skills/proposta-email/references/nao-contatar-template.md"
}
$f4 = @'
# Não contatar

Leads que pediram para não receber mais e-mails, ou que devem ser evitados
por outro motivo (endereço inválido, exclusão manual).

Este arquivo é consultado ANTES de qualquer envio, em `/proposta`, `/followup`
e `/prospectar`. Não remova linhas daqui — um pedido de saída é definitivo.

| E-mail | Negócio | Data do pedido | Como pediu |
| --- | --- | --- | --- |

'@
Set-Content -Path $dest -Value $f4 -Encoding UTF8
$applied += "skills/proposta-email/references/nao-contatar-template.md"

Write-Host ""
Write-Host "Aplicado:" -ForegroundColor Green
foreach ($a in $applied) { Write-Host "  - $a" }
Write-Host ""
Write-Host "Backup dos originais: $BackupDir" -ForegroundColor DarkGray
Write-Host ""
Write-Host "Proximo passo, dentro de $RepoPath :" -ForegroundColor Cyan
Write-Host "  git status"
Write-Host "  git add ."
Write-Host '  git commit -m "feat: linha de origem/saida e lista de nao contatar"'
Write-Host "  git push"
