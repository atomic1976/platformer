#!/usr/bin/env python3
import argparse
import plistlib
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument('--method', required=True)
parser.add_argument('--team-id', required=True)
parser.add_argument('--bundle-id', required=True)
parser.add_argument('--profile-name', default='')
parser.add_argument('--output', required=True)
args = parser.parse_args()

export = {
    'method': args.method,
    'signingStyle': 'manual',
    'teamID': args.team_id,
    'stripSwiftSymbols': True,
    'compileBitcode': False,
    'destination': 'export',
}
if args.profile_name:
    export['provisioningProfiles'] = {args.bundle_id: args.profile_name}

out = Path(args.output)
out.parent.mkdir(parents=True, exist_ok=True)
with out.open('wb') as f:
    plistlib.dump(export, f)
print(f'Wrote {out}')
