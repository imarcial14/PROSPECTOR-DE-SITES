#!/usr/bin/env node
// Prospector de Sites — vídeo de prévia (antes e depois) com HyperFrames.
//
// Uso (na raiz da pasta conectada):
//   node ferramentas-video/gerar-video.mjs preparar   sites/[slug]
//   node ferramentas-video/gerar-video.mjs previa     sites/[slug]
//   node ferramentas-video/gerar-video.mjs renderizar sites/[slug]
//   node ferramentas-video/gerar-video.mjs tudo       sites/[slug]
//   node ferramentas-video/gerar-video.mjs pendentes  sites          (tudo para cada cliente com dados-video.json e sem vídeo)
//
// Lê sites/[slug]/video/dados-video.json (escrito pelo Claude) e gera
// sites/[slug]/video/previa-[slug].mp4 (1080x1920, 20 s, sem som).

import { spawnSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const AQUI = path.dirname(fileURLToPath(import.meta.url));
const TEMPLATE = path.join(AQUI, "template");
// chama o CLI do HyperFrames pelo próprio Node (sem shell): funciona igual no Windows, no Mac e com espaços no caminho
const HF_BIN = path.join(AQUI, "node_modules", "hyperframes", "bin", "hyperframes.mjs");

// Medidas do modelo (não mudar sem mudar o template/index.html)
const TELA_W = 560; // largura da tela do celular no vídeo
const TELA_H = 1160; // altura da tela do celular no vídeo
const MOBILE_W = 390; // largura do celular emulado na captura
const S = TELA_W / MOBILE_W; // px da captura -> px da tela no vídeo
const DESKTOP_W = 1440;
const VISTA_W = 960;
const VISTA_H = 824;
const SD = VISTA_W / DESKTOP_W;
const ZONA_BOTAO_FLUTUANTE = 150; // rodapé da tela coberto pelo botão de WhatsApp do vídeo

const LIMITES = {
  tituloAntes: 60, tituloDepois: 60, tituloDesktop: 40, textoPonte: 28,
  aviso1: 30, aviso2: 30, aviso3: 30, destaque1: 34, destaque2: 34, destaque3: 34,
  negocio: 40, fechamento: 60, convite: 72, assinatura: 48,
};

function sair(msg) {
  console.error(`ERRO: ${msg}`);
  process.exit(1);
}
function log(msg) {
  console.log(msg);
}
function rodar(args, cwd, opts = {}) {
  const r = spawnSync(process.execPath, [HF_BIN, ...args], { cwd, encoding: "utf8", maxBuffer: 64 * 1024 * 1024, ...opts });
  return r;
}
function garantirFerramentas() {
  if (!fs.existsSync(HF_BIN)) sair(`HyperFrames não instalado. Rode uma vez: cd "${AQUI}" && npm install`);
}
function lerDados(pastaCliente) {
  const arq = path.join(pastaCliente, "video", "dados-video.json");
  if (!fs.existsSync(arq)) sair(`não achei ${arq}. O Claude escreve esse arquivo antes (skill video-previa).`);
  const d = JSON.parse(fs.readFileSync(arq, "utf8"));
  d.slug = d.slug || path.basename(path.resolve(pastaCliente));
  d.textos = d.textos || {};
  d.cores = d.cores || {};
  d.modoAntes = d.modoAntes === "perfil" ? "perfil" : "site";
  return d;
}
function resolverAlvo(alvo, raiz) {
  if (!alvo) return null;
  if (/^https?:\/\//i.test(alvo) || alvo.startsWith("file:")) return alvo;
  const abs = path.isAbsolute(alvo) ? alvo : path.resolve(raiz, alvo);
  if (!fs.existsSync(abs)) sair(`página não encontrada: ${abs}`);
  return pathToFileURL(abs).href;
}
function chromePath() {
  if (process.env.CHROME_PATH && fs.existsSync(process.env.CHROME_PATH)) return process.env.CHROME_PATH;
  rodar(["browser", "ensure"], AQUI);
  const r = rodar(["browser", "path"], AQUI);
  const linhas = `${r.stdout || ""}`.trim().split(/\r?\n/).filter(Boolean);
  const p = linhas[linhas.length - 1];
  if (!p || !fs.existsSync(p)) sair("não achei o Chrome. Rode: npx hyperframes browser ensure (na pasta ferramentas-video) ou defina CHROME_PATH.");
  return p;
}
const clamp = (x, a, b) => Math.max(a, Math.min(b, x));

async function abrir(browser, url, viewport, ua) {
  const page = await browser.newPage();
  if (ua) await page.setUserAgent(ua);
  await page.setViewport(viewport);
  try {
    await page.goto(url, { waitUntil: "networkidle2", timeout: 60000 });
  } catch (e) {
    await page.close();
    throw new Error(`não consegui abrir ${url}: ${e.message}`);
  }
  // rola até o fim para carregar imagens lazy-load, depois volta ao topo
  await page.evaluate(async () => {
    const passo = Math.max(300, window.innerHeight * 0.8);
    for (let y = 0; y < document.documentElement.scrollHeight; y += passo) {
      window.scrollTo(0, y);
      await new Promise((r) => setTimeout(r, 120));
    }
    window.scrollTo(0, 0);
  });
  await new Promise((r) => setTimeout(r, 900));
  return page;
}

const UA_CELULAR =
  "Mozilla/5.0 (iPhone; CPU iPhone OS 17_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.5 Mobile/15E148 Safari/604.1";

async function preparar(pastaCliente) {
  garantirFerramentas();
  const raiz = process.cwd();
  const d = lerDados(pastaCliente);
  const pastaVideo = path.join(pastaCliente, "video");
  const projeto = path.join(pastaVideo, "projeto");
  const img = path.join(projeto, "assets", "img");

  // textos: limites de tamanho para caber no layout
  const problemas = [];
  for (const [k, max] of Object.entries(LIMITES)) {
    const t = d.textos[k];
    if (t && t.length > max) problemas.push(`${k} tem ${t.length} caracteres (máx. ${max}): "${t}"`);
  }
  if (problemas.length) sair(`encurte estes textos em dados-video.json:\n  - ${problemas.join("\n  - ")}`);

  fs.rmSync(projeto, { recursive: true, force: true });
  fs.cpSync(TEMPLATE, projeto, { recursive: true });
  fs.mkdirSync(img, { recursive: true });

  const { default: puppeteer } = await import("puppeteer-core");
  const browser = await puppeteer.launch({
    executablePath: chromePath(),
    headless: true,
    args: ["--no-sandbox", "--disable-dev-shm-usage", "--hide-scrollbars"],
  });
  const avisos = [];
  const medidas = {};
  try {
    // ANTES
    if (d.modoAntes === "site") {
      if (!d.urlAntiga) sair("modoAntes = site, mas falta urlAntiga em dados-video.json.");
      const p = await abrir(browser, d.urlAntiga, { width: MOBILE_W, height: 844, deviceScaleFactor: 2, isMobile: true, hasTouch: true }, UA_CELULAR);
      const h = await p.evaluate(() => document.documentElement.scrollHeight);
      await p.screenshot({ path: path.join(img, "antes.png"), clip: { x: 0, y: 0, width: MOBILE_W, height: Math.min(h, 1700) }, captureBeyondViewport: true });
      await p.close();
    } else {
      const p = await browser.newPage();
      await p.setViewport({ width: 4, height: 4 });
      await p.setContent("<html><body style='margin:0;background:#f1f3f6'></body></html>");
      await p.screenshot({ path: path.join(img, "antes.png") });
      await p.close();
    }

    // DEPOIS (celular)
    const urlNova = resolverAlvo(d.paginaNova, raiz);
    if (!urlNova) sair("falta paginaNova em dados-video.json.");
    const pm = await abrir(browser, urlNova, { width: MOBILE_W, height: 844, deviceScaleFactor: 2, isMobile: true, hasTouch: true }, UA_CELULAR);
    const info = await pm.evaluate(() => {
      const ehZap = (el) => !!el && !!el.closest && !!el.closest('a[href*="wa.me"],a[href*="whatsapp"]');
      let temZap = false;
      // esconde elementos fixos da metade de baixo (botão flutuante, aviso de cookies): o vídeo desenha o seu próprio botão
      for (const el of document.querySelectorAll("body *")) {
        const cs = getComputedStyle(el);
        if (cs.position !== "fixed") continue;
        const r = el.getBoundingClientRect();
        if (r.top > window.innerHeight * 0.4) {
          if (ehZap(el) || el.querySelector('a[href*="wa.me"],a[href*="whatsapp"]')) temZap = true;
          el.style.setProperty("visibility", "hidden", "important");
        }
      }
      if (document.querySelector('a[href*="wa.me"],a[href*="whatsapp"]')) temZap = true;
      const visivel = (el) => {
        const r = el.getBoundingClientRect();
        const cs = getComputedStyle(el);
        return r.width > 40 && r.height > 24 && cs.visibility !== "hidden" && cs.display !== "none" && cs.position !== "fixed";
      };
      const docTop = (el) => el.getBoundingClientRect().top + window.scrollY;
      const candidatos = [
        ...document.querySelectorAll('a[href*="wa.me"],a[href*="whatsapp"]'),
        ...document.querySelectorAll('a[href^="tel:"]'),
        ...[...document.querySelectorAll("a,button")].filter((el) => /agend|marc|whats|contato|fale/i.test(el.textContent || "")),
      ];
      let cta = null;
      for (const el of candidatos) {
        if (!visivel(el)) continue;
        const r = el.getBoundingClientRect();
        const top = docTop(el);
        if (top > 1400) continue;
        cta = { left: r.left, top, width: r.width, height: r.height, texto: (el.textContent || "").trim().slice(0, 60) };
        break;
      }
      const secoes = [...document.querySelectorAll("h2")].filter(visivel).map((el) => ({ top: docTop(el), texto: (el.textContent || "").trim().slice(0, 60) }));
      const quebradas = [...document.images].filter((im) => im.complete && im.naturalWidth === 0 && im.getBoundingClientRect().width > 0).map((im) => im.src);
      return { altura: document.documentElement.scrollHeight, temZap, cta, secoes, quebradas };
    });
    const alturaCaptura = Math.min(info.altura, 7000);
    await pm.screenshot({ path: path.join(img, "depois.png"), clip: { x: 0, y: 0, width: MOBILE_W, height: alturaCaptura }, captureBeyondViewport: true });
    await pm.close();
    if (info.quebradas.length) avisos.push(`${info.quebradas.length} imagem(ns) não carregaram na página nova (ex.: ${info.quebradas[0]}). Prefira a URL publicada em paginaNova.`);

    // DEPOIS (computador)
    const pd = await abrir(browser, urlNova, { width: DESKTOP_W, height: 900, deviceScaleFactor: 1 });
    const hd = await pd.evaluate(() => {
      for (const el of document.querySelectorAll("body *")) {
        const cs = getComputedStyle(el);
        if (cs.position === "fixed" && el.getBoundingClientRect().top > window.innerHeight * 0.4) el.style.setProperty("visibility", "hidden", "important");
      }
      return document.documentElement.scrollHeight;
    });
    const alturaDesk = Math.min(hd, 2600);
    await pd.screenshot({ path: path.join(img, "desktop.png"), clip: { x: 0, y: 0, width: DESKTOP_W, height: alturaDesk }, captureBeyondViewport: true });
    await pd.close();

    // MEDIDAS
    const maxRol = Math.max(0, Math.round(alturaCaptura * S - TELA_H));
    const secoes = info.secoes.filter((s) => s.top > 500 && s.top < alturaCaptura - 300);
    let r1, r3;
    if (secoes.length) {
      r1 = (secoes[0].top - 40) * S;
      const alvo = alturaCaptura * 0.72;
      const depoisDeR1 = secoes.filter((s) => (s.top - 40) * S > r1 + 900);
      const escolhida = depoisDeR1.sort((a, b) => Math.abs(a.top - alvo) - Math.abs(b.top - alvo))[0];
      r3 = escolhida ? (escolhida.top - 40) * S : maxRol * 0.85;
    } else {
      r1 = maxRol * 0.3;
      r3 = maxRol * 0.85;
      avisos.push("a página nova não tem títulos <h2>: a rolagem foi calculada por proporção.");
    }
    r1 = clamp(Math.round(r1), 0, maxRol);
    const r2 = clamp(Math.round(r1 + 260), r1, maxRol);
    r3 = clamp(Math.round(r3), r2, maxRol);
    const rF = clamp(Math.round(r3 + 90), r3, maxRol);
    medidas.rolagem1 = r1;
    medidas.rolagem2 = r2;
    medidas.rolagem3 = r3;
    medidas.rolagemFinal = rF;
    medidas.rolagemDesktop = Math.round(clamp(alturaDesk * SD - VISTA_H, 0, 520));
    medidas.temZap = info.temZap ? "sim" : "nao";
    if (info.cta && (info.cta.top + info.cta.height) * S < TELA_H - ZONA_BOTAO_FLUTUANTE) {
      medidas.temCta = "sim";
      medidas.ctaLeft = Math.round(info.cta.left * S);
      medidas.ctaTop = Math.round(info.cta.top * S);
      medidas.ctaWidth = Math.round(info.cta.width * S);
      medidas.ctaHeight = Math.round(info.cta.height * S);
    } else {
      medidas.temCta = "nao";
      avisos.push("não achei um botão de contato (WhatsApp, telefone ou agendar) na primeira tela da página nova: o destaque 1 aparece sem o contorno no botão.");
    }
    medidas._cta = info.cta;
    medidas._secoes = info.secoes;
  } finally {
    await browser.close();
  }

  // VARIÁVEIS: grava no projeto como valores padrão (check, previa e render usam os mesmos)
  const valores = {
    modoAntes: d.modoAntes,
    ...d.textos,
    corMarca: d.cores.marca,
    corDestaque: d.cores.destaque,
    ...Object.fromEntries(Object.entries(medidas).filter(([k]) => !k.startsWith("_"))),
  };
  const idx = path.join(projeto, "index.html");
  let html = fs.readFileSync(idx, "utf8");
  const m = html.match(/data-composition-variables='([\s\S]*?)'/);
  const decl = JSON.parse(m[1]);
  for (const v of decl) {
    if (valores[v.id] !== undefined && valores[v.id] !== null && valores[v.id] !== "") v.default = valores[v.id];
  }
  const esc = JSON.stringify(decl, null, 2).replace(/'/g, "&#39;");
  html = html.replace(m[0], `data-composition-variables='${esc}'`);
  // também troca os textos visíveis do HTML (os data-var-text), para o editor e o check lerem o texto do cliente
  html = html.replace(/(<([a-z0-9]+)[^>]*data-var-text="([a-zA-Z0-9]+)"[^>]*>)([^<]*)(<\/\2>)/g, (tudo, abre, tag, id, _txt, fecha) => {
    const t = valores[id];
    if (!t) return tudo;
    const seguro = String(t).replace(/&/g, "&amp;").replace(/</g, "&lt;");
    return `${abre}${seguro}${fecha}`;
  });
  fs.writeFileSync(idx, html);
  fs.writeFileSync(path.join(pastaVideo, "medidas.json"), JSON.stringify({ valores, medidas, avisos }, null, 2));

  log(`OK preparado: ${projeto}`);
  log(`Capturas para revisar: ${path.join(img, "antes.png")} · ${path.join(img, "depois.png")} · ${path.join(img, "desktop.png")}`);
  for (const a of avisos) log(`AVISO: ${a}`);
}

function checar(projeto) {
  const r = rodar(["check", "--json"], projeto);
  const saida = `${r.stdout || ""}`;
  let rel = null;
  try {
    rel = JSON.parse(saida.slice(saida.indexOf("{")));
  } catch {
    /* ignora */
  }
  if (!rel) sair(`o check do HyperFrames não respondeu:\n${(r.stderr || saida).slice(-2000)}`);
  const achados = [];
  const andar = (o) => {
    if (Array.isArray(o)) return o.forEach(andar);
    if (o && typeof o === "object") {
      if (o.code && o.severity) achados.push(o);
      Object.values(o).forEach(andar);
    }
  };
  andar(rel);
  const ignorar = new Set(["film_silent", "audio_none", "outside_safe_zone", "nested_structure_needs_subcomposition", "composition_file_too_large", "timeline_track_too_dense"]);
  const vistos = new Set();
  const relevantes = achados.filter((a) => {
    const k = `${a.code}|${a.selector}`;
    if (a.severity === "info" || ignorar.has(a.code) || vistos.has(k)) return false;
    vistos.add(k);
    return true;
  });
  for (const a of relevantes) log(`${a.severity.toUpperCase()} ${a.code} ${a.selector || ""}: ${String(a.message).slice(0, 200)}`);
  const erros = relevantes.filter((a) => a.severity === "error");
  if (rel.ok === false || erros.length) sair("o check encontrou erros (acima). Corrija os textos/dados e rode preparar de novo.");
}

function previa(pastaCliente) {
  garantirFerramentas();
  const projeto = path.join(pastaCliente, "video", "projeto");
  if (!fs.existsSync(projeto)) sair("rode preparar antes.");
  checar(projeto);
  const destino = path.join(pastaCliente, "video", "quadros");
  fs.rmSync(destino, { recursive: true, force: true });
  const r = rodar(["snapshot", "--at", "0.2,3.6,5.6,7.4,10.2,12.9,15,19.5", "--no-end", "-o", path.resolve(destino)], projeto);
  if (r.status !== 0) sair(`snapshot falhou:\n${(r.stderr || r.stdout || "").slice(-2000)}`);
  const folha = fs.readdirSync(destino).find((f) => f.startsWith("contact-sheet"));
  log(`OK quadros: ${folha ? path.join(destino, folha) : destino}`);
}

function renderizar(pastaCliente) {
  garantirFerramentas();
  const d = lerDados(pastaCliente);
  const projeto = path.join(pastaCliente, "video", "projeto");
  if (!fs.existsSync(projeto)) sair("rode preparar antes.");
  checar(projeto);
  const saida = path.resolve(pastaCliente, "video", `previa-${d.slug}.mp4`);
  log("Renderizando (pode levar alguns minutos)...");
  const r = rodar(["render", "-o", saida, "--quality", "delivery"], projeto, { stdio: ["ignore", "pipe", "pipe"] });
  if (r.status !== 0 || !fs.existsSync(saida)) sair(`render falhou:\n${(r.stderr || r.stdout || "").slice(-3000)}`);
  const mb = (fs.statSync(saida).size / 1024 / 1024).toFixed(1);
  log(`OK vídeo: ${saida} (${mb} MB)`);
}

async function tudo(pastaCliente) {
  await preparar(pastaCliente);
  renderizar(pastaCliente);
}

async function pendentes(pastaSites) {
  const slugs = fs.readdirSync(pastaSites).filter((s) => fs.existsSync(path.join(pastaSites, s, "video", "dados-video.json")));
  const falta = slugs.filter((s) => !fs.existsSync(path.join(pastaSites, s, "video", `previa-${s}.mp4`)));
  if (!falta.length) return log("Nenhum vídeo pendente.");
  for (const s of falta) {
    log(`\n=== ${s} ===`);
    const r = spawnSync(process.execPath, [fileURLToPath(import.meta.url), "tudo", path.join(pastaSites, s)], { stdio: "inherit" });
    if (r.status !== 0) log(`(${s} falhou; veja a mensagem acima)`);
  }
}

const [cmd, alvo] = process.argv.slice(2);
if (!cmd || !alvo) {
  console.log("Uso: node gerar-video.mjs <preparar|previa|renderizar|tudo> sites/[slug]   |   node gerar-video.mjs pendentes sites");
  process.exit(1);
}
const acoes = { preparar, previa, renderizar, tudo, pendentes };
if (!acoes[cmd]) sair(`comando desconhecido: ${cmd}`);
await acoes[cmd](alvo);
