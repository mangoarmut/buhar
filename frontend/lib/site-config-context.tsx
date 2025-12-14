"use client"

import { createContext, useContext, ReactNode } from 'react'

/**
 * Site Config Context
 * Provides site settings from WordPress to all components
 */

export interface SiteConfig {
    name: string
    description: string
    logo: string | null
    phone: string
    email: string
    address: string
}

const defaultConfig: SiteConfig = {
    name: 'Hallowen',
    description: 'Premium Elektronik Sigara Mağazası',
    logo: null,
    phone: '0850 123 4567',
    email: 'info@vapezone.com.tr',
    address: 'Levent, İstanbul, Türkiye',
}

const SiteConfigContext = createContext<SiteConfig>(defaultConfig)

export function SiteConfigProvider({
    children,
    config = defaultConfig,
}: {
    children: ReactNode
    config?: SiteConfig
}) {
    return (
        <SiteConfigContext.Provider value={config}>
            {children}
        </SiteConfigContext.Provider>
    )
}

export function useSiteConfig() {
    return useContext(SiteConfigContext)
}
