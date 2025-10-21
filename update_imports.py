#!/usr/bin/env python3
import os
import re

def update_imports_in_file(file_path):
    """Update design system imports in a single file"""
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        # Pattern to match design system imports
        pattern = r"import\s+'package:fisioapp/core/design_system/[^']*';"
        
        # Find all design system imports
        imports = re.findall(pattern, content)
        
        if not imports:
            return False
        
        # Remove all design system imports
        content = re.sub(pattern, '', content)
        
        # Add the common design system import
        # Find the first import line to insert after
        first_import_match = re.search(r"import\s+'package:[^']*';", content)
        if first_import_match:
            insert_pos = first_import_match.end()
            content = content[:insert_pos] + "\nimport 'package:design_system/design_system.dart';" + content[insert_pos:]
        else:
            # If no imports found, add at the beginning
            content = "import 'package:design_system/design_system.dart';\n" + content
        
        # Clean up multiple empty lines
        content = re.sub(r'\n\s*\n\s*\n', '\n\n', content)
        
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(content)
        
        print(f"Updated: {file_path}")
        return True
        
    except Exception as e:
        print(f"Error updating {file_path}: {e}")
        return False

def main():
    # Directory to process
    base_dir = "apps/fisioweb/lib"
    
    # Find all Dart files
    dart_files = []
    for root, dirs, files in os.walk(base_dir):
        for file in files:
            if file.endswith('.dart'):
                dart_files.append(os.path.join(root, file))
    
    updated_count = 0
    for file_path in dart_files:
        if update_imports_in_file(file_path):
            updated_count += 1
    
    print(f"Updated {updated_count} files")

if __name__ == "__main__":
    main()
