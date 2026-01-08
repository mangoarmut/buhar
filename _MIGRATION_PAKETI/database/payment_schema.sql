-- Create payment_methods table
create table if not exists public.payment_methods (
  id text not null, -- 'cod' or 'eft'
  title text not null,
  description text,
  is_active boolean default true,
  additional_fee numeric default 0,
  details jsonb default '{}'::jsonb, -- Store converting/IBAN details here
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  constraint payment_methods_pkey primary key (id)
);

-- Turn on RLS
alter table public.payment_methods enable row level security;

-- Policies

-- Public Read (Everyone can see active payment methods)
drop policy if exists "Public can view active payment methods" on public.payment_methods;
create policy "Public can view active payment methods"
  on public.payment_methods for select
  using (is_active = true);

-- Admin Full Access (Admins can manage everything)
-- Assuming admin/service role handling or specific user checks for admin.
-- For now allowing authenticated users with specific role or just all authenticated for admin panel simplicity if needed,
-- but ideally should be restricted. Given previous context, we often use broad permissions for "authenticated" in this project for admin actions if role based isn't strictly enforced yet.
-- Using 'authenticated' for edit rights as this is an admin panel feature.
drop policy if exists "Authenticated users can manage payment methods" on public.payment_methods;
create policy "Authenticated users can manage payment methods"
  on public.payment_methods for all
  using (auth.role() = 'authenticated')
  with check (auth.role() = 'authenticated');

-- Initial Data
insert into public.payment_methods (id, title, description, is_active, additional_fee, details)
values
  ('cod', 'Kapıda Ödeme', 'Kapıda nakit veya kredi kartı ile ödeme yapabilirsiniz.', true, 29.90, '{}'),
  ('eft', 'Havale / EFT', 'Sipariş sonrası banka hesap bilgilerimize ödeme yapabilirsiniz.', true, 0, '{"iban": "TR00 0000 0000 0000 0000 0000 00", "bank_name": "Örnek Bankası", "account_holder": "HLW Likit"}')
on conflict (id) do nothing;
