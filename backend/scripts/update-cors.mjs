
import { S3Client, PutBucketCorsCommand } from "@aws-sdk/client-s3";
import dotenv from "dotenv";
import path from "path";
import { fileURLToPath } from "url";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

// Load .env.local from parent directory
dotenv.config({ path: path.resolve(__dirname, "../.env.local") });

// Debug: Print masked credentials to verify loading (without exposing full secrets)
console.log("Loading configuration...");
console.log("Bucket:", process.env.R2_BUCKET_NAME || "MISSING");
console.log("Endpoint:", process.env.R2_ENDPOINT || "MISSING");

const accountId = process.env.R2_ACCOUNT_ID;
const accessKeyId = process.env.R2_ACCESS_KEY_ID;
const secretAccessKey = process.env.R2_SECRET_ACCESS_KEY;
const bucketName = process.env.R2_BUCKET_NAME;
const endpoint = process.env.R2_ENDPOINT;

if (!accessKeyId || !secretAccessKey || !endpoint || !bucketName) {
    console.error("❌ Error: Missing R2 credentials in .env.local");
    process.exit(1);
}

const client = new S3Client({
    region: "auto",
    endpoint: endpoint,
    credentials: {
        AccessKeyId: accessKeyId, // Note: param name might be case sensitive in some SDK versions, but usually lowercase keys in object
        SecretAccessKey: secretAccessKey,
    },
});
// SDK v3 expects credentials object with accessKeyId (camelCase) usually
// Re-creating client with correct property names just in case
const clientV3 = new S3Client({
    region: "auto",
    endpoint: endpoint,
    credentials: {
        accessKeyId: accessKeyId,
        secretAccessKey: secretAccessKey
    }
});


const corsRules = [
    {
        AllowedHeaders: ["*"],
        AllowedMethods: ["GET", "HEAD", "PUT", "POST", "DELETE"],
        AllowedOrigins: [
            "http://localhost:3000",
            "https://admin-59b98.web.app",
            "https://yonetim.hlwlikit.com",
        ],
        ExposeHeaders: ["ETag"],
        MaxAgeSeconds: 3600,
    },
];

console.log("Updating CORS configuration for bucket:", bucketName);

const command = new PutBucketCorsCommand({
    Bucket: bucketName,
    CORSConfiguration: {
        CORSRules: corsRules,
    },
});

try {
    await clientV3.send(command);
    console.log("✅ CORS configuration updated successfully!");
} catch (err) {
    console.error("❌ Error updating CORS:", err);
    // Log full error for debugging
    console.error(JSON.stringify(err, null, 2));
}
