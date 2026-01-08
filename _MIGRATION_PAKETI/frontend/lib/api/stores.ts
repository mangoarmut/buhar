import { createClient } from '../supabase/client'

export async function getStoreIdBySlug(slug: string): Promise<string | null> {
    const supabase = createClient()
    
    const { data, error } = await supabase
        .from('stores')
        .select('id')
        .eq('slug', slug)
        .maybeSingle()

    if (error || !data) {
        console.warn('Store fetch error or not found:', error)
        return null
    }

    return data.id
}

export async function getStoreByDomain(domain: string) {
    const supabase = createClient()
    
    // Normalize domain (remove port or www)
    const cleanDomain = domain.replace('www.', '').split(':')[0]

    const { data, error } = await supabase
        .from('stores')
        .select('*')
        .eq('domain', cleanDomain)
        .maybeSingle()
    
    if (error) {
        console.error('Error fetching store by domain:', cleanDomain, error)
        return null
    }

    return data
}
