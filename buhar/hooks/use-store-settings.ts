import { useEffect, useState } from 'react'
import { createClient } from '@/lib/supabase/client'

export interface StoreSettings {
    member_only_cart: boolean
    member_only_checkout: boolean
}

export function useStoreSettings() {
    const [settings, setSettings] = useState<StoreSettings>({
        member_only_cart: false,
        member_only_checkout: false,
    })
    const [loading, setLoading] = useState(true)

    useEffect(() => {
        async function fetchSettings() {
            const supabase = createClient()
            try {
                const { data, error } = await supabase
                    .from('store_settings')
                    .select('*')
                    .single()

                if (data) {
                    setSettings({
                        member_only_cart: data.member_only_cart ?? false,
                        member_only_checkout: data.member_only_checkout ?? false,
                    })
                }
            } catch (e) {
                console.error('Error fetching store settings:', e)
            } finally {
                setLoading(false)
            }
        }

        fetchSettings()
    }, [])

    return { settings, loading }
}
