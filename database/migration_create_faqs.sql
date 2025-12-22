-- Create store_faqs table
CREATE TABLE IF NOT EXISTS public.store_faqs (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    store_id UUID NOT NULL REFERENCES public.stores(id) ON DELETE CASCADE,
    question TEXT NOT NULL,
    answer TEXT NOT NULL,
    display_order INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Enable RLS
ALTER TABLE public.store_faqs ENABLE ROW LEVEL SECURITY;

-- Create policies
CREATE POLICY "Public FAQs are viewable by everyone" 
ON public.store_faqs FOR SELECT 
USING (true);

CREATE POLICY "Store owners can manage their own FAQs" 
ON public.store_faqs FOR ALL 
USING (store_id IN (
    SELECT store_id FROM public.user_roles WHERE user_id = auth.uid()
));

-- Add triggers for updated_at
CREATE TRIGGER update_store_faqs_updated_at
    BEFORE UPDATE ON public.store_faqs
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();
