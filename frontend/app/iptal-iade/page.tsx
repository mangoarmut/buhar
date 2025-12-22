import type { Metadata } from "next"
import { headers } from "next/headers"
import { notFound } from "next/navigation"
import { getStoreByDomain } from "@/lib/api/stores"
import { Card, CardContent } from "@/components/ui/card"
import { ScrollText } from "lucide-react"

export const metadata: Metadata = {
    title: "İptal ve İade Koşulları",
    description: "Satın aldığınız ürünlerin iptal ve iade süreçleri hakkında bilgiler.",
}

export default async function CancellationPage() {
    const headersList = await headers()
    const domain = headersList.get("host") || ""
    const store = await getStoreByDomain(domain)

    if (!store) {
        return notFound()
    }

    const policyText = store.policy_cancellation

    return (
        <div className="container mx-auto px-4 py-8 md:py-12 max-w-4xl">
            <div className="text-center mb-10">
                <h1 className="text-3xl font-bold tracking-tight text-foreground mb-4">İptal ve İade Koşulları</h1>
                <p className="text-muted-foreground text-lg">
                    Mesafeli satış sözleşmesi ve iade süreçleri hakkında detaylı bilgiler.
                </p>
            </div>

            <Card>
                <CardContent className="p-6 md:p-10">
                    {policyText ? (
                        <div className="prose prose-stone dark:prose-invert max-w-none whitespace-pre-wrap">
                            {policyText}
                        </div>
                    ) : (
                        <div className="text-center py-10">
                            <div className="mx-auto bg-muted rounded-full w-16 h-16 flex items-center justify-center mb-4">
                                <ScrollText className="h-8 w-8 text-muted-foreground" />
                            </div>
                            <h3 className="text-lg font-semibold mb-2">Henüz Eklenmedi</h3>
                            <p className="text-muted-foreground">Bu mağaza için henüz detaylı iptal ve iade koşulları metni girilmemiştir.</p>
                        </div>
                    )}
                </CardContent>
            </Card>
        </div>
    )
}
