import { getStores } from "./actions"
import { StoreList } from "@/components/admin/stores/store-list"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Store } from "lucide-react"

export const dynamic = "force-dynamic"

export default async function StoresPage() {
    try {
        const stores = await getStores()

        return (
            <div className="space-y-6">
                <div className="flex items-center justify-between">
                    <div>
                        <h2 className="text-2xl font-bold tracking-tight">Mağaza Yönetimi</h2>
                        <p className="text-muted-foreground">Sistemdeki tüm e-ticaret siteleri ve ayarları.</p>
                    </div>
                </div>

                <Card>
                    <CardHeader>
                        <CardTitle className="flex items-center gap-2">
                            <Store className="w-5 h-5" />
                            Mağazalar
                        </CardTitle>
                        <CardDescription>
                            Her bir satır ayrı bir e-ticaret sitesini temsil eder. (Örn: hlwlikit.com, oopslikit.com)
                        </CardDescription>
                    </CardHeader>
                    <CardContent>
                        <StoreList stores={stores} />
                    </CardContent>
                </Card>
            </div>
        )
    } catch (error: any) {
        return (
            <div className="p-8 text-center text-red-500">
                <h2 className="text-xl font-bold">Hata</h2>
                <p className="mt-2">Mağazalar yüklenirken bir sorun oluştu.</p>
                <p className="text-sm text-gray-400 mt-4">Hata Detayı: {error.message}</p>
            </div>
        )
    }
}
