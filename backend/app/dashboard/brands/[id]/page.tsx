import { BrandForm } from "@/components/admin/brands/brand-form"

interface PageProps {
    params: Promise<{ id: string }>
}

export default async function EditBrandPage({ params }: PageProps) {
    const { id } = await params
    return <BrandForm id={id} />
}
