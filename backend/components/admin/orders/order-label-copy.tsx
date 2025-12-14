"use client"

import { useState } from "react"
import { Copy, Check, Printer, Package, Truck } from "lucide-react"
import { Button } from "@/components/ui/button"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Textarea } from "@/components/ui/textarea"

interface OrderItem {
  id: string
  product_name: string
  variant_name?: string
  quantity: number
}

interface ShippingAddress {
  address?: string
  city?: string
  postalCode?: string
}

interface OrderLabelCopyProps {
  orderNumber: string
  customerName: string
  customerPhone: string
  shippingAddress: ShippingAddress | null
  items: OrderItem[]
}

export function OrderLabelCopy({ 
  orderNumber, 
  customerName, 
  customerPhone, 
  shippingAddress, 
  items 
}: OrderLabelCopyProps) {
  const [copiedProduct, setCopiedProduct] = useState(false)
  const [copiedAddress, setCopiedAddress] = useState(false)

  // Ürün etiketi formatı
  const productLabel = items.map(item => {
    let label = `${item.product_name}`
    if (item.variant_name) {
      label += `\n${item.variant_name}`
    }
    if (item.quantity > 1) {
      label += ` (x${item.quantity})`
    }
    return label
  }).join('\n\n')

  // Adres etiketi formatı
  const addressLabel = `${customerName}
${customerPhone}
${shippingAddress?.address || ''}
${shippingAddress?.city || ''} ${shippingAddress?.postalCode || ''}`.trim()

  const copyToClipboard = async (text: string, type: 'product' | 'address') => {
    try {
      await navigator.clipboard.writeText(text)
      if (type === 'product') {
        setCopiedProduct(true)
        setTimeout(() => setCopiedProduct(false), 2000)
      } else {
        setCopiedAddress(true)
        setTimeout(() => setCopiedAddress(false), 2000)
      }
    } catch (err) {
      console.error('Kopyalama hatası:', err)
    }
  }

  return (
    <div className="space-y-4">
      {/* Ürün Etiketi */}
      <Card>
        <CardHeader className="pb-3">
          <CardTitle className="text-sm flex items-center gap-2">
            <Package className="h-4 w-4" />
            Ürün Etiketi
          </CardTitle>
        </CardHeader>
        <CardContent className="space-y-3">
          <Textarea 
            value={productLabel} 
            readOnly 
            className="font-mono text-xs min-h-[80px] resize-none bg-muted/50"
          />
          <Button 
            variant="outline" 
            size="sm" 
            className="w-full"
            onClick={() => copyToClipboard(productLabel, 'product')}
          >
            {copiedProduct ? (
              <>
                <Check className="h-3 w-3 mr-2 text-green-500" />
                Kopyalandı!
              </>
            ) : (
              <>
                <Copy className="h-3 w-3 mr-2" />
                Ürün Etiketini Kopyala
              </>
            )}
          </Button>
        </CardContent>
      </Card>

      {/* Adres Etiketi */}
      <Card>
        <CardHeader className="pb-3">
          <CardTitle className="text-sm flex items-center gap-2">
            <Truck className="h-4 w-4" />
            Kargo Etiketi
          </CardTitle>
        </CardHeader>
        <CardContent className="space-y-3">
          <Textarea 
            value={addressLabel} 
            readOnly 
            className="font-mono text-xs min-h-[80px] resize-none bg-muted/50"
          />
          <Button 
            variant="outline" 
            size="sm" 
            className="w-full"
            onClick={() => copyToClipboard(addressLabel, 'address')}
          >
            {copiedAddress ? (
              <>
                <Check className="h-3 w-3 mr-2 text-green-500" />
                Kopyalandı!
              </>
            ) : (
              <>
                <Copy className="h-3 w-3 mr-2" />
                Kargo Etiketini Kopyala
              </>
            )}
          </Button>
        </CardContent>
      </Card>

      {/* Yazdır butonu */}
      <Button 
        variant="default" 
        className="w-full"
        onClick={() => {
          const printContent = `
━━━━━━━━━━━━━━━━━━━
ÜRÜN ETİKETİ
━━━━━━━━━━━━━━━━━━━
${productLabel}

━━━━━━━━━━━━━━━━━━━
KARGO ETİKETİ
━━━━━━━━━━━━━━━━━━━
${addressLabel}

Sipariş: ${orderNumber}
━━━━━━━━━━━━━━━━━━━
          `.trim()
          
          const printWindow = window.open('', '_blank')
          if (printWindow) {
            printWindow.document.write(`
              <html>
                <head>
                  <title>Sipariş Etiketi - ${orderNumber}</title>
                  <style>
                    body { 
                      font-family: monospace; 
                      font-size: 12px; 
                      padding: 10px;
                      white-space: pre-wrap;
                    }
                    @media print {
                      body { margin: 0; padding: 5px; }
                    }
                  </style>
                </head>
                <body>${printContent.replace(/\n/g, '<br>')}</body>
              </html>
            `)
            printWindow.document.close()
            printWindow.print()
          }
        }}
      >
        <Printer className="h-4 w-4 mr-2" />
        Tümünü Yazdır
      </Button>
    </div>
  )
}
