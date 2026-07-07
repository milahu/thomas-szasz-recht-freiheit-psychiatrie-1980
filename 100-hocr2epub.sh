#!/usr/bin/env bash

set -eu

# dst=$(basename "$0" .sh).epub
dst=.

doc_title="$(head -n1 readme.md | sed 's/^#\s*//')"

if false; then
  scan_resolution=600
else
  source 030-measure-page-size.txt
fi

if [ "$dst" != "." ] && [ -e "$dst" ]; then
  echo "error: output exists: $dst"
  exit 1
fi

# downscale to 300 dpi
# 600 dpi -> 300 dpi: 90 MB -> 60 MB
scale=$(python -c "print(300 / $scan_resolution)")

args=(
  hocr-to-epub-fxl
  --output "$dst"
)
if [ "$dst" = "." ]; then
  args+=(
    --output-unpacked
  )
fi

doc_modified=$(
  {
    git show -s --format=%cI HEAD
    stat -c%y 090-ocr | sed -E 's/^([0-9-]+) ([0-9:]+)\.[0-9]+ ([+-][0-9]{2})([0-9]{2})$/\1T\2\3:\4/'
  } |
  LANG=C sort |
  tail -n1
)

args+=(
  --scale "$scale"
  --image-format avif
  --text-format html
  --doc-modified "$doc_modified"
  --color-image-pages 353
  --doc-title "Recht, Freiheit und Psychiatrie"
  --doc-subtitle "Auf dem Weg zum therapeutischen Staat?"
  --doc-description "»Das schon 1963 in den USA publizierte ›Law, Liberty and Psychiatry‹
(deutsch: ›Recht, Freiheit und Psychiatrie‹) ...
ist noch genau so aktuell wie vor 15 Jahren.
Der Klassiker gehört zum Besten,
was bisher zum Thema Menschen- und Grundrechte psychiatrischer Patienten und Pseudopatienten
veröffentlicht worden ist.

Die ungemein ausführliche Schrift des amerikanischen Humanisten,
versehen mit vielen historischen Beispielen psychiatrischen Unrechts,
versucht, Freiheit und Freiheitsrechte der Betroffenen in allen ihren Aspekten zu analysieren,
und unterbreitet aktuelle Reformvorschläge.«

&mdash; Dieter Stortz, in: Psychologie Heute

»Thomas S. Szasz, der in den USA lebende Psychiater,
gehört zu den bedeutenden Kritikern der traditionellen Psychiatrie.«

&mdash; Hans-Jürgen Heinrichs, in: Frankfurter Allgemeine Zeitung"
  --doc-subject "psychiatry"
  --doc-date 1980
  --doc-edition 1
  --doc-extent "352 pages"
  --doc-author "Thomas S. Szasz"
  # --doc-introducer ""
  # --doc-contributor ""
  --doc-translator "Werner Schwarz"
  --doc-publisher "Fischer Taschenbuch Verlag GmbH, Frankfurt am Main"
  --doc-language de
  --doc-isbn 9783596267224
  --doc-cover-image 070-deskew/353.jpg
  --canonical-url-base https://milahu.github.io/thomas-szasz-recht-freiheit-psychiatrie-1980/
)

 printf '>'
for a in "${args[@]}" "$@"; do printf ' %q' "$a"; done
echo ' *-ocr/*.hocr'

"${args[@]}" "$@" *-ocr/*.hocr

if [ "$dst" = "." ]; then
  echo "done ./index.xhtml"
  exit
fi

echo "done $dst"

rm -rf $dst.unzip
mkdir $dst.unzip
cd $dst.unzip
unzip -q ../$dst
cd ..

echo "done $dst.unzip/index.html"
