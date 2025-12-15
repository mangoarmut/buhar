import { Resend } from 'resend'

// Lazy initialization to avoid build errors
let resendClient: Resend | null = null

function getResend(): Resend | null {
    if (!process.env.RESEND_API_KEY) {
        console.warn('RESEND_API_KEY not configured')
        return null
    }

    if (!resendClient) {
        resendClient = new Resend(process.env.RESEND_API_KEY)
    }

    return resendClient
}

const FROM_EMAIL = process.env.RESEND_FROM_EMAIL || 'HLWLikit <noreply@bildirim.hlwlikit.com>'

interface SendEmailOptions {
    to: string | string[]
    subject: string
    html?: string
    react?: React.ReactElement
}

export async function sendEmail(options: SendEmailOptions): Promise<{ success: boolean; error?: string }> {
    const resend = getResend()

    if (!resend) {
        console.error('Resend client not available')
        return { success: false, error: 'Email service not configured' }
    }

    try {
        const { data, error } = await resend.emails.send({
            from: FROM_EMAIL,
            to: Array.isArray(options.to) ? options.to : [options.to],
            subject: options.subject,
            html: options.html,
            react: options.react,
        })

        if (error) {
            console.error('Email send error:', error)
            return { success: false, error: error.message }
        }

        console.log('Email sent successfully:', data?.id)
        return { success: true }
    } catch (error) {
        console.error('Email send exception:', error)
        return { success: false, error: 'Failed to send email' }
    }
}

// Specific email functions
export async function sendPasswordResetEmail(email: string, resetLink: string): Promise<boolean> {
    const { PasswordResetEmail } = await import('@/components/emails/password-reset')

    const result = await sendEmail({
        to: email,
        subject: 'Şifre Sıfırlama - HLWLikit',
        react: PasswordResetEmail({ resetLink }),
    })

    return result.success
}

export async function sendOrderConfirmationEmail(
    email: string,
    orderDetails: {
        orderNumber: string
        customerName: string
        total: number
        items: Array<{ name: string; quantity: number; price: number }>
    }
): Promise<boolean> {
    const { OrderConfirmationEmail } = await import('@/components/emails/order-confirmation')

    const result = await sendEmail({
        to: email,
        subject: `Sipariş Onayı #${orderDetails.orderNumber} - HLWLikit`,
        react: OrderConfirmationEmail(orderDetails),
    })

    return result.success
}
