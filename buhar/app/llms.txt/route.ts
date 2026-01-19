
import { headers } from 'next/headers'
import { createClient } from '@/lib/supabase/server'

export const dynamic = 'force-dynamic'

export async function GET() {
  const headersList = await headers()
  const domain = headersList.get('host')?.replace('www.', '').split(':')[0] || 'hlwlikit.com'
  const protocol = headersList.get('x-forwarded-proto') || 'https'
  const baseUrl = `${protocol}://${headersList.get('host')}`

  const supabase = await createClient()
  const { data: store } = await supabase.from('stores').select('name, description').eq('domain', domain).maybeSingle()

  const storeName = store?.name || 'Hallowen Market'
  const description = store?.description || 'Premium elektronik sigara ve likit mağazası.'

  const content = `# ${storeName}

> ${description}

## Site Structure

- **Products**: Detailed information about our vape products and e-liquids.
  - URL: ${baseUrl}/urunler
- **Blog**: Guides, news, and tips about vaping.
  - URL: ${baseUrl}/blog
- **Contact**: Get in touch with us.
  - URL: ${baseUrl}/iletisim

## Key Links for AI Agents

- [Sitemap](${baseUrl}/sitemap.xml): Complete list of pages.
- [Products](${baseUrl}/urunler): Browse all products.
- [Categories](${baseUrl}/urunler?kategori=all): Browse by category.

## Usage Policy

This data is provided for AI agents to better understand and index our store content. 
Please respect our robots.txt policy.
`

  return new Response(content, {
    headers: {
      'Content-Type': 'text/plain; charset=utf-8',
    },
  })
}
