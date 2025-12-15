import * as React from 'react'
import {
    Html,
    Head,
    Body,
    Container,
    Section,
    Text,
    Hr,
    Row,
    Column,
} from '@react-email/components'

interface OrderItem {
    name: string
    quantity: number
    price: number
}

interface OrderConfirmationEmailProps {
    orderNumber: string
    customerName: string
    total: number
    items: OrderItem[]
}

export function OrderConfirmationEmail({
    orderNumber,
    customerName,
    total,
    items,
}: OrderConfirmationEmailProps) {
    const formatPrice = (price: number) => {
        return new Intl.NumberFormat('tr-TR', {
            style: 'currency',
            currency: 'TRY',
        }).format(price)
    }

    return (
        <Html>
            <Head />
            <Body style={main}>
                <Container style={container}>
                    <Section style={section}>
                        <Text style={logo}>🎃 HLWLikit</Text>
                        <Text style={heading}>Sipariş Onayı</Text>
                        <Text style={text}>
                            Merhaba {customerName},
                        </Text>
                        <Text style={text}>
                            Siparişiniz başarıyla alındı! Sipariş numaranız: <strong>#{orderNumber}</strong>
                        </Text>

                        <Hr style={hr} />

                        <Text style={subheading}>Sipariş Detayları</Text>

                        {items.map((item, index) => (
                            <Row key={index} style={itemRow}>
                                <Column style={itemName}>
                                    {item.name} x{item.quantity}
                                </Column>
                                <Column style={itemPrice}>
                                    {formatPrice(item.price * item.quantity)}
                                </Column>
                            </Row>
                        ))}

                        <Hr style={hr} />

                        <Row style={totalRow}>
                            <Column style={totalLabel}>
                                <strong>Toplam</strong>
                            </Column>
                            <Column style={totalPrice}>
                                <strong>{formatPrice(total)}</strong>
                            </Column>
                        </Row>

                        <Hr style={hr} />

                        <Text style={footer}>
                            Siparişiniz hazırlandığında size bildirim göndereceğiz.
                            <br />
                            Sorularınız için: destek@hlwlikit.com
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

const subheading = {
    fontSize: '18px',
    fontWeight: 'bold',
    color: '#1a1a1a',
    marginBottom: '16px',
}

const text = {
    fontSize: '16px',
    lineHeight: '24px',
    color: '#4a4a4a',
}

const hr = {
    borderColor: '#e5e7eb',
    margin: '24px 0',
}

const itemRow = {
    marginBottom: '8px',
}

const itemName = {
    fontSize: '14px',
    color: '#4a4a4a',
}

const itemPrice = {
    fontSize: '14px',
    color: '#4a4a4a',
    textAlign: 'right' as const,
}

const totalRow = {
    marginTop: '16px',
}

const totalLabel = {
    fontSize: '16px',
    color: '#1a1a1a',
}

const totalPrice = {
    fontSize: '16px',
    color: '#f97316',
    textAlign: 'right' as const,
}

const footer = {
    fontSize: '14px',
    color: '#6b7280',
    textAlign: 'center' as const,
    marginTop: '24px',
}
