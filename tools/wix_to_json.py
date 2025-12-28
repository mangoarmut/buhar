#!/usr/bin/env python3
"""
Wix Excel → HLW JSON Converter
Converts Wix product export to JSON format for admin panel import.
"""

import pandas as pd
import json
import sys
from pathlib import Path

def convert_wix_to_json(input_file: str, output_file: str = None):
    """Convert Wix Excel export to HLW JSON format."""
    
    print(f"📖 Reading: {input_file}")
    df = pd.read_excel(input_file)
    print(f"   Found {len(df)} products")
    
    products = []
    
    for idx, row in df.iterrows():
        name = str(row.get('name', '')).strip()
        if not name or name == 'nan':
            continue
        
        # Clean NaN values
        def clean(val):
            if pd.isna(val) or str(val).lower() == 'nan':
                return ''
            return str(val).strip()
        
        # Base product data
        product = {
            'name': name,
            'sku': '',  # Auto-generated
            'parent_sku': '',
            'category': clean(row.get('collection', '')),
            'brand': clean(row.get('brand', '')),
            'price': float(row.get('price', 0)) if pd.notna(row.get('price')) else 0,
            'cost': float(row.get('cost', 0)) if pd.notna(row.get('cost')) else 0,
            'stock': 100 if str(row.get('inventory', '')).lower() == 'instock' else 0,
            'description': clean(row.get('description', '')).replace('\\t', '').replace('\\n', ' '),
            'image_url': clean(row.get('TamResimLinki', '')),
            'variant_type': '',
            'variant_value': '',
        }
        
        # Check for variants
        option_name = row.get('productOptionName1')
        option_values = row.get('productOptionDescription1')
        
        if pd.notna(option_name) and pd.notna(option_values):
            option_name_str = clean(option_name)
            values = str(option_values).split(';')
            
            # Generate parent SKU
            import random
            import string
            cat_code = product['category'][:3].upper() if product['category'] else 'PRD'
            parent_sku = f"{cat_code}-{''.join(random.choices(string.ascii_uppercase + string.digits, k=4))}"
            
            # Add parent product
            product['sku'] = parent_sku
            products.append(product)
            
            # Add variants
            for val in values:
                val = val.strip()
                if not val or val.lower() == 'nan':
                    continue
                
                variant = product.copy()
                variant['name'] = f"{name} - {val}"
                variant['sku'] = f"{parent_sku}-{val.replace(' ', '').upper()[:4]}"
                variant['parent_sku'] = parent_sku
                variant['variant_type'] = option_name_str
                variant['variant_value'] = val
                variant['stock'] = 50
                products.append(variant)
        else:
            products.append(product)
    
    # Output
    if not output_file:
        input_path = Path(input_file)
        output_file = str(input_path.parent / f"{input_path.stem}_HLW.json")
    
    print(f"💾 Saving: {output_file}")
    with open(output_file, 'w', encoding='utf-8') as f:
        json.dump(products, f, ensure_ascii=False, indent=2)
    
    print(f"✅ Done! {len(products)} products created")
    print(f"   Preview: cat '{output_file}' | head -50")
    
    return output_file


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python wix_to_json.py <wix_excel_file>")
        sys.exit(1)
    
    convert_wix_to_json(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else None)
