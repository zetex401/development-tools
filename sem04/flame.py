"""Read perf script from stdin and render a compact SVG flame graph."""
from collections import Counter
from html import escape
from pathlib import Path
import sys

paths = Counter()
for block in sys.stdin.read().strip().split("\n\n"):
    frames = []
    for line in block.splitlines()[1:]:
        parts = line.split()
        if len(parts) < 3:
            continue
        symbol = parts[1].split("+")[0]
        if symbol == "[unknown]":
            symbol = Path(parts[-1].strip("()")).name
        frames.append(symbol)
    if frames:
        paths[tuple(reversed(frames))] += 1

total = sum(paths.values())
height = 100 + 35 * max(map(len, paths))
print(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 {height}" font-family="DejaVu Sans, sans-serif">')
print('<rect width="100%" height="100%" fill="#faf8f2"/>')
print('<text x="20" y="31" font-size="21" font-weight="bold">slow.c · профиль CPU</text>')
print(f'<text x="20" y="56" font-size="14">perf · {total} снимков стека · ширина блока показывает долю выборок</text>')
palette = ["#ffdba4", "#ffc57c", "#ffa763", "#ff895d", "#f36b46", "#f4ae6e"]
for depth in range(max(map(len, paths))):
    blocks = Counter()
    for path, n in sorted(paths.items()):
        blocks[path[:depth+1]] += n
    x = 20
    for path, count in blocks.items():
        w = 960 * count / total
        y = height - 55 - depth * 35
        if len(path) > depth:
            label = escape(f"{path[-1]} · {count} ({count/total:.1%})")
            print(f'<g><title>{label}</title><rect x="{x}" y="{y}" width="{w}" height="33" fill="{palette[depth % 6]}" stroke="white"/>')
            if w > 9 * len(label):
                print(f'<text x="{x+8}" y="{y+22}" fill="#301b15" font-size="14">{label}</text>')
            print('</g>')
        x += w
print('</svg>')
