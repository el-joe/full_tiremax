"""Scope the prototype CSS under .tm (so legacy Chakra pages are untouched) and wrap it in @layer tm."""
import re, sys
html, js, out = sys.argv[1:4]
css = '\n'.join(re.findall(r'<style[^>]*>(.*?)</style>', open(html).read(), re.S))
j = open(js).read()
css += '\n' + '\n'.join(re.findall(r'\.textContent=`(.*?)`', j, re.S)) + '\n' + '\n'.join(re.findall(r'<style>(.*?)</style>', j, re.S))
css = re.sub(r'/\*.*?\*/', '', css, flags=re.S)
css = re.sub(r'@font-face\{[^}]*\}', '', css)
css = css.replace('url(DATA)', 'var(--tm-hero)')
# class names that collide with Tailwind utilities
css = re.sub(r'\.sticky(?![\w-])', '.pinbar', css)
css = re.sub(r'\.outline(?![\w-])', '.ghost', css)
SC = ':is(.tm,.tm *)'
# links styled as the prototype's <button> navigation: <Link className="b">
BTN = re.compile(r'(?<![\w.#\-\[:"=])button(?![\w-])')

def split_top(s, ch):
    parts, depth, cur = [], 0, ''
    for c in s:
        if c in '([': depth += 1
        elif c in ')]': depth -= 1
        if c == ch and depth == 0: parts.append(cur); cur = ''
        else: cur += c
    parts.append(cur); return parts

def scope(sel):
    sel = sel.strip()
    if not sel or sel.startswith((':root', 'html')): return sel
    m = re.match(r'body((?:\[[^\]]*\]|:[\w-]+\((?:[^()]|\([^()]*\))*\))*)\s*(.*)$', sel, re.S)
    pre = ''
    if m:
        pre, sel = 'body' + m.group(1) + ' ', m.group(2).strip()
        if not sel: return '.tm-body' if not m.group(1) else pre.strip()
    m = re.match(r'(\*|[a-zA-Z][\w-]*|[.#][\w-]+|\[[^\]]*\])', sel)
    if not m: return pre + '.tm ' + sel
    return pre + m.group(1) + SC + sel[m.end():]

def walk(s):
    out, i = '', 0
    while i < len(s):
        j = s.find('{', i)
        if j < 0: break
        head = s[i:j].strip(); depth = 1; k = j + 1
        while depth: depth += {'{': 1, '}': -1}.get(s[k], 0); k += 1
        body = s[j + 1:k - 1]
        if head.startswith('@media') or head.startswith('@supports'): out += head + '{' + walk(body) + '}\n'
        elif head.startswith('@'): out += head + '{' + body + '}\n'
        else: out += BTN.sub(':is(button,a:where(.b))', ','.join(scope(x) for x in split_top(head, ','))) + '{' + body + '}\n'
        i = k
    return out

open(out, 'w').write('/* Generated from the approved client prototype by tool/scope_css.py — edit tm-extra.css instead. */\n@layer tm{\n' + walk(css) + '}\n')
