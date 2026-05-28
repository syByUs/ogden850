#!/usr/bin/env python3
"""
爬取 https://ogden.munch.love/ 的 Ogden's Basic English 850 词数据
依赖：pip install requests beautifulsoup4 lxml

运行方式：python scrape_ogden.py
输出：words_ogden.json
"""

import json
import time
import re
import sys
from urllib.parse import urljoin

try:
    import requests
    from bs4 import BeautifulSoup
except ImportError:
    print("请先安装依赖：pip install requests beautifulsoup4 lxml")
    sys.exit(1)

BASE_URL = "https://ogden.munch.love"
HEADERS = {
    "User-Agent": (
        "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) "
        "AppleWebKit/537.36 (KHTML, like Gecko) "
        "Chrome/120.0.0.0 Safari/537.36"
    ),
    "Accept-Language": "en-US,en;q=0.9,zh-CN;q=0.8,zh;q=0.7",
}

# Ogden 分类映射（根据网站可能的分类名称，按需调整）
CATEGORY_MAP = {
    "operations": "op",
    "operation": "op",
    "op": "op",
    "general things": "gt",
    "general": "gt",
    "gt": "gt",
    "picturable things": "pt",
    "picturable": "pt",
    "pt": "pt",
    "qualities general": "qg",
    "qualities - general": "qg",
    "qg": "qg",
    "qualities opposites": "qo",
    "qualities - opposites": "qo",
    "qo": "qo",
}

def normalize_category(raw):
    """将网站分类名称标准化为 op/gt/pt/qg/qo"""
    if not raw:
        return "gt"
    key = raw.lower().strip()
    return CATEGORY_MAP.get(key, key[:2].lower())

def fetch_page(url, retries=3, delay=1.0):
    """获取页面内容，带重试"""
    for attempt in range(retries):
        try:
            resp = requests.get(url, headers=HEADERS, timeout=15)
            resp.raise_for_status()
            resp.encoding = 'utf-8'
            return resp.text
        except requests.RequestException as e:
            print(f"  请求失败（第 {attempt+1} 次）：{e}")
            if attempt < retries - 1:
                time.sleep(delay * (attempt + 1))
    return None

def parse_index_page(html):
    """
    解析首页，提取所有单词的链接列表
    返回：[{"word": "come", "url": "https://...", "category": "op"}, ...]
    """
    soup = BeautifulSoup(html, 'lxml')
    words = []
    
    # 尝试多种可能的页面结构
    # 方案1：查找所有 <a> 标签，过滤出单词链接
    links = soup.find_all('a', href=True)
    
    for link in links:
        href = link.get('href', '')
        text = link.get_text(strip=True)
        
        # 过滤：只保留看起来像单词详情页的链接
        # 常见模式：/word/come 或 /come 或 ?word=come
        if not text or not re.match(r'^[a-zA-Z]+$', text):
            continue
        if len(text) > 30:  # 单词不会太长
            continue
        
        full_url = urljoin(BASE_URL, href)
        if BASE_URL not in full_url:
            continue
        
        # 尝试从链接或父元素中获取分类
        category = ""
        parent = link.parent
        while parent and parent.name not in ('body', 'html', None):
            cls = ' '.join(parent.get('class', []))
            data_cat = parent.get('data-category', '')
            if data_cat:
                category = data_cat
                break
            # 检查是否有分类相关的 class
            for cat_key in CATEGORY_MAP:
                if cat_key in cls.lower():
                    category = cat_key
                    break
            if category:
                break
            parent = parent.parent
        
        words.append({
            "word": text.lower(),
            "url": full_url,
            "category": normalize_category(category)
        })
    
    # 去重（保留第一次出现）
    seen = set()
    unique_words = []
    for w in words:
        if w['word'] not in seen:
            seen.add(w['word'])
            unique_words.append(w)
    
    return unique_words

