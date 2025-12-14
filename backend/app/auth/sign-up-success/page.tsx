import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Mail } from "lucide-react"
import Link from "next/link"
import { Button } from "@/components/ui/button"

export default function SignUpSuccessPage() {
  return (
    <div className="min-h-screen flex items-center justify-center bg-muted/30">
      <Card className="w-full max-w-md text-center">
        <CardHeader>
          <div className="flex justify-center mb-4">
            <div className="flex items-center justify-center w-12 h-12 rounded-lg bg-primary text-primary-foreground">
              <Mail className="w-6 h-6" />
            </div>
          </div>
          <CardTitle className="text-2xl">E-postanızı Kontrol Edin</CardTitle>
          <CardDescription>
            Hesabınızı doğrulamak için e-posta adresinize bir onay bağlantısı gönderdik.
          </CardDescription>
        </CardHeader>
        <CardContent>
          <Button asChild variant="outline" className="w-full bg-transparent">
            <Link href="/auth/login">Giriş Sayfasına Dön</Link>
          </Button>
        </CardContent>
      </Card>
    </div>
  )
}
