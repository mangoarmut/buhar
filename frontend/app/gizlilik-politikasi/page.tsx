'use client';

import { useEffect, useState } from 'react';
import { createClient } from '@/lib/supabase/client';
import ReactMarkdown from 'react-markdown';

export default function GizlilikPolitikasiPage() {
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
                    .select('name, policy_privacy')
                    .eq('domain', domain)
                    .single();

                if (error) throw error;

                setStoreName(data.name || '');
                setPolicy(data.policy_privacy || 'Gizlilik politikası henüz eklenmemiş.');
            } catch (error) {
                console.error('Error loading policy:', error);
                setPolicy('Gizlilik politikası yüklenirken bir hata oluştu.');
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
                <h1 className="text-3xl font-bold text-gray-900 mb-2">Gizlilik Politikası</h1>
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
