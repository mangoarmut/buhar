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
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { StoreData, createUser } from "@/app/dashboard/users/actions"
import { toast } from "sonner"
import { Loader2, Plus } from "lucide-react"

interface NewUserDialogProps {
    stores: StoreData[]
    onSuccess: () => void
}

export function NewUserDialog({ stores, onSuccess }: NewUserDialogProps) {
    const [open, setOpen] = useState(false)
    const [loading, setLoading] = useState(false)
    const [formData, setFormData] = useState({
        first_name: "",
        last_name: "",
        email: "",
        password: "",
        role: "editor",
        assigned_store_id: "global"
    })

    const handleSave = async () => {
        if (!formData.email || !formData.password) {
            toast.error("Email ve şifre zorunludur")
            return
        }

        setLoading(true)
        try {
            const result = await createUser(formData)

            if (result.success) {
                toast.success("Kullanıcı oluşturuldu")
                setOpen(false)
                setFormData({
                    first_name: "",
                    last_name: "",
                    email: "",
                    password: "",
                    role: "editor",
                    assigned_store_id: "global"
                })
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
        <>
            <Button onClick={() => setOpen(true)}>
                <Plus className="mr-2 h-4 w-4" />
                Yeni Kullanıcı
            </Button>

            <Dialog open={open} onOpenChange={setOpen}>
                <DialogContent className="sm:max-w-[500px]">
                    <DialogHeader>
                        <DialogTitle>Yeni Kullanıcı Oluştur</DialogTitle>
                        <DialogDescription>
                            Sisteme manuel olarak yeni bir personel ekleyin.
                        </DialogDescription>
                    </DialogHeader>
                    <div className="grid gap-4 py-4">
                        <div className="grid grid-cols-2 gap-4">
                            <div className="space-y-2">
                                <Label htmlFor="first_name">İsim</Label>
                                <Input
                                    id="first_name"
                                    value={formData.first_name}
                                    onChange={(e) => setFormData({ ...formData, first_name: e.target.value })}
                                />
                            </div>
                            <div className="space-y-2">
                                <Label htmlFor="last_name">Soyisim</Label>
                                <Input
                                    id="last_name"
                                    value={formData.last_name}
                                    onChange={(e) => setFormData({ ...formData, last_name: e.target.value })}
                                />
                            </div>
                        </div>
                        <div className="space-y-2">
                            <Label htmlFor="email">Email *</Label>
                            <Input
                                id="email"
                                type="email"
                                value={formData.email}
                                onChange={(e) => setFormData({ ...formData, email: e.target.value })}
                            />
                        </div>
                        <div className="space-y-2">
                            <Label htmlFor="password">Şifre *</Label>
                            <Input
                                id="password"
                                type="password"
                                value={formData.password}
                                onChange={(e) => setFormData({ ...formData, password: e.target.value })}
                            />
                        </div>

                        <div className="grid grid-cols-2 gap-4">
                            <div className="space-y-2">
                                <Label htmlFor="role">Rol</Label>
                                <Select value={formData.role} onValueChange={(val) => setFormData({ ...formData, role: val })}>
                                    <SelectTrigger>
                                        <SelectValue placeholder="Rol seçin" />
                                    </SelectTrigger>
                                    <SelectContent>
                                        <SelectItem value="super_admin">Süper Admin</SelectItem>
                                        <SelectItem value="store_admin">Mağaza Müdürü</SelectItem>
                                        <SelectItem value="editor">Editör</SelectItem>
                                        <SelectItem value="support">Destek</SelectItem>
                                        <SelectItem value="customer">Müşteri</SelectItem>
                                    </SelectContent>
                                </Select>
                            </div>
                            <div className="space-y-2">
                                <Label htmlFor="store">Mağaza</Label>
                                <Select value={formData.assigned_store_id} onValueChange={(val) => setFormData({ ...formData, assigned_store_id: val })}>
                                    <SelectTrigger>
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
                    </div>
                    <DialogFooter>
                        <Button type="button" variant="secondary" onClick={() => setOpen(false)}>
                            İptal
                        </Button>
                        <Button type="submit" onClick={handleSave} disabled={loading}>
                            {loading && <Loader2 className="mr-2 h-4 w-4 animate-spin" />}
                            Oluştur
                        </Button>
                    </DialogFooter>
                </DialogContent>
            </Dialog>
        </>
    )
}
