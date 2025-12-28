import type React from "react"
import { Inter, Geist_Mono } from "next/font/google"
import { Analytics } from "@vercel/analytics/next"
import { Providers } from "@/lib/providers"
import { InstallPrompt } from "@/components/pwa/install-prompt"
import { generateOrganizationSchema, generateWebsiteSchema } from "@/lib/schema"
import "./globals.css"
import { headers } from "next/headers"
import { getStoreByDomain } from "@/lib/api/stores"
import { themes, type Theme } from "@/lib/themes"
import type { Metadata } from 'next'

export const revalidate = 60 // Cache layout/settings for 1 Minute

const inter = Inter({ subsets: ["latin"] })
const geistMono = Geist_Mono({ subsets: ["latin"] })

// Helper: Hex to HSL
function hexToHsl(hex: string): string | null {
  const result = /^#?([a-f\d]{2})([a-f\d]{2})([a-f\d]{2})$/i.exec(hex);
  if (!result) return null;
  let r = parseInt(result[1], 16) / 255;
  let g = parseInt(result[2], 16) / 255;
  let b = parseInt(result[3], 16) / 255;
  const max = Math.max(r, g, b), min = Math.min(r, g, b);
  let h = 0, s = 0, l = (max + min) / 2;
  if (max !== min) {
    const d = max - min;
    s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
    switch (max) {
      case r: h = (g - b) / d + (g < b ? 6 : 0); break;
      case g: h = (b - r) / d + 2; break;
      case b: h = (r - g) / d + 4; break;
    }
    h /= 6;
  }
  return `${(h * 360).toFixed(1)} ${(s * 100).toFixed(1)}% ${(l * 100).toFixed(1)}%`;
}

export async function generateMetadata(): Promise<Metadata> {
  try {
    const headersList = await headers()
    const domain = headersList.get("host")?.replace('www.', '').split(':')[0] || ""

    // Use Safe Server Client
    const supabase = await getSupabaseClient()
    const { data: store } = await supabase.from('stores').select('*').eq('domain', domain).maybeSingle()

    if (!store) return { title: 'Mağaza Bulunamadı' }

    return {
      title: {
        default: store.seo_settings?.meta_title || store.name,
        template: `%s | ${store.name}`,
      },
      description: store.seo_settings?.meta_description || `Welcome to ${store.name}`,
      manifest: '/api/manifest',
      icons: {
        icon: store.branding?.favicon_32 || store.logo_url || '/favicon.ico',
        shortcut: store.branding?.favicon_16 || store.logo_url || '/favicon.ico',
        apple: store.branding?.apple_touch_icon || store.logo_url || '/icons/icon-180x180.png',
      },
      themeColor: store.branding?.primary_color || store.theme_config?.primary_color || '#3B82F6',
      appleWebApp: {
        capable: true,
        title: store.branding?.pwa_short_name || store.name,
        statusBarStyle: 'default',
      },
    }
  } catch (e) {
    console.error('Metadata Error:', e)
    return { title: 'Hallowen Market' }
  }
}

// Helper to reliably get client
import { createClient } from "@/lib/supabase/server"
async function getSupabaseClient() {
  return createClient().catch(() => {
    // Fallback Mock for critical failures? No, better to fail safely.
    // We return a dummy client or let it throw but handled above.
    return { from: () => ({ select: () => ({ eq: () => ({ maybeSingle: () => ({ data: null }) }) }) }) } as any
  })
}

