"use client"

import type React from "react"
import dynamic from "next/dynamic"
import { Sidebar } from "@/components/admin/sidebar"
import { Header } from "@/components/admin/header"
import { useState } from "react"

// Dynamic import to prevent hydration mismatch with Radix UI
const CommandPalette = dynamic(() => import("@/components/admin/command-palette").then(mod => mod.CommandPalette), {
  ssr: false
})

export default function DashboardLayout({
  children,
}: {
  children: React.ReactNode
}) {
  const [sidebarOpen, setSidebarOpen] = useState(false)

  return (
    <div className="min-h-screen bg-background">
      <CommandPalette />
      <Sidebar isOpen={sidebarOpen} onClose={() => setSidebarOpen(false)} />

      <div className="lg:pl-[220px]">
        <Header onMenuClick={() => setSidebarOpen(true)} />
        <main className="p-4 md:p-6">{children}</main>
      </div>
    </div>
  )
}
