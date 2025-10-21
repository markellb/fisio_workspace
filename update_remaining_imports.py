#!/usr/bin/env python3
import os
import re

def update_file_imports(file_path):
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
        
        # Add the common design system import if not already present
        if "import 'package:design_system/design_system.dart';" not in content:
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
    # Files that need to be updated
    files_to_update = [
        "apps/fisioweb/lib/features/mis_citas/presentation/screens/appointments_screen.dart",
        "apps/fisioweb/lib/features/reservar/presentation/widgets/fisio_details.dart",
        "apps/fisioweb/lib/features/reservar/presentation/screens/booking_screen.dart",
        "apps/fisioweb/lib/features/reservar/presentation/widgets/fisio_reservar.dart",
        "apps/fisioweb/lib/features/perfil/presentation/screens/profile_screen.dart",
        "apps/fisioweb/lib/features/perfil/presentation/screens/seleccionar_metodo_pago.dart",
        "apps/fisioweb/lib/features/perfil/presentation/widgets/credit_card_widget.dart",
        "apps/fisioweb/lib/features/perfil/presentation/screens/add_credit_card_screen.dart",
        "apps/fisioweb/lib/core/dialog_selection_page/widgets/multi_page_selector_screen.dart",
        "apps/fisioweb/lib/core/dialog_selection_page/widgets/selection_summary.dart",
    ]
    
    updated_count = 0
    for file_path in files_to_update:
        if os.path.exists(file_path):
            if update_file_imports(file_path):
                updated_count += 1
        else:
            print(f"File not found: {file_path}")
    
    print(f"Updated {updated_count} files")

if __name__ == "__main__":
    main()
