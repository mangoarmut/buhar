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
  // Map Supabase store data to SiteConfig
  const explicitConfig = store ? {
    name: store.name,
    description: store.description || "Premium Shop",
    logo: store.logo_url,
    phone: store.contact_phone || "",
    email: store.contact_email || "",
    address: store.address || "",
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
