
import { createClient } from '@supabase/supabase-js';
import dotenv from 'dotenv';
import path from 'path';

// Load env vars from .env.local
dotenv.config({ path: path.resolve(__dirname, '../.env.local') });

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL;
const supabaseKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;

if (!supabaseUrl || !supabaseKey) {
  console.error('Missing Supabase credentials in .env.local');
  process.exit(1);
}

const supabase = createClient(supabaseUrl, supabaseKey);

async function verifyStockDecrement() {
  console.log('--- Starting Stock Decrement Verification ---');

  // 1. Fetch a test product (ensure it has stock)
  const { data: products, error: prodError } = await supabase
    .from('products')
    .select('id, name, stock_quantity, price')
    .gt('stock_quantity', 10)
    .limit(1);

  if (prodError || !products || products.length === 0) {
    console.error('Failed to fetch a test product:', prodError);
    return;
  }

  const product = products[0];
  const initialStock = product.stock_quantity;
  console.log(`Test Product: ${product.name} (ID: ${product.id})`);
  console.log(`Initial Stock: ${initialStock}`);

  // 2. Need a valid Store ID (fetch first one found)
  const { data: stores } = await supabase.from('stores').select('id').limit(1);
  if (!stores || stores.length === 0) {
      console.error('No stores found to associate order with.');
      return;
  }
  const storeId = stores[0].id;

  // 3. Create a dummy order
  const { data: order, error: orderError } = await supabase
    .from('orders')
    .insert({
      order_number: `TEST-${Date.now()}`,
      store_id: storeId,
      customer_name: 'Test Bot',
      customer_email: 'test@example.com',
      customer_phone: '5551234567', // Required field
      shipping_address: { city: 'Test City', address_line: 'Test Address' }, // Likely Jsonb, simpler is better
      payment_method: 'test',
      subtotal: product.price,
      shipping_cost: 0,
      door_fee: 0,
      total: product.price,
      status: 'pending'
    })
    .select()
    .single();

  if (orderError) {
    console.error('Failed to create test order:', orderError);
    return;
  }
  console.log('Test Order Created:', order.id);

  // 4. Insert Order Item (This should trigger the decrement)
  const qtyToBuy = 2;
  const { error: itemError } = await supabase
    .from('order_items')
    .insert({
      order_id: order.id,
      product_id: product.id,
      quantity: qtyToBuy,
      unit_price: product.price,
      total_price: product.price * qtyToBuy,
      product_name: product.name
      // Note: Not testing variant_id here for simplicity, focusing on main trigger logic
    });

  if (itemError) {
    console.error('Failed to insert order item:', itemError);
    // Try to cleanup order
    await supabase.from('orders').delete().eq('id', order.id);
    return;
  }
  console.log(`Inserted Order Item (Qty: ${qtyToBuy})`);

  // 5. Check Stock Again
  const { data: updatedProduct } = await supabase
    .from('products')
    .select('stock_quantity')
    .eq('id', product.id)
    .single();

  const newStock = updatedProduct?.stock_quantity;
  console.log(`New Stock: ${newStock}`);

  // 6. Verification
  if (newStock === initialStock - qtyToBuy) {
    console.log('✅ TRİGGER ÇALIŞIYOR! Stok başarıyla düştü.');
  } else {
    console.error(`❌ TRİGGER ÇALIŞMADI. Beklenen: ${initialStock - qtyToBuy}, Mevcut: ${newStock}`);
    console.error('Lütfen phase4_stock.sql dosyasını çalıştırdığınızdan emin olun.');
  }

  // 7. Cleanup
  console.log('Cleaning up test data...');
  await supabase.from('order_items').delete().eq('order_id', order.id);
  await supabase.from('orders').delete().eq('id', order.id);
  
  // Note: We do NOT revert the stock change automatically to keep the test pure (it proves DB change).
  // But strictly speaking, if we delete the order_item, does it increment stock?
  // Usually NO, unless there's a DELETE trigger. 
  // So we manually revert stock to be nice.
  await supabase
    .from('products')
    .update({ stock_quantity: initialStock })
    .eq('id', product.id);
  console.log('Stock reverted to original value.');
}

verifyStockDecrement();
