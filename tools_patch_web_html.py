# -*- coding: utf-8 -*-
"""在 Godot Web 导出后修补 build/web/index.html 并准备 CDN 加速资源：

1) 标题统一为《千锤一注》；
2) mainPack 注入 ?v=<tag> 缓存戳，并给 fileSizes 补齐带 ?v= 的精确字节键（进度条拿得到总字节）；
3) 在 build/web/web_assets/ 下生成带本构建唯一 tag 的文件名副本：
   - pack_<tag>.pck（原始资源包副本，<20MB 可直接走 jsDelivr）
   - wasm_<tag>.wasm.gz（index.wasm 的 gzip 压缩包约 9MB，<20MB 可绕过 jsDelivr 20MB 限制）
   唯一文件名保证 jsDelivr 缓存键永不串旧版本（若某构建尚未同步到 CDN，该 tag 404 会自动秒回退源站，绝不加载错版本）；
4) 注入 fetch 拦截器（window.fetch 包装）：
   - 仅拦截主包 index.pck / index.wasm 请求；其它小文件照常直连；
   - jsDelivr 三域名竞速 + 直连 GitHub Pages 竞速（Promise.any 谁先完整且字节数校验正确用谁，其余 AbortController 取消）；
   - wasm.gz 经 DecompressionStream('gzip') 解压后返回 application/wasm 响应，支持 instantiateStreaming；
   - 下载过程实时把已下载 MB 写进 #status-notice，慢网也有明确进度反馈。

用法（在仓库根目录执行）：python tools_patch_web_html.py [tag]
"""
import gzip
import os
import re
import shutil
import sys
import time

OWNER = "Brian-Lin-C"
REPO = "gunlu"

