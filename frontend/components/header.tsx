"use client"

import Link from "next/link"
import { useState, useEffect, useRef } from "react"
import { ShoppingCart, Menu, X, Search, Heart, BarChart3, User as UserIcon, Bell, LogOut, Package } from "lucide-react"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Badge } from "@/components/ui/badge"

import { DropdownMenu, DropdownMenuContent, DropdownMenuItem, DropdownMenuTrigger, DropdownMenuSeparator } from "@/components/ui/dropdown-menu"
import {
  NavigationMenu,
  NavigationMenuContent,
  NavigationMenuItem,
  NavigationMenuLink,
  NavigationMenuList,
  NavigationMenuTrigger,
  navigationMenuTriggerStyle,
} from "@/components/ui/navigation-menu"
import { useCart } from "@/lib/cart-context"
import { useFavorites } from "@/lib/favorites-context"
import { useCompare } from "@/lib/compare-context"
import { useNotifications } from "@/lib/notification-context"
import { useSiteConfig } from "@/lib/site-config-context"
import type { Product, Category } from "@/lib/data"
import { ThemeToggle } from "@/components/theme-toggle"
import { createClient } from "@/lib/supabase/client"
import type { User, AuthChangeEvent, Session } from "@supabase/supabase-js"

// --- EXTRACTED COMPONENTS TO FIX FOCUS LOSS ---

const SearchBar = ({
  className = "",
  searchQuery,
  setSearchQuery,
  showSearch,
  setShowSearch,
  searchResults
}: {
  className?: string
  searchQuery: string
  setSearchQuery: (q: string) => void
  showSearch: boolean
  setShowSearch: (s: boolean) => void
  searchResults: Partial<Product>[]
}) => {
  const searchRef = useRef<HTMLDivElement>(null)

  // Use local click outside listener inside this component
  useEffect(() => {
    const handleClickOutside = (e: MouseEvent) => {
      if (searchRef.current && !searchRef.current.contains(e.target as Node)) {
        setShowSearch(false)
      }
    }
    document.addEventListener("mousedown", handleClickOutside)
    return () => document.removeEventListener("mousedown", handleClickOutside)
  }, [setShowSearch])

  return (
    <div className={`hidden items-center gap-2 md:flex relative ${className}`} ref={searchRef}>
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
          {searchResults.map((product: any) => (
            <Link
              key={product.id}
              href={`/urun/${product.slug || product.id}`}
              className="flex items-center gap-3 p-3 hover:bg-secondary transition-colors"
              onClick={() => { setShowSearch(false); setSearchQuery("") }}
            >
              <div className="h-10 w-10 rounded bg-secondary overflow-hidden shrink-0">
                <img src={(product as any).image_url || product.image || "/placeholder.svg"} alt={product.name} className="h-full w-full object-cover" />
              </div>
              <div className="flex flex-col flex-1 min-w-0">
                <span className="font-medium text-foreground truncate">{product.name}</span>
                <span className="text-xs text-muted-foreground">{typeof product.category === 'object' ? product.category?.name : (product.category || '')}</span>
              </div>
              <span className="text-sm font-bold text-primary shrink-0">₺{product.price}</span>
            </Link>
          ))}
        </div>
      )}
    </div>
  )
}

