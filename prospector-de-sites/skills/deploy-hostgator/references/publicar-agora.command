#!/bin/bash
# Prospector de Sites — publica a fila no Netlify ou na HostGator (Mac).
# O provedor vem do prospector-config.json: publicacao.provedor = "netlify" ou "hostgator" (padrao: hostgator).
# Manual: duplo clique. Automatico (launchd): chamado com --auto (log em publicador-log.txt, sem pause).
cd "$(dirname "$0")"
AUTO=0; [ "$1" = "--auto" ] && AUTO=1
log(){ if [ $AUTO -eq 1 ]; then echo "[$(date '+%d/%m %H:%M:%S')] $1" >> publicador-log.txt; else echo "$1"; fi; }
fim(){ [ $AUTO -eq 0 ] && read -p "Pressione Enter para fechar..."; exit $1; }
[ -f fila-publicacao.txt ] || { [ $AUTO -eq 0 ] && log "Nada na fila — peca /publicar ao Claude primeiro."; fim 0; }
CFG=prospector-config.json
[ -f $CFG ] || { log "ERRO: prospector-config.json nao encontrado."; fim 1; }
command -v python3 >/dev/null 2>&1 || { log "ERRO: o publicador precisa do Python 3 (python.org/downloads)."; fim 1; }
PROVEDOR=$(python3 -c "import json;print(str((json.load(open('$CFG')).get('publicacao') or {}).get('provedor') or 'hostgator').lower())")

# ---------------------------------------------------------------- Netlify (API, deploy por ZIP)
# Cada deploy do Netlify e uma foto COMPLETA do site: todos os clientes ja publicados ficam em
# publicacao-netlify/ e o site inteiro sobe num unico deploy. Plano gratis: 300 creditos/mes,
# 15 por deploy de producao -> o limite mensal protege o saldo.
if [ "$PROVEDOR" = "netlify" ]; then
  python3 - "$AUTO" <<'PYEOF'
import json, os, sys, zipfile, tempfile, time, datetime, urllib.request, urllib.error, urllib.parse

AUTO = sys.argv[1] == "1"
def log(msg):
    if AUTO:
        with open("publicador-log.txt", "a", encoding="utf-8") as f:
            f.write("[%s] %s\n" % (datetime.datetime.now().strftime("%d/%m %H:%M:%S"), msg))
    else:
        print(msg)

cfg = json.load(open("prospector-config.json", encoding="utf-8"))
nf = cfg.get("netlify") or {}
token = str(nf.get("token") or "")
site_nome = str(nf.get("siteNome") or "").strip().lower()
try:
    limite = int(nf.get("limiteDeploysMes") or 15)
except ValueError:
    limite = 15
if not token or not site_nome:
    log("ERRO: preencha a conexao Netlify (dashboard > Configuracoes): nome do site e token.")
    sys.exit(1)

# Trava contra execucao dupla: quem conseguir renomear a fila e quem publica.
try:
    os.rename("fila-publicacao.txt", "fila-processando.txt")
except OSError:
    sys.exit(0)
fila = [l for l in open("fila-processando.txt", encoding="utf-8").read().splitlines() if "|" in l]

API = os.environ.get("PROSPECTOR_NETLIFY_API", "https://api.netlify.com/api/v1")
ESPELHO = os.path.abspath("publicacao-netlify")
HIST = "netlify-deploys.txt"
ESTADO = "netlify-site.json"
agora = datetime.datetime.now()

feitos = 0
if os.path.exists(HIST):
    feitos = sum(1 for l in open(HIST, encoding="utf-8") if l.startswith(agora.strftime("%Y-%m")))
if feitos >= limite:
    os.replace("fila-processando.txt", "fila-bloqueada-limite.txt")
    log("BLOQUEADO: ja foram %d deploys neste mes (limite %d). Cada deploy gasta 15 dos 300 creditos gratis. "
        "Aumente netlify.limiteDeploysMes no config se tiver credito sobrando." % (feitos, limite))
    sys.exit(1)

