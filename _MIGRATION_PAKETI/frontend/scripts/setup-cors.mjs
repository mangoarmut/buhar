import { S3Client, PutBucketCorsCommand } from "@aws-sdk/client-s3";

// Read env vars from process.env (assumes they are loaded)
const R2_ENDPOINT = process.env.R2_ENDPOINT;
const R2_ACCESS_KEY_ID = process.env.R2_ACCESS_KEY_ID;
const R2_SECRET_ACCESS_KEY = process.env.R2_SECRET_ACCESS_KEY;
const R2_BUCKET_NAME = process.env.R2_BUCKET_NAME;

if (!R2_ENDPOINT || !R2_ACCESS_KEY_ID || !R2_SECRET_ACCESS_KEY || !R2_BUCKET_NAME) {
    console.error("❌ Missing required environment variables.");
    process.exit(1);
}

const client = new S3Client({
    region: "auto",
    endpoint: R2_ENDPOINT,
    credentials: {
        accessKeyId: R2_ACCESS_KEY_ID,
        secretAccessKey: R2_SECRET_ACCESS_KEY,
    },
});

const corsRules = [
    {
        AllowedHeaders: ["*"],
        AllowedMethods: ["GET", "PUT", "POST", "DELETE", "HEAD"],
        AllowedOrigins: ["*"], // For development simplicity. In prod, you might restrict this.
        ExposeHeaders: ["ETag"],
        MaxAgeSeconds: 3600,
    },
];

const command = new PutBucketCorsCommand({
    Bucket: R2_BUCKET_NAME,
    CORSConfiguration: {
        CORSRules: corsRules,
    },
});

try {
    console.log(`Setting CORS for bucket: ${R2_BUCKET_NAME}...`);
    await client.send(command);
    console.log("✅ CORS configuration successfully applied!");
} catch (err) {
    console.error("❌ Error setting CORS:", err);
}
