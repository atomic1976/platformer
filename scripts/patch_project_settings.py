#!/usr/bin/env python3
import argparse
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument('--project', required=True)
parser.add_argument('--bundle-id', required=True)
parser.add_argument('--team-id', required=True)
args = parser.parse_args()

path = Path(args.project)
text = path.read_text(encoding='utf-8')
text = text.replace('PRODUCT_BUNDLE_IDENTIFIER = com.example.PiPlumberXcode;', f'PRODUCT_BUNDLE_IDENTIFIER = {args.bundle_id};')
text = text.replace('DEVELOPMENT_TEAM = "";', f'DEVELOPMENT_TEAM = {args.team_id};')
path.write_text(text, encoding='utf-8')
print(f'Patched {path}')
