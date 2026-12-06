#!/bin/bash
# Publishes site/ to S3 and clears the CloudFront cache. Run by .github/workflows/deploy.yml.
set -euo pipefail
B=trivon-ai-web; DIST=EVVPY478FFHFQ
H="text/html; charset=utf-8"; C="max-age=300"
cd "$(dirname "$0")/../site"
TS="backup/auto-$(date -u +%Y%m%dT%H%M%SZ)"
aws s3 cp "s3://$B/index.html" "s3://$B/$TS-index.html" --quiet || true
# html pages: each served at its .html key and at the clean URL without .html (intake, tools/<name>)
find . -name '*.html' | sed 's#^\./##' | while read -r f; do
  aws s3 cp "$f" "s3://$B/$f" --content-type "$H" --cache-control "$C" --quiet
  case "$f" in index.html) ;; *) aws s3 cp "$f" "s3://$B/${f%.html}" --content-type "$H" --cache-control "$C" --quiet;; esac
  echo "published $f"
done
find . -name '*.xlsx' | sed 's#^\./##' | while read -r f; do
  aws s3 cp "$f" "s3://$B/$f" --content-type "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" --cache-control "$C" --quiet
  echo "published $f"
done
aws cloudfront create-invalidation --distribution-id "$DIST" --paths "/*" --query Invalidation.Id --output text
# verify what S3 now serves matches the repo
fail=0
for f in $(find . -name '*.html' -o -name '*.xlsx' | sed 's#^\./##'); do
  aws s3 cp "s3://$B/$f" /tmp/chk --quiet
  if [ "$(sha256sum < /tmp/chk)" = "$(sha256sum < "$f")" ]; then echo "OK $f"; else echo "MISMATCH $f"; fail=1; fi
done
exit $fail
