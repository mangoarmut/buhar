"use client"

import React, { useState, useCallback, useRef } from "react"
import { Upload, X, ImageIcon, Loader2 } from "lucide-react"
import { cn } from "@/lib/utils"

interface ImageUploadProps {
  value?: string[]
  onChange: (urls: string[]) => void
  maxFiles?: number
  className?: string
}

export function ImageUpload({
  value = [],
  onChange,
  maxFiles = 5,
  className,
}: ImageUploadProps) {
  const [isUploading, setIsUploading] = useState(false)
  const [isDragging, setIsDragging] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const inputRef = useRef<HTMLInputElement>(null)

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
      return null
    }
  }

  const handleFiles = useCallback(
    async (files: FileList | File[]) => {
      setError(null)
      const fileArray = Array.from(files)

      // Check max files limit
      if (value.length + fileArray.length > maxFiles) {
        setError(`En fazla ${maxFiles} görsel yükleyebilirsiniz`)
        return
      }

      // Filter valid image files
      const validFiles = fileArray.filter((file) =>
        ["image/jpeg", "image/png", "image/webp", "image/gif"].includes(file.type)
      )

      if (validFiles.length !== fileArray.length) {
        setError("Sadece JPEG, PNG, WebP ve GIF dosyaları desteklenir")
      }

      if (validFiles.length === 0) return

      setIsUploading(true)

      const uploadPromises = validFiles.map((file) => uploadFile(file))
      const results = await Promise.all(uploadPromises)

      const successfulUrls = results.filter((url): url is string => url !== null)
      
      if (successfulUrls.length > 0) {
        onChange([...value, ...successfulUrls])
      }

      if (successfulUrls.length < validFiles.length) {
        setError("Bazı dosyalar yüklenemedi")
      }

      setIsUploading(false)
    },
    [value, onChange, maxFiles]
  )

  const handleDrop = useCallback(
    (e: React.DragEvent) => {
      e.preventDefault()
      setIsDragging(false)
      handleFiles(e.dataTransfer.files)
    },
    [handleFiles]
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
      if (e.target.files) {
        handleFiles(e.target.files)
      }
    },
    [handleFiles]
  )

  const removeImage = useCallback(
    (indexToRemove: number) => {
      onChange(value.filter((_, index) => index !== indexToRemove))
    },
    [value, onChange]
  )

  return (
    <div className={cn("space-y-4", className)}>
      {/* Drop Zone */}
      <div
        onClick={() => inputRef.current?.click()}
        onDrop={handleDrop}
        onDragOver={handleDragOver}
        onDragLeave={handleDragLeave}
        className={cn(
          "border-2 border-dashed rounded-lg p-6 text-center cursor-pointer transition-colors",
          isDragging
            ? "border-blue-500 bg-blue-50"
            : "border-zinc-300 hover:border-zinc-400 bg-zinc-50",
          isUploading && "pointer-events-none opacity-60"
        )}
      >
        <input
          ref={inputRef}
          type="file"
          accept="image/jpeg,image/png,image/webp,image/gif"
          multiple
          onChange={handleInputChange}
          className="hidden"
          disabled={isUploading}
        />
        
        <div className="flex flex-col items-center gap-2">
          {isUploading ? (
            <>
              <Loader2 className="h-8 w-8 text-zinc-400 animate-spin" />
              <p className="text-sm text-zinc-600">Yükleniyor...</p>
            </>
          ) : (
            <>
              <Upload className="h-8 w-8 text-zinc-400" />
              <p className="text-sm text-zinc-600">
                <span className="font-medium text-zinc-900">Dosya seçin</span> veya sürükleyip bırakın
              </p>
              <p className="text-xs text-zinc-500">
                PNG, JPG, WebP, GIF (maks. 10MB)
              </p>
            </>
          )}
        </div>
      </div>

      {/* Error Message */}
      {error && (
        <p className="text-sm text-red-600">{error}</p>
      )}

      {/* Image Previews */}
      {value.length > 0 && (
        <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 gap-4">
          {value.map((url, index) => (
            <div
              key={index}
              className="relative group aspect-square rounded-lg overflow-hidden border border-zinc-200 bg-zinc-100"
            >
              <img
                src={url}
                alt={`Ürün görseli ${index + 1}`}
                className="w-full h-full object-cover"
              />
              <button
                type="button"
                onClick={() => removeImage(index)}
                className="absolute top-2 right-2 p-1 rounded-full bg-black/50 text-white opacity-0 group-hover:opacity-100 transition-opacity hover:bg-black/70"
              >
                <X className="h-4 w-4" />
              </button>
              {index === 0 && (
                <span className="absolute bottom-2 left-2 px-2 py-0.5 text-xs bg-black/50 text-white rounded">
                  Ana Görsel
                </span>
              )}
            </div>
          ))}
          
          {/* Add more placeholder */}
          {value.length < maxFiles && (
            <div
              onClick={() => inputRef.current?.click()}
              className="aspect-square rounded-lg border-2 border-dashed border-zinc-300 flex flex-col items-center justify-center gap-1 cursor-pointer hover:border-zinc-400 transition-colors"
            >
              <ImageIcon className="h-6 w-6 text-zinc-400" />
              <span className="text-xs text-zinc-500">Ekle</span>
            </div>
          )}
        </div>
      )}
    </div>
  )
}