def chamar(metodo, caminho, corpo=None, tipo=None):
    req = urllib.request.Request(API + caminho, data=corpo, method=metodo)
    req.add_header("Authorization", "Bearer " + token)
    if tipo:
        req.add_header("Content-Type", tipo)
    with urllib.request.urlopen(req, timeout=120) as r:
        return json.loads(r.read().decode("utf-8") or "null")

def escrever(caminho, texto):
    with open(caminho, "w", encoding="utf-8", newline="\n") as f:
        f.write(texto)

try:
    os.makedirs(ESPELHO, exist_ok=True)
    if not os.path.exists(os.path.join(ESPELHO, "_headers")):
        escrever(os.path.join(ESPELHO, "_headers"), "/*\n  X-Robots-Tag: noindex, nofollow\n")
    if not os.path.exists(os.path.join(ESPELHO, "robots.txt")):
        escrever(os.path.join(ESPELHO, "robots.txt"), "User-agent: *\nDisallow: /\n")
    if not os.path.exists(os.path.join(ESPELHO, "index.html")):
        escrever(os.path.join(ESPELHO, "index.html"),
                 '<!doctype html><html lang="pt-BR"><head><meta charset="utf-8"><meta name="robots" content="noindex">'
                 '<meta name="viewport" content="width=device-width,initial-scale=1"><title>Pr&eacute;vias</title></head>'
                 '<body style="font-family:system-ui,sans-serif;display:grid;place-items:center;min-height:100vh;margin:0;color:#444">'
                 '<p>Pr&eacute;vias de sites.</p></body></html>')

    copiados = 0
    for linha in fila:
        local, remoto = [p.strip() for p in linha.split("|", 1)]
        remoto = remoto.lstrip("/")
        if remoto.startswith("public_html/"):
            remoto = remoto[len("public_html/"):]
        if not os.path.isfile(local):
            log("PULOU (nao existe): " + local)
            continue
        destino = os.path.join(ESPELHO, *remoto.split("/"))
        os.makedirs(os.path.dirname(destino), exist_ok=True)
        with open(local, "rb") as a, open(destino, "wb") as b:
            b.write(a.read())
        copiados += 1
    if copiados == 0:
        raise RuntimeError("nenhum arquivo da fila existe na pasta")

    site_id = site_url = ""
    if os.path.exists(ESTADO):
        s = json.load(open(ESTADO, encoding="utf-8-sig"))
        if s.get("nome") == site_nome:
            site_id, site_url = s.get("id", ""), s.get("url", "")
    if not site_id:
        lista = chamar("GET", "/sites?filter=all&name=" + urllib.parse.quote(site_nome)) or []
        achado = next((x for x in lista if x.get("name") == site_nome), None)
        if not achado:
            log("Criando o site %s no Netlify ..." % site_nome)
            achado = chamar("POST", "/sites", json.dumps({"name": site_nome}).encode("utf-8"), "application/json")
        site_id = achado["id"]
        site_url = achado.get("ssl_url") or "https://%s.netlify.app" % site_nome
        escrever(ESTADO, json.dumps({"id": site_id, "nome": site_nome, "url": site_url}, indent=2))

    zip_path = os.path.join(tempfile.gettempdir(), "prospector-netlify.zip")
    with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as z:
        for raiz, _, arquivos in os.walk(ESPELHO):
            for nome in arquivos:
                cheio = os.path.join(raiz, nome)
                z.write(cheio, os.path.relpath(cheio, ESPELHO).replace(os.sep, "/"))

    log("Enviando %d arquivo(s) novos; o site inteiro sobe num unico deploy ..." % copiados)
    dep = chamar("POST", "/sites/%s/deploys" % site_id, open(zip_path, "rb").read(), "application/zip")
    st = dep
    for _ in range(60):
        if st.get("state") == "ready":
            break
        if st.get("state") == "error":
            raise RuntimeError("o Netlify recusou o deploy: %s" % st.get("error_message"))
        time.sleep(3)
        st = chamar("GET", "/deploys/%s" % dep["id"])
    if st.get("state") != "ready":
        raise RuntimeError("o deploy nao ficou pronto em 3 minutos (confira no painel do Netlify)")

    with open(HIST, "a", encoding="utf-8") as f:
        f.write("%s %s\n" % (datetime.datetime.now().strftime("%Y-%m-%d %H:%M"), dep["id"]))
    os.replace("fila-processando.txt", "fila-publicada-%s.txt" % datetime.datetime.now().strftime("%Y%m%d-%H%M"))
    log("PUBLICADO em %s (deploy %d de %d neste mes)." % (site_url, feitos + 1, limite))
    log("Avise o Claude ('publiquei') para verificar as URLs.")
    sys.exit(0)
