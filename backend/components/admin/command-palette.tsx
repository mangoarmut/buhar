"use client"

import * as React from "react"
import { useRouter } from "next/navigation"
import { 
  Package, 
  ShoppingCart, 
  Users, 
  Settings, 
  Palette, 
  Ticket, 
  LayoutDashboard,
  Search,
  Truck,
  Tag
} from "lucide-react"
import {
  CommandDialog,
  CommandEmpty,
  CommandGroup,
  CommandInput,
  CommandItem,
  CommandList,
  CommandSeparator,
} from "@/components/ui/command"

const navigationItems = [
  { href: "/dashboard", label: "Gösterge Paneli", icon: LayoutDashboard, shortcut: "G D" },
  { href: "/dashboard/products", label: "Ürünler", icon: Package, shortcut: "G P" },
  { href: "/dashboard/orders", label: "Siparişler", icon: ShoppingCart, shortcut: "G O" },
  { href: "/dashboard/customers", label: "Müşteriler", icon: Users, shortcut: "G C" },
  { href: "/dashboard/attributes", label: "Özellikler", icon: Palette, shortcut: "G A" },
  { href: "/dashboard/coupons", label: "Kuponlar", icon: Ticket, shortcut: "G K" },
  { href: "/dashboard/discounts", label: "İndirimler", icon: Tag, shortcut: "G I" },
  { href: "/dashboard/shipments", label: "Kargo", icon: Truck, shortcut: "G S" },
  { href: "/dashboard/settings", label: "Ayarlar", icon: Settings, shortcut: "G ," },
]

const quickActions = [
  { label: "Yeni Ürün Oluştur", href: "/dashboard/products/new", icon: Package },
  { label: "Siparişleri Görüntüle", href: "/dashboard/orders", icon: ShoppingCart },
  { label: "Müşteri Ara", href: "/dashboard/customers", icon: Users },
]

export function CommandPalette() {
  const [open, setOpen] = React.useState(false)
  const router = useRouter()

  React.useEffect(() => {
    const down = (e: KeyboardEvent) => {
      if (e.key === "k" && (e.metaKey || e.ctrlKey)) {
        e.preventDefault()
        setOpen((open) => !open)
      }
    }

    document.addEventListener("keydown", down)
    return () => document.removeEventListener("keydown", down)
  }, [])

  const runCommand = React.useCallback((command: () => void) => {
    setOpen(false)
    command()
  }, [])

  return (
    <CommandDialog open={open} onOpenChange={setOpen}>
      <CommandInput placeholder="Aramak veya gitmek için yazın..." />
      <CommandList>
        <CommandEmpty>Sonuç bulunamadı.</CommandEmpty>
        
        <CommandGroup heading="Hızlı İşlemler">
          {quickActions.map((action) => (
            <CommandItem
              key={action.href}
              onSelect={() => runCommand(() => router.push(action.href))}
            >
              <action.icon className="mr-2 h-4 w-4" />
              <span>{action.label}</span>
            </CommandItem>
          ))}
        </CommandGroup>
        
        <CommandSeparator />
        
        <CommandGroup heading="Navigasyon">
          {navigationItems.map((item) => (
            <CommandItem
              key={item.href}
              onSelect={() => runCommand(() => router.push(item.href))}
            >
              <item.icon className="mr-2 h-4 w-4" />
              <span>{item.label}</span>
              <span className="ml-auto text-xs text-muted-foreground">{item.shortcut}</span>
            </CommandItem>
          ))}
        </CommandGroup>
      </CommandList>
    </CommandDialog>
  )
}