INTERCEPTOR_JS = r"""
<script id="gunlu-fast-cdn">
(function () {
  const TAG = "__TAG__";
  const EXPECT_PCK = __PCK_SIZE__;
  const EXPECT_WASM = __WASM_SIZE__;
  const CDNS = [
    "https://fastly.jsdelivr.net/gh/__OWNER__/__REPO__@gh-pages/web_assets/",
    "https://cdn.jsdelivr.net/gh/__OWNER__/__REPO__@gh-pages/web_assets/",
    "https://gcore.jsdelivr.net/gh/__OWNER__/__REPO__@gh-pages/web_assets/"
  ];
  const origFetch = window.fetch.bind(window);
  const hasDS = typeof DecompressionStream !== "undefined";
  const CACHE_OK = (typeof caches !== "undefined") && (location.protocol === "https:" || location.hostname === "127.0.0.1" || location.hostname === "localhost");
  const CK_BASE = location.origin + "/__gunlu_bin_cache__/" + TAG + "_";
  const KEEP1 = CK_BASE + "pck", KEEP2 = CK_BASE + "wasm";

  function cacheGet(kind) {
    if (!CACHE_OK) return Promise.resolve(null);
    const p = caches.open("gunlu-bin-v1").then(c => c.match(CK_BASE + kind)).then(r => r ? r.arrayBuffer() : null);
    return Promise.race([p.catch(() => null), new Promise(res => setTimeout(() => res(null), 1200))]);
  }

  function cachePut(kind, buf) {
    if (!CACHE_OK || !buf) return;
    setTimeout(() => {
      caches.open("gunlu-bin-v1").then(c => {
        return c.keys().then(keys => {
          for (const req of keys) {
            const u = String(req.url);
            if (u.indexOf("/__gunlu_bin_cache__/") >= 0 && u !== KEEP1 && u !== KEEP2) c.delete(req);
          }
          return c.put(CK_BASE + kind, new Response(buf, { headers: { "Content-Type": "application/octet-stream" } }));
        }).catch(() => {});
      }).catch(() => {});
    }, 200);
  }

  function setStatusText(t) {
    try {
      const el = document.getElementById("status-notice");
      if (el && t) el.textContent = t;
    } catch (e) {}
  }

  const PROG_SYNC_V1 = 1;
  // PCK 与 WASM 两路合并总进度；多源并发竞速时按「各源完成字节最大值」汇总，保证进度与进度条单调不后退
  const dlProg = { pckTotal: EXPECT_PCK, wasmTotal: Math.round(EXPECT_WASM * 0.2974), slots: [], floorPct: 0, lastTxtPct: -1, settledPck: false, settledWasm: false };

  function estimateStreamTotal(resp, kind) {
    try {
      const cl = parseInt(resp.headers.get("Content-Length") || "0", 10);
      const ce = (resp.headers.get("Content-Encoding") || "").toLowerCase();
      if (kind === "pck") return EXPECT_PCK;
      // 服务端带 Content-Encoding: gzip 时浏览器 fetch 流会自动解压成原始 wasm，分母用解压后体积
      if (ce.indexOf("gzip") >= 0) return EXPECT_WASM;
      // 原始 .wasm.gz 字节流：优先 Content-Length，其次实测压缩比估算
      if (cl > 1024 && cl < EXPECT_WASM) return cl;
      return Math.round(EXPECT_WASM * 0.2974);
    } catch (e) {
      return kind === "pck" ? EXPECT_PCK : Math.round(EXPECT_WASM * 0.2974);
    }
  }

  function renderOverallProgress() {
    const bar = document.getElementById("status-progress");
    let pckGot = 0, wasmGot = 0;
    for (const s of dlProg.slots) {
      if (s.k === "pck") { if (s.got > pckGot) pckGot = s.got; }
      else { if (s.got > wasmGot) wasmGot = s.got; }
    }
    const tp = Math.max(1, dlProg.pckTotal);
    const tw = Math.max(1, dlProg.wasmTotal);
    const doneB = Math.min(pckGot, tp) + Math.min(wasmGot, tw);
    const totB = tp + tw;
    let pct = Math.max(0, Math.min(100, (doneB / Math.max(1, totB)) * 100));
    if (pct < dlProg.floorPct) pct = dlProg.floorPct;
    dlProg.floorPct = pct;
    if (bar) {
      try {
        bar.style.display = "block";
        bar.max = 100;
        if (pct >= Number(bar.value || 0)) bar.value = pct;
      } catch (e) {}
    }
    return { ip: Math.floor(dlProg.floorPct), doneMb: doneB / 1048576, totMb: totB / 1048576 };
  }

  function markStreamSettled(kind) {
    if (kind === "pck") dlProg.settledPck = true;
    else dlProg.settledWasm = true;
  }

  async function readAllWithProgress(resp, label, kind) {
    const knd = kind || (label.indexOf("包") >= 0 ? "pck" : "wasm");
    const sKey = (knd === "pck") ? "settledPck" : "settledWasm";
    const slot = { k: knd, got: 0 };
    dlProg.slots.push(slot);
    const est = estimateStreamTotal(resp, knd);
    if (est > dlProg[knd + "Total"] * 0.5) dlProg[knd + "Total"] = est;
    renderOverallProgress();
    if (!resp.body || !resp.body.getReader) {
      const ab = await resp.arrayBuffer();
      slot.got = ab.byteLength;
      renderOverallProgress();
      return ab;
    }
    const reader = resp.body.getReader();
    const chunks = [];
    let got = 0;
    while (true) {
      const r = await reader.read();
      if (r.done) break;
      const chunk = r.value;
      chunks.push(chunk);
      got += chunk.byteLength;
      slot.got = got;
      const st = renderOverallProgress();
      if (!dlProg[sKey] && st.ip > dlProg.lastTxtPct) {
        dlProg.lastTxtPct = st.ip;
        setStatusText("正在加速下载游戏资源… 已加载 " + st.doneMb.toFixed(1) + " / " + st.totMb.toFixed(1) + " MB · 总进度 " + st.ip + "%");
      }
    }
    const out = new Uint8Array(got);
    let off = 0;
    for (const c of chunks) { out.set(c, off); off += c.byteLength; }
    slot.got = Math.max(slot.got, out.byteLength);
    renderOverallProgress();
    return out.buffer;
  }

  async function fetchJsd(kind, signal) {
    const fname = kind === "pck" ? ("pack_" + TAG + ".pck") : ("wasm_" + TAG + ".wasm.gz");
    const tasks = CDNS.map(base => (async () => {
      const r = await origFetch(base + fname, { signal: signal, mode: "cors", credentials: "omit", cache: "default" });
      if (!r.ok) throw new Error("http " + r.status);
      if (kind === "pck") {
        const buf = await readAllWithProgress(r, "资源包");
        if (buf.byteLength !== EXPECT_PCK) throw new Error("pck size mismatch " + buf.byteLength);
        cachePut("pck", buf);
        markStreamSettled("pck");
        return new Response(buf, { status: 200, headers: { "Content-Type": "application/octet-stream" } });
      } else {
        const ce = (r.headers.get("Content-Encoding") || "").toLowerCase();
        let rawBuf;
        if (ce.indexOf("gzip") >= 0 || !hasDS) {
          const gzBuf = await readAllWithProgress(r, "引擎");
          if (gzBuf.byteLength === EXPECT_WASM) {
            rawBuf = gzBuf;
          } else {
            const ds = new DecompressionStream("gzip");
            const outStream = new Blob([gzBuf]).stream().pipeThrough(ds);
            rawBuf = await new Response(outStream).arrayBuffer();
          }
        } else {
          // 原始 gzip 字节：先下完（带进度显示）再用原生流解压
          const gzBuf = await readAllWithProgress(r, "引擎");
          if (gzBuf.byteLength === EXPECT_WASM) {
            rawBuf = gzBuf;
          } else {
            const ds = new DecompressionStream("gzip");
            const outStream = new Blob([gzBuf]).stream().pipeThrough(ds);
            rawBuf = await new Response(outStream).arrayBuffer();
          }
        }
        if (rawBuf.byteLength !== EXPECT_WASM) throw new Error("wasm size mismatch " + rawBuf.byteLength);
        dlProg.pckTotal = EXPECT_PCK; dlProg.wasmTotal = Math.round(EXPECT_WASM * 0.2974);
        setStatusText("资源下载完成，正在启动引擎…");
        try { const bb = document.getElementById("status-progress"); if (bb) { bb.style.display = "block"; bb.max = 100; bb.value = 100; } } catch (e) {}
        cachePut("wasm", rawBuf);
        markStreamSettled("wasm");
        return new Response(rawBuf, { status: 200, headers: { "Content-Type": "application/wasm" } });
      }
    })());
    return await Promise.any(tasks);
  }

  async function fetchOrigin(url, init, signal) {
    const opts = Object.assign({}, init || {}, { signal: signal });
    const r = await origFetch(url, opts);
    if (!r.ok) throw new Error("origin http " + r.status);
    const clean = url.split("?")[0];
    const isWasm = clean.endsWith("/index.wasm") || clean === "index.wasm";
    const buf = await readAllWithProgress(r, isWasm ? "引擎直连" : "资源直连");
    // wasm 直连时若服务端未带 gzip 头导致拿到压缩字节则解压，正常 32MB 直接使用
    if (isWasm && buf.byteLength !== EXPECT_WASM && buf.byteLength < EXPECT_WASM * 0.6 && hasDS) {
      const ds = new DecompressionStream("gzip");
      const outS = new Blob([buf]).stream().pipeThrough(ds);
      const dec = await new Response(outS).arrayBuffer();
      markStreamSettled("wasm");
      return new Response(dec, { status: 200, headers: { "Content-Type": "application/wasm" } });
    }
    if (isWasm) { if (buf.byteLength === EXPECT_WASM) cachePut("wasm", buf); markStreamSettled("wasm"); return new Response(buf, { status: 200, headers: { "Content-Type": "application/wasm" } }); }
    cachePut("pck", buf);
    markStreamSettled("pck");
    return new Response(buf, { status: 200, headers: { "Content-Type": "application/octet-stream" } });
  }

  window.fetch = function (input, init) {
    let u = "";
    try { u = (typeof input === "string") ? input : (input && input.url) ? input.url : String(input); } catch (e) { u = ""; }
    const clean = u.split("?")[0];
    const isWasm = clean.endsWith("/index.wasm") || clean === "index.wasm";
    const isPck = clean.endsWith("/index.pck") || clean === "index.pck";
    if ((!isWasm && !isPck) || !hasDS || location.protocol === "file:") {
      return origFetch(input, init);
    }
    const kind = isWasm ? "wasm" : "pck";
    return (async () => {
      const ctrls = [];
      const mk = (fn) => new Promise((resolve, reject) => {
        const ac = new AbortController();
        ctrls.push(ac);
        const tm = setTimeout(() => { try { ac.abort(); } catch (e) {} reject(new Error("timeout")); }, 60000);
        fn(ac.signal).then(v => { clearTimeout(tm); resolve(v); }, e => { clearTimeout(tm); reject(e); });
      });
      try {
        const cacheTask = mk(async (sig) => {
          const cb = await cacheGet(kind);
          if (!cb || sig.aborted) throw new Error("cache-miss");
          if (kind === "pck" && cb.byteLength === EXPECT_PCK) {
            window.__gunluCacheHits = (window.__gunluCacheHits || 0) + 1;
            try { const bb = document.getElementById("status-progress"); if (bb) { bb.style.display = "block"; bb.max = 100; bb.value = 100; } } catch (e) {}
            setStatusText("命中本地缓存，正在秒开…");
            return new Response(cb, { status: 200, headers: { "Content-Type": "application/octet-stream" } });
          }
          if (kind === "wasm" && cb.byteLength === EXPECT_WASM) {
            window.__gunluCacheHits = (window.__gunluCacheHits || 0) + 1;
            try { const bb = document.getElementById("status-progress"); if (bb) { bb.style.display = "block"; bb.max = 100; bb.value = 100; } } catch (e) {}
            setStatusText("命中本地缓存，正在秒开…");
            return new Response(cb, { status: 200, headers: { "Content-Type": "application/wasm" } });
          }
          throw new Error("cache-invalid");
        });
        const winner = await Promise.any([
          cacheTask,
          mk(sig => fetchJsd(kind, sig)),
          mk(sig => fetchOrigin(u, init, sig))
        ]);
        for (const c of ctrls) { try { c.abort(); } catch (e) {} }
        return winner;
      } catch (err) {
        return origFetch(input, init);
      }
    })();
  };
})();
</script>
"""


