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

export function Providers({ children }: { children: ReactNode }) {
  return (
    <ThemeProvider>
      <SiteConfigProvider>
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
