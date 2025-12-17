"use client"

import type React from "react"
import { useState } from "react"
import { useRouter } from "next/navigation"
import { createClient } from "@/lib/supabase/client"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Package } from "lucide-react"
import { safeLogin } from "../actions"

export default function LoginPage() {
  const [email, setEmail] = useState("")
  const [password, setPassword] = useState("")
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const router = useRouter()

  const handleGoogleLogin = async () => {
    const supabase = createClient()
    await supabase.auth.signInWithOAuth({
      provider: "google",
      options: {
        redirectTo: `${window.location.origin}/auth/callback`,
      },
    })
  }

  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault()
    setLoading(true)
    setError(null)

    const formData = new FormData()
    formData.append("email", email)
    formData.append("password", password)

    try {
      const result = await safeLogin(formData)

      if (!result.success) {
        setError(result.error || "Giriş başarısız")
        setLoading(false)
        return
      }

      router.push("/dashboard")
      router.refresh()
    } catch (err) {
      setError("Beklenmeyen bir hata oluştu")
      setLoading(false)
    }
  }

  return (
    <div className="min-h-screen flex items-center justify-center bg-[url('https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?q=80&w=2070&auto=format&fit=crop')] bg-cover bg-center relative">
      <div className="absolute inset-0 bg-black/80 backdrop-blur-sm" />

      <Card className="w-full max-w-md bg-zinc-900/50 backdrop-blur-md border-zinc-800 shadow-2xl relative z-10 transition-all duration-300 hover:border-zinc-700 hover:shadow-purple-500/10 hover:bg-zinc-900/60">
        <CardHeader className="text-center space-y-4 pt-8">
          <div className="flex justify-center">
            <div className="flex items-center justify-center w-16 h-16 rounded-2xl bg-gradient-to-br from-white to-gray-300 shadow-lg transform transition-transform hover:scale-105 duration-300">
              <Package className="w-8 h-8 text-black" />
            </div>
          </div>
          <div className="space-y-2">
            <CardTitle className="text-3xl font-bold tracking-tight text-white">Yönetim Paneli</CardTitle>
            <CardDescription className="text-zinc-400 text-base">Mağaza ve siparişlerinizi yönetin</CardDescription>
          </div>
        </CardHeader>
        <CardContent className="space-y-6 pb-8 px-8">
          <div className="space-y-4">
            <Button
              variant="outline"
              type="button"
              onClick={handleGoogleLogin}
              className="w-full h-12 bg-white text-gray-700 font-bold text-base hover:bg-gray-100 border-0 transition-all duration-200 hover:scale-[1.02] active:scale-[0.98] shadow-lg shadow-white/5 relative"
            >
              <div className="absolute left-4">
                <svg version="1.1" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" className="w-6 h-6">
                  <path fill="#EA4335" d="M24 9.5c3.5 0 6.6 1.1 9.5 3.1l7.1-7.1C35.8 2.1 30.6 0 24 0 14.7 0 6.7 5.7 3.1 13.9l8.6 6.7C13.5 13.9 18.2 9.5 24 9.5z"></path>
                  <path fill="#4285F4" d="M46.7 24.5c0-1.6-.1-2.9-.4-4.2H24v8h12.8c-.5 2.5-2 4.6-4.2 6l7.1 7.1c4.2-3.8 6.9-9.5 6.9-16.9z"></path>
                  <path fill="#FBBC05" d="M11.6 28.5c-1-2.9-1-5.9 0-8.9l-8.6-6.7C.8 17.6 0 20.7 0 24s.8 6.4 3 11.2l8.6-6.7z"></path>
                  <path fill="#34A853" d="M24 48c6.5 0 11.9-2.1 15.8-5.8l-7.1-7.1c-2.1 1.5-4.9 2.4-8.7 2.4-5.8 0-10.5-4.3-12.3-11.1l-8.6 6.7C6.7 42.3 14.7 48 24 48z"></path>
                </svg>
              </div>
              Google ile Devam Et
            </Button>
          </div>

          <div className="relative">
            <div className="absolute inset-0 flex items-center">
              <span className="w-full border-t border-zinc-700" />
            </div>
            <div className="relative flex justify-center text-xs uppercase">
              <span className="bg-transparent px-2 text-zinc-500 font-medium tracking-wider">veya e-posta</span>
            </div>
          </div>

          <form onSubmit={handleLogin} className="space-y-4">
            {error && <div className="p-4 text-sm font-medium text-red-200 bg-red-900/40 rounded-lg border border-red-500/50 flex items-center animate-shake">{error}</div>}
            <div className="space-y-2">
              <Label htmlFor="email" className="text-zinc-300 font-medium">E-posta Adresi</Label>
              <Input
                id="email"
                type="email"
                placeholder="ornek@sirket.com"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                required
                className="h-11 bg-zinc-950/50 border-zinc-700 text-white placeholder:text-zinc-600 focus:border-white/20 focus:ring-white/10 transition-colors"
              />
            </div>
            <div className="space-y-2">
              <div className="flex items-center justify-between">
                <Label htmlFor="password" className="text-zinc-300 font-medium">Şifre</Label>
              </div>
              <Input
                id="password"
                type="password"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                required
                className="h-11 bg-zinc-950/50 border-zinc-700 text-white focus:border-white/20 focus:ring-white/10 transition-colors"
              />
            </div>
            <Button
              type="submit"
              className="w-full h-11 bg-indigo-600 hover:bg-indigo-500 text-white font-medium transition-all duration-200 hover:scale-[1.02] active:scale-[0.98] shadow-lg shadow-indigo-500/20"
              disabled={loading}
            >
              {loading ? (
                <div className="flex items-center justify-center gap-2">
                  <div className="w-4 h-4 border-2 border-white/30 border-t-white rounded-full animate-spin" />
                  <span>Giriş Yapılıyor...</span>
                </div>
              ) : (
                "Giriş Yap"
              )}
            </Button>
          </form>
        </CardContent>
      </Card>

      {/* Footer / Copyright */}
      <div className="absolute bottom-6 text-zinc-500 text-sm font-medium">
        &copy; {new Date().getFullYear()} E-Ticaret Yönetim Paneli
      </div>
    </div>
  )
}
