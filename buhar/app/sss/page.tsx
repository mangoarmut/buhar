import type { Metadata } from "next"
import { headers } from "next/headers"
import { notFound } from "next/navigation"
import { getStoreByDomain } from "@/lib/api/stores"
import { createClient } from "@/lib/supabase/client"
import { Accordion, AccordionContent, AccordionItem, AccordionTrigger } from "@/components/ui/accordion"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"

export const metadata: Metadata = {
    title: "Sıkça Sorulan Sorular",
    description: "Mağazamız hakkında sıkça sorulan sorular ve cevapları.",
}

export default async function FAQPage() {
    const headersList = await headers()
    const domain = headersList.get("host") || ""
    const store = await getStoreByDomain(domain)

    if (!store) {
        return notFound()
    }

    interface FAQItem {
        id: string
        question: string
        answer: string
    }

    const supabase = createClient()
    const { data } = await supabase
        .from('store_faqs')
        .select('*')
        .eq('store_id', store.id)
        .eq('is_active', true)
        .order('display_order', { ascending: true })

    const faqs = (data || []) as FAQItem[]

    // Fallback if no FAQs are added yet
    const hasFaqs = faqs && faqs.length > 0;

    return (
        <div className="container mx-auto px-4 py-8 md:py-12 max-w-3xl">
            <div className="text-center mb-10">
                <h1 className="text-3xl font-bold tracking-tight text-foreground mb-4">Sıkça Sorulan Sorular</h1>
                <p className="text-muted-foreground text-lg">
                    Merak ettiğiniz konular hakkında detaylı bilgilere aşağıdan ulaşabilirsiniz.
                </p>
            </div>

            {!hasFaqs ? (
                <Card className="text-center py-12">
                    <CardContent>
                        <div className="mx-auto bg-muted rounded-full w-16 h-16 flex items-center justify-center mb-4">
                            <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className="text-muted-foreground"><circle cx="12" cy="12" r="10" /><path d="M9.09 9a3 3 0 0 1 5.83 1c0 2-3 3-3 3" /><path d="M12 17h.01" /></svg>
                        </div>
                        <h3 className="text-lg font-semibold mb-2">Henüz Soru Eklenmedi</h3>
                        <p className="text-muted-foreground">Bu mağaza için henüz sıkça sorulan sorular alanı doldurulmamış.</p>
                    </CardContent>
                </Card>
            ) : (
                <Accordion type="single" collapsible className="w-full space-y-4">
                    {faqs.map((faq) => (
                        <AccordionItem key={faq.id} value={faq.id} className="border rounded-lg px-4 bg-card">
                            <AccordionTrigger className="text-left font-medium text-lg py-4 hover:no-underline hover:text-primary transition-colors">
                                {faq.question}
                            </AccordionTrigger>
                            <AccordionContent className="text-muted-foreground text-base pb-4 leading-relaxed">
                                {faq.answer}
                            </AccordionContent>
                        </AccordionItem>
                    ))}
                </Accordion>
            )}
        </div>
    )
}
