#!/usr/bin/env python3
"""
Reduce a CD-HIT .clstr file to one representative ('*') per cluster and
write those sequences, downloaded from NCBI, to a FASTA file.

Usage:
    python filter_clstr.py -i input.clstr -o output.fasta
    python filter_clstr.py -i input.clstr -o output.fasta --api-key KEY --email you@example.com

Written by Claude Sonnet 5.5 on 11/25/2026
"""

import argparse
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

EFETCH_URL = "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi"
BATCH_SIZE = 200
MAX_RETRIES = 4

# Entry line, e.g.:  0	2799aa, >NP_000537.3... *
NAME_PATTERN = re.compile(r">(.*?)\.\.\.")
TYPE_PATTERN = re.compile(r",\s*\d+(aa|nt),")


def parse_clstr(path):
    """Return (total_entries, representatives) where representatives is a
    list of (accession, db) in cluster order."""
    total = 0
    reps = []
    n_clusters = 0
    clusters_with_rep = 0
    has_rep = False

    with open(path, "r") as f:
        for line in f:
            line = line.rstrip("\n")
            if line.startswith(">Cluster"):
                if n_clusters and has_rep:
                    clusters_with_rep += 1
                n_clusters += 1
                has_rep = False
                continue
            if not line.strip():
                continue

            name_match = NAME_PATTERN.search(line)
            if not name_match:
                print(f"Warning: could not parse line: {line}", file=sys.stderr)
                continue

            total += 1
            if line.rstrip().endswith("*"):
                type_match = TYPE_PATTERN.search(line)
                db = "nuccore" if (type_match and type_match.group(1) == "nt") else "protein"
                reps.append((name_match.group(1), db))
                has_rep = True

    if n_clusters and has_rep:
        clusters_with_rep += 1
    if clusters_with_rep != n_clusters:
        print(f"Warning: {n_clusters - clusters_with_rep} cluster(s) had no '*' entry.",
              file=sys.stderr)
    return total, reps


def parse_fasta(text):
    """Yield (first_token_of_header, full_record_text) for each record."""
    header, lines = None, []
    for line in text.splitlines():
        if line.startswith(">"):
            if header is not None:
                yield header, "\n".join(lines) + "\n"
            header = line[1:].split()[0] if line[1:].strip() else ""
            lines = [line]
        elif header is not None and line.strip():
            lines.append(line)
    if header is not None:
        yield header, "\n".join(lines) + "\n"


def efetch_batch(ids, db, api_key=None, email=None):
    params = {"db": db, "id": ",".join(ids), "rettype": "fasta", "retmode": "text"}
    if api_key:
        params["api_key"] = api_key
    if email:
        params["email"] = email
    data = urllib.parse.urlencode(params).encode()

    for attempt in range(1, MAX_RETRIES + 1):
        try:
            with urllib.request.urlopen(EFETCH_URL, data=data, timeout=60) as resp:
                return resp.read().decode()
        except (urllib.error.URLError, TimeoutError) as e:
            if attempt == MAX_RETRIES:
                raise
            wait = 2 ** attempt
            print(f"  Request failed ({e}); retrying in {wait}s...", file=sys.stderr)
            time.sleep(wait)


def fetch_sequences(reps, api_key=None, email=None):
    """Return {accession: fasta_record_text} for the requested accessions."""
    delay = 0.11 if api_key else 0.34  # NCBI limits: 10 req/s with key, 3 without
    results = {}

    for db in ("protein", "nuccore"):
        accs = [a for a, d in reps if d == db]
        for i in range(0, len(accs), BATCH_SIZE):
            batch = accs[i:i + BATCH_SIZE]
            print(f"Fetching {len(batch)} {db} record(s) "
                  f"({min(i + BATCH_SIZE, len(accs))}/{len(accs)})...")
            text = efetch_batch(batch, db, api_key, email)

            returned = {}
            for hdr, rec in parse_fasta(text):
                returned[hdr] = rec
                returned.setdefault(hdr.split(".")[0], rec)  # match versionless queries

            for acc in batch:
                rec = returned.get(acc) or returned.get(acc.split(".")[0])
                if rec:
                    results[acc] = rec
            time.sleep(delay)

    return results


def main():
    parser = argparse.ArgumentParser(
        description="Keep one representative per CD-HIT cluster and write a FASTA file from NCBI."
    )
    parser.add_argument("-i", "--input", required=True, help="Input .clstr file")
    parser.add_argument("-o", "--output", required=True, help="Output FASTA file")
    parser.add_argument("--api-key", help="Optional NCBI API key (faster rate limit)")
    parser.add_argument("--email", help="Optional contact email for NCBI")
    args = parser.parse_args()

    total, reps = parse_clstr(args.input)
    kept = len(reps)

    print(f"Original number of entries:          {total}")
    print(f"Entries after removing redundancies: {kept}")
    print(f"Redundancies removed:                {total - kept}")
    print()

    results = fetch_sequences(reps, args.api_key, args.email)

    written = 0
    missing = []
    with open(args.output, "w") as fout:
        for acc, _ in reps:
            rec = results.get(acc)
            if rec:
                fout.write(rec)
                written += 1
            else:
                missing.append(acc)

    print(f"\nWrote {written} sequence(s) to {args.output}")
    if missing:
        print(f"Warning: {len(missing)} accession(s) could not be retrieved: "
              + ", ".join(missing), file=sys.stderr)


if __name__ == "__main__":
    main()