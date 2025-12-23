-- Enable the pg_net extension to send HTTP requests from Postgres
create extension if not exists pg_net;

-- Create a Trigger Function that calls Edge Function
create or replace function public.trigger_notify_users()
returns trigger
language plpgsql
security definer
as $$
begin
  -- Call the Edge Function via pg_net (asynchronous)
  -- URL should be configured or hardcoded to your project URL
  -- Replace PROJECT_REF with your actual supabase project ref if needed, or use a relative path if supported locally, 
  -- but usually pg_net needs full URL.
  -- For stability with Edge Functions, we typically use the net.http_post
  
  -- NOTE: You must replace 'YOUR_PROJECT_REF' with your actual project reference id.
  -- Or provide the full URL in the migration instruction.
  -- Since I don't know the REF, I'm assuming a common pattern or asking user to replace it.
  
  perform net.http_post(
      url := 'https://YOUR_PROJECT_REF.supabase.co/functions/v1/notify-users',
      headers := '{"Content-Type": "application/json", "Authorization": "Bearer SERVICE_ROLE_KEY"}'::jsonb,
      body := jsonb_build_object(
          'type', TG_OP,
          'table', TG_TABLE_NAME,
          'record', row_to_json(NEW),
          'old_record', row_to_json(OLD)
      )
  );

  return new;
end;
$$;

-- Trigger for Orders (Status Change)
drop trigger if exists on_order_status_change on public.orders;
create trigger on_order_status_change
after update on public.orders
for each row
when (old.status is distinct from new.status)
execute function public.trigger_notify_users();

-- Trigger for Messages (Admin Reply)
drop trigger if exists on_message_reply on public.contact_messages;
create trigger on_message_reply
after update on public.contact_messages
for each row
when (old.admin_reply is distinct from new.admin_reply and new.admin_reply is not null)
execute function public.trigger_notify_users();
