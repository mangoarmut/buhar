import { NextRequest, NextResponse } from "next/server"
import { S3Client, PutObjectCommand } from "@aws-sdk/client-s3"
import { getSignedUrl } from "@aws-sdk/s3-request-presigner"
import sharp from "sharp"

// Cloudflare R2 client configuration
const R2 = new S3Client({
  region: "auto",
  endpoint: process.env.R2_ENDPOINT!,
  credentials: {
    accessKeyId: process.env.R2_ACCESS_KEY_ID!,
    secretAccessKey: process.env.R2_SECRET_ACCESS_KEY!,
  },
})

const BUCKET_NAME = process.env.R2_BUCKET_NAME!
const PUBLIC_URL = process.env.R2_PUBLIC_URL!

// Allowed file types
const ALLOWED_TYPES = ["image/jpeg", "image/png", "image/webp", "image/gif"]
const MAX_SIZE = 10 * 1024 * 1024 // 10MB

/**
 * Resmi WebP formatına çevirir ve optimize eder
 */
async function optimizeImage(buffer: Buffer, contentType: string): Promise<Buffer> {
  try {
    // Sharp ile WebP'e çevir ve optimize et
    const optimized = await sharp(buffer)
      .webp({ quality: 85 }) // WebP formatı, %85 kalite
      .resize(1200, 1200, { 
        fit: "inside", 
        withoutEnlargement: true 
      })
      .toBuffer()
    
    return optimized
  } catch (error) {
    console.error("Image optimization failed, using original:", error)
    return buffer
  }
}

/**
 * Generate presigned URL for client-side upload
 */
export async function GET(request: NextRequest) {
  try {
    const { searchParams } = new URL(request.url)
    const filename = searchParams.get("filename")
    const contentType = searchParams.get("contentType")

    if (!filename || !contentType) {
      return NextResponse.json(
        { error: "filename and contentType are required" },
        { status: 400 }
      )
    }

    if (!ALLOWED_TYPES.includes(contentType)) {
      return NextResponse.json(
        { error: `Invalid file type. Allowed: ${ALLOWED_TYPES.join(", ")}` },
        { status: 400 }
      )
    }

    // WebP olarak kaydet
    const timestamp = Date.now()
    const key = `products/${timestamp}-${Math.random().toString(36).substring(7)}.webp`

    const command = new PutObjectCommand({
      Bucket: BUCKET_NAME,
      Key: key,
      ContentType: "image/webp",
    })

    const presignedUrl = await getSignedUrl(R2, command, { expiresIn: 3600 })

    return NextResponse.json({
      uploadUrl: presignedUrl,
      publicUrl: `${PUBLIC_URL}/${key}`,
      key,
    })
  } catch (error) {
    console.error("Error generating presigned URL:", error)
    return NextResponse.json(
      { error: "Failed to generate upload URL" },
      { status: 500 }
    )
  }
}

/**
 * Direct server-side upload with WebP conversion
 */
export async function POST(request: NextRequest) {
  try {
    const formData = await request.formData()
    const file = formData.get("file") as File | null

    if (!file) {
      return NextResponse.json({ error: "File is required" }, { status: 400 })
    }

    if (!ALLOWED_TYPES.includes(file.type)) {
      return NextResponse.json(
        { error: `Invalid file type. Allowed: ${ALLOWED_TYPES.join(", ")}` },
        { status: 400 }
      )
    }

    if (file.size > MAX_SIZE) {
      return NextResponse.json(
        { error: "File size exceeds 10MB limit" },
        { status: 400 }
      )
    }

    // Resmi buffer'a çevir
    const originalBuffer = Buffer.from(await file.arrayBuffer())
    
    // WebP'e çevir ve optimize et
    const optimizedBuffer = await optimizeImage(originalBuffer, file.type)

    // Unique filename (her zaman .webp)
    const timestamp = Date.now()
    const key = `products/${timestamp}-${Math.random().toString(36).substring(7)}.webp`

    const command = new PutObjectCommand({
      Bucket: BUCKET_NAME,
      Key: key,
      Body: optimizedBuffer,
      ContentType: "image/webp",
    })

    await R2.send(command)

    const publicUrl = `${PUBLIC_URL}/${key}`

    // Boyut karşılaştırması logla
    const sizeBefore = (originalBuffer.length / 1024).toFixed(1)
    const sizeAfter = (optimizedBuffer.length / 1024).toFixed(1)
    console.log(`Image optimized: ${sizeBefore}KB → ${sizeAfter}KB (${file.name})`)

    return NextResponse.json({
      success: true,
      url: publicUrl,
      key,
      optimization: {
        originalSize: originalBuffer.length,
        optimizedSize: optimizedBuffer.length,
        savedPercent: Math.round((1 - optimizedBuffer.length / originalBuffer.length) * 100),
      },
    })
  } catch (error) {
    console.error("Error uploading file:", error)
    return NextResponse.json(
      { error: "Failed to upload file" },
      { status: 500 }
    )
  }
}
