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
    whatsapp?: string
    id?: string // Store ID (UUID)
    themeConfig?: any

    // NEW: Social Media Links
    socialMedia?: {
        instagram?: string
        facebook?: string
        twitter?: string
        youtube?: string
    }

    // NEW: Shipping Settings
    shipping?: {
        freeShippingThreshold?: number
        defaultShippingCost?: number
        codFee?: number
    }

    // NEW: Payment Settings
    payment?: {
        bankAccount?: {
            bank_name?: string
            account_holder?: string
            iban?: string
        } | null
    }

    // NEW: Working Hours
    workingHours?: Record<string, any>
}


import { siteConfig as envConfig } from './config'

const defaultConfig: SiteConfig = {
    name: envConfig.name,
    description: envConfig.description,
    logo: null,
    phone: envConfig.phone,
    email: envConfig.email,
    address: envConfig.address,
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
