"use client"

import Link from "next/link"
import { usePathname } from "next/navigation"
import {
    User as UserIcon,
    Package,
    Bell,
    MessageSquare,
    LogOut,
    Menu,
    X
} from "lucide-react"
import { Button } from "@/components/ui/button"

interface AccountSidebarProps {
    user: any
    orderCount: number
    unreadNotifications: number
    unreadMessages?: number
    sidebarOpen: boolean
    setSidebarOpen: (open: boolean) => void
    onSignOut: () => void
}

export function AccountSidebar({
    user,
    orderCount,
    unreadNotifications,
    unreadMessages = 0,
    sidebarOpen,
    setSidebarOpen,
    onSignOut
}: AccountSidebarProps) {
    const pathname = usePathname()

    const menuItems = [
        { href: '/hesabim', icon: UserIcon, label: 'Dashboard', active: pathname === '/hesabim' },
        { href: '/hesabim/siparislerim', icon: Package, label: 'Siparişlerim', badge: orderCount, active: pathname?.startsWith('/hesabim/siparislerim') },
        { href: '/hesabim/bildirimler', icon: Bell, label: 'Bildirimler', badge: unreadNotifications, badgeColor: 'bg-red-500', active: pathname === '/hesabim/bildirimler' },
        { href: '/hesabim/mesajlarim', icon: MessageSquare, label: 'Mesajlarım', badge: unreadMessages, badgeColor: 'bg-blue-500', active: pathname === '/hesabim/mesajlarim' },
    ]

    return (
        <aside className={`lg:w-64 shrink-0 ${sidebarOpen ? 'block' : 'hidden lg:block'}`}>
            <div className="bg-card rounded-lg border border-border p-4 sticky top-24">
                {/* User Info */}
                <div className="flex items-center gap-3 pb-4 border-b border-border mb-4">
                    <div className="h-12 w-12 rounded-full bg-primary/10 flex items-center justify-center">
                        <span className="text-lg font-semibold text-primary">
                            {user?.user_metadata?.full_name?.[0]?.toUpperCase() || user?.email?.[0]?.toUpperCase()}
                        </span>
                    </div>
                    <div className="min-w-0">
                        <p className="font-semibold truncate">
                            {user?.user_metadata?.full_name || 'Kullanıcı'}
                        </p>
                        <p className="text-xs text-muted-foreground truncate">{user?.email}</p>
                    </div>
                </div>

                {/* Menu */}
                <nav className="space-y-1">
                    {menuItems.map((item) => (
                        <Link
                            key={item.href}
                            href={item.href}
                            onClick={() => setSidebarOpen(false)}
                            className={`flex items-center justify-between px-3 py-2.5 rounded-lg transition-colors ${item.active
                                    ? 'bg-primary/10 text-primary font-medium'
                                    : 'text-muted-foreground hover:bg-muted hover:text-foreground'
                                }`}
                        >
                            <div className="flex items-center gap-3">
                                <item.icon className="h-4 w-4" />
                                <span>{item.label}</span>
                            </div>
                            {item.badge !== undefined && item.badge > 0 && (
                                <span className={`px-2 py-0.5 text-xs font-medium rounded-full text-white ${item.badgeColor || 'bg-primary'}`}>
                                    {item.badge}
                                </span>
                            )}
                        </Link>
                    ))}

                    <div className="pt-4 mt-4 border-t border-border">
                        <button
                            onClick={onSignOut}
                            className="flex items-center gap-3 px-3 py-2.5 rounded-lg text-red-500 hover:bg-red-500/10 transition-colors w-full"
                        >
                            <LogOut className="h-4 w-4" />
                            <span>Çıkış Yap</span>
                        </button>
                    </div>
                </nav>
            </div>
        </aside>
    )
}
