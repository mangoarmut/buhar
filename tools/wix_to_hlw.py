#!/usr/bin/env python3
"""
Wix Excel → HLW Admin Format Converter
Converts Wix product export to our admin panel's import format.
"""

import pandas as pd
import sys
from pathlib import Path

def convert_wix_to_hlw(input_file: str, output_file: str = None):
    """Convert Wix Excel export to HLW Admin import format."""
    
    # Read Wix Excel
    print(f"📖 Reading: {input_file}")
    df = pd.read_excel(input_file)
    print(f"   Found {len(df)} products")
    
    # Prepare output rows
    output_rows = []
    
    for idx, row in df.iterrows():
        name = str(row.get('name', '')).strip()
        if not name:
            continue
            
        # Base product data
        base_data = {
            'Ürün Adı *': name,
            'SKU (Stok Kodu) *': '',  # Will be auto-generated
            'Ana Ürün SKU (Varyasyon ise)': '',  # Parent
            'Kategori Adı': str(row.get('collection', '')).strip(),
            'Marka Adı': str(row.get('brand', '')).strip(),
            'Satış Fiyatı': row.get('price', 0),
            'Maliyet Fiyatı': row.get('cost', 0) if pd.notna(row.get('cost')) else 0,
            'Stok Adedi': 100 if str(row.get('inventory', '')).lower() == 'instock' else 0,
            'Açıklama': str(row.get('description', '')).replace('\\t', '').replace('\\n', ' '),
            'Görsel URL (Virgülle ayırın)': str(row.get('TamResimLinki', '')),
            'Varyasyon Tipi 1 (Örn: Renk)': '',
            'Varyasyon Değer 1 (Örn: Kırmızı)': '',
            'Varyasyon Tipi 2 (Örn: Beden)': '',
            'Varyasyon Değer 2 (Örn: XL)': '',
        }
        
        # Check for variants (productOptionName1)
        option_name = row.get('productOptionName1')
        option_values = row.get('productOptionDescription1')
        
        if pd.notna(option_name) and pd.notna(option_values):
            # Has variants - create parent + children
            option_name_str = str(option_name).strip()
            values = str(option_values).split(';')
            
            # Generate parent SKU
            cat_code = base_data['Kategori Adı'][:3].upper() if base_data['Kategori Adı'] else 'PRD'
            import random
            import string
            parent_sku = f"{cat_code}-{''.join(random.choices(string.ascii_uppercase + string.digits, k=4))}"
            
            # Add parent product (no variant values)
            parent_row = base_data.copy()
            parent_row['SKU (Stok Kodu) *'] = parent_sku
            output_rows.append(parent_row)
            
            # Add variant rows
            for val in values:
                val = val.strip()
                if not val:
                    continue
                    
                variant_row = base_data.copy()
                variant_row['Ürün Adı *'] = f"{name} - {val}"
                variant_row['SKU (Stok Kodu) *'] = f"{parent_sku}-{val.replace(' ', '').upper()[:4]}"
                variant_row['Ana Ürün SKU (Varyasyon ise)'] = parent_sku
                variant_row['Varyasyon Tipi 1 (Örn: Renk)'] = option_name_str
                variant_row['Varyasyon Değer 1 (Örn: Kırmızı)'] = val
                variant_row['Stok Adedi'] = 50  # Distribute stock across variants
                output_rows.append(variant_row)
        else:
            # Simple product without variants
            output_rows.append(base_data)
    
    # Create output DataFrame
    output_df = pd.DataFrame(output_rows)
    
    # Replace NaN with empty strings (multiple methods to ensure it works)
    output_df = output_df.fillna('')
    output_df = output_df.replace('nan', '')
    output_df = output_df.replace(float('nan'), '')
    
    # Convert all columns to string and replace any remaining 'nan'
    for col in output_df.columns:
        output_df[col] = output_df[col].astype(str).replace('nan', '')
    
    # Determine output filename
    if not output_file:
        input_path = Path(input_file)
        output_file = str(input_path.parent / f"{input_path.stem}_HLW_Format.xlsx")
    
    # Save to Excel
    print(f"💾 Saving: {output_file}")
    output_df.to_excel(output_file, index=False, sheet_name='Urunler')
    
    print(f"✅ Done! {len(output_rows)} rows created ({len(df)} original products)")
    print(f"   Open with: libreoffice '{output_file}'")
    
    return output_file


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python wix_to_hlw.py <wix_excel_file> [output_file]")
        print("Example: python wix_to_hlw.py Wix_Urunler_HQ.xlsx")
        sys.exit(1)
    
    input_file = sys.argv[1]
    output_file = sys.argv[2] if len(sys.argv) > 2 else None
    
    convert_wix_to_hlw(input_file, output_file)