except urllib.error.HTTPError as e:
    detalhe = "%s %s" % (e.code, e.read().decode("utf-8", "replace")[:300])
    if e.code == 401:
        detalhe = "token invalido ou expirado. Gere outro no Netlify e cole no dashboard. " + detalhe
    if e.code == 422:
        detalhe = "esse nome de site ja pertence a outra conta. Troque o nome no dashboard. " + detalhe
    os.replace("fila-processando.txt", "fila-com-erro.txt")
    log("ERRO na publicacao Netlify: " + detalhe)
    sys.exit(1)
except (urllib.error.URLError, TimeoutError, ConnectionError) as e:
    # Sem internet: devolve a fila para tentar de novo no proximo minuto
    os.replace("fila-processando.txt", "fila-publicacao.txt")
    log("Sem conexao com o Netlify, tento de novo em 1 minuto: %s" % e)
    sys.exit(1)
except Exception as e:
    if os.path.exists("fila-processando.txt"):
        os.replace("fila-processando.txt", "fila-com-erro.txt")
    log("ERRO na publicacao Netlify: %s" % e)
    sys.exit(1)
PYEOF
  fim $?
fi

# ---------------------------------------------------------------- HostGator (FTP)
U=$(python3 -c "import json;print(json.load(open('$CFG'))['hostgator'].get('usuario',''))")
P=$(python3 -c "import json;print(json.load(open('$CFG'))['hostgator'].get('senha',''))")
SRV=$(python3 -c "import json;print(json.load(open('$CFG'))['hostgator'].get('servidor',''))")
[ -n "$U" ] && [ -n "$P" ] && [ -n "$SRV" ] || { log "ERRO: preencha a conexao HostGator no dashboard (Configuracoes), incluindo a senha."; fim 1; }
OK=0; FALHA=0
while IFS='|' read -r LOCAL REMOTO; do
  LOCAL=$(echo "$LOCAL" | xargs); REMOTO=$(echo "$REMOTO" | xargs)
  [ -z "$LOCAL" ] && continue
  if [ ! -f "$LOCAL" ]; then log "PULOU (nao existe): $LOCAL"; FALHA=$((FALHA+1)); continue; fi
  log "Subindo $LOCAL -> $REMOTO ..."
  if curl -sS --connect-timeout 20 -T "$LOCAL" "ftp://$SRV/$REMOTO" --user "$U:$P" --ftp-create-dirs; then
    log "  OK"; OK=$((OK+1))
  else
    log "  FALHOU"; FALHA=$((FALHA+1))
  fi
done < fila-publicacao.txt
log "Concluido: $OK enviados, $FALHA falhas."
if [ $FALHA -eq 0 ] && [ $OK -gt 0 ]; then
  mv fila-publicacao.txt "fila-publicada-$(date '+%Y%m%d-%H%M').txt"
  log "Fila concluida. Avise o Claude ('publiquei') para verificar as URLs."
fi
fim 0
