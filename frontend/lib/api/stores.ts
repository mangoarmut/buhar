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
