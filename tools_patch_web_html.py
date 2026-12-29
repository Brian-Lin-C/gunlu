# -*- coding: utf-8 -*-
"""在 Godot Web 导出后修补 build/web/index.html：
1) 标题统一为《滚炉 · 金铺大亨》；
2) 给 mainPack 注入唯一 ?v=<tag> 缓存戳，同时在 fileSizes 中补齐带 ?v= 的精确字节数键，保证进度条能拿到总字节数；
3) onProgress 同步在 #status-notice 显示中文下载百分比与 MB 数（慢网下用户能清楚看到正在正常加载，而非卡死）。

用法（在仓库根目录执行）：python tools_patch_web_html.py [tag]
默认 tag 为当前时间戳；CI 传 $GITHUB_SHA。
"""
import os
import re
import sys
import time


def main():
    tag = sys.argv[1] if len(sys.argv) > 1 else str(int(time.time()))
    bdir = os.path.join("build", "web")
    html_p = os.path.join(bdir, "index.html")
    pck_p = os.path.join(bdir, "index.pck")
    wasm_p = os.path.join(bdir, "index.wasm")
    assert os.path.exists(html_p) and os.path.exists(pck_p) and os.path.exists(wasm_p), "web build files missing"

    pck_sz = os.path.getsize(pck_p)
    wasm_sz = os.path.getsize(wasm_p)

    s = open(html_p, encoding="utf-8").read()
    s = re.sub(r"<title>.*?</title>", "<title>滚炉 · 金铺大亨</title>", s, flags=re.S)

    # 幂等清理旧的 mainPack / fileSizes 注入行（重复运行不会叠加）
    s = re.sub(r"\s*'mainPack':\s*'[^']+',", "", s)
    s = re.sub(r"\s*'fileSizes':\s*\{[^}]*\},", "", s)

    pck_url = f"index.pck?v={tag}"
    inject = (
        "engine.startGame({\n"
        f"\t\t\t'mainPack': '{pck_url}',\n"
        f"\t\t\t'fileSizes': {{'index.pck?v={tag}': {pck_sz}, 'index.pck': {pck_sz}, 'index.wasm': {wasm_sz}}},"
    )
    assert "engine.startGame({" in s
    s = s.replace("engine.startGame({", inject, 1)

    # 增强 onProgress：同时显示中文百分比和 MB 进度文本（找不到默认块也不影响主功能）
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
    # 下载完成后进入引擎前清空提示文字，避免残字（引擎启动后整个 #status 会被隐藏）
    s = s.replace(".then(() => {\n\t\t\t\tsetStatusMode('hidden');", ".then(() => {\n\t\t\t\tstatusNotice.textContent = '';\n\t\t\t\tsetStatusMode('hidden');", 1)

    open(html_p, "w", encoding="utf-8").write(s)
    open(os.path.join(bdir, ".nojekyll"), "w").write("")
    print(f"WEB_HTML_PATCHED tag={tag} pck={pck_sz} wasm={wasm_sz} hasFileSizeKey={pck_url in s}")


if __name__ == "__main__":
    main()
