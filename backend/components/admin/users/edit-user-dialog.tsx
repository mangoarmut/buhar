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
import {
    Select,
    SelectContent,
    SelectItem,
    SelectTrigger,
    SelectValue,
} from "@/components/ui/select"
import { Label } from "@/components/ui/label"
import { ProfileData, StoreData, updateProfile } from "@/app/dashboard/users/actions"
import { toast } from "sonner"
import { Loader2 } from "lucide-react"

interface EditUserDialogProps {
    user: ProfileData
    stores: StoreData[]
    open: boolean
    onOpenChange: (open: boolean) => void
    onSuccess: () => void
}

export function EditUserDialog({ user, stores, open, onOpenChange, onSuccess }: EditUserDialogProps) {
    const [role, setRole] = useState(user.role)
    const [storeId, setStoreId] = useState<string>(user.assigned_store_id || "global")
    const [loading, setLoading] = useState(false)

    const handleSave = async () => {
        setLoading(true)
        try {
            const assignedStore = storeId === "global" ? null : storeId
            const result = await updateProfile(user.id, { role, assigned_store_id: assignedStore })

            if (result.success) {
                toast.success("Kullanıcı güncellendi")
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
                    <DialogTitle>Kullanıcı Düzenle</DialogTitle>
                    <DialogDescription>
                        {user.email} kullanıcısının yetkilerini yönetin.
                    </DialogDescription>
                </DialogHeader>
                <div className="grid gap-4 py-4">
                    <div className="grid grid-cols-4 items-center gap-4">
                        <Label htmlFor="role" className="text-right">
                            Rol
                        </Label>
                        <Select value={role} onValueChange={(val: any) => setRole(val)}>
                            <SelectTrigger className="col-span-3">
                                <SelectValue placeholder="Rol seçin" />
                            </SelectTrigger>
                            <SelectContent>
                                <SelectItem value="super_admin">Süper Admin (Her Şey)</SelectItem>
                                <SelectItem value="store_admin">Mağaza Müdürü (Tek Mağaza)</SelectItem>
                                <SelectItem value="editor">Editör (Ürün Düzenle)</SelectItem>
                                <SelectItem value="support">Destek (Sipariş Görüntüle)</SelectItem>
                                <SelectItem value="customer">Müşteri</SelectItem>
                            </SelectContent>
                        </Select>
                    </div>
                    <div className="grid grid-cols-4 items-center gap-4">
                        <Label htmlFor="store" className="text-right">
                            Mağaza
                        </Label>
                        <Select value={storeId || "global"} onValueChange={setStoreId}>
                            <SelectTrigger className="col-span-3">
                                <SelectValue placeholder="Mağaza seçin" />
                            </SelectTrigger>
                            <SelectContent>
                                <SelectItem value="global">Global (Tüm Mağazalar)</SelectItem>
                                {stores.map((store) => (
                                    <SelectItem key={store.id} value={store.id}>
                                        {store.name}
                                    </SelectItem>
                                ))}
                            </SelectContent>
                        </Select>
                    </div>
                </div>
                <DialogFooter>
                    <Button type="button" variant="secondary" onClick={() => onOpenChange(false)}>
                        İptal
                    </Button>
                    <Button type="submit" onClick={handleSave} disabled={loading}>
                        {loading && <Loader2 className="mr-2 h-4 w-4 animate-spin" />}
                        Kaydet
                    </Button>
                </DialogFooter>
            </DialogContent>
        </Dialog>
    )
}
