#!/usr/bin/env python3
"""Checagem rápida dos sites dos leads, do jeito que um celular abre. Só biblioteca padrão.

Adaptado de find-local-clients/scripts/site_check.py, do pacote boring-marketing-skills
(MIT, (c) 2026 Boring Marketing, LLC), para clínicas e consultórios no Brasil: procura
WhatsApp (wa.me, api.whatsapp.com, wa.link), botão de agendar, telefone brasileiro,
plataforma gratuita (Google Sites, Wix grátis, Canva...) e o ano do rodapé.

Ela lê o HTML, não a tela. "No topo" significa que o primeiro link aparece dentro do
<header> ou nos primeiros ~600 caracteres de texto visível. É um indício da primeira
tela, não uma prova: um botão flutuante de WhatsApp fica no fim do HTML e mesmo assim
aparece na primeira tela. Confirme os finalistas no celular (390 px), no Chrome ou pela
captura do /video.

Uso:
    python3 checar_sites.py leads.csv > sites.csv        # coluna site/siteAntigo/url/"Site atual"
    python3 checar_sites.py https://clinica.com.br outra.com.br
    python3 checar_sites.py leads.csv --promessa "avaliação gratuita" --promessa "sábado"

Colunas: entrada, url_final, status, https, segundos, viewport, whatsapp_links,
whatsapp_no_topo, whatsapp_flutuante, tel_links, tel_no_topo, numero_no_topo,
agendar_no_topo, promessa_no_topo, plataforma_gratis, ano_rodape, sinais, titulo.

Sinais: erro_ssl, tempo_esgotado, erro_dns, erro_http, url_invalida, estacionado,
so_javascript, sem_site, sem_viewport, plataforma_gratis, rodape_antigo.

Saída: 0 ok, 1 argumentos inválidos.
"""

import argparse
import csv
import datetime
import http.client
import re
import socket
import ssl
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from html.parser import HTMLParser

UA = ("Mozilla/5.0 (iPhone; CPU iPhone OS 17_5 like Mac OS X) AppleWebKit/605.1.15 "
      "(KHTML, like Gecko) Version/17.5 Mobile/15E148 Safari/604.1")
TOPO = 600
PROMESSA = 800
ANO_ATUAL = datetime.date.today().year
TELEFONE_RE = re.compile(r"\(?\b\d{2}\)?[\s.\-]?9?\d{4}[\s.\-]?\d{4}\b")
AGENDAR_RE = re.compile(r"\b(agend\w*|marc(ar|que)\s+(sua\s+|uma\s+)?(consulta|avalia\w+|hor\w+)|agende|reserv\w*)\b", re.I)
ESTACIONADO_RE = re.compile(r"dom[ií]nio (est[aá] )?(à|a) venda|compre este dom[ií]nio|this domain (may be|is) for sale|"
                            r"buy this domain|domain (is )?for sale|domain parking|parked free", re.I)
ANO_RE = re.compile(r"(?:©|&copy;|copyright)\s*(?:\d{4}\s*[-–]\s*)?(\d{4})", re.I)
WHATS_RE = re.compile(r"wa\.me/|api\.whatsapp\.com|wa\.link/|whatsapp\.com/send|^whatsapp:", re.I)
FLUTUANTE_RE = re.compile(r"float|flutuante|fixed|sticky", re.I)
PLATAFORMAS = (
    "sites.google.com", "wixsite.com", "canva.site", "my.canva.site", "webnode.page",
    "webnode.com.br", "blogspot.com", "wordpress.com", "business.site", "godaddysites.com",
    "linktr.ee", "carrd.co", "negocio.site", "site123.me", "webflow.io", "netlify.app",
    "vercel.app", "github.io",
)
COLUNAS_URL = ("site", "siteantigo", "site atual", "website", "url", "dominio", "domínio", "web")