MOBILE_HEAD = r"""<!-- gunlu-mobile-head-begin -->
<meta name="theme-color" content="#16583f">
<link rel="preconnect" href="https://fastly.jsdelivr.net" crossorigin>
<link rel="preconnect" href="https://cdn.jsdelivr.net" crossorigin>
<link rel="dns-prefetch" href="https://gcore.jsdelivr.net">
<meta name="mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
<style id="gunlu-mobile-css">
  html, body { overscroll-behavior: none !important; -webkit-user-select: none !important; user-select: none !important; -webkit-touch-callout: none !important; -webkit-tap-highlight-color: transparent !important; }
  #canvas { touch-action: none !important; }
  #gunlu-rotate-tip { display: none; position: fixed; inset: 0; z-index: 99999; background: rgba(10, 42, 30, 0.95); align-items: center; justify-content: center; font-family: "PingFang SC", "Microsoft YaHei", sans-serif; }
  @media (orientation: portrait) and (max-width: 900px) and (pointer: coarse) { #gunlu-rotate-tip.rt-on { display: flex !important; } }
  .rt-card { background: #fdf6e7; border: 3px solid #d4a636; border-radius: 22px; padding: 24px 20px 20px; width: 82vw; max-width: 350px; text-align: center; box-shadow: 0 12px 32px rgba(0,0,0,.35); color: #2b1f10; box-sizing: border-box; }
  .rt-phone-wrap { height: 88px; display: flex; align-items: center; justify-content: center; margin-bottom: 12px; }
  .rt-phone { width: 40px; height: 70px; border: 3px solid #c89224; border-radius: 9px; background: #fffaf0; position: relative; animation: rtTurn 2.4s ease-in-out infinite; }
  .rt-phone::after { content: ""; position: absolute; bottom: 3px; left: 50%; width: 10px; height: 3px; margin-left: -5px; border-radius: 2px; background: #c89224; }
  @keyframes rtTurn { 0%, 20% { transform: rotate(0deg); } 55%, 85% { transform: rotate(-90deg); } 100% { transform: rotate(0deg); } }
  .rt-title { font-size: 22px; font-weight: 800; color: #6b3e05; margin-bottom: 8px; }
  .rt-sub { font-size: 14px; line-height: 1.6; color: #5b4b37; margin-bottom: 16px; }
  #rt-dismiss { display: inline-block; padding: 10px 22px; border-radius: 999px; background: #2fb65d; color: #fff; font-size: 15px; font-weight: 700; cursor: pointer; border: 2px solid #1d8a43; }
  .rt-hint { margin-top: 12px; font-size: 12px; color: #8a7654; }
</style>
<!-- gunlu-mobile-head-end -->"""

