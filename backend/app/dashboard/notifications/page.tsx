import { createClient } from "@/lib/supabase/server"
import { NotificationsPageClient } from "@/components/admin/notifications/notifications-page-client"

export default async function NotificationsPage() {
  const supabase = await createClient()

  const { data: notifications } = await supabase
    .from("notifications")
    .select("*")
    .order("created_at", { ascending: false })
    .limit(50)

  return <NotificationsPageClient initialNotifications={notifications || []} />
}
