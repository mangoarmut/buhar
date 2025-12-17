"use client"

import { useState, useEffect } from "react"
import { useRouter } from "next/navigation"
import { createClient } from "@/lib/supabase/client"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Switch } from "@/components/ui/switch"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { toast } from "sonner"
import { ArrowLeft, Save } from "lucide-react"
import Link from "next/link"

import { SingleImageUpload } from "@/components/ui/single-image-upload"

export function BrandForm({ id }: { id?: string }) {
    const router = useRouter()
    const supabase = createClient()
    const [loading, setLoading] = useState(false)
    const [formData, setFormData] = useState({
        name: "",
        slug: "",
        logo_url: "",
        is_active: true
    })

    useEffect(() => {
        if (id) {
            loadBrand(id)
        }
    }, [id])

    const loadBrand = async (brandId: string) => {
        const { data } = await supabase.from("brands").select("*").eq("id", brandId).single()
        if (data) {
            setFormData({
                name: data.name,
                slug: data.slug,
                logo_url: data.logo_url || "",
                is_active: data.is_active
            })
        }
    }

    const generateSlug = (name: string) => {
        return name
            .toLowerCase()
            .replace(/[^a-z0-9\s-]/g, '')
            .replace(/\s+/g, '-')
    }

    const handleChange = (e: React.ChangeEvent<HTMLInputElement>) => {
        const { name, value } = e.target
        if (name === "name" && !id) {
            setFormData(prev => ({
                ...prev,
                name: value,
                slug: generateSlug(value)
            }))
        } else {
            setFormData(prev => ({ ...prev, [name]: value }))
        }
    }

    const handleSubmit = async (e: React.FormEvent) => {
        e.preventDefault()
        setLoading(true)

        try {
            if (id) {
                const { error } = await supabase
                    .from("brands")
                    .update(formData)
                    .eq("id", id)
                if (error) throw error
                toast.success("Marka güncellendi")
            } else {
                const { error } = await supabase
                    .from("brands")
                    .insert(formData)
                if (error) throw error
                toast.success("Marka oluşturuldu")
            }
            router.push("/dashboard/brands")
            router.refresh()
        } catch (error) {
            toast.error("İşlem başarısız")
            console.error(error)
        } finally {
            setLoading(false)
        }
    }

    return (
        <div className="p-8 max-w-2xl mx-auto">
            <div className="flex items-center gap-4 mb-8">
                <Link href="/dashboard/brands">
                    <Button variant="ghost" size="icon">
                        <ArrowLeft className="h-4 w-4" />
                    </Button>
                </Link>
                <h1 className="text-3xl font-bold">{id ? "Markayı Düzenle" : "Yeni Marka"}</h1>
            </div>

            <Card>
                <CardHeader>
                    <CardTitle>Marka Bilgileri</CardTitle>
                </CardHeader>
                <CardContent>
                    <form onSubmit={handleSubmit} className="space-y-6">
                        <div className="space-y-2">
                            <Label>Marka Logosu</Label>
                            <SingleImageUpload
                                value={formData.logo_url}
                                onChange={(url) => setFormData(prev => ({ ...prev, logo_url: url || "" }))}
                                aspectRatio="square"
                            />
                        </div>

                        <div className="space-y-2">
                            <Label htmlFor="name">Marka Adı</Label>
                            <Input
                                id="name"
                                name="name"
                                value={formData.name}
                                onChange={handleChange}
                                required
                            />
                        </div>

                        <div className="space-y-2">
                            <Label htmlFor="slug">Slug (URL)</Label>
                            <Input
                                id="slug"
                                name="slug"
                                value={formData.slug}
                                onChange={handleChange}
                                required
                            />
                        </div>

                        <div className="flex items-center justify-between">
                            <Label htmlFor="is_active">Aktif mi?</Label>
                            <Switch
                                id="is_active"
                                checked={formData.is_active}
                                onCheckedChange={(checked) => setFormData(prev => ({ ...prev, is_active: checked }))}
                            />
                        </div>

                        <Button type="submit" disabled={loading} className="w-full">
                            <Save className="mr-2 h-4 w-4" />
                            {loading ? "Kaydediliyor..." : "Kaydet"}
                        </Button>
                    </form>
                </CardContent>
            </Card>
        </div>
    )
}
