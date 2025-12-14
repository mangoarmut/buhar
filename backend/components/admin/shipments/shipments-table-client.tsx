"use client"

import { useState, useEffect, useCallback, useMemo, useTransition } from "react"
import { useRouter, useSearchParams, usePathname } from "next/navigation"
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table"
import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Skeleton } from "@/components/ui/skeleton"
import { DropdownMenu, DropdownMenuContent, DropdownMenuItem, DropdownMenuTrigger } from "@/components/ui/dropdown-menu"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"
import { MoreHorizontal, ExternalLink, Search, Truck, ChevronLeft, ChevronRight, ChevronUp, ChevronDown } from "lucide-react"
import { createClient } from "@/lib/supabase/client"
import { Card, CardContent } from "@/components/ui/card"

interface ShipmentWithOrder {
  id: string
  order_id: string
  carrier: string
  tracking_number: string
  status: string
  shipped_at: string | null
  delivered_at: string | null
  created_at: string
  order?: {
    order_number: string
    customer?: { first_name: string; last_name: string } | null
  } | null
}

interface ShipmentsTableClientProps {
  shipments: ShipmentWithOrder[]
  totalCount: number
  currentPage: number
  totalPages: number
  limit: number
  currentQuery: string
  currentStatus: string
  currentSort: string
  currentOrder: string
}

const statusLabels: Record<string, { label: string; className: string }> = {
  pending: { label: "Hazırlanıyor", className: "bg-yellow-100 text-yellow-800" },
  shipped: { label: "Kargoda", className: "bg-blue-100 text-blue-800" },
  in_transit: { label: "Yolda", className: "bg-purple-100 text-purple-800" },
  delivered: { label: "Teslim Edildi", className: "bg-green-100 text-green-800" },
  returned: { label: "İade", className: "bg-red-100 text-red-800" },
}

