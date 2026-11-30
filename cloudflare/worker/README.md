# Cloudflare model distribution

This Worker serves public, versioned AI model files from Cloudflare R2. It does not
receive meal photos and does not run paid inference requests. Image classification
runs locally in the mobile app.

## Deploy
1. Install Wrangler: `npm install -g wrangler`
2. Authenticate: `wrangler login`
3. Create the bucket: `wrangler r2 bucket create cal-scanner-models`
4. From this directory, deploy: `wrangler deploy`
5. Upload a trained release from the repository root:
   ```bash
   wrangler r2 object put cal-scanner-models/manifest.json --file ml/output/manifest.json
   wrangler r2 object put cal-scanner-models/model.tflite --file ml/output/model.tflite
   ```

The public Worker URL is the model distribution endpoint. Keep model files immutable
per version in future releases and update the manifest only after both files have
uploaded successfully. No API key is embedded in the APK.

R2 storage, Class A/B operations, and Worker requests remain subject to Cloudflare
account quotas and pricing. "Unlimited scans" means no per-day app scan counter; it
does not mean unlimited cloud bandwidth or unlimited downloads.
