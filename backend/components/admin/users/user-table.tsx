"use client"

import { useState } from "react"
import { ProfileData, StoreData } from "@/app/dashboard/users/actions"
import {
    Table,
    TableBody,
    TableCell,
    TableHead,
    TableHeader,
    TableRow,
} from "@/components/ui/table"
import { Button } from "@/components/ui/button"
import { Edit2, Shield, Store } from "lucide-react"
import { Badge } from "@/components/ui/badge"
import { EditUserDialog } from "./edit-user-dialog"
import { NewUserDialog } from "./new-user-dialog"
import { useRouter } from "next/navigation"

interface UserTableProps {
    users: ProfileData[]
    stores: StoreData[]
}

export function UserTable({ users, stores }: UserTableProps) {
    const [selectedUser, setSelectedUser] = useState<ProfileData | null>(null)
    const [dialogOpen, setDialogOpen] = useState(false)
    const router = useRouter()

    const handleEdit = (user: ProfileData) => {
        setSelectedUser(user)
        setDialogOpen(true)
    }

    const getStoreName = (storeId: string | null) => {
        if (!storeId) return "Global"
        return stores.find(s => s.id === storeId)?.name || "Bilinmiyor"
    }

    const getRoleBadge = (role: string) => {
        switch (role) {
            case 'super_admin': return <Badge className="bg-purple-600">Süper Admin</Badge>
            case 'store_admin': return <Badge className="bg-blue-600">Mağaza Müdürü</Badge>
            case 'editor': return <Badge className="bg-green-600">Editör</Badge>
            case 'support': return <Badge className="bg-yellow-600">Destek</Badge>
            default: return <Badge variant="secondary">Müşteri</Badge>
        }
    }

    return (
        <div>
            <div className="flex justify-end mb-4">
                <NewUserDialog stores={stores} onSuccess={() => router.refresh()} />
            </div>

            <div className="rounded-md border">
                <Table>
                    <TableHeader>
                        <TableRow>
                            <TableHead>Email / İsim</TableHead>
                            <TableHead>Rol</TableHead>
                            <TableHead>Atanan Mağaza</TableHead>
                            <TableHead>Kayıt Tarihi</TableHead>
                            <TableHead className="text-right">İşlemler</TableHead>
                        </TableRow>
                    </TableHeader>
                    <TableBody>
                        {users.map((user) => (
                            <TableRow key={user.id}>
                                <TableCell>
                                    <div className="font-medium">{user.email}</div>
                                    <div className="text-xs text-muted-foreground">{user.first_name || ""} {user.last_name || ""}</div>
                                </TableCell>
                                <TableCell>{getRoleBadge(user.role)}</TableCell>
                                <TableCell>
                                    <div className="flex items-center gap-1">
                                        <Store className="w-3 h-3 text-muted-foreground" />
                                        {getStoreName(user.assigned_store_id)}
                                    </div>
                                </TableCell>
                                <TableCell>{new Date(user.created_at).toLocaleDateString()}</TableCell>
                                <TableCell className="text-right">
                                    <Button variant="ghost" size="icon" onClick={() => handleEdit(user)}>
                                        <Edit2 className="h-4 w-4" />
                                    </Button>
                                </TableCell>
                            </TableRow>
                        ))}
                    </TableBody>
                </Table>
            </div>

            {selectedUser && (
                <EditUserDialog
                    user={selectedUser}
                    stores={stores}
                    open={dialogOpen}
                    onOpenChange={setDialogOpen}
                    onSuccess={() => router.refresh()}
                />
            )}
        </div>
    )
}
