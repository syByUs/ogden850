#!/usr/bin/env python3
"""
为 ogden_words.json 中的每个单词补充 IPA 音标
数据来源：https://api.dictionaryapi.dev/api/v2/entries/en/{word}

运行方式：python fetch_phonetics.py
输出：ogden_words_with_ipa.json
"""

import json
import time
import sys
import urllib.request
import urllib.error

INPUT_FILE = "ogden_words.json"
OUTPUT_FILE = "ogden_words_with_ipa.json"
API_BASE = "https://api.dictionaryapi.dev/api/v2/entries/en"

def fetch_ipa(word: str) -> str:
    """从 Free Dictionary API 获取单词的 IPA 音标，失败返回空字符串"""
    url = f"{API_BASE}/{word}"
    try:
        req = urllib.request.Request(
            url,
            headers={"User-Agent": "ogden-app-builder/1.0"}
        )
        with urllib.request.urlopen(req, timeout=8) as resp:
            data = json.loads(resp.read().decode("utf-8"))
            # 遍历所有发音，优先取有 text 的第一个
            for entry in data:
                phonetics = entry.get("phonetics", [])
                for p in phonetics:
                    text = p.get("text", "").strip()
                    if text:
                        return text
                # 也检查顶层 phonetic 字段
                top = entry.get("phonetic", "").strip()
                if top:
                    return top
    except urllib.error.HTTPError as e:
        if e.code == 404:
            pass  # 单词不在词典中，正常情况
        else:
            print(f"  HTTP {e.code} for '{word}'")
    except Exception as e:
        print(f"  Error for '{word}': {e}")
    return ""

def main():
    # 加载已有数据
    with open(INPUT_FILE, encoding="utf-8") as f:
        words = json.load(f)
    print(f"加载 {len(words)} 个词条")

    # 检查是否已有部分结果（支持断点续传）
    try:
        with open(OUTPUT_FILE, encoding="utf-8") as f:
            done = json.load(f)
        done_map = {w["w"]: w for w in done}
        print(f"已有 {len(done_map)} 个词条有结果，继续补充...")
    except FileNotFoundError:
        done_map = {}

    results = []
    total = len(words)

    for i, entry in enumerate(words, 1):
        word = entry["w"]

        # 断点续传：已处理过的直接用缓存
        if word in done_map:
            results.append(done_map[word])
            continue

        ipa = fetch_ipa(word)
        new_entry = dict(entry)
        new_entry["ipa"] = ipa

        results.append(new_entry)

        status = f"✓ {ipa}" if ipa else "✗ 无音标"
        print(f"  [{i}/{total}] {word:20s} {status}")

        # 每处理 10 个词保存一次（防止中断丢失进度）
        if i % 10 == 0:
            with open(OUTPUT_FILE, "w", encoding="utf-8") as f:
                json.dump(results, f, ensure_ascii=False, indent=2)

        # 礼貌延迟，避免触发限流
        time.sleep(0.3)

    # 最终保存
    with open(OUTPUT_FILE, "w", encoding="utf-8") as f:
        json.dump(results, f, ensure_ascii=False, indent=2)

    # 统计
    with_ipa = sum(1 for w in results if w.get("ipa"))
    without_ipa = [w["w"] for w in results if not w.get("ipa")]
    print(f"\n完成！")
    print(f"  有音标：{with_ipa} / {total}")
    print(f"  无音标：{len(without_ipa)} 个")
    if without_ipa:
        print(f"  无音标词列表：{without_ipa}")
    print(f"\n已生成：{OUTPUT_FILE}")

if __name__ == "__main__":
    main()