export default async function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode
}>) {
  let store = null
  let baseTheme: Theme = 'halloween'

  try {
    const headersList = await headers()
    const domain = headersList.get("host")?.replace('www.', '').split(':')[0] || ""

    const supabase = await getSupabaseClient()
    const { data } = await supabase.from('stores').select('*').eq('domain', domain).maybeSingle()

    if (data) {
      store = data
    } else if (domain === 'localhost') {
      // Dev Fallback: Prefer HLW Likit store for local development
      const { data: hlwStore } = await supabase.from('stores').select('*').eq('domain', 'hlwlikit.com').maybeSingle()
      if (hlwStore) {
        store = hlwStore
      } else {
        // Ultimate fallback: first store by created_at
        const { data: fallback } = await supabase.from('stores').select('*').order('created_at', { ascending: true }).limit(1).maybeSingle()
        store = fallback
      }
      console.log('[Dev] Loaded Fallback Store:', store?.name)
    }


    if (store?.theme_config?.base_theme) {
      baseTheme = store.theme_config.base_theme as Theme
    }
  } catch (error) {
    console.error("RootLayout Critical Error:", error)
    // Fallback to default theme if DB fails
  }

  const themeColors = themes[baseTheme] || themes.zinc

  // Custom Color Overrides
  // Fallback: If no config exists at all, default to HLW Orange (#F97316) to preserve legacy look.
  // If config exists but primary is null, it means "Use Base Theme Colors".
  const customPrimaryHex = store?.theme_config?.colors?.primary ?? (!store?.theme_config ? '#F97316' : null)
  const customPrimaryHsl = customPrimaryHex ? hexToHsl(customPrimaryHex) : null

  let overrideCss = ''
  if (customPrimaryHsl) {
    // We strictly use HSL syntax to match our updated themes.ts
    // Simple logic: if lightness > 50%, foreground is black, else white
    const lightness = parseFloat(customPrimaryHsl.split(' ')[2])
    const fgColor = lightness > 60 ? 'hsl(240 5.9% 10%)' : 'hsl(0 0% 98%)'

    overrideCss = `
      :root {
        --primary: hsl(${customPrimaryHsl});
        --primary-foreground: ${fgColor};
        --ring: hsl(${customPrimaryHsl});
      }
      .dark {
        --primary: hsl(${customPrimaryHsl});
        --primary-foreground: ${fgColor};
        --ring: hsl(${customPrimaryHsl});
      }
    `
  }

  const themeCss = `
    :root {
      ${Object.entries(themeColors.light).map(([k, v]) => `${k}: ${v};`).join('')}
    }
    .dark {
      ${Object.entries(themeColors.dark).map(([k, v]) => `${k}: ${v};`).join('')}
    }
    ${overrideCss}
  `

  // 4. Suspension Check
  if (store && store.is_suspended) {
    return (
      <html lang="tr">
        <body className="flex min-h-screen items-center justify-center bg-gray-50 text-gray-900">
          <div className="text-center p-8 max-w-md bg-white shadow-lg rounded-2xl border border-gray-200">
            <div className="mx-auto bg-red-100 p-4 rounded-full w-16 h-16 flex items-center justify-center mb-6">
              <svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className="text-red-500"><circle cx="12" cy="12" r="10" /><line x1="12" x2="12" y1="8" y2="12" /><line x1="12" x2="12.01" y1="16" y2="16" /></svg>
            </div>
            <h1 className="text-2xl font-bold mb-2 text-gray-900">Mağaza Hizmete Kapalı</h1>
            <p className="text-gray-500 mb-6">Bu mağaza geçici olarak servise kapatılmıştır. Lütfen mağaza sahibi ile iletişime geçiniz.</p>
            <div className="text-sm text-gray-400">Store ID: {store.id.split('-')[0]}...</div>
          </div>
        </body>
      </html>
    )
  }

  return (
    <html lang="tr" suppressHydrationWarning>
      <head>
        <style dangerouslySetInnerHTML={{ __html: themeCss }} />
        {/* Schema.org JSON-LD */}
        <script
          type="application/ld+json"
          dangerouslySetInnerHTML={{
            __html: JSON.stringify(generateOrganizationSchema()),
          }}
        />
        <script
          type="application/ld+json"
          dangerouslySetInnerHTML={{
            __html: JSON.stringify(generateWebsiteSchema()),
          }}
        />
        {/* Google Search Console Verification */}
        {store?.integrations?.google_search_console_code && (
          <meta name="google-site-verification" content={store.integrations.google_search_console_code} />
        )}
      </head>
      <body
        className={`font-sans antialiased`}
      >
        <Providers store={store}>
          {/* OneSignal Vanilla JS SDK - more reliable than react-onesignal */}
          {store?.integrations?.onesignal_app_id && (
            <>
              <script src="https://cdn.onesignal.com/sdks/web/v16/OneSignalSDK.page.js" defer />
              <script
                dangerouslySetInnerHTML={{
                  __html: `
                    window.OneSignalDeferred = window.OneSignalDeferred || [];
                    OneSignalDeferred.push(async function(OneSignal) {
                      if (window.location.hostname === 'localhost') return;
                      await OneSignal.init({
                        appId: "${store.integrations.onesignal_app_id}",
                        notifyButton: {
                          enable: true,
                          size: 'medium',
                          position: 'bottom-right',
                          prenotify: true,
                          showCredit: false,
                          text: {
                            'tip.state.unsubscribed': 'Bildirimlere abone ol',
                            'tip.state.subscribed': 'Bildirim ayarları',
                            'tip.state.blocked': 'Bildirimler engellendi',
                            'message.prenotify': 'Anlık bildirimler almak için tıklayın',
                            'message.action.subscribed': 'Bildirimlere abone oldunuz! 🎉',
                            'message.action.resubscribed': 'Bildirimlere tekrar abone oldunuz!',
                            'message.action.unsubscribed': 'Bildirimlerden çıktınız',
                            'dialog.main.title': 'Site Bildirimlerini Yönet',
                            'dialog.main.button.subscribe': 'ABONE OL',
                            'dialog.main.button.unsubscribe': 'Abonelikten Çık',
                            'dialog.blocked.title': 'Bildirimler Engellendi',
                            'dialog.blocked.message': 'Bildirimlere izin vermek için tarayıcı ayarlarından izin verin.'
                          }
                        },
                      });
                    });
                  `,
                }}
              />
            </>
          )}
          <div className="relative flex min-h-screen flex-col">
            <InstallPrompt />
            {children}
          </div>
        </Providers>
        <Analytics />
        {/* Google Analytics */}
        {store?.integrations?.google_analytics_id && (
          <>
            <script
              async
              src={`https://www.googletagmanager.com/gtag/js?id=${store.integrations.google_analytics_id}`}
            />
            <script
              dangerouslySetInnerHTML={{
                __html: `
                  window.dataLayer = window.dataLayer || [];
                  function gtag(){dataLayer.push(arguments);}
                  gtag('js', new Date());
                  gtag('config', '${store.integrations.google_analytics_id}');
                `,
              }}
            />
          </>
        )}
      </body>
    </html>
  )
}
