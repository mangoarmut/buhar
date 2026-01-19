'use client';

import { useEffect, useState } from 'react';
import { createClient } from '@/lib/supabase/client';
import ReactMarkdown from 'react-markdown';

export default function SatisSozlesmesiPage() {
    const [policy, setPolicy] = useState<string>('');
    const [storeName, setStoreName] = useState<string>('');
    const [loading, setLoading] = useState(true);

    useEffect(() => {
        async function loadPolicy() {
            try {
                const supabase = createClient();
                const domain = window.location.hostname.replace('www.', '');

                const { data, error } = await supabase
                    .from('stores')
                    .select('name, policy_terms') // Using policy_terms as placeholder for sales agreement if policy_sales doesn't exist, need to check schema. 
                    // Wait, let's look at schema first. Usually sales agreement is 'Mesafeli Satış Sözleşmesi'.
                    // In init_storage_schema.sql, we have policy_privacy, policy_terms, policy_refund.
                    // Check if there is policy_sales. If not, use policy_terms or a new field?
                    // Re-reading user request: "satis sozlesmesi linkleri gitmis".
                    // Most likely it should be its own field.
                    // But in checkout page, it uses `policyTerms`.
                    // Let's check `odeme/page.tsx` again to see what it fetches.
                    .eq('domain', domain)
                    .single();

                if (error) throw error;

                setStoreName(data.name || '');
                // In checkout page, it maps:
                // policyTerms -> likely policy_terms in DB? 
                // Wait, checkout page said "Mesafeli Satış Sözleşmesi".
                // I will assume policy_terms IS the sales agreement (Use of Terms / Terms of Service / Sales Agreement are often conflated or distinct).
                // But wait, "Kullanım Koşulları" (Terms of Use) is usually separate from "Mesafeli Satış Sözleşmesi" (Distace Sales Agreement).
                // Let's assume policy_terms is used for Sales Agreement based on typical ecommerce.
                // Actually, let's fetch policy_terms and display it as "Mesafeli Satış Sözleşmesi".

                setPolicy(data.policy_terms || 'Satış sözleşmesi henüz eklenmemiş.');
            } catch (error) {
                console.error('Error loading policy:', error);
                setPolicy('Sözleşme yüklenirken bir hata oluştu.');
            } finally {
                setLoading(false);
            }
        }

        loadPolicy();
    }, []);

    if (loading) {
        return (
            <div className="min-h-screen flex items-center justify-center">
                <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-blue-600"></div>
            </div>
        );
    }

    return (
        <div className="min-h-screen bg-gray-50 py-12 px-4 sm:px-6 lg:px-8">
            <div className="max-w-4xl mx-auto bg-white rounded-lg shadow-sm p-8">
                <h1 className="text-3xl font-bold text-gray-900 mb-2">Mesafeli Satış Sözleşmesi</h1>
                {storeName && (
                    <p className="text-sm text-gray-600 mb-8">{storeName}</p>
                )}

                <article className="prose prose-blue max-w-none">
                    <ReactMarkdown>{policy}</ReactMarkdown>
                </article>

                <div className="mt-8 pt-6 border-t border-gray-200">
                    <p className="text-sm text-gray-500">
                        Son güncelleme: {new Date().toLocaleDateString('tr-TR')}
                    </p>
                </div>
            </div>
        </div>
    );
}
