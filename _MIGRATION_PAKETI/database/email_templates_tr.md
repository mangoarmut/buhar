# Supabase E-Posta Şablonları (Türkçe)

Aşağıdaki HTML kodlarını Supabase Panelinde **Authentication -> Check Email Templates** kısmına yapıştırabilirsiniz.

---

## 1. E-Posta Doğrulama (Confirm Signup)
**Subject:** HLW Likit - Hesabınızı Doğrulayın

```html
<h2>Hoşgeldiniz!</h2>
<p>HLW Likit sistemine kaydınız alındı.</p>
<p>Hesabınızı doğrulamak için lütfen aşağıdaki bağlantıya tıklayın:</p>
<p>
  <a href="{{ .ConfirmationURL }}" style="background-color: #F97316; color: white; padding: 10px 20px; text-decoration: none; border-radius: 5px;">Hesabımı Doğrula</a>
</p>
<p>veya bu linki tarayıcınıza yapıştırın: {{ .ConfirmationURL }}</p>
```

---

## 2. Kullanıcı Daveti (Invite User)
**Subject:** HLW Likit Yönetim Paneli Daveti

```html
<h2>Ekibe Katılın!</h2>
<p>Sizi HLW Likit Yönetim Paneline davet ediyoruz.</p>
<p>Giriş yapmak ve şifrenizi belirlemek için tıklayın:</p>
<p>
  <a href="{{ .SiteURL }}/login#access_token={{ .Token }}&refresh_token={{ .RefreshToken }}&type=invite" style="background-color: #F97316; color: white; padding: 10px 20px; text-decoration: none; border-radius: 5px;">Daveti Kabul Et</a>
</p>
```

---

## 3. Şifre Sıfırlama (Reset Password)
**Subject:** Şifre Sıfırlama İsteği

```html
<h2>Şifrenizi mi unuttunuz?</h2>
<p>Hesabınız için şifre sıfırlama talebi aldık.</p>
<p>Şifrenizi yenilemek için aşağıdaki butona tıklayın:</p>
<p>
  <a href="{{ .SiteURL }}/reset-password#access_token={{ .Token }}&refresh_token={{ .RefreshToken }}&type=recovery" style="background-color: #F97316; color: white; padding: 10px 20px; text-decoration: none; border-radius: 5px;">Şifremi Sıfırla</a>
</p>
<p>Eğer bu isteği siz yapmadıysanız, bu e-postayı görmezden gelebilirsiniz.</p>
```

---

## 4. Email Değişikliği (Change Email Address)
**Subject:** E-Posta Adresi Değişikliği

```html
<h2>E-Posta Değişikliği</h2>
<p>Hesabınızın e-posta adresini değiştirmek için aşağıdaki bağlantıya tıklayın:</p>
<p>
  <a href="{{ .ConfirmationURL }}" style="background-color: #F97316; color: white; padding: 10px 20px; text-decoration: none; border-radius: 5px;">Değişikliği Onayla</a>
</p>
```
