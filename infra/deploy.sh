#!/usr/bin/env bash
# Upload the site to qntm.rorads.com and invalidate the cache.
#   media/  <- offline_pictures/{full,full_thumbs,mains,audio} (not in git)
#   /       <- dist/ (run `npm run build` first)
# Usage: infra/deploy.sh
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(dirname "$here")
profile=${AWS_PROFILE_WRITE:-personal-admin}
bucket=$(terraform -chdir="$here" output -raw bucket)
dist=$(terraform -chdir="$here" output -raw distribution_id)
s3() { aws s3 "$@" --profile "$profile" --only-show-errors; }

for d in full full_thumbs mains audio; do
  [ -d "$root/offline_pictures/$d" ] || { echo "missing offline_pictures/$d" >&2; exit 1; }
done
s3 sync "$root/offline_pictures/" "s3://$bucket/media/" --delete \
  --exclude '.*' --exclude '*/.*' --cache-control 'public, max-age=86400'
s3 sync "$root/dist/" "s3://$bucket/" --delete --exclude 'media/*' \
  --exclude 'index.html' --cache-control 'public, max-age=300'
s3 cp "$root/dist/index.html" "s3://$bucket/index.html" --cache-control 'no-cache'
aws cloudfront create-invalidation --distribution-id "$dist" --paths '/*' \
  --profile "$profile" --query 'Invalidation.Id' --output text
echo "https://qntm.rorads.com/"
