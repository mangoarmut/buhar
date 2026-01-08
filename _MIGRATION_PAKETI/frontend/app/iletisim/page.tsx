"use client"

import type React from "react"

import { useState } from "react"
import { createClient } from "@supabase/supabase-js"
import { Header } from "@/components/header"
import { Footer } from "@/components/footer"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Textarea } from "@/components/ui/textarea"
import { MapPin, Phone, Mail, Clock, Send, CheckCircle2, MessageCircle, AlertCircle } from "lucide-react"

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL!
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!

export default function ContactPage() {
  const [isSubmitted, setIsSubmitted] = useState(false)
  const [isLoading, setIsLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [formData, setFormData] = useState({
    name: "",
    email: "",
    phone: "",
    subject: "",
    message: "",
  })

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    setIsLoading(true)
    setError(null)

    try {
      const supabase = createClient(supabaseUrl, supabaseAnonKey)

      const { error: insertError } = await supabase.from("contact_messages").insert({
        name: formData.name,
        email: formData.email,
        phone: formData.phone || null,
        subject: formData.subject,
        message: formData.message,
        status: "new",
      })

      if (insertError) {
        throw new Error(insertError.message)
      }

      // Also create notification for admin
      await supabase.from("notifications").insert({
        title: `📩 Yeni İletişim Mesajı`,
        message: `${formData.name} yeni bir mesaj gönderdi: "${formData.subject}"`,
        type: "contact",
        is_read: false,
        user_id: null,
      })

      setIsSubmitted(true)
      setFormData({ name: "", email: "", phone: "", subject: "", message: "" })
    } catch (err) {
      console.error("Contact form error:", err)
      setError(err instanceof Error ? err.message : "Mesaj gönderilemedi")
    } finally {
      setIsLoading(false)
    }
  }


  return (
    <div className="flex min-h-screen flex-col">
      <Header />
      <main className="flex-1">
        {/* Hero Section */}
        <section className="relative py-20 bg-gradient-to-b from-primary/10 to-background">
          <div className="container mx-auto px-4 text-center">
            <h1 className="text-4xl md:text-5xl font-bold text-foreground mb-4">İletişim</h1>
            <p className="text-xl text-muted-foreground max-w-2xl mx-auto">
              Sorularınız, önerileriniz veya siparişleriniz için bizimle iletişime geçin.
            </p>
          </div>
        </section>

        {/* Contact Section */}
        <section className="py-16">
          <div className="container mx-auto px-4">
            <div className="grid gap-12 lg:grid-cols-2">
              {/* Contact Info */}
              <div>
                <h2 className="text-2xl font-bold text-foreground mb-6">Bize Ulaşın</h2>
                <p className="text-muted-foreground mb-8">
                  Herhangi bir sorunuz varsa veya yardıma ihtiyacınız varsa, aşağıdaki iletişim bilgilerinden bize
                  ulaşabilirsiniz. En kısa sürede size döneceğiz.
                </p>

                <div className="space-y-6">
                  <div className="flex items-start gap-4">
                    <div className="w-12 h-12 rounded-lg bg-primary/10 flex items-center justify-center shrink-0">
                      <MapPin className="h-6 w-6 text-primary" />
                    </div>
                    <div>
                      <h3 className="font-semibold text-foreground">Adres</h3>
                      <p className="text-muted-foreground">
                        İstiklal Caddesi No:123
                        <br />
                        Beyoğlu, İstanbul 34430
                      </p>
                    </div>
                  </div>

                  <div className="flex items-start gap-4">
                    <div className="w-12 h-12 rounded-lg bg-primary/10 flex items-center justify-center shrink-0">
                      <Phone className="h-6 w-6 text-primary" />
                    </div>
                    <div>
                      <h3 className="font-semibold text-foreground">Telefon</h3>
                      <p className="text-muted-foreground">+90 (212) 123 45 67</p>
                      <p className="text-muted-foreground">+90 (532) 123 45 67 (WhatsApp)</p>
                    </div>
                  </div>

                  <div className="flex items-start gap-4">
                    <div className="w-12 h-12 rounded-lg bg-primary/10 flex items-center justify-center shrink-0">
                      <Mail className="h-6 w-6 text-primary" />
                    </div>
                    <div>
                      <h3 className="font-semibold text-foreground">E-posta</h3>
                      <p className="text-muted-foreground">info@vapezone.com.tr</p>
                      <p className="text-muted-foreground">destek@vapezone.com.tr</p>
                    </div>
                  </div>

                  <div className="flex items-start gap-4">
                    <div className="w-12 h-12 rounded-lg bg-primary/10 flex items-center justify-center shrink-0">
                      <Clock className="h-6 w-6 text-primary" />
                    </div>
                    <div>
                      <h3 className="font-semibold text-foreground">Çalışma Saatleri</h3>
                      <p className="text-muted-foreground">Pazartesi - Cumartesi: 09:00 - 20:00</p>
                      <p className="text-muted-foreground">Pazar: 10:00 - 18:00</p>
                    </div>
                  </div>
                </div>

                <div className="mt-8">
                  <Button className="bg-green-600 hover:bg-green-700 text-white" size="lg" asChild>
                    <a href="https://wa.me/905321234567" target="_blank" rel="noopener noreferrer">
                      <MessageCircle className="mr-2 h-5 w-5" />
                      WhatsApp ile Yazın
                    </a>
                  </Button>
                </div>
              </div>

              {/* Contact Form */}
              <div className="bg-card border border-border rounded-lg p-6 md:p-8">
                {isSubmitted ? (
                  <div className="text-center py-8">
                    <div className="rounded-full bg-green-500/10 p-4 inline-flex mb-4">
                      <CheckCircle2 className="h-12 w-12 text-green-500" />
                    </div>
                    <h3 className="text-xl font-semibold text-foreground mb-2">Mesajınız Alındı!</h3>
                    <p className="text-muted-foreground mb-6">En kısa sürede size geri döneceğiz. Teşekkürler!</p>
                    <Button variant="outline" onClick={() => setIsSubmitted(false)}>
                      Yeni Mesaj Gönder
                    </Button>
                  </div>
                ) : (
                  <>
                    <h2 className="text-2xl font-bold text-foreground mb-6">Mesaj Gönderin</h2>
                    {error && (
                      <div className="bg-destructive/10 border border-destructive rounded-lg p-4 mb-4 flex items-center gap-2">
                        <AlertCircle className="h-5 w-5 text-destructive" />
                        <p className="text-destructive text-sm">{error}</p>
                      </div>
                    )}
                    <form onSubmit={handleSubmit} className="space-y-4">
                      <div className="grid gap-4 sm:grid-cols-2">
                        <div>
                          <Label htmlFor="name">Ad Soyad</Label>
                          <Input
                            id="name"
                            placeholder="Adınız Soyadınız"
                            className="mt-1 bg-secondary"
                            required
                            value={formData.name}
                            onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                          />
                        </div>
                        <div>
                          <Label htmlFor="email">E-posta</Label>
                          <Input
                            id="email"
                            type="email"
                            placeholder="ornek@email.com"
                            className="mt-1 bg-secondary"
                            required
                            value={formData.email}
                            onChange={(e) => setFormData({ ...formData, email: e.target.value })}
                          />
                        </div>
                      </div>
                      <div>
                        <Label htmlFor="phone">Telefon (Opsiyonel)</Label>
                        <Input
                          id="phone"
                          type="tel"
                          placeholder="05XX XXX XX XX"
                          className="mt-1 bg-secondary"
                          value={formData.phone}
                          onChange={(e) => setFormData({ ...formData, phone: e.target.value })}
                        />
                      </div>
                      <div>
                        <Label htmlFor="subject">Konu</Label>
                        <Input
                          id="subject"
                          placeholder="Mesajınızın konusu"
                          className="mt-1 bg-secondary"
                          required
                          value={formData.subject}
                          onChange={(e) => setFormData({ ...formData, subject: e.target.value })}
                        />
                      </div>
                      <div>
                        <Label htmlFor="message">Mesaj</Label>
                        <Textarea
                          id="message"
                          placeholder="Mesajınızı buraya yazın..."
                          className="mt-1 bg-secondary min-h-32"
                          required
                          value={formData.message}
                          onChange={(e) => setFormData({ ...formData, message: e.target.value })}
                        />
                      </div>
                      <Button type="submit" className="w-full bg-primary text-primary-foreground" disabled={isLoading}>
                        {isLoading ? (
                          <>
                            <div className="mr-2 h-4 w-4 animate-spin rounded-full border-2 border-primary-foreground border-t-transparent" />
                            Gönderiliyor...
                          </>
                        ) : (
                          <>
                            <Send className="mr-2 h-4 w-4" />
                            Mesaj Gönder
                          </>
                        )}
                      </Button>
                    </form>
                  </>
                )}
              </div>
            </div>
          </div>
        </section>

        {/* Map Section */}
        <section className="py-8">
          <div className="container mx-auto px-4">
            <div className="rounded-lg overflow-hidden border border-border bg-secondary h-80 flex items-center justify-center">
              <div className="text-center">
                <MapPin className="h-12 w-12 text-muted-foreground mx-auto mb-4" />
                <p className="text-muted-foreground">Harita burada görüntülenecek</p>
              </div>
            </div>
          </div>
        </section>
      </main>
      <Footer />
    </div >
  )
}