const HeaderActions = ({
  user,
  handleSignOut,
  mobileMenuOpen,
  setMobileMenuOpen
}: {
  user: User | null
  handleSignOut: () => void
  mobileMenuOpen: boolean
  setMobileMenuOpen: (o: boolean) => void
}) => {
  // Hooks called internally
  const { totalItems } = useCart()
  const { favorites } = useFavorites()
  const { compareList } = useCompare()
  const { unreadCount } = useNotifications()

  return (
    <div className="flex items-center gap-2">
      <ThemeToggle />

      {/* Favoriler */}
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

      {/* Karşılaştırma */}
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

      {/* Bildirimler */}
      {user && (
        <Button variant="ghost" size="icon" className="relative" asChild>
          <Link href="/hesabim/bildirimler">
            <Bell className="h-5 w-5" />
            {unreadCount > 0 && (
              <Badge className="absolute -right-1 -top-1 h-5 w-5 rounded-full p-0 text-xs flex items-center justify-center bg-red-500 text-white">
                {unreadCount}
              </Badge>
            )}
          </Link>
        </Button>
      )}

      {/* Kullanıcı Menüsü */}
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
                {unreadCount > 0 && (
                  <Badge className="ml-auto bg-red-500 text-white">{unreadCount}</Badge>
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

      {/* Sepet */}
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

      <Button variant="ghost" size="icon" className="lg:hidden" onClick={() => setMobileMenuOpen(!mobileMenuOpen)}>
        {mobileMenuOpen ? <X className="h-5 w-5" /> : <Menu className="h-5 w-5" />}
      </Button>
    </div>
  )
}

// --- MAIN HEADER COMPONENT ---

export function Header() {
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false)
  const [searchQuery, setSearchQuery] = useState("")
  const [searchResults, setSearchResults] = useState<Partial<Product>[]>([])
  const [showSearch, setShowSearch] = useState(false)
  const [categories, setCategories] = useState<Category[]>([])
  const [user, setUser] = useState<User | null>(null)

  const siteConfig = useSiteConfig()

  // Fetch categories with sessionStorage caching (5 min TTL)
  useEffect(() => {
    async function loadData() {
      const CACHE_KEY = 'hlw_categories_cache'
      const CACHE_TTL = 5 * 60 * 1000 // 5 minutes

      try {
        // Check sessionStorage cache first
        const cached = sessionStorage.getItem(CACHE_KEY)
        if (cached) {
          const { data, timestamp } = JSON.parse(cached)
          if (Date.now() - timestamp < CACHE_TTL) {
            setCategories(data)
            return // Use cache, skip API call
          }
        }

        // Fetch from API if no valid cache
        const categoriesRes = await fetch('/api/categories')

        if (categoriesRes.ok) {
          const categoriesData = await categoriesRes.json()
          setCategories(categoriesData)

          // Save to sessionStorage
          sessionStorage.setItem(CACHE_KEY, JSON.stringify({
            data: categoriesData,
            timestamp: Date.now()
          }))
        }
      } catch (error) {
        console.error('Error fetching header data:', error)
      }
    }
    loadData()
  }, [])

  // Server-Side Search with 500ms debounce (optimized from 300ms)
  useEffect(() => {
    if (searchQuery.length > 1) {
      const timeoutId = setTimeout(async () => {
        try {
          const res = await fetch(`/api/search?q=${encodeURIComponent(searchQuery)}`)
          if (res.ok) {
            const results = await res.json()
            setSearchResults(results)
            setShowSearch(true)
          }
        } catch (e) {
          console.error('Search error:', e)
        }
      }, 500) // Increased from 300ms to reduce API calls
      return () => clearTimeout(timeoutId)
    } else {
      setSearchResults([])
      setShowSearch(false)
    }
  }, [searchQuery])


  // Click outside listener removed from here as SearchBar handles its own

  // Auth state listener + notification polling
  useEffect(() => {
    const supabase = createClient()

    const fetchUser = async () => {
      const { data: { user } } = await supabase.auth.getUser()
      setUser(user)
    }

    fetchUser()

    const { data: { subscription } } = supabase.auth.onAuthStateChange((event: AuthChangeEvent, session: Session | null) => {
      setUser(session?.user ?? null)
    })

    return () => {
      subscription.unsubscribe()
    }
  }, [])

  const handleSignOut = async () => {
    const supabase = createClient()
    await supabase.auth.signOut()
    setUser(null)
    window.location.href = '/'
  }

  const headerStyle = siteConfig.themeConfig?.layout?.header_style || 'default'
  const largeLogo = siteConfig.themeConfig?.layout?.large_logo

  const Logo = ({ size = 'normal' }: { size?: 'normal' | 'large' }) => {
    if (largeLogo) {
      return (
        <Link href="/" className="flex items-center">
          <img
            src={largeLogo}
            alt={siteConfig.name}
            className={`${size === 'large' ? "h-16" : "h-12"} w-auto object-contain`}
          />
        </Link>
      )
    }
    return (
      <Link href="/" className="flex items-center gap-3">
        <img
          src={siteConfig.logo || "/android-chrome-192x192.png"}
          alt={siteConfig.name}
          className={`${size === 'large' ? "w-14 h-14" : "w-12 h-12"} object-contain rounded-lg`}
        />
        <span className={`${size === 'large' ? 'text-2xl' : 'text-xl'} font-bold text-foreground`}>{siteConfig.name}</span>
      </Link>
    )
  }

  // Common Nav Links
  const NavLinks = () => {
    const rootCategories = categories.filter(c => !c.parentId);
    const getChildren = (id: string) => categories.filter(c => c.parentId === id);

    return (
      <NavigationMenu>
        <NavigationMenuList>
          <NavigationMenuItem>
            <NavigationMenuLink asChild>
              <Link href="/" className={navigationMenuTriggerStyle()}>
                Ana Sayfa
              </Link>
            </NavigationMenuLink>
          </NavigationMenuItem>

          {/* Dynamic Category Tree */}
          {rootCategories.map(root => {
            const children = getChildren(root.id);
            if (children.length > 0) {
              return (
                <NavigationMenuItem key={root.id}>
                  <NavigationMenuTrigger>{root.name}</NavigationMenuTrigger>
                  <NavigationMenuContent>
                    <ul className="grid w-[400px] gap-3 p-4 md:w-[500px] md:grid-cols-2 lg:w-[600px]">
                      {/* Root Category Header/Link */}
                      <li className="row-span-3 col-span-1">
                        <NavigationMenuLink asChild>
                          <Link
                            className="flex h-full w-full select-none flex-col justify-end rounded-md bg-gradient-to-b from-muted/50 to-muted p-6 no-underline outline-none focus:shadow-md"
                            href={`/urunler?kategori=${root.slug}`}
                          >
                            <div className="mb-2 mt-4 text-lg font-medium">
                              Tüm {root.name}
                            </div>
                            <p className="text-sm leading-tight text-muted-foreground">
                              {root.description || `${root.name} ürünlerini inceleyin.`}
                            </p>
                          </Link>
                        </NavigationMenuLink>
                      </li>
                      {children.map(child => (
                        <li key={child.id}>
                          <NavigationMenuLink asChild>
                            <Link
                              href={`/urunler?kategori=${child.slug}`}
                              className="block select-none space-y-1 rounded-md p-3 leading-none no-underline outline-none transition-colors hover:bg-accent hover:text-accent-foreground focus:bg-accent focus:text-accent-foreground"
                            >
                              <div className="text-sm font-medium leading-none">{child.name}</div>
                            </Link>
                          </NavigationMenuLink>
                        </li>
                      ))}
                    </ul>
                  </NavigationMenuContent>
                </NavigationMenuItem>
              )
            }
            return null;
          })}

          {/* Single "Kategoriler" Mega Menu Option */}
          <NavigationMenuItem>
            <NavigationMenuTrigger>Kategoriler</NavigationMenuTrigger>
            <NavigationMenuContent>
              <ul className="grid w-[400px] gap-3 p-4 md:w-[600px] md:grid-cols-3 lg:w-[800px]">
                {rootCategories.map((root) => {
                  const children = getChildren(root.id);
                  return (
                    <li key={root.id} className="row-span-1 group">
                      <Link href={`/urunler?kategori=${root.slug}`} className="block mb-2 text-sm font-bold text-foreground hover:text-primary">
                        {root.name}
                      </Link>
                      {children.length > 0 && (
                        <ul className="space-y-1">
                          {children.slice(0, 5).map(child => (
                            <li key={child.id}>
                              <Link href={`/urunler?kategori=${child.slug}`} className="text-sm text-muted-foreground hover:text-foreground">
                                {child.name}
                              </Link>
                            </li>
                          ))}
                          {children.length > 5 && (
                            <li><Link href={`/urunler?kategori=${root.slug}`} className="text-xs text-primary underline">Tümünü Gör</Link></li>
                          )}
                        </ul>
                      )}
                    </li>
                  )
                })}
              </ul>
            </NavigationMenuContent>
          </NavigationMenuItem>

          <NavigationMenuItem>
            <NavigationMenuLink asChild>
              <Link href="/urunler" className={navigationMenuTriggerStyle()}>
                Tüm Ürünler
              </Link>
            </NavigationMenuLink>
          </NavigationMenuItem>
          <NavigationMenuItem>
            <NavigationMenuLink asChild>
              <Link href="/hakkimizda" className={navigationMenuTriggerStyle()}>
                Hakkımızda
              </Link>
            </NavigationMenuLink>
          </NavigationMenuItem>
          <NavigationMenuItem>
            <NavigationMenuLink asChild>
              <Link href="/iletisim" className={navigationMenuTriggerStyle()}>
                İletişim
              </Link>
            </NavigationMenuLink>
          </NavigationMenuItem>
        </NavigationMenuList>
      </NavigationMenu>
    )
  }

  // Secondary Nav for Centered Layout
  const BottomNav = () => (
    <div className="hidden lg:flex justify-center py-3 border-t border-border">
      <NavLinks />
    </div>
  )

  return (
    <header className="sticky top-0 z-50 w-full border-b border-border bg-background/95 backdrop-blur supports-[backdrop-filter]:bg-background/60">

      {/* === CENTERED LAYOUT (Luxury / Magazine Style) === */}
      {headerStyle === 'centered' && (
        <div className="flex flex-col w-full">
          <div className="container mx-auto px-4 h-20 flex items-center justify-between relative">
            <div className="flex-1 flex justify-start items-center">
              <Button variant="ghost" size="icon" className="lg:hidden mr-2" onClick={() => setMobileMenuOpen(!mobileMenuOpen)}>
                <Menu className="h-6 w-6" />
              </Button>
              <div className="hidden lg:block w-64">
                <SearchBar
                  searchQuery={searchQuery}
                  setSearchQuery={setSearchQuery}
                  showSearch={showSearch}
                  setShowSearch={setShowSearch}
                  searchResults={searchResults}
                />
              </div>
            </div>

            <div className="absolute left-1/2 top-1/2 -translate-x-1/2 -translate-y-1/2">
              <Logo size="large" />
            </div>

            <div className="flex-1 flex justify-end items-center gap-2">
              <HeaderActions
                user={user}
                handleSignOut={handleSignOut}
                mobileMenuOpen={mobileMenuOpen}
                setMobileMenuOpen={setMobileMenuOpen}
              />
            </div>
          </div>
          <BottomNav />
        </div>
      )}

      {/* === MINIMAL LAYOUT (Search Focused / Marketplace Style) === */}
      {headerStyle === 'minimal' && (
        <div className="container mx-auto px-4 h-16 flex items-center gap-4 justify-between">
          <div className="shrink-0">
            <Logo />
          </div>

          <div className="flex-1 max-w-2xl hidden md:block px-4">
            <div className="relative group">
              <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                <Search className="h-4 w-4 text-muted-foreground group-focus-within:text-primary transition-colors" />
              </div>
              <Input
                placeholder="Aradığınız ürün nedir?"
                className="w-full pl-10 bg-secondary/50 border-transparent focus:bg-background focus:border-primary transition-all rounded-full"
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
                onFocus={() => searchQuery.length > 1 && setShowSearch(true)}
              />
              {/* Reuse existing search dropdown logic if needed */}
              {showSearch && searchResults.length > 0 && (
                <div className="absolute top-full left-0 right-0 mt-2 bg-card border border-border rounded-lg shadow-xl overflow-hidden z-50">
                  {searchResults.map((product: any) => (
                    <Link key={product.id} href={`/urun/${product.slug || product.id}`} onClick={() => { setShowSearch(false); setSearchQuery("") }} className="flex items-center gap-3 p-3 hover:bg-secondary/50">
                      <img src={(product as any).image_url || product.image || "/placeholder.svg"} className="h-8 w-8 rounded object-cover" alt="" />
                      <div className="flex-1 min-w-0">
                        <div className="font-medium truncate">{product.name}</div>
                      </div>
                      <span className="font-bold text-primary">₺{product.price}</span>
                    </Link>
                  ))}
                </div>
              )}
            </div>
          </div>

          <div className="flex items-center gap-2 shrink-0">
            <div className="md:hidden">
              <Button variant="ghost" size="icon" onClick={() => setShowSearch(!showSearch)}><Search className="h-5 w-5" /></Button>
            </div>
            <HeaderActions
              user={user}
              handleSignOut={handleSignOut}
              mobileMenuOpen={mobileMenuOpen}
              setMobileMenuOpen={setMobileMenuOpen}
            />
            <Button variant="ghost" size="icon" className="lg:hidden ml-1" onClick={() => setMobileMenuOpen(!mobileMenuOpen)}>
              <Menu className="h-5 w-5" />
            </Button>
          </div>
        </div>
      )}

      {/* === DEFAULT LAYOUT (Classic E-commerce) === */}
      {headerStyle === 'default' && (
        <div className="container mx-auto px-4 h-16 flex items-center justify-between">
          <div className="flex items-center gap-4 min-w-0 flex-1">
            <div className="shrink-0">
              <Logo />
            </div>
            <div className="hidden lg:block overflow-hidden">
              <NavLinks />
            </div>
          </div>

          <div className="flex items-center gap-2 shrink-0">
            <div className="hidden xl:block w-64">
              <SearchBar
                searchQuery={searchQuery}
                setSearchQuery={setSearchQuery}
                showSearch={showSearch}
                setShowSearch={setShowSearch}
                searchResults={searchResults}
              />
            </div>
            <HeaderActions
              user={user}
              handleSignOut={handleSignOut}
              mobileMenuOpen={mobileMenuOpen}
              setMobileMenuOpen={setMobileMenuOpen}
            />
          </div>
        </div>
      )}

      {/* Mobile Search Bar (Expanded for Minimal/Default if needed) */}
      {headerStyle === 'minimal' && showSearch && (
        <div className="md:hidden px-4 pb-4 animate-in slide-in-from-top-1">
          <Input
            autoFocus
            placeholder="Ürün ara..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
          />
        </div>
      )}

      {/* Mobile Menu Overlay (Shared) */}
      {mobileMenuOpen && (
        <div className="border-t border-border py-4 lg:hidden animate-in slide-in-from-top-2 bg-background">
          <div className="container px-4">
            <div className="mb-4 relative">
              <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
              <Input placeholder="Mobil arama..." className="w-full pl-9" value={searchQuery} onChange={e => setSearchQuery(e.target.value)} />
            </div>
            <nav className="grid gap-2">
              <Link href="/" className="px-2 py-2 hover:bg-secondary rounded font-medium" onClick={() => setMobileMenuOpen(false)}>Ana Sayfa</Link>
              <Link href="/urunler" className="px-2 py-2 hover:bg-secondary rounded font-medium" onClick={() => setMobileMenuOpen(false)}>Ürünler</Link>
              <div className="px-2 py-2 font-medium text-muted-foreground text-sm">Kategoriler</div>

              {categories.filter(c => !c.parentId).map((root) => (
                <div key={root.id}>
                  <Link href={`/urunler?kategori=${root.slug}`} className="block px-4 py-2 hover:bg-secondary rounded font-medium text-sm" onClick={() => setMobileMenuOpen(false)}>
                    {root.name}
                  </Link>
                  {/* Children */}
                  {categories.filter(c => c.parentId === root.id).map(child => (
                    <Link key={child.id} href={`/urunler?kategori=${child.slug}`} className="block px-8 py-2 text-muted-foreground hover:text-foreground text-sm" onClick={() => setMobileMenuOpen(false)}>
                      - {child.name}
                    </Link>
                  ))}
                </div>
              ))}
              <div className="h-px bg-border my-2"></div>
              <Link href="/hakkimizda" className="px-2 py-2 hover:bg-secondary rounded font-medium" onClick={() => setMobileMenuOpen(false)}>Hakkımızda</Link>
              <Link href="/iletisim" className="px-2 py-2 hover:bg-secondary rounded font-medium" onClick={() => setMobileMenuOpen(false)}>İletişim</Link>
            </nav>
          </div>
        </div>
      )}
    </header>
  )
}
