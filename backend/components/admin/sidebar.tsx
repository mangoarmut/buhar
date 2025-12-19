"use client"

import Link from "next/link"
import { usePathname, useRouter } from "next/navigation"
import { cn } from "@/lib/utils"
import { createClient } from "@/lib/supabase/client"
import {
  LayoutDashboard,
  Package,
  ShoppingCart,
  Users,
  Truck,
  Settings,
  LogOut,
  X,
  Tag,
  Ticket,
  ChevronRight,
  Layers,
  Search,
  MessageSquare,
  Star,
  FileText
} from "lucide-react"
import { Button } from "@/components/ui/button"
import { useMemo, useState, useEffect } from "react"

interface MenuItem {
  href: string
  label: string
  icon: any
  children?: { href: string; label: string }[]
}

const menuItems: MenuItem[] = [
  { href: "/dashboard", label: "Özet", icon: LayoutDashboard },
  {
    href: "/dashboard/products",
    label: "Ürünler",
    icon: Package,
    children: [
      { href: "/dashboard/products", label: "Tüm Ürünler" },
      { href: "/dashboard/categories", label: "Kategoriler" },
      { href: "/dashboard/brands", label: "Markalar" },
      { href: "/dashboard/attributes", label: "Özellikler" },
    ]
  },
  { href: "/dashboard/orders", label: "Siparişler", icon: ShoppingCart },
  { href: "/dashboard/inventory", label: "Stok", icon: Layers },
  { href: "/dashboard/customers", label: "Müşteriler", icon: Users },
  { href: "/dashboard/coupons", label: "Kuponlar", icon: Ticket },
  { href: "/dashboard/discounts", label: "İndirimler", icon: Tag },
  { href: "/dashboard/shipments", label: "Kargo", icon: Truck },
  { href: "/dashboard/messages", label: "İletişim", icon: MessageSquare },
  { href: "/dashboard/reviews", label: "Yorumlar", icon: Star },
  {
    href: "/dashboard/blog",
    label: "Blog",
    icon: FileText,
    children: [
      { href: "/dashboard/blog", label: "Yazılar" },
      { href: "/dashboard/blog/comments", label: "Blog Yorumları" },
    ]
  },
  {
    href: "/dashboard/settings",
    label: "Yönetim",
    icon: Settings,
    children: [
      { href: "/dashboard/users", label: "Kullanıcılar" },
      // { href: "/dashboard/stores", label: "Mağazalar" }, // Removed for Single Tenant Legacy
      { href: "/dashboard/settings", label: "Ayarlar" },
    ]
  }
]

interface SidebarProps {
  isOpen: boolean
  onClose: () => void
}

