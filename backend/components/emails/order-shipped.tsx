
import * as React from 'react';

interface OrderShippedEmailProps {
  customerName: string;
  orderNumber: string;
  trackingNumber?: string;
  carrier?: string;
}

export const OrderShippedEmail: React.FC<OrderShippedEmailProps> = ({
  customerName,
  orderNumber,
  trackingNumber,
  carrier,
}) => (
  <div style={{ fontFamily: 'sans-serif', lineHeight: '1.5', color: '#333' }}>
    <h1 style={{ color: '#000', fontSize: '24px' }}>Siparişiniz Kargoya Verildi! 🚚</h1>
    <p>Merhaba <strong>{customerName}</strong>,</p>
    <p><strong>{orderNumber}</strong> numaralı siparişiniz hazırlanıp kargoya verilmiştir.</p>
    
    <div style={{ margin: '20px 0', backgroundColor: '#f0f9ff', padding: '16px', borderRadius: '8px', borderLeft: '4px solid #0284c7' }}>
      <h3 style={{ fontSize: '16px', marginTop: '0', color: '#0369a1' }}>Kargo Bilgileri</h3>
      {carrier && <p style={{ margin: '5px 0' }}><strong>Kargo Firması:</strong> {carrier}</p>}
      {trackingNumber ? (
        <p style={{ margin: '5px 0' }}>
          <strong>Takip Numarası:</strong> {trackingNumber}
        </p>
      ) : (
        <p style={{ margin: '5px 0', fontStyle: 'italic' }}>Takip numarası yakında sms ile iletilecektir.</p>
      )}
    </div>

    <p style={{ fontSize: '14px', marginTop: '20px' }}>
      Siparişiniz yola çıktı ve en kısa sürede size ulaşacaktır.
    </p>

    <p style={{ fontSize: '12px', color: '#888', marginTop: '30px' }}>
      Bu e-posta otomatik olarak gönderilmiştir. Sorularınız için <a href="mailto:destek@buhar.co">destek@buhar.co</a> adresinden bize ulaşabilirsiniz.
    </p>
  </div>
);

export default OrderShippedEmail;
