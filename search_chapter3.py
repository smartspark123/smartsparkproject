with open('extracted_text.txt', 'r', encoding='utf-8') as f:
    content = f.read()

# Search for different variations of Chapter 3
searches = ['CHAPTER 3', 'Chapter 3', 'chapter 3', 'METHODOLOGY', 'Methodology', 'methodology']

for search in searches:
    if search in content:
        index = content.find(search)
        print(f"=== Found '{search}' at position {index} ===")
        print(content[index:index+1500])
        print("\n" + "="*80 + "\n")
