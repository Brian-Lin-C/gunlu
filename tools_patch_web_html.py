# -*- coding: utf-8 -*-
"""在 Godot Web 导出后修补 build/web/index.html 并准备 CDN 加速资源：

1) 标题统一为《滚炉 · 金铺大亨》；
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

  function setStatusText(t) {
    try {
      const el = document.getElementById("status-notice");
      if (el && t) el.textContent = t;
    } catch (e) {}
  }

  async function readAllWithProgress(resp, label) {
    if (!resp.body || !resp.body.getReader) return await resp.arrayBuffer();
    const reader = resp.body.getReader();
    const chunks = [];
    let got = 0;
    while (true) {
      const r = await reader.read();
      if (r.done) break;
      const chunk = r.value;
      chunks.push(chunk);
      got += chunk.byteLength;
      setStatusText("正在加速下载游戏资源（" + label + "）… 已加载 " + (got / 1048576).toFixed(1) + " MB");
    }
    const out = new Uint8Array(got);
    let off = 0;
    for (const c of chunks) { out.set(c, off); off += c.byteLength; }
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
        setStatusText("资源下载完成，正在启动引擎…");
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
      return new Response(dec, { status: 200, headers: { "Content-Type": "application/wasm" } });
    }
    if (isWasm) return new Response(buf, { status: 200, headers: { "Content-Type": "application/wasm" } });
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
        const winner = await Promise.any([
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
    s = re.sub(r"<title>.*?</title>", "<title>滚炉 · 金铺大亨</title>", s, flags=re.S)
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

    open(html_p, "w", encoding="utf-8").write(s)
    open(os.path.join(bdir, ".nojekyll"), "w").write("")
    print(f"WEB_HTML_PATCHED tag={tag} pck={pck_sz} wasm={wasm_sz} cdn_assets_ready=True")


if __name__ == "__main__":
    main()
