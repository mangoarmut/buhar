"use client"

import { X, CheckCircle, AlertCircle, AlertTriangle, Info } from "lucide-react"
import { useToast } from "@/lib/toast-context"
import { Button } from "@/components/ui/button"

const icons = {
  success: CheckCircle,
  error: AlertCircle,
  warning: AlertTriangle,
  info: Info,
}

const colors = {
  success: "bg-green-500/10 border-green-500/50 text-green-500",
  error: "bg-red-500/10 border-red-500/50 text-red-500",
  warning: "bg-yellow-500/10 border-yellow-500/50 text-yellow-500",
  info: "bg-blue-500/10 border-blue-500/50 text-blue-500",
}

export function ToastContainer() {
  const { toasts, removeToast } = useToast()

  if (toasts.length === 0) return null

  return (
    <div className="fixed bottom-4 right-4 z-[100] flex flex-col gap-2">
      {toasts.map((toast) => {
        const Icon = icons[toast.type]
        return (
          <div
            key={toast.id}
            className={`flex items-start gap-3 rounded-lg border p-4 shadow-lg backdrop-blur-sm animate-in slide-in-from-right-full ${colors[toast.type]}`}
          >
            <Icon className="h-5 w-5 shrink-0 mt-0.5" />
            <div className="flex-1">
              <p className="font-medium text-foreground">{toast.title}</p>
              {toast.description && <p className="text-sm text-muted-foreground mt-1">{toast.description}</p>}
            </div>
            <Button variant="ghost" size="icon" className="h-6 w-6 shrink-0" onClick={() => removeToast(toast.id)}>
              <X className="h-4 w-4" />
            </Button>
          </div>
        )
      })}
    </div>
  )
}
