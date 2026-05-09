import os

def fix_external_imports():
    for root, dirs, files in os.walk('lib'):
        for file in files:
            if not file.endswith('.dart'):
                continue
            path = os.path.join(root, file)
            with open(path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            # Change 'features/userside/auth/' to 'features/auth/'
            new_content = content.replace('features/userside/auth/', 'features/auth/')
            
            if content != new_content:
                with open(path, 'w', encoding='utf-8') as f:
                    f.write(new_content)
                print(f"Fixed external imports in {path}")

def fix_internal_auth_imports():
    auth_path = os.path.join('lib', 'features', 'auth')
    for root, dirs, files in os.walk(auth_path):
        for file in files:
            if not file.endswith('.dart'):
                continue
            path = os.path.join(root, file)
            with open(path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            # Since it moved up one level, ../../../ becomes ../../
            new_content = content.replace('../../../core/', '../../core/')
            new_content = new_content.replace('../../../widgets/', '../../widgets/')
            new_content = new_content.replace('../../../routes/', '../../routes/')
            new_content = new_content.replace('../../../gen/', '../../gen/')
            
            if content != new_content:
                with open(path, 'w', encoding='utf-8') as f:
                    f.write(new_content)
                print(f"Fixed internal imports in {path}")

if __name__ == '__main__':
    fix_external_imports()
    fix_internal_auth_imports()
