"use client"

import Link from "next/link"
import { useState, useEffect, useRef } from "react"
import { ShoppingCart, Menu, X, Search, ChevronDown, Heart, BarChart3, User as UserIcon, Bell, LogOut, Package, Settings } from "lucide-react"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Badge } from "@/components/ui/badge"
import { DropdownMenu, DropdownMenuContent, DropdownMenuItem, DropdownMenuTrigger, DropdownMenuSeparator } from "@/components/ui/dropdown-menu"
import { useCart } from "@/lib/cart-context"
import { useFavorites } from "@/lib/favorites-context"
import { useCompare } from "@/lib/compare-context"
import { useSiteConfig } from "@/lib/site-config-context"
import type { Product, Category } from "@/lib/data"
import { ThemeToggle } from "@/components/theme-toggle"
import { createClient } from "@/lib/supabase/client"
import type { User } from "@supabase/supabase-js"

import Fuse from "fuse.js"

export function Header() {
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false)
  const [searchQuery, setSearchQuery] = useState("")
  const [searchResults, setSearchResults] = useState<Partial<Product>[]>([])
  const [showSearch, setShowSearch] = useState(false)
  const [categories, setCategories] = useState<Category[]>([])
  const [searchIndex, setSearchIndex] = useState<Partial<Product>[]>([])

  const [user, setUser] = useState<User | null>(null)
  const [unreadNotifications, setUnreadNotifications] = useState(0)
  const searchRef = useRef<HTMLDivElement>(null)

  const { totalItems } = useCart()
  const { favorites } = useFavorites()
  const { compareList } = useCompare()
  const siteConfig = useSiteConfig()

  // Initialize Fuse instance
  const fuse = new Fuse(searchIndex, {
    keys: ['name', 'category', 'brand.name'],
    threshold: 0.3, // 0.0 = exact match, 1.0 = match anything
    includeScore: true
  })

  // Fetch categories and search index
  useEffect(() => {
    async function loadData() {
      try {
        const [categoriesRes, searchIndexRes] = await Promise.all([
          fetch('/api/categories'),
          fetch('/api/search-index')
        ])

        if (categoriesRes.ok) {
          const categoriesData = await categoriesRes.json()
          setCategories(categoriesData)
        }

        if (searchIndexRes.ok) {
          const indexData = await searchIndexRes.json()
          setSearchIndex(indexData)
        }
      } catch (error) {
        console.error('Error fetching header data:', error)
      }
    }
    loadData()
  }, [])

  // Instant Search with Fuse.js
  useEffect(() => {
    if (searchQuery.length > 1) {
      if (searchIndex.length > 0) {
        // Client-side fuzzy search
        const results = fuse.search(searchQuery)
        setSearchResults(results.map(r => r.item).slice(0, 5))
        setShowSearch(true)
      } else {
        // Fallback to server search if index not ready (should generally be ready)
        // Or simply wait.
      }
    } else {
      setSearchResults([])
      setShowSearch(false)
    }
  }, [searchQuery, searchIndex])

  // Close search on click outside
  useEffect(() => {
    const handleClickOutside = (e: MouseEvent) => {
      if (searchRef.current && !searchRef.current.contains(e.target as Node)) {
        setShowSearch(false)
      }
    }
    document.addEventListener("mousedown", handleClickOutside)
    return () => document.removeEventListener("mousedown", handleClickOutside)
  }, [])

  // Auth state listener + notification polling
  useEffect(() => {
    const supabase = createClient()

    const fetchUser = async () => {
      const { data: { user } } = await supabase.auth.getUser()
      setUser(user)

      if (user) {
        // Fetch unread notification count
        const { count } = await supabase
          .from('notifications')
          .select('*', { count: 'exact', head: true })
          .eq('user_id', user.id)
          .eq('is_read', false)

        setUnreadNotifications(count || 0)
      }
    }

    fetchUser()

    // Set up polling every 60 seconds for notifications
    const pollingInterval = setInterval(() => {
      fetchUser()
    }, 60000)

    const { data: { subscription } } = supabase.auth.onAuthStateChange((event, session) => {
      setUser(session?.user ?? null)
    })

    return () => {
      subscription.unsubscribe()
      clearInterval(pollingInterval)
    }
  }, [])

  const handleSignOut = async () => {
    const supabase = createClient()
    await supabase.auth.signOut()
    setUser(null)
    window.location.href = '/'
  }

  return (
    <header className="sticky top-0 z-50 w-full border-b border-border bg-background/95 backdrop-blur supports-[backdrop-filter]:bg-background/60">
      <div className="container mx-auto px-4">
        <div className="flex h-16 items-center justify-between">
          {/* Logo */}
          <Link href="/" className="flex items-center gap-2">
            <img src="/android-chrome-192x192.png" alt="HLW Likit" className="w-10 h-10" />
            <span className="text-xl font-bold text-foreground">{siteConfig.name}</span>
          </Link>

          {/* Desktop Navigation */}
          <nav className="hidden items-center gap-6 lg:flex">
            <Link href="/" className="text-sm font-medium text-foreground hover:text-primary transition-colors">
              Ana Sayfa
            </Link>
            <DropdownMenu>
              <DropdownMenuTrigger className="flex items-center gap-1 text-sm font-medium text-foreground hover:text-primary transition-colors">
                Kategoriler <ChevronDown className="h-4 w-4" />
              </DropdownMenuTrigger>
              <DropdownMenuContent align="center" className="w-48">
                {categories.map((category) => (
                  <DropdownMenuItem key={category.id} asChild>
                    <Link href={`/urunler?kategori=${category.slug}`}>{category.name}</Link>
                  </DropdownMenuItem>
                ))}
              </DropdownMenuContent>
            </DropdownMenu>
            <Link href="/urunler" className="text-sm font-medium text-foreground hover:text-primary transition-colors">
              Ürünler
            </Link>
            <Link
              href="/hakkimizda"
              className="text-sm font-medium text-foreground hover:text-primary transition-colors"
            >
              Hakkımızda
            </Link>
            <Link href="/blog" className="text-sm font-medium text-foreground hover:text-primary transition-colors">
              Blog
            </Link>
            <Link href="/iletisim" className="text-sm font-medium text-foreground hover:text-primary transition-colors">
              İletişim
            </Link>
          </nav>

          {/* Search and Actions */}
          <div className="flex items-center gap-2">
            <div className="hidden items-center gap-2 md:flex relative" ref={searchRef}>
              <div className="relative">
                <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
                <Input
                  placeholder="Ürün ara..."
                  className="w-64 pl-9 bg-secondary border-border"
                  value={searchQuery}
                  onChange={(e) => setSearchQuery(e.target.value)}
                  onFocus={() => searchQuery.length > 1 && setShowSearch(true)}
                />
              </div>

              {/* Search Suggestions Dropdown */}
              {showSearch && searchResults.length > 0 && (
                <div className="absolute top-full left-0 right-0 mt-2 bg-card border border-border rounded-lg shadow-lg overflow-hidden z-50">
                  {searchResults.map((product) => (
                    <Link
                      key={product.id}
                      href={`/urun/${product.slug || product.id}`}
                      className="flex items-center gap-3 p-3 hover:bg-secondary transition-colors"
                      onClick={() => {
                        setShowSearch(false)
                        setSearchQuery("")
                      }}
                    >
                      <div className="h-10 w-10 rounded bg-secondary overflow-hidden shrink-0">
                        <img
                          src={product.image || "/placeholder.svg"}
                          alt={product.name}
                          className="h-full w-full object-cover"
                        />
                      </div>
                      <div className="flex flex-col">
                        <span className="font-medium text-foreground">{product.name}</span>
                        <span className="text-xs text-muted-foreground">
                          {product.brand?.name ? `${product.brand.name} • ` : ''}
                          {typeof product.category === 'string' ? product.category : product.category?.name}
                        </span>
                      </div>
                      <span className="text-sm font-bold text-primary">₺{product.price}</span>
                    </Link>
                  ))}
                  <Link
                    href={`/urunler?arama=${searchQuery}`}
                    className="block p-3 text-center text-sm text-primary hover:bg-secondary transition-colors border-t border-border"
                    onClick={() => {
                      setShowSearch(false)
                      setSearchQuery("")
                    }}
                  >
                    Tüm sonuçları gör
                  </Link>
                </div>
              )}
            </div>

            <ThemeToggle />

            <Button variant="ghost" size="icon" className="hidden md:flex relative" asChild>
              <Link href="/favoriler">
                <Heart className="h-5 w-5" />
                {favorites.length > 0 && (
                  <Badge className="absolute -right-1 -top-1 h-5 w-5 rounded-full p-0 text-xs flex items-center justify-center bg-red-500 text-white">
                    {favorites.length}
                  </Badge>
                )}
              </Link>
            </Button>

            <Button variant="ghost" size="icon" className="hidden md:flex relative" asChild>
              <Link href="/karsilastir">
                <BarChart3 className="h-5 w-5" />
                {compareList.length > 0 && (
                  <Badge className="absolute -right-1 -top-1 h-5 w-5 rounded-full p-0 text-xs flex items-center justify-center bg-primary text-primary-foreground">
                    {compareList.length}
                  </Badge>
                )}
              </Link>
            </Button>

            {/* Notification Bell - only show when logged in */}
            {user && (
              <Button variant="ghost" size="icon" className="relative" asChild>
                <Link href="/hesabim/bildirimler">
                  <Bell className="h-5 w-5" />
                  {unreadNotifications > 0 && (
                    <Badge className="absolute -right-1 -top-1 h-5 w-5 rounded-full p-0 text-xs flex items-center justify-center bg-red-500 text-white">
                      {unreadNotifications}
                    </Badge>
                  )}
                </Link>
              </Button>
            )}

            {/* User Profile Dropdown */}
            {user ? (
              <DropdownMenu>
                <DropdownMenuTrigger asChild>
                  <Button variant="ghost" size="icon" className="relative">
                    <div className="h-8 w-8 rounded-full bg-primary/10 flex items-center justify-center">
                      <span className="text-sm font-medium text-primary">
                        {user.user_metadata?.full_name?.[0]?.toUpperCase() || user.email?.[0]?.toUpperCase()}
                      </span>
                    </div>
                  </Button>
                </DropdownMenuTrigger>
                <DropdownMenuContent align="end" className="w-56">
                  <div className="px-3 py-2">
                    <p className="text-sm font-medium">{user.user_metadata?.full_name || 'Kullanıcı'}</p>
                    <p className="text-xs text-muted-foreground">{user.email}</p>
                  </div>
                  <DropdownMenuSeparator />
                  <DropdownMenuItem asChild>
                    <Link href="/hesabim" className="cursor-pointer">
                      <UserIcon className="mr-2 h-4 w-4" />
                      Hesabım
                    </Link>
                  </DropdownMenuItem>
                  <DropdownMenuItem asChild>
                    <Link href="/hesabim/siparislerim" className="cursor-pointer">
                      <Package className="mr-2 h-4 w-4" />
                      Siparişlerim
                    </Link>
                  </DropdownMenuItem>
                  <DropdownMenuItem asChild>
                    <Link href="/hesabim/bildirimler" className="cursor-pointer">
                      <Bell className="mr-2 h-4 w-4" />
                      Bildirimler
                      {unreadNotifications > 0 && (
                        <Badge className="ml-auto bg-red-500 text-white">{unreadNotifications}</Badge>
                      )}
                    </Link>
                  </DropdownMenuItem>
                  <DropdownMenuSeparator />
                  <DropdownMenuItem onClick={handleSignOut} className="text-red-500 cursor-pointer">
                    <LogOut className="mr-2 h-4 w-4" />
                    Çıkış Yap
                  </DropdownMenuItem>
                </DropdownMenuContent>
              </DropdownMenu>
            ) : (
              <Button variant="ghost" size="icon" asChild>
                <Link href="/giris">
                  <UserIcon className="h-5 w-5" />
                </Link>
              </Button>
            )}

            <Button variant="ghost" size="icon" className="relative" asChild>
              <Link href="/sepet">
                <ShoppingCart className="h-5 w-5" />
                {totalItems > 0 && (
                  <Badge className="absolute -right-1 -top-1 h-5 w-5 rounded-full p-0 text-xs flex items-center justify-center bg-primary text-primary-foreground">
                    {totalItems}
                  </Badge>
                )}
              </Link>
            </Button>

            {/* Mobile Menu Button */}
            <Button
              variant="ghost"
              size="icon"
              className="lg:hidden"
              onClick={() => setMobileMenuOpen(!mobileMenuOpen)}
            >
              {mobileMenuOpen ? <X className="h-5 w-5" /> : <Menu className="h-5 w-5" />}
            </Button>
          </div>
        </div>

        {/* Mobile Menu */}
        {mobileMenuOpen && (
          <div className="border-t border-border py-4 lg:hidden">
            <div className="mb-4">
              <div className="relative">
                <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
                <Input
                  placeholder="Ürün ara..."
                  className="w-full pl-9 bg-secondary border-border"
                  value={searchQuery}
                  onChange={(e) => setSearchQuery(e.target.value)}
                />
              </div>
            </div>
            <nav className="flex flex-col gap-3">
              <Link
                href="/"
                className="text-sm font-medium text-foreground hover:text-primary"
                onClick={() => setMobileMenuOpen(false)}
              >
                Ana Sayfa
              </Link>
              <Link
                href="/urunler"
                className="text-sm font-medium text-foreground hover:text-primary"
                onClick={() => setMobileMenuOpen(false)}
              >
                Ürünler
              </Link>
              {categories.map((category) => (
                <Link
                  key={category.id}
                  href={`/urunler?kategori=${category.slug}`}
                  className="pl-4 text-sm text-muted-foreground hover:text-primary"
                  onClick={() => setMobileMenuOpen(false)}
                >
                  {category.name}
                </Link>
              ))}
              <Link
                href="/favoriler"
                className="text-sm font-medium text-foreground hover:text-primary"
                onClick={() => setMobileMenuOpen(false)}
              >
                Favorilerim ({favorites.length})
              </Link>
              <Link
                href="/karsilastir"
                className="text-sm font-medium text-foreground hover:text-primary"
                onClick={() => setMobileMenuOpen(false)}
              >
                Karşılaştır ({compareList.length})
              </Link>
              <Link
                href="/hakkimizda"
                className="text-sm font-medium text-foreground hover:text-primary"
                onClick={() => setMobileMenuOpen(false)}
              >
                Hakkımızda
              </Link>
              <Link
                href="/blog"
                className="text-sm font-medium text-foreground hover:text-primary"
                onClick={() => setMobileMenuOpen(false)}
              >
                Blog
              </Link>
              <Link
                href="/iletisim"
                className="text-sm font-medium text-foreground hover:text-primary"
                onClick={() => setMobileMenuOpen(false)}
              >
                İletişim
              </Link>
            </nav>
          </div>
        )}
      </div>
    </header>
  )
}
