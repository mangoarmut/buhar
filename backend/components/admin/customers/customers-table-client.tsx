"use client"

import { useState, useEffect, useCallback, useTransition } from "react"
import { useRouter, useSearchParams, usePathname } from "next/navigation"
import type { Customer } from "@/lib/types"
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table"
import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Skeleton } from "@/components/ui/skeleton"
import { DropdownMenu, DropdownMenuContent, DropdownMenuItem, DropdownMenuTrigger } from "@/components/ui/dropdown-menu"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"
import { MoreHorizontal, Eye, Search, Users, Mail, Phone, ChevronLeft, ChevronRight, ChevronUp, ChevronDown } from "lucide-react"
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar"
import Link from "next/link"
import { Card, CardContent } from "@/components/ui/card"

interface CustomersTableClientProps {
  customers: Customer[]
  totalCount: number
  currentPage: number
  totalPages: number
  limit: number
  currentQuery: string
  currentStatus: string
  currentSort: string
  currentOrder: string
}

export function CustomersTableClient({
  customers,
  totalCount,
  currentPage,
  totalPages,
  limit,
  currentQuery,
  currentStatus,
  currentSort,
  currentOrder,
}: CustomersTableClientProps) {
  const router = useRouter()
  const pathname = usePathname()
  const searchParams = useSearchParams()
  const [isPending, startTransition] = useTransition()

  const [searchInput, setSearchInput] = useState(currentQuery)

  // Debounce search
  useEffect(() => {
    const timer = setTimeout(() => {
      if (searchInput !== currentQuery) {
        updateURL({ q: searchInput, page: "1" })
      }
    }, 300)
    return () => clearTimeout(timer)
  }, [searchInput])

  const updateURL = useCallback(
    (updates: Record<string, string>) => {
      const params = new URLSearchParams(searchParams.toString())

      Object.entries(updates).forEach(([key, value]) => {
        if (value && value !== "all" && value !== "") {
          params.set(key, value)
        } else {
          params.delete(key)
        }
      })

      startTransition(() => {
        router.push(`${pathname}?${params.toString()}`)
      })
    },
    [searchParams, pathname, router],
  )

  const handleStatusFilter = (status: string) => {
    updateURL({ status, page: "1" })
  }

  const handleLimitChange = (newLimit: string) => {
    updateURL({ limit: newLimit, page: "1" })
  }

  const handlePageChange = (newPage: number) => {
    updateURL({ page: newPage.toString() })
  }

  const handleSort = (column: string) => {
    let newOrder = "asc"
    if (currentSort === column && currentOrder === "asc") {
      newOrder = "desc"
    }
    updateURL({ sort: column, order: newOrder, page: "1" })
  }

  const SortHeader = ({ column, label, className = "" }: { column: string; label: string; className?: string }) => (
    <TableHead
      className={`cursor-pointer hover:text-primary transition-colors ${className}`}
      onClick={() => handleSort(column)}
    >
      <div className="flex items-center gap-1">
        <span>{label}</span>
        {currentSort === column && (
          currentOrder === "asc"
            ? <ChevronUp className="h-3 w-3 text-primary" />
            : <ChevronDown className="h-3 w-3 text-primary" />
        )}
      </div>
    </TableHead>
  )

  const formatCurrency = (amount: number) => {
    return new Intl.NumberFormat("tr-TR", {
      style: "currency",
      currency: "TRY",
    }).format(amount)
  }

  const formatDate = (dateString: string) => {
    return new Date(dateString).toLocaleDateString("tr-TR", {
      day: "2-digit",
      month: "2-digit",
      year: "numeric",
    })
  }

  const TableSkeleton = () => (
    <>
      {Array.from({ length: limit }).map((_, i) => (
        <TableRow key={i}>
          <TableCell>
            <Skeleton className="h-10 w-10 rounded-full" />
          </TableCell>
          <TableCell>
            <Skeleton className="h-4 w-40" />
          </TableCell>
          <TableCell>
            <Skeleton className="h-4 w-12" />
          </TableCell>
          <TableCell>
            <Skeleton className="h-4 w-20" />
          </TableCell>
          <TableCell>
            <Skeleton className="h-4 w-24" />
          </TableCell>
          <TableCell>
            <Skeleton className="h-6 w-16" />
          </TableCell>
          <TableCell>
            <Skeleton className="h-8 w-8" />
          </TableCell>
        </TableRow>
      ))}
    </>
  )

  const MobileSkeleton = () => (
    <>
      {Array.from({ length: limit }).map((_, i) => (
        <div key={i} className="rounded-lg border border-border p-4 space-y-3">
          <div className="flex items-center gap-3">
            <Skeleton className="h-10 w-10 rounded-full" />
            <div className="space-y-2">
              <Skeleton className="h-4 w-32" />
              <Skeleton className="h-3 w-40" />
            </div>
          </div>
          <Skeleton className="h-6 w-20" />
        </div>
      ))}
    </>
  )

  return (
    <Card>
      <CardContent className="p-4 lg:p-6">
        {/* Filters */}
        <div className="mb-4 flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div className="flex flex-col gap-4 sm:flex-row sm:items-center flex-1">
            <div className="relative flex-1 w-full sm:max-w-sm">
              <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
              <Input
                placeholder="Ad, email veya telefon ile ara..."
                value={searchInput}
                onChange={(e) => setSearchInput(e.target.value)}
                className="pl-9"
              />
            </div>
            <Select value={currentStatus} onValueChange={handleStatusFilter}>
              <SelectTrigger className="w-full sm:w-[150px]">
                <SelectValue placeholder="Durum" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="all">Tümü</SelectItem>
                <SelectItem value="active">Aktif</SelectItem>
                <SelectItem value="inactive">Pasif</SelectItem>
              </SelectContent>
            </Select>
          </div>

          <Select value={limit.toString()} onValueChange={handleLimitChange}>
            <SelectTrigger className="w-full sm:w-[120px]">
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="10">10 satır</SelectItem>
              <SelectItem value="20">20 satır</SelectItem>
              <SelectItem value="50">50 satır</SelectItem>
              <SelectItem value="100">100 satır</SelectItem>
            </SelectContent>
          </Select>
        </div>

        {/* Mobile View */}
        <div className="space-y-4 lg:hidden">
          {isPending ? (
            <MobileSkeleton />
          ) : customers.length === 0 ? (
            <div className="flex flex-col items-center justify-center gap-2 py-12 text-muted-foreground">
              <Users className="h-8 w-8" />
              <p>Müşteri bulunamadı</p>
            </div>
          ) : (
            customers.map((customer) => (
              <div key={customer.id} className="rounded-lg border border-border p-4 space-y-3">
                <div className="flex items-center gap-3">
                  <div className="flex h-10 w-10 items-center justify-center rounded-full bg-muted shrink-0">
                    <Avatar className="h-10 w-10">
                      <AvatarImage src={customer.avatar_url || ""} alt={`${customer.first_name} ${customer.last_name}`} />
                      <AvatarFallback>
                        {customer.first_name?.[0]}
                        {customer.last_name?.[0]}
                      </AvatarFallback>
                    </Avatar>
                  </div>
                  <div className="min-w-0 flex-1">
                    <p className="font-medium truncate">
                      {customer.first_name} {customer.last_name}
                    </p>
                    <p className="text-sm text-muted-foreground truncate">{customer.email}</p>
                    {customer.phone && <p className="text-sm text-muted-foreground">{customer.phone}</p>}
                  </div>
                </div>

                <div className="flex items-center justify-between pt-2 border-t border-border">
                  <div className="flex items-center gap-3 text-sm">
                    <span>{customer.total_orders} sipariş</span>
                    <span className="font-medium">{formatCurrency(customer.total_spent)}</span>
                  </div>
                  <Badge
                    variant={customer.is_active ? "default" : "secondary"}
                    className={customer.is_active ? "bg-green-100 text-green-800" : ""}
                  >
                    {customer.is_active ? "Aktif" : "Pasif"}
                  </Badge>
                </div>
              </div>
            ))
          )}
        </div>

        {/* Desktop Table */}
        <div className="hidden lg:block rounded-md border border-border">
          <Table>
            <TableHeader>
              <TableRow>
                <SortHeader column="name" label="Müşteri" />
                <SortHeader column="email" label="İletişim" />
                <SortHeader column="orders" label="Siparişler" className="text-center" />
                <TableHead className="text-right">Toplam Harcama</TableHead>
                <SortHeader column="created" label="Kayıt Tarihi" />
                <TableHead>Durum</TableHead>
                <TableHead className="w-16">İşlemler</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {isPending ? (
                <TableSkeleton />
              ) : customers.length === 0 ? (
                <TableRow>
                  <TableCell colSpan={7} className="h-32 text-center">
                    <div className="flex flex-col items-center gap-2 text-muted-foreground">
                      <Users className="h-8 w-8" />
                      <p>Müşteri bulunamadı</p>
                    </div>
                  </TableCell>
                </TableRow>
              ) : (
                customers.map((customer) => (
                  <TableRow key={customer.id}>
                    <TableCell>
                      <div className="flex items-center gap-3">
                        <div className="flex h-10 w-10 items-center justify-center rounded-full bg-muted">
                          <Avatar className="h-10 w-10">
                            <AvatarImage src={customer.avatar_url || ""} alt={`${customer.first_name} ${customer.last_name}`} />
                            <AvatarFallback>
                              {customer.first_name?.[0]}
                              {customer.last_name?.[0]}
                            </AvatarFallback>
                          </Avatar>
                        </div>
                        <div>
                          <p className="font-medium">
                            {customer.first_name} {customer.last_name}
                          </p>
                          {customer.company && <p className="text-xs text-muted-foreground">{customer.company}</p>}
                        </div>
                      </div>
                    </TableCell>
                    <TableCell>
                      <div className="flex flex-col gap-1">
                        <div className="flex items-center gap-1 text-sm">
                          <Mail className="h-3 w-3 text-muted-foreground" />
                          <span className="text-muted-foreground">{customer.email}</span>
                        </div>
                        {customer.phone && (
                          <div className="flex items-center gap-1 text-sm">
                            <Phone className="h-3 w-3 text-muted-foreground" />
                            <span className="text-muted-foreground">{customer.phone}</span>
                          </div>
                        )}
                      </div>
                    </TableCell>
                    <TableCell className="text-center">{customer.total_orders}</TableCell>
                    <TableCell className="text-right font-medium">{formatCurrency(customer.total_spent)}</TableCell>
                    <TableCell className="text-muted-foreground">{formatDate(customer.created_at)}</TableCell>
                    <TableCell>
                      <Badge
                        variant={customer.is_active ? "default" : "secondary"}
                        className={customer.is_active ? "bg-green-100 text-green-800 hover:bg-green-100" : ""}
                      >
                        {customer.is_active ? "Aktif" : "Pasif"}
                      </Badge>
                    </TableCell>
                    <TableCell>
                      <DropdownMenu>
                        <DropdownMenuTrigger asChild>
                          <Button variant="ghost" size="icon" className="h-8 w-8">
                            <MoreHorizontal className="h-4 w-4" />
                          </Button>
                        </DropdownMenuTrigger>
                        <DropdownMenuContent align="end">
                          <DropdownMenuItem asChild>
                            <Link href={`/dashboard/customers/${customer.id}`}>
                              <Eye className="mr-2 h-4 w-4" />
                              Profili Gör
                            </Link>
                          </DropdownMenuItem>
                        </DropdownMenuContent>
                      </DropdownMenu>
                    </TableCell>
                  </TableRow>
                ))
              )}
            </TableBody>
          </Table>
        </div>

        {/* Pagination */}
        <div className="mt-4 flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div className="text-sm text-muted-foreground">
            Toplam {totalCount} müşteriden {(currentPage - 1) * limit + 1}-{Math.min(currentPage * limit, totalCount)}{" "}
            arası gösteriliyor
          </div>

          <div className="flex items-center gap-2">
            <Button
              variant="outline"
              size="sm"
              onClick={() => handlePageChange(currentPage - 1)}
              disabled={currentPage <= 1 || isPending}
            >
              <ChevronLeft className="h-4 w-4" />
              Önceki
            </Button>

            <span className="text-sm px-2">
              Sayfa {currentPage} / {totalPages || 1}
            </span>

            <Button
              variant="outline"
              size="sm"
              onClick={() => handlePageChange(currentPage + 1)}
              disabled={currentPage >= totalPages || isPending}
            >
              Sonraki
              <ChevronRight className="h-4 w-4" />
            </Button>
          </div>
        </div>
      </CardContent>
    </Card>
  )
}
