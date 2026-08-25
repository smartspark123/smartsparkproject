with open('extracted_text.txt', 'r', encoding='utf-8') as f:
    text = f.read()

import re
keywords = ['badge', 'reward', 'gamif', 'certificate', 'achievement', 'score', 'star', 'point', 'level']
for kw in keywords:
    matches = [m.start() for m in re.finditer(kw, text, re.IGNORECASE)]
    print(f'Keyword "{kw}": {len(matches)} matches')
    for m in matches[:5]:
        snippet = text[max(0, m-50):min(len(text), m+100)].replace('\n', ' ')
        print(f'  ...{snippet}...')
