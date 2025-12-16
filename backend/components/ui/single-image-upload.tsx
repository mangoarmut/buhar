"use client"

import React, { useState, useCallback, useRef } from "react"
import { Upload, X, Loader2, ImageIcon } from "lucide-react"
import { cn } from "@/lib/utils"

interface SingleImageUploadProps {
    value?: string | null
    onChange: (url: string | null) => void
    className?: string
    aspectRatio?: "square" | "video" | "wide"
}

export function SingleImageUpload({
    value,
    onChange,
    className,
    aspectRatio = "square",
}: SingleImageUploadProps) {
    const [isUploading, setIsUploading] = useState(false)
    const [isDragging, setIsDragging] = useState(false)
    const [error, setError] = useState<string | null>(null)
    const inputRef = useRef<HTMLInputElement>(null)

    const aspectClasses = {
        square: "aspect-square",
        video: "aspect-video",
        wide: "aspect-[2/1]",
    }

    const uploadFile = async (file: File): Promise<string | null> => {
        try {
            const formData = new FormData()
            formData.append("file", file)

            const response = await fetch("/api/upload", {
                method: "POST",
                body: formData,
            })

            if (!response.ok) {
                const data = await response.json()
                throw new Error(data.error || "Upload failed")
            }

            const data = await response.json()
            return data.url
        } catch (err) {
            console.error("Upload error:", err)
            setError("Yükleme başarısız")
            return null
        }
    }

    const handleFile = useCallback(
        async (file: File) => {
            setError(null)

            // Validate file type
            if (!["image/jpeg", "image/png", "image/webp", "image/gif"].includes(file.type)) {
                setError("Sadece JPEG, PNG, WebP ve GIF desteklenir")
                return
            }

            setIsUploading(true)
            const url = await uploadFile(file)
            if (url) {
                onChange(url)
            }
            setIsUploading(false)
        },
        [onChange]
    )

    const handleDrop = useCallback(
        (e: React.DragEvent) => {
            e.preventDefault()
            setIsDragging(false)
            if (e.dataTransfer.files[0]) {
                handleFile(e.dataTransfer.files[0])
            }
        },
        [handleFile]
    )

    const handleDragOver = useCallback((e: React.DragEvent) => {
        e.preventDefault()
        setIsDragging(true)
    }, [])

    const handleDragLeave = useCallback((e: React.DragEvent) => {
        e.preventDefault()
        setIsDragging(false)
    }, [])

    const handleInputChange = useCallback(
        (e: React.ChangeEvent<HTMLInputElement>) => {
            if (e.target.files?.[0]) {
                handleFile(e.target.files[0])
            }
        },
        [handleFile]
    )

    const removeImage = useCallback(() => {
        onChange(null)
    }, [onChange])

    return (
        <div className={cn("space-y-2", className)}>
            {value ? (
                // Image preview
                <div className={cn("relative group rounded-lg overflow-hidden border border-border bg-muted", aspectClasses[aspectRatio])}>
                    <img
                        src={value}
                        alt="Kategori görseli"
                        className="w-full h-full object-cover"
                    />
                    <button
                        type="button"
                        onClick={removeImage}
                        className="absolute top-2 right-2 p-1.5 rounded-full bg-black/50 text-white opacity-0 group-hover:opacity-100 transition-opacity hover:bg-black/70"
                    >
                        <X className="h-4 w-4" />
                    </button>
                </div>
            ) : (
                // Upload zone
                <div
                    onClick={() => inputRef.current?.click()}
                    onDrop={handleDrop}
                    onDragOver={handleDragOver}
                    onDragLeave={handleDragLeave}
                    className={cn(
                        "border-2 border-dashed rounded-lg p-6 text-center cursor-pointer transition-colors",
                        aspectClasses[aspectRatio],
                        "flex flex-col items-center justify-center",
                        isDragging
                            ? "border-primary bg-primary/10"
                            : "border-border hover:border-primary/50 bg-muted/50",
                        isUploading && "pointer-events-none opacity-60"
                    )}
                >
                    <input
                        ref={inputRef}
                        type="file"
                        accept="image/jpeg,image/png,image/webp,image/gif"
                        onChange={handleInputChange}
                        className="hidden"
                        disabled={isUploading}
                    />

                    {isUploading ? (
                        <>
                            <Loader2 className="h-8 w-8 text-muted-foreground animate-spin" />
                            <p className="text-sm text-muted-foreground mt-2">Yükleniyor...</p>
                        </>
                    ) : (
                        <>
                            <ImageIcon className="h-8 w-8 text-muted-foreground" />
                            <p className="text-sm text-muted-foreground mt-2">
                                Resim yüklemek için tıklayın
                            </p>
                        </>
                    )}
                </div>
            )}

            {error && <p className="text-sm text-destructive">{error}</p>}
        </div>
    )
}
