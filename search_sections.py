with open('extracted_text.txt', 'r', encoding='utf-8') as f:
    content = f.read()

# Find objective section
if 'objective' in content.lower():
    obj_index = content.lower().find('objective')
    print("=== OBJECTIVE SECTION ===")
    print(content[max(0, obj_index-200):obj_index+1000])
    print("\n")

# Find chapter 3 section
if 'chapter 3' in content.lower():
    chap3_index = content.lower().find('chapter 3')
    print("=== CHAPTER 3 SECTION ===")
    print(content[chap3_index:chap3_index+2000])