MOBILE_BODY = r"""<!-- gunlu-mobile-body-begin -->
<div id="gunlu-rotate-tip" class="rt-on">
  <div class="rt-card">
    <div class="rt-phone-wrap"><div class="rt-phone"></div></div>
    <div class="rt-title">请旋转手机 · 横屏游玩</div>
    <div class="rt-sub">《千锤一注》为横屏打磨，横过来画面更大、按钮更好点！<br>将手机横过来即可自动进入游戏。</div>
    <div id="rt-dismiss">先竖屏看看</div>
    <div class="rt-hint">小贴士：横屏后点右上角「菜单」可切全屏</div>
  </div>
</div>
<script id="gunlu-mobile-guards">
(function () {
  document.addEventListener("contextmenu", function (e) { if (e.target && e.target.id === "canvas") e.preventDefault(); }, false);
  document.addEventListener("gesturestart", function (e) { e.preventDefault(); }, { passive: false });
  document.addEventListener("gesturechange", function (e) { e.preventDefault(); }, { passive: false });
  document.addEventListener("dblclick", function (e) { if (e.target && e.target.id === "canvas") e.preventDefault(); }, false);
  const tip = document.getElementById("gunlu-rotate-tip");
  const btn = document.getElementById("rt-dismiss");
  if (btn && tip) {
    btn.addEventListener("click", function (ev) { ev.stopPropagation(); ev.preventDefault(); tip.classList.remove("rt-on"); });
    btn.addEventListener("touchstart", function (ev) { ev.stopPropagation(); }, { passive: true });
    window.addEventListener("resize", function () { const coarse = !!(window.matchMedia && window.matchMedia("(pointer: coarse)").matches); if (!coarse) tip.classList.remove("rt-on"); else if (window.innerWidth > window.innerHeight) tip.classList.add("rt-on"); });
  }
})();
</script>
<!-- gunlu-mobile-body-end -->"""


