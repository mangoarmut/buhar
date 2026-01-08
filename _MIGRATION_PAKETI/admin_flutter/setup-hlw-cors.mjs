import { S3Client, PutBucketCorsCommand } from "@aws-sdk/client-s3";
import dotenv from "dotenv";

dotenv.config({ path: ".env" });

const r2Endpoint = process.env.R2_ENDPOINT;
const r2AccessKey = process.env.R2_ACCESS_KEY_ID;
const r2SecretKey = process.env.R2_SECRET_ACCESS_KEY;
const bucketName = process.env.R2_BUCKET_NAME || "hlwlikit";

if (!r2Endpoint || !r2AccessKey || !r2SecretKey) {
    console.error("❌ Missing R2 credentials in admin_flutter/.env");
    process.exit(1);
}

const s3 = new S3Client({
    region: "auto",
    endpoint: r2Endpoint,
    credentials: {
        accessKeyId: r2AccessKey,
        secretAccessKey: r2SecretKey,
    },
});

const corsConfig = {
    Bucket: bucketName,
    CORSConfiguration: {
        CORSRules: [
            {
                AllowedHeaders: ["*"],
                AllowedMethods: ["GET", "PUT", "POST", "DELETE", "HEAD"],
                AllowedOrigins: ["*"], // Update with specific domains if needed
                ExposeHeaders: ["ETag"],
                MaxAgeSeconds: 3600,
            },
        ],
    },
};

async function setupCors() {
    try {
        console.log(`🚀 Setting up CORS for bucket: ${bucketName}...`);
        await s3.send(new PutBucketCorsCommand(corsConfig));
        console.log("✅ CORS configuration applied successfully!");
    } catch (err) {
        console.error("❌ Error applying CORS:", err.message);
    }
}

setupCors();
