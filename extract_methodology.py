with open('extracted_text.txt', 'r', encoding='utf-8') as f:
    content = f.read()

# Extract METHODOLOGY section (Chapter 3)
methodology_index = content.find('METHODOLOGY')
if methodology_index != -1:
    # Extract a large section around METHODOLOGY
    methodology_section = content[methodology_index:methodology_index+10000]
    print("=== CHAPTER 3: METHODOLOGY ===")
    print(methodology_section)
