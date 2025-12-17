"use client"

import { useState } from "react"
import { StoreData, deleteStore } from "@/app/dashboard/stores/actions"
import {
    Table,
    TableBody,
    TableCell,
    TableHead,
    TableHeader,
    TableRow,
} from "@/components/ui/table"
import { Button } from "@/components/ui/button"
import { Edit2, Trash2, Globe, ExternalLink } from "lucide-react"
import { StoreDialog } from "./store-dialog"
import { useRouter } from "next/navigation"
import { toast } from "sonner"
import {
    AlertDialog,
    AlertDialogAction,
    AlertDialogCancel,
    AlertDialogContent,
    AlertDialogDescription,
    AlertDialogFooter,
    AlertDialogHeader,
    AlertDialogTitle,
} from "@/components/ui/alert-dialog"

interface StoreListProps {
    stores: StoreData[]
}

export function StoreList({ stores }: StoreListProps) {
    const [selectedStore, setSelectedStore] = useState<StoreData | null>(null)
    const [dialogOpen, setDialogOpen] = useState(false)

    const [deleteId, setDeleteId] = useState<string | null>(null)
    const router = useRouter()

    const handleEdit = (store: StoreData) => {
        setSelectedStore(store)
        setDialogOpen(true)
    }

    const handleCreate = () => {
        setSelectedStore(null)
        setDialogOpen(true)
    }

    const handleDelete = async () => {
        if (!deleteId) return
        try {
            const result = await deleteStore(deleteId)
            if (result.success) {
                toast.success("Mağaza silindi")
                router.refresh()
            } else {
                toast.error(result.error)
            }
        } catch {
            toast.error("Hata oluştu")
        } finally {
            setDeleteId(null)
        }
    }

    return (
        <div>
            <div className="flex justify-end mb-4">
                <Button onClick={handleCreate}>+ Yeni Mağaza Ekle</Button>
            </div>

            <div className="rounded-md border">
                <Table>
                    <TableHeader>
                        <TableRow>
                            <TableHead>Mağaza Adı</TableHead>
                            <TableHead>Slug (Kod)</TableHead>
                            <TableHead>Domain</TableHead>
                            <TableHead>Oluşturulma</TableHead>
                            <TableHead className="text-right">İşlemler</TableHead>
                        </TableRow>
                    </TableHeader>
                    <TableBody>
                        {stores.map((store) => (
                            <TableRow key={store.id}>
                                <TableCell className="font-medium">{store.name}</TableCell>
                                <TableCell>
                                    <code className="bg-muted px-2 py-1 rounded text-xs">{store.slug}</code>
                                </TableCell>
                                <TableCell>
                                    {store.domain ? (
                                        <a href={`https://${store.domain}`} target="_blank" className="flex items-center gap-1 hover:underline text-blue-500">
                                            {store.domain} <ExternalLink className="w-3 h-3" />
                                        </a>
                                    ) : (
                                        <span className="text-muted-foreground">-</span>
                                    )}
                                </TableCell>
                                <TableCell>{new Date(store.created_at).toLocaleDateString()}</TableCell>
                                <TableCell className="text-right">
                                    <Button variant="ghost" size="icon" onClick={() => handleEdit(store)}>
                                        <Edit2 className="h-4 w-4" />
                                    </Button>
                                    <Button variant="ghost" size="icon" className="text-red-500 hover:text-red-600 hover:bg-red-50" onClick={() => setDeleteId(store.id)}>
                                        <Trash2 className="h-4 w-4" />
                                    </Button>
                                </TableCell>
                            </TableRow>
                        ))}
                    </TableBody>
                </Table>
            </div>

            <StoreDialog
                store={selectedStore || undefined}
                open={dialogOpen}
                onOpenChange={setDialogOpen}
                onSuccess={() => router.refresh()}
            />

            <AlertDialog open={!!deleteId} onOpenChange={(open) => !open && setDeleteId(null)}>
                <AlertDialogContent>
                    <AlertDialogHeader>
                        <AlertDialogTitle>Emin misiniz?</AlertDialogTitle>
                        <AlertDialogDescription>
                            Bu mağazayı silmek istediğinize emin misiniz? Bu işlem geri alınamaz.
                            İlişkili veriler (stoklar vb.) hatalara yol açabilir.
                        </AlertDialogDescription>
                    </AlertDialogHeader>
                    <AlertDialogFooter>
                        <AlertDialogCancel>İptal</AlertDialogCancel>
                        <AlertDialogAction onClick={handleDelete} className="bg-red-600 hover:bg-red-700">Sil</AlertDialogAction>
                    </AlertDialogFooter>
                </AlertDialogContent>
            </AlertDialog>
        </div>
    )
}