def main():
    tag = sys.argv[1] if len(sys.argv) > 1 else str(int(time.time()))
    bdir = os.path.join("build", "web")
    html_p = os.path.join(bdir, "index.html")
    pck_p = os.path.join(bdir, "index.pck")
    wasm_p = os.path.join(bdir, "index.wasm")
    assert os.path.exists(html_p) and os.path.exists(pck_p) and os.path.exists(wasm_p), "web build files missing"

    pck_sz = os.path.getsize(pck_p)
    wasm_sz = os.path.getsize(wasm_p)

    # 生成带本构建唯一 tag 的 CDN 加速文件（放入 build/web/web_assets 子目录，随 gh-pages 一起发布）
    assets_dir = os.path.join(bdir, "web_assets")
    os.makedirs(assets_dir, exist_ok=True)
    dst_pck = os.path.join(assets_dir, f"pack_{tag}.pck")
    dst_wasm_gz = os.path.join(assets_dir, f"wasm_{tag}.wasm.gz")
    shutil.copyfile(pck_p, dst_pck)
    raw_wasm = open(wasm_p, "rb").read()
    gz_bytes = gzip.compress(raw_wasm, compresslevel=9, mtime=0)
    assert len(gzip.decompress(gz_bytes)) == wasm_sz
    open(dst_wasm_gz, "wb").write(gz_bytes)
    print(f"CDN assets written: {dst_pck} ({pck_sz}), {dst_wasm_gz} ({len(gz_bytes)})")

    s = open(html_p, encoding="utf-8").read()
    s = re.sub(r"<title>.*?</title>", "<title>千锤一注</title>", s, flags=re.S)
    s = re.sub(r"<script id=\"gunlu-fast-cdn\">.*?</script>\s*", "", s, flags=re.S)

    # 幂等清理旧的 mainPack / fileSizes 注入行
    s = re.sub(r"\s*'mainPack':\s*'[^']+',", "", s)
    s = re.sub(r"\s*'fileSizes':\s*\{[^}]*\},", "", s)

    pck_url = f"index.pck?v={tag}"
    inject = (
        "engine.startGame({\n"
        f"\t\t\t'mainPack': '{pck_url}',\n"
        f"\t\t\t'fileSizes': {{'{pck_url}': {pck_sz}, 'index.pck': {pck_sz}, 'index.wasm': {wasm_sz}}},"
    )
    assert "engine.startGame({" in s
    s = s.replace("engine.startGame({", inject, 1)

    s = re.sub(
        r"if \(current > 0 && total > 0\) \{\s*statusProgress\.value = current;\s*statusProgress\.max = total;\s*\} else \{\s*statusProgress\.removeAttribute\('value'\);\s*statusProgress\.removeAttribute\('max'\);\s*\}",
        "if (current > 0 && total > 0) {\n"
        "\t\t\t\t\tstatusProgress.value = current;\n"
        "\t\t\t\t\tstatusProgress.max = total;\n"
        "\t\t\t\t\tstatusNotice.textContent = '正在加载游戏资源 ' + Math.round(current / total * 100) + '%（' + (current / 1048576).toFixed(1) + ' / ' + (total / 1048576).toFixed(1) + ' MB）';\n"
        "\t\t\t\t} else {\n"
        "\t\t\t\t\tstatusProgress.removeAttribute('value');\n"
        "\t\t\t\t\tstatusProgress.removeAttribute('max');\n"
        "\t\t\t\t\tif (current > 0) { statusNotice.textContent = '正在加载游戏资源，已下载 ' + (current / 1048576).toFixed(1) + ' MB…'; }\n"
        "\t\t\t\t}",
        s,
        count=1,
    )
    s = s.replace(".then(() => {\n\t\t\t\tsetStatusMode('hidden');", ".then(() => {\n\t\t\t\tstatusNotice.textContent = '';\n\t\t\t\tsetStatusMode('hidden');", 1)

    js_block = (
        INTERCEPTOR_JS.replace("__TAG__", tag)
        .replace("__PCK_SIZE__", str(pck_sz))
        .replace("__WASM_SIZE__", str(wasm_sz))
        .replace("__OWNER__", OWNER)
        .replace("__REPO__", REPO)
    )
    anchor = '<script src="index.js"></script>'
    assert anchor in s
    s = s.replace(anchor, anchor + "\n\t\t" + js_block, 1)

    # 移动端 meta / CSS / 竖屏转屏提示层（幂等注入）
    s = re.sub(r"<!-- gunlu-mobile-head-begin -->.*?<!-- gunlu-mobile-head-end -->\s*", "", s, flags=re.S)
    s = re.sub(r"<!-- gunlu-mobile-body-begin -->.*?<!-- gunlu-mobile-body-end -->\s*", "", s, flags=re.S)
    s = re.sub(r'<meta name="viewport"[^>]*>', '<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, minimum-scale=1.0, user-scalable=no, viewport-fit=cover">', s, count=1)
    vm = re.search(r'<meta name="viewport"[^>]*>', s)
    assert vm is not None and "</canvas>" in s
    s = s[:vm.end()] + "\n\t\t" + MOBILE_HEAD + s[vm.end():]
    s = s.replace("</canvas>", "</canvas>\n\t\t" + MOBILE_BODY, 1)

    open(html_p, "w", encoding="utf-8").write(s)
    open(os.path.join(bdir, ".nojekyll"), "w").write("")
    print(f"WEB_HTML_PATCHED tag={tag} pck={pck_sz} wasm={wasm_sz} cdn_assets_ready=True")


if __name__ == "__main__":
    main()
