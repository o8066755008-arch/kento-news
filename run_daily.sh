#!/bin/sh
# 1時間おきに実行する（ただし GitHub の定期実行は混雑すると間引かれ、1日に数回しか動かないこともある）。
#   毎回（軽い更新）: ニュース取得・翻訳 → サムネイル → サイト用データ更新 → 通知
#   前回の「すべての更新」から3時間以上たっていたら、または手動実行（FULL=1）なら:
#     上に加えて 動画・STARTO のグループ別ニュース・トピックまとめ・イベント・FC会員数
# 費用（AI）がかかるのは主に「すべての更新」なので、実行の回数が増えても費用はほとんど増えない
cd "$(dirname "$0")"
NOW=$(date +%s)
LAST=$(cat last_full.txt 2>/dev/null || echo 0)
if [ "$FULL" = "1" ] || [ $((NOW - LAST)) -ge 10200 ]; then FULL=1; fi
echo "[更新] $(date '+%Y-%m-%d %H:%M') $( [ "$FULL" = "1" ] && echo すべて || echo 軽い更新)"
python3 crawler.py
python3 thumbnails.py
if [ "$FULL" = "1" ]; then
  python3 videos.py
  python3 starto.py
  python3 digest.py
  python3 events.py
  python3 fanclub.py
  echo "$NOW" > last_full.txt
fi
python3 build_site.py
python3 notify.py
