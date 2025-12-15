import * as React from 'react'
import {
    Html,
    Head,
    Body,
    Container,
    Section,
    Text,
    Button,
    Hr,
} from '@react-email/components'

interface PasswordResetEmailProps {
    resetLink: string
}

export function PasswordResetEmail({ resetLink }: PasswordResetEmailProps) {
    return (
        <Html>
            <Head />
            <Body style={main}>
                <Container style={container}>
                    <Section style={section}>
                        <Text style={logo}>🎃 HLWLikit</Text>
                        <Text style={heading}>Şifre Sıfırlama</Text>
                        <Text style={text}>
                            Hesabınız için şifre sıfırlama talebinde bulundunuz.
                            Aşağıdaki butona tıklayarak yeni şifrenizi belirleyebilirsiniz.
                        </Text>
                        <Button style={button} href={resetLink}>
                            Şifremi Sıfırla
                        </Button>
                        <Text style={smallText}>
                            Bu bağlantı 1 saat geçerlidir.
                        </Text>
                        <Hr style={hr} />
                        <Text style={footer}>
                            Eğer bu talebi siz yapmadıysanız, bu e-postayı görmezden gelebilirsiniz.
                        </Text>
                    </Section>
                </Container>
            </Body>
        </Html>
    )
}

// Styles
const main = {
    backgroundColor: '#f6f9fc',
    fontFamily: '-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif',
}

const container = {
    margin: '0 auto',
    padding: '40px 20px',
    maxWidth: '560px',
}

const section = {
    backgroundColor: '#ffffff',
    borderRadius: '8px',
    padding: '40px',
    boxShadow: '0 2px 8px rgba(0, 0, 0, 0.05)',
}

const logo = {
    fontSize: '32px',
    textAlign: 'center' as const,
    marginBottom: '24px',
}

const heading = {
    fontSize: '24px',
    fontWeight: 'bold',
    textAlign: 'center' as const,
    color: '#1a1a1a',
    marginBottom: '16px',
}

const text = {
    fontSize: '16px',
    lineHeight: '24px',
    color: '#4a4a4a',
    textAlign: 'center' as const,
    marginBottom: '24px',
}

const button = {
    backgroundColor: '#f97316',
    borderRadius: '6px',
    color: '#ffffff',
    fontSize: '16px',
    fontWeight: 'bold',
    padding: '12px 24px',
    textDecoration: 'none',
    display: 'block',
    textAlign: 'center' as const,
    marginBottom: '16px',
}

const smallText = {
    fontSize: '14px',
    color: '#6b7280',
    textAlign: 'center' as const,
}

const hr = {
    borderColor: '#e5e7eb',
    margin: '24px 0',
}

const footer = {
    fontSize: '12px',
    color: '#9ca3af',
    textAlign: 'center' as const,
}