export function Sidebar({ isOpen, onClose }: SidebarProps) {
  const pathname = usePathname()
  const router = useRouter()
  const supabase = useMemo(() => createClient(), [])
  const [userRole, setUserRole] = useState<string | null>(null)
  const [siteName, setSiteName] = useState("G Admin")
  const [expandedMenu, setExpandedMenu] = useState<string | null>(null)

  useEffect(() => {
    const init = async () => {
      // 1. Get User Role
      const { data: { user }, error: authError } = await supabase.auth.getUser()
      console.log("Sidebar Debug: User:", user, "Auth Error:", authError)

      if (user) {
        const { data: profile, error: profileError } = await supabase
          .from("profiles")
          .select("role")
          .eq("id", user.id)
          .single()

        console.log("Sidebar Debug: Profile:", profile, "Profile Error:", profileError)

        if (profile?.role) {
          setUserRole(profile.role)
        } else {
          // Fallback or potentially missing profile
          console.warn("Sidebar Debug: No role found in profile, defaulting to customer")
          setUserRole("customer") // Or keep null?
        }
      }

      // 2. Get Site Name
      const CACHE_KEY = "admin_site_name"
      const CACHE_DURATION = 60 * 60 * 1000 // 1 hour
      const cached = localStorage.getItem(CACHE_KEY)

      if (cached) {
        try {
          const { name, timestamp } = JSON.parse(cached)
          if (Date.now() - timestamp < CACHE_DURATION) {
            setSiteName(name)
            return
          }
        } catch { }
      }

      try {
        const res = await fetch("/api/settings/store_info")
        if (res.ok) {
          const data = await res.json()
          if (data?.name) {
            setSiteName(data.name)
            localStorage.setItem(CACHE_KEY, JSON.stringify({ name: data.name, timestamp: Date.now() }))
          }
        }
      } catch { }
    }

    init()
  }, [])

  const filteredMenuItems = useMemo(() => {
    if (!userRole) return []

    return menuItems.filter(item => {
      // Super Admin sees everything
      if (userRole === 'super_admin') return true

      // Store Admin: Hides "Yönetim" section
      if (userRole === 'store_admin') {
        return item.label !== "Yönetim"
      }

      // Editor: Only Products, Blog, Reviews
      if (userRole === 'editor') {
        return ["Ürünler", "Blog", "Yorumlar", "Özet"].includes(item.label)
      }

      // Support: Orders, Customers, Messages, Reviews, Shipments
      if (userRole === 'support') {
        return ["Siparişler", "Müşteriler", "İletişim", "Yorumlar", "Kargo", "Özet"].includes(item.label)
      }

      return false
    })
  }, [userRole])

  const handleLogout = async () => {
    await supabase.auth.signOut()
    router.push("/auth/login")
    router.refresh()
  }

  const isActive = (href: string) => {
    if (href === "/dashboard") return pathname === href
    return pathname.startsWith(href)
  }

  return (
    <>
      {isOpen && <div className="fixed inset-0 z-40 bg-black/50 lg:hidden" onClick={onClose} />}

      <aside
        className={cn(
          "fixed left-0 top-0 z-50 h-screen w-[220px] border-r border-border bg-background transition-transform duration-300",
          "lg:translate-x-0",
          isOpen ? "translate-x-0" : "-translate-x-full",
        )}
      >
        <div className="flex h-full flex-col">
          {/* Logo */}
          <div className="flex h-14 items-center justify-between border-b border-border px-4">
            <Link href="/dashboard" className="flex items-center gap-2">
              <div className="flex h-7 w-7 items-center justify-center rounded-md bg-primary">
                <Package className="h-4 w-4 text-primary-foreground" />
              </div>
              <span className="text-sm font-semibold text-foreground">{siteName}</span>
            </Link>
            <Button variant="ghost" size="icon" onClick={onClose} className="h-7 w-7 lg:hidden text-muted-foreground">
              <X className="h-4 w-4" />
            </Button>
          </div>

          {/* Search Shortcut */}
          <div className="px-3 py-3 border-b border-border">
            <button
              onClick={() => {
                const event = new KeyboardEvent('keydown', { key: 'k', ctrlKey: true })
                document.dispatchEvent(event)
              }}
              className="flex items-center gap-2 w-full px-3 py-1.5 text-sm text-muted-foreground bg-secondary rounded-md hover:bg-accent transition-colors"
            >
              <Search className="h-3.5 w-3.5" />
              <span className="flex-1 text-left">Ara...</span>
              <kbd className="text-[10px] bg-background px-1.5 py-0.5 rounded border border-border">⌘K</kbd>
            </button>
          </div>

          {/* Navigation */}
          {/* Navigation */}
          <nav className="flex-1 space-y-1 overflow-y-auto p-4">
            {filteredMenuItems.length === 0 && userRole && (
              <div className="p-4 text-sm text-yellow-600 bg-yellow-50 dark:bg-yellow-900/20 rounded-md border border-yellow-200 dark:border-yellow-900">
                <p className="font-semibold mb-1">Yetki Kısıtlı</p>
                <p>Menüye erişim izniniz bulunmuyor (Rol: {userRole}). Lütfen yönetici ile iletişime geçin.</p>
              </div>
            )}
            {filteredMenuItems.map((item) => (
              <div key={item.href} className="mb-2">
                {item.children ? (
                  <>
                    <button
                      onClick={() => setExpandedMenu(expandedMenu === item.href ? null : item.href)}
                      className={cn(
                        "flex w-full items-center justify-between rounded-md px-3 py-2 text-sm font-medium transition-colors hover:bg-muted",
                        isActive(item.href) ? "bg-muted text-primary" : "text-muted-foreground",
                      )}
                    >
                      <div className="flex items-center gap-3">
                        <item.icon className="h-4 w-4" />
                        {item.label}
                      </div>
                      <ChevronRight
                        className={cn("h-4 w-4 transition-transform", expandedMenu === item.href && "rotate-90")}
                      />
                    </button>
                    {expandedMenu === item.href && (
                      <div className="mt-1 ml-4 space-y-1 border-l pl-3">
                        {item.children.map((child) => (
                          <Link
                            key={child.href}
                            href={child.href}
                            className={cn(
                              "block rounded-md px-3 py-2 text-sm font-medium transition-colors hover:text-primary",
                              pathname === child.href ? "text-primary font-semibold" : "text-muted-foreground",
                            )}
                          >
                            {child.label}
                          </Link>
                        ))}
                      </div>
                    )}
                  </>
                ) : (
                  <Link
                    href={item.href}
                    className={cn(
                      "flex items-center gap-3 rounded-md px-3 py-2 text-sm font-medium transition-colors hover:bg-muted",
                      isActive(item.href) ? "bg-muted text-primary" : "text-muted-foreground",
                    )}
                  >
                    <item.icon className="h-4 w-4" />
                    {item.label}
                  </Link>
                )}
              </div>
            ))}
          </nav>

          {/* Settings & Logout */}
          <div className="border-t border-border p-3 space-y-1">
            <Link
              href="/dashboard/settings"
              className={cn(
                "flex items-center gap-3 rounded-md px-3 py-2 text-[13px] font-medium transition-colors",
                pathname.startsWith("/dashboard/settings")
                  ? "bg-secondary text-primary"
                  : "text-muted-foreground hover:bg-secondary"
              )}
            >
              <Settings className="h-4 w-4 text-muted-foreground" />
              <span>Ayarlar</span>
            </Link>
            <button
              onClick={handleLogout}
              className="flex w-full items-center gap-3 rounded-md px-3 py-2 text-[13px] font-medium text-muted-foreground transition-colors hover:bg-destructive/10 hover:text-destructive"
            >
              <LogOut className="h-4 w-4 text-muted-foreground" />
              <span>Çıkış Yap</span>
            </button>
          </div>
        </div >
      </aside >
    </>
  )
}
