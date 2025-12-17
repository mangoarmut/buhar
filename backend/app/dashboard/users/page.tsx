import { getProfiles, getStores } from "./actions"
import { UserTable } from "@/components/admin/users/user-table"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Users } from "lucide-react"

export const dynamic = "force-dynamic"

export default async function UsersPage() {
    try {
        const [profiles, stores] = await Promise.all([
            getProfiles(),
            getStores(),
        ])

        return (
            <div className="space-y-6">
                <div className="flex items-center justify-between">
                    <div>
                        <h2 className="text-2xl font-bold tracking-tight">Kullanıcı Yönetimi</h2>
                        <p className="text-muted-foreground">Personel rollerini ve mağaza atamalarını yönetin.</p>
                    </div>
                </div>

                <Card>
                    <CardHeader>
                        <CardTitle className="flex items-center gap-2">
                            <Users className="w-5 h-5" />
                            Kullanıcı Listesi
                        </CardTitle>
                        <CardDescription>
                            Sistemdeki tüm kayıtlı kullanıcılar. Yetkilendirme için düzenle butonunu kullanın.
                        </CardDescription>
                    </CardHeader>
                    <CardContent>
                        <UserTable users={profiles} stores={stores} />
                    </CardContent>
                </Card>
            </div>
        )
    } catch (error: any) {
        return (
            <div className="p-8 text-center text-red-500">
                <h2 className="text-xl font-bold">Erişim Reddedildi</h2>
                <p className="mt-2">Bu sayfayı görüntülemek için Super Admin yetkisine sahip olmalısınız.</p>
                <p className="text-sm text-gray-400 mt-4">Hata Detayı: {error.message}</p>
            </div>
        )
    }
}