export function ShipmentsTableClient({
  shipments,
  totalCount,
  currentPage,
  totalPages,
  limit,
  currentQuery,
  currentStatus,
  currentSort,
  currentOrder,
}: ShipmentsTableClientProps) {
  const router = useRouter()
  const pathname = usePathname()
  const searchParams = useSearchParams()
  const [isPending, startTransition] = useTransition()
  const supabase = useMemo(() => createClient(), [])

  const [searchInput, setSearchInput] = useState(currentQuery)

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

  const handleStatusChange = async (shipmentId: string, newStatus: string) => {
    const updates: Record<string, any> = { status: newStatus }
    if (newStatus === "shipped") updates.shipped_at = new Date().toISOString()
    if (newStatus === "delivered") updates.delivered_at = new Date().toISOString()

    await supabase.from("shipments").update(updates).eq("id", shipmentId)
    router.refresh()
  }

  const formatDate = (dateString: string | null) => {
    if (!dateString) return "-"
    return new Date(dateString).toLocaleDateString("tr-TR", {
      day: "2-digit",
      month: "2-digit",
      year: "numeric",
      hour: "2-digit",
      minute: "2-digit",
    })
  }

  const TableSkeleton = () => (
    <>
      {Array.from({ length: limit }).map((_, i) => (
        <TableRow key={i}>
          <TableCell>
            <Skeleton className="h-4 w-24" />
          </TableCell>
          <TableCell>
            <Skeleton className="h-4 w-32" />
          </TableCell>
          <TableCell>
            <Skeleton className="h-4 w-28" />
          </TableCell>
          <TableCell>
            <Skeleton className="h-6 w-20" />
          </TableCell>
          <TableCell>
            <Skeleton className="h-4 w-28" />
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
          <div className="space-y-2">
            <Skeleton className="h-4 w-32" />
            <Skeleton className="h-3 w-48" />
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
                placeholder="Takip no veya kargo firması..."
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
                <SelectItem value="pending">Hazırlanıyor</SelectItem>
                <SelectItem value="shipped">Kargoda</SelectItem>
                <SelectItem value="in_transit">Yolda</SelectItem>
                <SelectItem value="delivered">Teslim Edildi</SelectItem>
                <SelectItem value="returned">İade</SelectItem>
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
          ) : shipments.length === 0 ? (
            <div className="flex flex-col items-center justify-center gap-2 py-12 text-muted-foreground">
              <Truck className="h-8 w-8" />
              <p>Kargo bulunamadı</p>
            </div>
          ) : (
            shipments.map((shipment) => (
              <div key={shipment.id} className="rounded-lg border border-border p-4 space-y-3">
                <div className="flex items-start justify-between">
                  <div>
                    <p className="font-medium">{shipment.carrier}</p>
                    <p className="text-sm text-muted-foreground font-mono">{shipment.tracking_number}</p>
                  </div>
                  <Badge className={statusLabels[shipment.status]?.className || ""}>
                    {statusLabels[shipment.status]?.label || shipment.status}
                  </Badge>
                </div>
                {shipment.order && (
                  <p className="text-sm text-muted-foreground">
                    Sipariş: #{shipment.order.order_number} - {shipment.order.customer?.first_name}{" "}
                    {shipment.order.customer?.last_name}
                  </p>
                )}
                <p className="text-xs text-muted-foreground">
                  {formatDate(shipment.shipped_at || shipment.created_at)}
                </p>
              </div>
            ))
          )}
        </div>

        {/* Desktop Table */}
        <div className="hidden lg:block rounded-md border border-border">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Sipariş</TableHead>
                <TableHead>Müşteri</TableHead>
                <SortHeader column="carrier" label="Kargo Firması" />
                <SortHeader column="tracking" label="Takip No" />
                <TableHead>Durum</TableHead>
                <SortHeader column="created" label="Gönderim Tarihi" />
                <TableHead className="w-16">İşlemler</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {isPending ? (
                <TableSkeleton />
              ) : shipments.length === 0 ? (
                <TableRow>
                  <TableCell colSpan={7} className="h-32 text-center">
                    <div className="flex flex-col items-center gap-2 text-muted-foreground">
                      <Truck className="h-8 w-8" />
                      <p>Kargo bulunamadı</p>
                    </div>
                  </TableCell>
                </TableRow>
              ) : (
                shipments.map((shipment) => (
                  <TableRow key={shipment.id}>
                    <TableCell className="font-mono text-sm">#{shipment.order?.order_number || "-"}</TableCell>
                    <TableCell>
                      {shipment.order?.customer
                        ? `${shipment.order.customer.first_name} ${shipment.order.customer.last_name}`
                        : "-"}
                    </TableCell>
                    <TableCell className="font-medium">{shipment.carrier}</TableCell>
                    <TableCell className="font-mono text-sm">{shipment.tracking_number}</TableCell>
                    <TableCell>
                      <Badge className={statusLabels[shipment.status]?.className || ""}>
                        {statusLabels[shipment.status]?.label || shipment.status}
                      </Badge>
                    </TableCell>
                    <TableCell className="text-muted-foreground">
                      {formatDate(shipment.shipped_at || shipment.created_at)}
                    </TableCell>
                    <TableCell>
                      <DropdownMenu>
                        <DropdownMenuTrigger asChild>
                          <Button variant="ghost" size="icon" className="h-8 w-8">
                            <MoreHorizontal className="h-4 w-4" />
                          </Button>
                        </DropdownMenuTrigger>
                        <DropdownMenuContent align="end">
                          <DropdownMenuItem onClick={() => handleStatusChange(shipment.id, "shipped")}>
                            Kargoya Verildi
                          </DropdownMenuItem>
                          <DropdownMenuItem onClick={() => handleStatusChange(shipment.id, "in_transit")}>
                            Yolda
                          </DropdownMenuItem>
                          <DropdownMenuItem onClick={() => handleStatusChange(shipment.id, "delivered")}>
                            Teslim Edildi
                          </DropdownMenuItem>
                          <DropdownMenuItem asChild>
                            <a
                              href={`https://www.google.com/search?q=${shipment.carrier}+${shipment.tracking_number}`}
                              target="_blank"
                              rel="noopener noreferrer"
                            >
                              <ExternalLink className="mr-2 h-4 w-4" />
                              Takip Et
                            </a>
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
            Toplam {totalCount} kargodan {Math.min((currentPage - 1) * limit + 1, totalCount)}-
            {Math.min(currentPage * limit, totalCount)} arası gösteriliyor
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
