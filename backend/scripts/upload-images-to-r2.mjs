/**
 * R2 Image Upload Script
 * Frontend'deki ürün resimlerini Cloudflare R2'ye yükler
 * 
 * Kullanım: node scripts/upload-images-to-r2.mjs
 */

import { S3Client, PutObjectCommand } from "@aws-sdk/client-s3"
import { readFileSync, readdirSync } from "fs"
import { join, extname, basename } from "path"
import { config } from "dotenv"

// .env.local dosyasını yükle
config({ path: ".env.local" })

const R2 = new S3Client({
  region: "auto",
  endpoint: process.env.R2_ENDPOINT,
  credentials: {
    accessKeyId: process.env.R2_ACCESS_KEY_ID,
    secretAccessKey: process.env.R2_SECRET_ACCESS_KEY,
  },
})

const BUCKET_NAME = process.env.R2_BUCKET_NAME
const PUBLIC_URL = process.env.R2_PUBLIC_URL
const FRONTEND_PUBLIC = "../frontend/public"

// Yüklenecek resim dosyaları
const IMAGE_EXTENSIONS = [".jpg", ".jpeg", ".png", ".webp", ".gif"]

async function uploadFile(filePath, key) {
  const fileBuffer = readFileSync(filePath)
  const ext = extname(filePath).toLowerCase()
  
  const contentTypeMap = {
    ".jpg": "image/jpeg",
    ".jpeg": "image/jpeg",
    ".png": "image/png",
    ".webp": "image/webp",
    ".gif": "image/gif",
  }

  const command = new PutObjectCommand({
    Bucket: BUCKET_NAME,
    Key: key,
    Body: fileBuffer,
    ContentType: contentTypeMap[ext] || "image/jpeg",
  })

  await R2.send(command)
  return `${PUBLIC_URL}/${key}`
}

async function main() {
  console.log("🚀 R2 Image Upload Script")
  console.log("========================\n")
  
  // Konfigürasyonu kontrol et
  if (!process.env.R2_ENDPOINT || !process.env.R2_ACCESS_KEY_ID) {
    console.error("❌ R2 credentials not configured in .env.local")
    process.exit(1)
  }

  console.log(`📦 Bucket: ${BUCKET_NAME}`)
  console.log(`🌐 Public URL: ${PUBLIC_URL}\n`)

  // Frontend public dizinindeki resimleri bul
  const publicDir = join(process.cwd(), FRONTEND_PUBLIC)
  const files = readdirSync(publicDir)
  
  const imageFiles = files.filter(f => 
    IMAGE_EXTENSIONS.includes(extname(f).toLowerCase()) &&
    !f.includes("placeholder") && 
    !f.includes("icon")
  )

  console.log(`📁 Found ${imageFiles.length} images to upload\n`)

  const uploadedUrls = {}
  
  for (const file of imageFiles) {
    const filePath = join(publicDir, file)
    const key = `products/${file}`
    
    try {
      console.log(`⬆️  Uploading: ${file}`)
      const url = await uploadFile(filePath, key)
      uploadedUrls[`/${file}`] = url
      console.log(`   ✅ ${url}`)
    } catch (error) {
      console.error(`   ❌ Failed: ${error.message}`)
    }
  }

  console.log("\n========================")
  console.log("📋 URL Mapping (for SQL):\n")
  
  // SQL için kullanılacak URL mapping'i çıktıla
  for (const [localPath, r2Url] of Object.entries(uploadedUrls)) {
    console.log(`'${localPath}' => '${r2Url}'`)
  }

  console.log("\n✨ Done! Update the seed SQL with these R2 URLs")
  
  // JSON olarak da kaydet
  const mappingJson = JSON.stringify(uploadedUrls, null, 2)
  console.log("\n📄 JSON Mapping:")
  console.log(mappingJson)
}

main().catch(console.error)
