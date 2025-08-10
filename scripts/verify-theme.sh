#!/usr/bin/env bash
set -e

STORE="${STORE:-ecom-automate.myshopify.com}"
OPEN_EDITOR=true
CHECK=false

# very simple arg parser
while [ $# -gt 0 ]; do
  case "$1" in
    --store) STORE="$2"; shift 2 ;;
    --no-open) OPEN_EDITOR=false; shift ;;
    --check|--check-template) CHECK=true; shift ;;
    *) echo "ℹ️  Ignoring arg: $1"; shift ;;
  esac
done

echo "🔎 Listing themes for $STORE ..."
shopify theme list --store "$STORE" || { echo "❌ Shopify CLI failed. Run 'shopify login' and retry."; exit 1; }

LIVE_ID="$(shopify theme list --store "$STORE" | awk '/\[live\]/{gsub("#","",$NF); print $NF}')"
if [ -z "$LIVE_ID" ]; then echo "❌ Could not detect live theme id."; exit 1; fi
echo "✅ Live theme id: $LIVE_ID"

if $CHECK; then
  TMP="$(mktemp -d)"
  echo "📥 Checking files on LIVE (download if present) into $TMP ..."
  shopify theme pull --store "$STORE" --theme "$LIVE_ID" --path "$TMP" --only "templates/page.safar.json" || true
  shopify theme pull --store "$STORE" --theme "$LIVE_ID" --path "$TMP" --only "sections/safar-landing.liquid" || true

  if [ -f "$TMP/templates/page.safar.json" ]; then
    echo "✅ templates/page.safar.json FOUND"
  else
    echo "⚠️  templates/page.safar.json NOT found"
  fi

  if [ -f "$TMP/sections/safar-landing.liquid" ]; then
    echo "✅ sections/safar-landing.liquid FOUND"
  else
    echo "⚠️  sections/safar-landing.liquid NOT found"
  fi
fi

if $OPEN_EDITOR; then
  echo "🖥  Opening live theme editor..."
  shopify theme open --store "$STORE" --theme "$LIVE_ID"
fi
