with open('extracted_text.txt', 'r', encoding='utf-8') as f:
    text = f.read()

import re
matches = [m.start() for m in re.finditer('badge', text, re.IGNORECASE)]
print(f'Total matches for badge: {len(matches)}')
for i, m in enumerate(matches):
    snippet = text[max(0, m-80):min(len(text), m+120)].replace('\n', ' ')
    print(f'--- [{i+1}] ---')
    print(snippet)
