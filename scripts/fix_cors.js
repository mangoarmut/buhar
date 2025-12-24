const { S3Client, PutBucketCorsCommand } = require('@aws-sdk/client-s3');

// Config from User Logs
const accountId = '40cbf2207245c6fbd9ea589962223fd4';
const accessKeyId = 'a05ec19c5657ae782af890ab764cd857';
const secretAccessKey = 'da9410a500acf14d0ce520ffbce0ef6433a4ed2e0874e230c2f7cdd723b4b3c1';
const bucketName = 'buhar'; // User mentioned this bucket

// Debug
console.log('Fixing CORS for bucket:', bucketName);
console.log('Endpoint:', `https://${accountId}.r2.cloudflarestorage.com`);

const s3 = new S3Client({
    region: 'auto',
    endpoint: `https://${accountId}.r2.cloudflarestorage.com`,
    credentials: {
        accessKeyId: accessKeyId,
        secretAccessKey: secretAccessKey,
    },
});

const run = async () => {
    try {
        const params = {
            Bucket: bucketName,
            CORSConfiguration: {
                CORSRules: [
                    {
                        AllowedHeaders: ['*'],
                        AllowedMethods: ['PUT', 'POST', 'GET', 'DELETE', 'HEAD'],
                        AllowedOrigins: [
                            'http://localhost:3000',
                            'http://localhost:40237', // Admin Panel
                            'https://admin.hlwlikit.com',
                            'https://yonetim.hlwlikit.com',
                            'https://buhar.co',
                            'https://www.buhar.co',
                            'https://hlwlikit.com',
                            'https://www.hlwlikit.com',
                            '*' // Allow all for debugging if specific fail
                        ],
                        ExposeHeaders: ['ETag'],
                        MaxAgeSeconds: 3000,
                    },
                ],
            },
        };

        const data = await s3.send(new PutBucketCorsCommand(params));
        console.log('Success! CORS Configured via SDK.', data);
    } catch (err) {
        console.log('Error', err);
    }
};

run();
