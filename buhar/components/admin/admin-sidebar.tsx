"use client"

import Link from "next/link"
import { usePathname } from "next/navigation"
import { cn } from "@/lib/utils"
import {
  LayoutDashboard,
  Package,
  ShoppingCart,
  Users,
  Settings,
  BarChart3,
  Tag,
  LogOut,
  ChevronLeft,
  Ticket,
  Bell,
} from "lucide-react"
import { Button } from "@/components/ui/button"

const menuItems = [
  {
    title: "Genel Bakış",
    href: "/admin",
    icon: LayoutDashboard,
  },
  {
    title: "Ürünler",
    href: "/admin/urunler",
    icon: Package,
  },
  {
    title: "Siparişler",
    href: "/admin/siparisler",
    icon: ShoppingCart,
  },
  {
    title: "Kategoriler",
    href: "/admin/kategoriler",
    icon: Tag,
  },
  {
    title: "Müşteriler",
    href: "/admin/musteriler",
    icon: Users,
  },
  {
    title: "Kuponlar",
    href: "/admin/kuponlar",
    icon: Ticket,
  },
  {
    title: "Bildirimler",
    href: "/admin/bildirimler",
    icon: Bell,
  },
  {
    title: "Raporlar",
    href: "/admin/raporlar",
    icon: BarChart3,
  },
  {
    title: "Ayarlar",
    href: "/admin/ayarlar",
    icon: Settings,
  },
]

export function AdminSidebar() {
  const pathname = usePathname()

  return (
    <aside className="fixed left-0 top-0 z-40 h-screen w-64 border-r border-border bg-sidebar">
      <div className="flex h-full flex-col">
        {/* Logo */}
        <div className="flex h-16 items-center justify-between border-b border-sidebar-border px-4">
          <Link href="/admin" className="flex items-center gap-2">
            <div className="flex h-8 w-8 items-center justify-center rounded-lg bg-sidebar-primary">
              <span className="text-sm font-bold text-sidebar-primary-foreground">V</span>
            </div>
            <span className="text-lg font-bold text-sidebar-foreground">Hallowen</span>
          </Link>
        </div>

        {/* Navigation */}
        <nav className="flex-1 overflow-y-auto p-4">
          <ul className="space-y-1">
            {menuItems.map((item) => {
              const isActive = pathname === item.href
              return (
                <li key={item.href}>
                  <Link
                    href={item.href}
                    className={cn(
                      "flex items-center gap-3 rounded-lg px-3 py-2 text-sm font-medium transition-colors",
                      isActive
                        ? "bg-sidebar-accent text-sidebar-accent-foreground"
                        : "text-sidebar-foreground/70 hover:bg-sidebar-accent hover:text-sidebar-accent-foreground",
                    )}
                  >
                    <item.icon className="h-5 w-5" />
                    {item.title}
                  </Link>
                </li>
              )
            })}
          </ul>
        </nav>

        {/* Footer */}
        <div className="border-t border-sidebar-border p-4">
          <Link href="/">
            <Button variant="ghost" className="w-full justify-start text-sidebar-foreground/70">
              <ChevronLeft className="mr-2 h-4 w-4" />
              Mağazaya Dön
            </Button>
          </Link>
          <Button variant="ghost" className="w-full justify-start text-sidebar-foreground/70 mt-1">
            <LogOut className="mr-2 h-4 w-4" />
            Çıkış Yap
          </Button>
        </div>
      </div>
    </aside>
  )
}
