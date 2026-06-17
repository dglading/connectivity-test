#!/usr/bin/env bash

# test_100_sites_prompt.sh
# Connectivity test script for a Linux workload in AWS via Zscaler Internet Access.
# Prompts the user to test 100 popular, mainstream websites using either HTTP or HTTPS.
#
# Usage:
#   chmod +x test_100_sites_prompt.sh
#   ./test_100_sites_prompt.sh
#
# Optional:
#   OUTPUT_CSV=results.csv ./test_100_sites_prompt.sh

set -u

CONNECT_TIMEOUT=5
MAX_TIME=15
USER_AGENT="Mozilla/5.0 (ZIA Connectivity Test Script)"
OUTPUT_CSV="${OUTPUT_CSV:-}"

websites=(
  "google.com"
  "youtube.com"
  "facebook.com"
  "wikipedia.org"
  "amazon.com"
  "reddit.com"
  "yahoo.com"
  "bing.com"
  "microsoft.com"
  "apple.com"
  "linkedin.com"
  "netflix.com"
  "office.com"
  "live.com"
  "github.com"
  "stackoverflow.com"
  "instagram.com"
  "x.com"
  "whatsapp.com"
  "zoom.us"
  "adobe.com"
  "cnn.com"
  "nytimes.com"
  "bbc.com"
  "weather.com"
  "forbes.com"
  "imdb.com"
  "paypal.com"
  "dropbox.com"
  "salesforce.com"
  "slack.com"
  "spotify.com"
  "twitch.tv"
  "cloudflare.com"
  "mozilla.org"
  "wordpress.com"
  "walmart.com"
  "target.com"
  "bestbuy.com"
  "homedepot.com"
  "lowes.com"
  "costco.com"
  "ebay.com"
  "etsy.com"
  "nike.com"
  "intel.com"
  "ibm.com"
  "oracle.com"
  "cisco.com"
  "dell.com"
  "hp.com"
  "nvidia.com"
  "amd.com"
  "qualcomm.com"
  "siemens.com"
  "samsung.com"
  "hulu.com"
  "disney.com"
  "espn.com"
  "nba.com"
  "nfl.com"
  "mlb.com"
  "fifa.com"
  "nih.gov"
  "cdc.gov"
  "nasa.gov"
  "irs.gov"
  "usa.gov"
  "whitehouse.gov"
  "loc.gov"
  "mit.edu"
  "stanford.edu"
  "harvard.edu"
  "berkeley.edu"
  "coursera.org"
  "udemy.com"
  "khanacademy.org"
  "medium.com"
  "quora.com"
  "archive.org"
  "canva.com"
  "figma.com"
  "notion.so"
  "atlassian.com"
  "trello.com"
  "asana.com"
  "box.com"
  "okta.com"
  "zendesk.com"
  "hubspot.com"
  "shopify.com"
  "stripe.com"
  "airbnb.com"
  "ubereats.com"
  "uber.com"
  "doordash.com"
  "expedia.com"
  "booking.com"
  "tripadvisor.com"
  "indeed.com"
  "glassdoor.com"
  "webmd.com"
)

echo "Choose protocol to test:"
echo "  1) HTTP"
echo "  2) HTTPS"
read -rp "Enter 1 or 2: " protocol_choice

case "$protocol_choice" in
  1)
    PROTOCOL="http"
    ;;
  2)
    PROTOCOL="https"
    ;;
  *)
    echo "Invalid selection. Please run the script again and choose 1 or 2."
    exit 1
    ;;
esac

if [[ -n "$OUTPUT_CSV" ]]; then
  if [[ "$PROTOCOL" == "https" ]]; then
    echo "site,url,http_code,remote_ip,time_namelookup,time_connect,time_appconnect,time_starttransfer,time_total,result" > "$OUTPUT_CSV"
  else
    echo "site,url,http_code,remote_ip,time_namelookup,time_connect,time_starttransfer,time_total,result" > "$OUTPUT_CSV"
  fi
fi