def parse_word_detail(html, word, category):
    """
    解析单词详情页，提取所有字段
    返回：dict 或 None
    """
    soup = BeautifulSoup(html, 'lxml')
    
    result = {
        "w": word,
        "c": category,
        "zh": "",
        "en": "",
        "ex": "",
        "exz": "",
        "s": []
    }
    
    # 提取页面所有文本，用于调试
    page_text = soup.get_text(separator='\n', strip=True)
    
    # ── 策略1：查找常见的语义标签 ──
    
    # 英文释义（通常在 <p class="definition"> 或类似位置）
    for selector in [
        '[class*="definition"]', '[class*="meaning"]', '[class*="desc"]',
        '[class*="english"]', 'p.en', '.en-def', '#definition'
    ]:
        el = soup.select_one(selector)
        if el:
            result['en'] = el.get_text(strip=True)
            break
    
    # 中文释义
    for selector in [
        '[class*="chinese"]', '[class*="zh"]', '[class*="translation"]',
        '[lang="zh"]', '[lang="zh-CN"]', 'p.zh', '.zh-def'
    ]:
        el = soup.select_one(selector)
        if el:
            result['zh'] = el.get_text(strip=True)
            break
    
    # 例句
    for selector in [
        '[class*="example"]', '[class*="sentence"]', '[class*="sample"]',
        'p.example', '.ex', '#example'
    ]:
        el = soup.select_one(selector)
        if el:
            result['ex'] = el.get_text(strip=True)
            break
    
    # 例句翻译
    for selector in [
        '[class*="example-zh"]', '[class*="example-translation"]',
        '[class*="sentence-zh"]', '.exz', '.ex-zh'
    ]:
        el = soup.select_one(selector)
        if el:
            result['exz'] = el.get_text(strip=True)
            break
    
    # 同义词
    for selector in [
        '[class*="synonym"]', '[class*="similar"]', '[class*="related"]',
        '.synonyms', '#synonyms', 'ul.synonyms'
    ]:
        el = soup.select_one(selector)
        if el:
            items = el.find_all(['li', 'a', 'span'])
            result['s'] = [i.get_text(strip=True) for i in items if i.get_text(strip=True)]
            break
    
    # 分类（如果页面上有）
    for selector in [
        '[class*="category"]', '[class*="type"]', '[class*="class"]',
        '.category', '#category'
    ]:
        el = soup.select_one(selector)
        if el:
            raw_cat = el.get_text(strip=True)
            cat = normalize_category(raw_cat)
            if cat in ('op', 'gt', 'pt', 'qg', 'qo'):
                result['c'] = cat
            break
    
    # ── 策略2：如果上面没找到，打印页面结构供调试 ──
    if not result['en'] and not result['zh']:
        # 返回原始 HTML 结构摘要，帮助调试
        result['_debug_html'] = html[:2000]
    
    return result

def scrape_all():
    """主爬取流程"""
    print(f"正在访问首页：{BASE_URL}")
    index_html = fetch_page(BASE_URL)
    
    if not index_html:
        print("无法访问首页，请检查网络连接")
        sys.exit(1)
    
    # 先保存首页 HTML 供调试
    with open('_index_page.html', 'w', encoding='utf-8') as f:
        f.write(index_html)
    print("已保存首页 HTML 到 _index_page.html（供调试用）")
    
    print("\n解析首页，提取单词链接...")
    word_links = parse_index_page(index_html)
    print(f"找到 {len(word_links)} 个单词链接")
    
    if len(word_links) == 0:
        print("\n⚠️  未找到任何单词链接！")
        print("请打开 _index_page.html 查看页面结构，然后告诉我：")
        print("  1. 单词链接的 HTML 结构（例如 <a href='/word/come'>come</a>）")
        print("  2. 分类是如何标注的")
        print("  3. 详情页的 URL 格式")
        return []
    
    # 只爬取前 3 个词用于测试
    test_mode = "--test" in sys.argv
    if test_mode:
        word_links = word_links[:3]
        print(f"\n[测试模式] 只爬取前 3 个词")
    
    print(f"\n开始爬取 {len(word_links)} 个单词详情页...")
    results = []
    
    for i, item in enumerate(word_links, 1):
        word = item['word']
        url = item['url']
        category = item['category']
        
        print(f"  [{i}/{len(word_links)}] {word} ({category}) - {url}")
        
        html = fetch_page(url)
        if not html:
            print(f"    ⚠️  跳过（无法获取页面）")
            results.append({
                "w": word, "c": category,
                "zh": "", "en": "", "ex": "", "exz": "", "s": []
            })
            continue
        
        # 保存第一个词的详情页供调试
        if i == 1:
            with open('_first_word_page.html', 'w', encoding='utf-8') as f:
                f.write(html)
            print(f"    已保存详情页 HTML 到 _first_word_page.html（供调试用）")
        
        entry = parse_word_detail(html, word, category)
        results.append(entry)
        
        # 礼貌性延迟，避免对服务器造成压力
        time.sleep(0.5)
    
    return results

def main():
    results = scrape_all()
    
    if not results:
        return
    
    # 过滤掉调试字段
    clean_results = []
    for r in results:
        clean = {k: v for k, v in r.items() if not k.startswith('_')}
        clean_results.append(clean)
    
    # 统计
    from collections import Counter
    cat_counts = Counter(w['c'] for w in clean_results)
    filled = sum(1 for w in clean_results if w.get('en') or w.get('zh'))
    
    print(f"\n爬取完成！")
    print(f"  总词数：{len(clean_results)}")
    print(f"  有内容的词条：{filled}")
    for cat in ['op', 'gt', 'pt', 'qg', 'qo']:
        print(f"  {cat}: {cat_counts.get(cat, 0)} 词")
    
    output_path = 'words_ogden.json'
    with open(output_path, 'w', encoding='utf-8') as f:
        json.dump(clean_results, f, ensure_ascii=False, indent=2)
    
    print(f"\n已生成：{output_path}")
    
    # 如果有调试信息，提示用户
    debug_entries = [r for r in results if '_debug_html' in r]
    if debug_entries:
        print(f"\n⚠️  {len(debug_entries)} 个词条未能解析到内容")
        print("请查看 _first_word_page.html 了解详情页结构，")
        print("然后告诉我页面的 HTML 结构，我来调整解析逻辑")

if __name__ == '__main__':
    main()
