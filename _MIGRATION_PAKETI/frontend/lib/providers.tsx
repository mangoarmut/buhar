"use client"

import type { ReactNode } from "react"
import { ThemeProvider } from "./theme-provider"
import { CartProvider } from "./cart-context"
import { FavoritesProvider } from "./favorites-context"
import { CompareProvider } from "./compare-context"
import { RecentlyViewedProvider } from "./recently-viewed-context"
import { ToastProvider } from "./toast-context"
import { SiteConfigProvider } from "./site-config-context"
import { ToastContainer } from "@/components/toast-container"
import { NotificationProvider } from "./notification-context"

export function Providers({ children, store }: { children: ReactNode, store?: any }) {
  // Map Supabase store data to SiteConfig - using correct JSONB column paths
  const explicitConfig = store ? {
    // Basic Info
    name: store.name,
    description: store.seo_settings?.meta_description || store.description || "Premium Shop",
    logo: store.logo_url,

    // Contact Info (from contact_info JSONB)
    phone: store.contact_info?.phone || "",
    email: store.contact_info?.email || "",
    address: store.contact_info?.address || "",
    whatsapp: store.contact_info?.whatsapp || "",

    // Social Media (from social_media JSONB)
    socialMedia: {
      instagram: store.social_media?.instagram || "",
      facebook: store.social_media?.facebook || "",
      twitter: store.social_media?.twitter || "",
      youtube: store.social_media?.youtube || "",
    },

    // Shipping Settings (from shipping_settings JSONB)
    shipping: {
      freeShippingThreshold: store.shipping_settings?.free_shipping_threshold || 500,
      defaultShippingCost: store.shipping_settings?.default_shipping_cost || 49.90,
      codFee: store.shipping_settings?.cod_fee || 10,
    },

    // Payment Settings (from payment_settings JSONB)
    payment: {
      bankAccount: store.payment_settings?.bank_accounts?.[0] || null,
    },

    // Working Hours (from working_hours JSONB)
    workingHours: store.working_hours || {},

    // IDs and Config
    id: store.id,
    themeConfig: store.theme_config,
  } : undefined


  return (
    <ThemeProvider>
      <SiteConfigProvider config={explicitConfig}>
        <ToastProvider>
          <CartProvider>
            <FavoritesProvider>
              <CompareProvider>
                <RecentlyViewedProvider>
                  <NotificationProvider>
                    {children}
                    <ToastContainer />
                  </NotificationProvider>
                </RecentlyViewedProvider>
              </CompareProvider>
            </FavoritesProvider>
          </CartProvider>
        </ToastProvider>
      </SiteConfigProvider>
    </ThemeProvider>
  )
}