class LeitorPagina(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.pular = 0
        self.header = 0
        self.texto = []
        self.tam = 0
        self.titulo = ""
        self.no_titulo = False
        self.viewport = False
        self.scripts = 0
        self.tel = 0
        self.tel_pos = None
        self.tel_header = False
        self.whats = 0
        self.whats_pos = None
        self.whats_header = False
        self.whats_flutuante = False
        self.whats_marcas = []  # classes e ids dos links de WhatsApp
        self.no_style = False
        self.css = []

    def handle_starttag(self, tag, attrs):
        a = {k: (v or "") for k, v in attrs}
        if tag in ("script", "style", "noscript", "template", "svg"):
            self.pular += 1
            if tag == "script":
                self.scripts += 1
            elif tag == "style":
                self.no_style = True
        elif tag == "header":
            self.header += 1
        elif tag == "title":
            self.no_titulo = True
        elif tag == "meta" and a.get("name", "").lower() == "viewport":
            self.viewport = True
        elif tag == "a":
            href = a.get("href", "").strip()
            if href.lower().startswith("tel:"):
                self.tel += 1
                if self.tel_pos is None:
                    self.tel_pos = self.tam
                    self.tel_header = self.header > 0
            elif WHATS_RE.search(href):
                self.whats += 1
                marcas = " ".join([a.get("class", ""), a.get("id", ""), a.get("style", "")])
                if FLUTUANTE_RE.search(marcas):
                    self.whats_flutuante = True
                self.whats_marcas += ["." + c for c in a.get("class", "").split()]
                if a.get("id"):
                    self.whats_marcas.append("#" + a["id"])
                if self.whats_pos is None:
                    self.whats_pos = self.tam
                    self.whats_header = self.header > 0

    def handle_endtag(self, tag):
        if tag in ("script", "style", "noscript", "template", "svg") and self.pular:
            self.pular -= 1
            if tag == "style":
                self.no_style = False
        elif tag == "header" and self.header:
            self.header -= 1
        elif tag == "title":
            self.no_titulo = False

    def handle_data(self, data):
        if self.no_titulo:
            self.titulo += data.strip()
            return
        if self.no_style:
            self.css.append(data)
        if self.pular:
            return
        trecho = " ".join(data.split())
        if trecho:
            self.texto.append(trecho)
            self.tam += len(trecho) + 1

    def visivel(self):
        return " ".join(self.texto)

    def flutuante(self):
        """Botão de WhatsApp com position: fixed no CSS da página (aparece na primeira tela)."""
        if self.whats_flutuante:
            return True
        fixos = set()
        for seletores, regras in re.findall(r"([^{}]+)\{([^{}]*)\}", " ".join(self.css)):
            if re.search(r"position\s*:\s*(fixed|sticky)", regras, re.I):
                fixos.update(re.findall(r"[.#][\w-]+", seletores))
        return bool(fixos & set(self.whats_marcas))


def normalizar(url):
    url = (url or "").strip()
    if not url:
        return ""
    if not re.match(r"^https?://", url, re.I):
        url = "https://" + url
    return url


def plataforma(url):
    host = (urllib.parse.urlparse(url).hostname or "").lower()
    for p in PLATAFORMAS:
        if host == p or host.endswith("." + p):
            return p
    return ""


def no_topo(pos, header):
    return bool(pos is not None and (header or pos <= TOPO))


def checar(url, promessas):
    linha = {"entrada": url, "url_final": "", "status": "", "https": "", "segundos": "",
             "viewport": "", "whatsapp_links": "", "whatsapp_no_topo": "", "whatsapp_flutuante": "",
             "tel_links": "", "tel_no_topo": "", "numero_no_topo": "", "agendar_no_topo": "",
             "promessa_no_topo": "", "plataforma_gratis": "", "ano_rodape": "", "sinais": "", "titulo": ""}
    alvo = normalizar(url)
    if not alvo:
        linha["sinais"] = "sem_site"
        return linha
    sinais = []
    if plataforma(alvo):
        linha["plataforma_gratis"] = plataforma(alvo)
    inicio = time.time()
    try:
        req = urllib.request.Request(alvo, headers={"User-Agent": UA, "Accept": "text/html",
                                                    "Accept-Language": "pt-BR,pt;q=0.9"})
        with urllib.request.urlopen(req, timeout=15) as resp:
            corpo = resp.read(1_500_000).decode(resp.headers.get_content_charset() or "utf-8", "replace")
            linha["status"] = resp.status
            linha["url_final"] = resp.geturl()
    except urllib.error.HTTPError as e:
        linha["status"] = e.code
        linha["sinais"] = "erro_http"
        linha["segundos"] = round(time.time() - inicio, 1)
        return linha
    except urllib.error.URLError as e:
        motivo = e.reason
        if isinstance(motivo, ssl.SSLError) or "CERTIFICATE" in str(motivo).upper():
            sinais.append("erro_ssl")
        elif isinstance(motivo, socket.gaierror):
            sinais.append("erro_dns")
        elif isinstance(motivo, (socket.timeout, TimeoutError)):
            sinais.append("tempo_esgotado")
        else:
            sinais.append("erro_http")
        linha["sinais"] = ";".join(sinais)
        linha["segundos"] = round(time.time() - inicio, 1)
        return linha
    except (socket.timeout, TimeoutError):
        linha["sinais"] = "tempo_esgotado"
        linha["segundos"] = round(time.time() - inicio, 1)
        return linha
    except (ValueError, http.client.HTTPException, OSError):
        # Um valor estranho na coluna de site não pode parar o lote inteiro.
        linha["sinais"] = "url_invalida"
        linha["segundos"] = round(time.time() - inicio, 1)
        return linha

    linha["segundos"] = round(time.time() - inicio, 1)
    linha["https"] = linha["url_final"].lower().startswith("https://")
    pf = plataforma(linha["url_final"]) or linha["plataforma_gratis"]
    linha["plataforma_gratis"] = pf
    if pf:
        sinais.append("plataforma_gratis")
    pg = LeitorPagina()
    try:
        pg.feed(corpo)
    except Exception:  # HTML malformado não pode parar o lote
        pass
    texto = pg.visivel()
    topo = texto[:TOPO]
    linha["titulo"] = pg.titulo[:120]
    linha["viewport"] = pg.viewport
    if not pg.viewport:
        sinais.append("sem_viewport")
    linha["whatsapp_links"] = pg.whats
    linha["whatsapp_no_topo"] = no_topo(pg.whats_pos, pg.whats_header)
    linha["whatsapp_flutuante"] = pg.flutuante()
    linha["tel_links"] = pg.tel
    linha["tel_no_topo"] = no_topo(pg.tel_pos, pg.tel_header)
    linha["numero_no_topo"] = bool(TELEFONE_RE.search(topo))
    linha["agendar_no_topo"] = bool(AGENDAR_RE.search(topo))
    if promessas:
        t = texto[:PROMESSA].lower()
        linha["promessa_no_topo"] = "; ".join(f"{p}:{'sim' if p.lower() in t else 'não'}" for p in promessas)
    anos = [int(a) for a in ANO_RE.findall(corpo) if 1995 <= int(a) <= ANO_ATUAL + 1]
    if anos:
        linha["ano_rodape"] = max(anos)
        if max(anos) <= ANO_ATUAL - 3:
            sinais.append("rodape_antigo")
    if ESTACIONADO_RE.search(texto[:3000]):
        sinais.append("estacionado")
    if len(texto) < 200 and pg.scripts >= 3:
        sinais.append("so_javascript")
    linha["sinais"] = ";".join(sinais)
    return linha


def ler_urls(entradas):
    urls = []
    for item in entradas:
        if item.lower().endswith(".csv"):
            with open(item, newline="", encoding="utf-8-sig") as f:
                leitor = csv.DictReader(f)
                cols = {c.lower().strip(): c for c in (leitor.fieldnames or [])}
                col = next((cols[c] for c in COLUNAS_URL if c in cols), None)
                if not col:
                    print(f"{item}: não achei coluna de site (site, siteAntigo, Site atual, url)", file=sys.stderr)
                    sys.exit(1)
                urls.extend(r.get(col, "") for r in leitor)
        else:
            urls.append(item)
    return urls


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("entradas", nargs="+", help="um CSV com coluna de site, ou URLs")
    p.add_argument("--promessa", action="append", default=[],
                   help='frase a procurar no topo, ex.: "avaliação gratuita" (pode repetir)')
    p.add_argument("--paralelo", type=int, default=6)
    args = p.parse_args(argv)

    urls = ler_urls(args.entradas)
    with ThreadPoolExecutor(max_workers=max(1, min(12, args.paralelo))) as pool:
        linhas = list(pool.map(lambda u: checar(u, args.promessa), urls))

    w = csv.DictWriter(sys.stdout, fieldnames=list(linhas[0].keys()) if linhas else ["entrada"])
    w.writeheader()
    for l in linhas:
        w.writerow(l)
    quebrados = sum(1 for l in linhas if set(str(l["sinais"]).split(";")) &
                    {"erro_ssl", "erro_dns", "erro_http", "tempo_esgotado", "estacionado", "url_invalida"})
    sem_contato = sum(1 for l in linhas if l["whatsapp_no_topo"] is False and l["tel_no_topo"] is False
                      and not l["whatsapp_flutuante"])
    print(f"{len(linhas)} sites checados; {quebrados} fora do ar ou com erro; {sem_contato} sem WhatsApp/telefone "
          f"no topo nem botão flutuante (confirme no celular).", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
