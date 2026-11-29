---
name: auditoria-site
description: Esta skill deve ser usada ao auditar o site ATUAL de um lead de redesign — uma checagem técnica rápida e educada (até ~20 páginas) do jeito que o Google, as IAs e um celular veem o site, transformada numa lista curta de problemas em português, cada um com evidência. Serve para reforçar o problema principal da proposta, trazer uma prova nova no follow-up e responder "o que mais está errado?". Acione quando o usuário disser "auditar o site", "auditoria", "o que está errado no site do cliente" ou rodar /auditar.
---

# Auditoria do site do lead

Uma auditoria de 75 linhas esconde o que importa. Esta skill roda uma checagem técnica rápida no site atual do lead e devolve **de 3 a 5 problemas**, em palavras simples, cada um com a observação que o prova. O dono (ou quem cuida do site dele) consegue conferir cada item.

Adaptada da skill `site-audit` do pacote boring-marketing-skills (MIT, © 2026 Boring Marketing, LLC). O script `scripts/crawl_audit.py` e os arquivos em `references/original/` são os originais, em inglês; esta skill diz como usá-los no Prospector.

## Quando usar (e quando não)

- **Só lead de redesign**, já qualificado, com site próprio no ar. Site do zero não tem o que auditar.
- **Para que serve no funil:**
  1. **Reforçar o problema principal** da proposta com uma evidência técnica (ex.: "o site não tem versão para celular", "o link de agendamento do menu dá erro 404").
  2. **A prova nova do follow-up.** O follow-up nunca é "só passando para lembrar": ele traz um fato novo. Uma linha da auditoria serve.
  3. **Quando o cliente responde "o que mais está errado?"** — aí, sim, o relatório inteiro pode ir na conversa.
- **Nunca** anexe a auditoria ao primeiro e-mail (anexo de desconhecido vai para o spam; a checklist da skill `proposta-email` proíbe). Nunca rode a checagem em site que não seja de um lead qualificado.

## Rodar

Na primeira vez, copie `scripts/crawl_audit.py` desta skill para `ferramentas-auditoria/` na raiz da pasta conectada (sobrescrevendo versões antigas). Depois, na raiz da pasta conectada:

```bash
python3 ferramentas-auditoria/crawl_audit.py <site do lead> --mode quick --out sites/[slug]/auditoria
```

- **Modo rápido**: página inicial + ~20 páginas, robots.txt, acesso dos robôs de IA e velocidade da página inicial. Leva cerca de 1 minuto.
- **Educado por padrão**: o script se identifica no user-agent, respeita o robots.txt, faz poucas requisições por vez e desacelera se o site pedir. É uma visita leve, do tamanho da de um buscador.
- **Velocidade (PageSpeed)**: funciona sem chave, mas a cota sem chave costuma acabar; aí a auditoria diz que a velocidade não foi checada. Com `PAGESPEED_API_KEY` (grátis no Google Cloud), a medição sai. Sem ela, rode com `--no-psi` para não perder tempo.
- **Sem Python ou sem acesso ao site daqui?** O ambiente na nuvem costuma não alcançar sites de clientes. Se houver shell no computador do usuário, rode lá. Senão, faça uma amostra à mão (robots.txt, sitemap, página inicial e 3 a 5 páginas de serviço) e diga na nota de fontes que foi uma amostra.

Saída: `sites/[slug]/auditoria/findings.json` e `pages.jsonl`.

## Ler os achados

`findings.json` traz `findings` (cada um com `id`, `severity`, `count`, `examples`, `urls`, `observation`, `fix`, `effort`), `checked_and_fine`, `not_checked` e o bloco `site`. Carregue `references/original/checks.md` para o que cada achado significa e quando subir ou descer a gravidade.

Antes de qualquer item entrar na lista:

- **Confira um exemplo você mesmo.** Abra a URL de exemplo e ache a linha que prova (a tag, a regra do robots, o erro 404). Um item errado faz o dono desconfiar de todo o resto.
- **"Não checado" não é "ok".** O que estiver em `not_checked` vai para a nota de fontes como desconhecido.
- **Nada de número inventado.** Nunca diga quantos pacientes ou quanto dinheiro o problema custa, e nunca prometa que um conserto técnico faz a clínica aparecer no ChatGPT.

## Ordenar para uma clínica

Ordem padrão (mude com um motivo escrito):

1. **O que faz o paciente desistir no celular**: site sem HTTPS (aviso de "não seguro"), sem versão para celular (`viewport_missing`), página inicial lenta de verdade, link de agendamento ou de WhatsApp quebrado.
2. **O que tira o site do Google**: `noindex` em páginas de serviço, robots.txt bloqueando tudo, página canônica apontando para outro lugar.
3. **Caminhos quebrados** até as páginas de serviço: links do menu com erro, redirecionamentos em loop.
4. **Conteúdo que o Google não distingue**: páginas quase iguais, página de serviço com quase nada escrito.
5. **Robôs de busca das IAs bloqueados**, se o negócio quer aparecer nelas (quase sempre quer).
6. **O resto** (descrição, texto alternativo de imagem, marcação de dados, llms.txt) vai para "também vale fazer", em uma linha.

Junte achados com a mesma causa (20 links quebrados de um item do menu = 1 conserto). Escolha de 3 a 5. Site saudável pode ter 2: diga isso e pare.

## Escrever o relatório

`sites/[slug]/auditoria.md`, para o dono, em português simples — sem nome de script, código de achado ou rótulo de gravidade (isso fica em `sites/[slug]/auditoria/notas.md`):

```markdown
## Checagem do site: [domínio]
[data] · [N] páginas checadas, do jeito que o Google e um celular veem o site

**Corrigir primeiro:** [o item 1 por inteiro: o que está errado, por que importa para
uma clínica, as páginas afetadas (quantidade + 2 exemplos), o conserto e o esforço]

**Depois, nesta ordem:**
1. ...
2. ...

**Também vale fazer:** [uma linha]

**Checado e ok:** [uma linha]

**Na prévia que preparei:** [quais destes itens a página nova já resolve — só o que for verdade]

**Fontes e suposições:** [páginas checadas e data; o que não deu para checar; amostra à mão, se foi]
```

A linha "Na prévia que preparei" é o que liga a auditoria à venda: a lista mostra o problema e a página nova mostra o conserto. Só afirme o que a página nova de fato resolve.

## Depois de auditar

- Se a auditoria achou algo mais forte e mais perto do paciente do que o problema principal atual, atualize o **Motivo** e a **Evidência** do lead (e a pontuação, pela `references/pontuacao.md` da skill `prospeccao-maps`).
- Registre no banco/`leads.md`: `obs` += "Auditoria em [data]: [item principal em poucas palavras]".
- **Depois que o cliente fechar**, rode de novo no site novo com `--compare auto`: o "o que mudou desde [data]" é o relatório de prova do seu trabalho.
