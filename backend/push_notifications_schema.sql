-- Create a table to store Push Subscriptions
create table if not exists public.push_subscriptions (
  id uuid not null default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  subscription jsonb not null,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone default now(),
  constraint push_subscriptions_pkey primary key (id),
  constraint push_subscriptions_subscription_key unique (subscription)
);

-- RLS Policies
alter table public.push_subscriptions enable row level security;

drop policy if exists "Users can insert their own subscriptions" on public.push_subscriptions;
create policy "Users can insert their own subscriptions"
  on public.push_subscriptions for insert
  with check (auth.uid() = user_id);

drop policy if exists "Users can read their own subscriptions" on public.push_subscriptions;
create policy "Users can read their own subscriptions"
  on public.push_subscriptions for select
  using (auth.uid() = user_id);

drop policy if exists "Users can delete their own subscriptions" on public.push_subscriptions;
create policy "Users can delete their own subscriptions"
  on public.push_subscriptions for delete
  using (auth.uid() = user_id);

drop policy if exists "Users can update their own subscriptions" on public.push_subscriptions;
create policy "Users can update their own subscriptions"
  on public.push_subscriptions for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
