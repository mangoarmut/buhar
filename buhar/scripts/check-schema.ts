
import { createClient } from '@supabase/supabase-js';
import dotenv from 'dotenv';
import path from 'path';

dotenv.config({ path: path.resolve(__dirname, '../.env.local') });

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL;
const supabaseKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;

if (!supabaseUrl || !supabaseKey) {
  console.error('Missing credentials');
  process.exit(1);
}

const supabase = createClient(supabaseUrl, supabaseKey);

async function checkSchema() {
  console.log('Checking for specifications column...');
  
  // Try to select the column. If it doesn't exist, Supabase/Postgres will throw an error.
  const { data, error } = await supabase
    .from('products')
    .select('id, specifications')
    .limit(1);

  if (error) {
    console.error('❌ Column check failed:', error.message);
    if (error.message.includes('does not exist')) {
        console.log('It seems the column is missing. Please run phase6_fix_products.sql');
    }
  } else {
    console.log('✅ Column `specifications` exists!');
    console.log('Sample data:', data);
  }
}

checkSchema();
