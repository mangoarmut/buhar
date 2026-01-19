interface SendEmailParams {
  to: string
  subject: string
  html: string
  apiKey: string
  from: string
}

export async function sendEmail({ to, subject, html, apiKey, from }: SendEmailParams): Promise<boolean> {
  if (!apiKey || !from) {
    console.warn('[Resend] Missing API Key or Sender Email. Skipping email.')
    return false
  }

  try {
    const response = await fetch('https://api.resend.com/emails', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${apiKey}`,
      },
      body: JSON.stringify({
        from: from,
        to: [to],
        subject: subject,
        html: html,
      }),
    })

    const data = await response.json()

    if (!response.ok) {
      console.error('[Resend] Error sending email:', data)
      return false
    }

    console.log('[Resend] Email sent successfully:', data.id)
    return true
  } catch (error) {
    console.error('[Resend] Exception sending email:', error)
    return false
  }
}
