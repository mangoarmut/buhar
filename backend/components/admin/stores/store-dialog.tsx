"use client"

import { useState } from "react"
import { Button } from "@/components/ui/button"
import {
    Dialog,
    DialogContent,
    DialogDescription,
    DialogFooter,
    DialogHeader,
    DialogTitle,
} from "@/components/ui/dialog"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { createStore, updateStore, StoreData } from "@/app/dashboard/stores/actions"
import { toast } from "sonner"
import { Loader2 } from "lucide-react"

interface StoreDialogProps {
    store?: StoreData
    open: boolean
    onOpenChange: (open: boolean) => void
    onSuccess: () => void
}

export function StoreDialog({ store, open, onOpenChange, onSuccess }: StoreDialogProps) {
    const [name, setName] = useState(store?.name || "")
    const [slug, setSlug] = useState(store?.slug || "")
    const [domain, setDomain] = useState(store?.domain || "")
    const [loading, setLoading] = useState(false)

    const isEditing = !!store

    const handleSave = async (e: React.FormEvent) => {
        e.preventDefault()
        setLoading(true)

        try {
            const data = { name, slug, domain }
            const result = isEditing
                ? await updateStore(store.id, data)
                : await createStore(data)

            if (result.success) {
                toast.success(isEditing ? "Mağaza güncellendi" : "Mağaza oluşturuldu")
                onOpenChange(false)
                onSuccess()
            } else {
                toast.error(result.error)
            }
        } catch (error) {
            toast.error("Bir hata oluştu")
        } finally {
            setLoading(false)
        }
    }

    return (
        <Dialog open={open} onOpenChange={onOpenChange}>
            <DialogContent className="sm:max-w-[425px]">
                <DialogHeader>
                    <DialogTitle>{isEditing ? "Mağazayı Düzenle" : "Yeni Mağaza Ekle"}</DialogTitle>
                    <DialogDescription>
                        Mağaza bilgilerini {isEditing ? "güncelleyin" : "girin"}. Slug benzersiz olmalıdır.
                    </DialogDescription>
                </DialogHeader>
                <form onSubmit={handleSave} className="grid gap-4 py-4">
                    <div className="grid grid-cols-4 items-center gap-4">
                        <Label htmlFor="name" className="text-right">
                            Ad
                        </Label>
                        <Input
                            id="name"
                            value={name}
                            onChange={(e) => setName(e.target.value)}
                            className="col-span-3"
                            placeholder="Örn: Oops Likit"
                            required
                        />
                    </div>
                    <div className="grid grid-cols-4 items-center gap-4">
                        <Label htmlFor="slug" className="text-right">
                            Slug
                        </Label>
                        <Input
                            id="slug"
                            value={slug}
                            onChange={(e) => setSlug(e.target.value)}
                            className="col-span-3"
                            placeholder="rn: oops"
                            required
                        />
                    </div>
                    <div className="grid grid-cols-4 items-center gap-4">
                        <Label htmlFor="domain" className="text-right">
                            Domain
                        </Label>
                        <Input
                            id="domain"
                            value={domain}
                            onChange={(e) => setDomain(e.target.value)}
                            className="col-span-3"
                            placeholder="Örn: oopslikit.com"
                        />
                    </div>
                    <DialogFooter>
                        <Button type="button" variant="secondary" onClick={() => onOpenChange(false)}>
                            İptal
                        </Button>
                        <Button type="submit" disabled={loading}>
                            {loading && <Loader2 className="mr-2 h-4 w-4 animate-spin" />}
                            Kaydet
                        </Button>
                    </DialogFooter>
                </form>
            </DialogContent>
        </Dialog>
    )
}