printf "\nTesting %d websites using %s...\n\n" "${#websites[@]}" "$PROTOCOL"
printf "%-4s %-28s %-6s %-16s %-9s %-10s\n" "No." "Website" "Code" "Remote IP" "Time(s)" "Result"
printf "%s\n" "--------------------------------------------------------------------------------"

i=0
for site in "${websites[@]}"; do
  ((i++))
  url="${PROTOCOL}://${site}"

  if [[ "$PROTOCOL" == "https" ]]; then
    result=$(curl -L -sS -o /dev/null \
      --connect-timeout "$CONNECT_TIMEOUT" \
      --max-time "$MAX_TIME" \
      -A "$USER_AGENT" \
      -w "%{http_code},%{remote_ip},%{time_total},%{time_namelookup},%{time_connect},%{time_appconnect},%{time_starttransfer}" \
      "$url" 2>/dev/null)

    rc=$?

    if [[ $rc -eq 0 ]]; then
      IFS=',' read -r http_code remote_ip time_total time_namelookup time_connect time_appconnect time_starttransfer <<< "$result"

      if [[ "$http_code" =~ ^[23][0-9][0-9]$|^301$|^302$|^307$|^308$|^403$ ]]; then
        status="OK"
      else
        status="CHECK"
      fi

      printf "%-4s %-28s %-6s %-16s %-9s %-10s\n" \
        "$i" "$site" "$http_code" "${remote_ip:--}" "$time_total" "$status"

      if [[ -n "$OUTPUT_CSV" ]]; then
        echo "\"$site\",\"$url\",\"$http_code\",\"$remote_ip\",\"$time_namelookup\",\"$time_connect\",\"$time_appconnect\",\"$time_starttransfer\",\"$time_total\",\"$status\"" >> "$OUTPUT_CSV"
      fi
    else
      printf "%-4s %-28s %-6s %-16s %-9s %-10s\n" \
        "$i" "$site" "ERR" "-" "-" "FAILED"

      if [[ -n "$OUTPUT_CSV" ]]; then
        echo "\"$site\",\"$url\",\"ERR\",\"-\",\"-\",\"-\",\"-\",\"-\",\"-\",\"FAILED\"" >> "$OUTPUT_CSV"
      fi
    fi

  else
    result=$(curl -L -sS -o /dev/null \
      --connect-timeout "$CONNECT_TIMEOUT" \
      --max-time "$MAX_TIME" \
      -A "$USER_AGENT" \
      -w "%{http_code},%{remote_ip},%{time_total},%{time_namelookup},%{time_connect},%{time_starttransfer}" \
      "$url" 2>/dev/null)

    rc=$?

    if [[ $rc -eq 0 ]]; then
      IFS=',' read -r http_code remote_ip time_total time_namelookup time_connect time_starttransfer <<< "$result"

      if [[ "$http_code" =~ ^[23][0-9][0-9]$|^301$|^302$|^307$|^308$|^403$ ]]; then
        status="OK"
      else
        status="CHECK"
      fi

      printf "%-4s %-28s %-6s %-16s %-9s %-10s\n" \
        "$i" "$site" "$http_code" "${remote_ip:--}" "$time_total" "$status"

      if [[ -n "$OUTPUT_CSV" ]]; then
        echo "\"$site\",\"$url\",\"$http_code\",\"$remote_ip\",\"$time_namelookup\",\"$time_connect\",\"$time_starttransfer\",\"$time_total\",\"$status\"" >> "$OUTPUT_CSV"
      fi
    else
      printf "%-4s %-28s %-6s %-16s %-9s %-10s\n" \
        "$i" "$site" "ERR" "-" "-" "FAILED"

      if [[ -n "$OUTPUT_CSV" ]]; then
        echo "\"$site\",\"$url\",\"ERR\",\"-\",\"-\",\"-\",\"-\",\"-\",\"FAILED\"" >> "$OUTPUT_CSV"
      fi
    fi
  fi
done

printf "\nDone. Tested %d websites using %s.\n" "${#websites[@]}" "$PROTOCOL"

if [[ -n "$OUTPUT_CSV" ]]; then
  echo "CSV results saved to: $OUTPUT_CSV"
fi
