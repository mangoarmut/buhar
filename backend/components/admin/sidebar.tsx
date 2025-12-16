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
]

interface SidebarProps {
  isOpen: boolean
  onClose: () => void
}

export function Sidebar({ isOpen, onClose }: SidebarProps) {
  const pathname = usePathname()
  const router = useRouter()
  const supabase = useMemo(() => createClient(), [])
  const [expandedMenu, setExpandedMenu] = useState<string | null>("products")
  const [siteName, setSiteName] = useState("Admin Panel")

  // Fetch site name from settings with localStorage cache
  useEffect(() => {
    const CACHE_KEY = "admin_site_name"
    const CACHE_DURATION = 60 * 60 * 1000 // 1 hour

    const fetchSiteName = async () => {
      // Check localStorage cache first
      const cached = localStorage.getItem(CACHE_KEY)
      if (cached) {
        try {
          const { name, timestamp } = JSON.parse(cached)
          if (Date.now() - timestamp < CACHE_DURATION) {
            setSiteName(name)
            return // Use cached value
          }
        } catch { }
      }

      // Fetch from API if no cache or expired
      try {
        const res = await fetch("/api/settings/store_info")
        if (res.ok) {
          const data = await res.json()
          if (data?.name) {
            setSiteName(data.name)
            // Cache the result
            localStorage.setItem(CACHE_KEY, JSON.stringify({
              name: data.name,
              timestamp: Date.now()
            }))
          }
        }
      } catch { }
    }
    fetchSiteName()
  }, [])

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
          <nav className="flex-1 px-3 py-3 space-y-0.5 overflow-y-auto">
            {menuItems.map((item) => {
              const active = isActive(item.href)
              const hasChildren = item.children && item.children.length > 0
              const isExpanded = hasChildren && (expandedMenu === item.label.toLowerCase() || active)

              return (
                <div key={item.href}>
                  <Link
                    href={hasChildren ? "#" : item.href}
                    onClick={(e) => {
                      if (hasChildren) {
                        e.preventDefault()
                        setExpandedMenu(isExpanded ? null : item.label.toLowerCase())
                      } else {
                        onClose()
                      }
                    }}
                    className={cn(
                      "flex items-center gap-3 rounded-md px-3 py-2.5 text-sm font-medium transition-colors",
                      active
                        ? "bg-secondary text-primary"
                        : "text-muted-foreground hover:bg-secondary hover:text-foreground",
                    )}
                  >
                    <item.icon className={cn(
                      "h-5 w-5 shrink-0",
                      active ? "text-primary" : "text-muted-foreground"
                    )} />
                    <span className="flex-1">{item.label}</span>
                    {hasChildren && (
                      <ChevronRight className={cn(
                        "h-3 w-3 transition-transform",
                        isExpanded && "rotate-90"
                      )} />
                    )}
                  </Link>

                  {/* Children */}
                  {hasChildren && isExpanded && (
                    <div className="ml-6 mt-1 space-y-0.5">
                      {item.children!.map((child) => (
                        <Link
                          key={child.href}
                          href={child.href}
                          onClick={onClose}
                          className={cn(
                            "flex items-center px-3 py-1.5 text-[12px] font-medium rounded-md transition-colors",
                            pathname === child.href
                              ? "text-primary bg-secondary"
                              : "text-muted-foreground hover:text-foreground"
                          )}
                        >
                          {child.label}
                        </Link>
                      ))}
                    </div>
                  )}
                </div>
              )
            })}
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
        </div>
      </aside>
    </>
  )
}
