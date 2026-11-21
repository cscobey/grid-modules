"""Synchronize Lua into the existing Grid profiles, or check the committed bundles."""
import argparse,datetime,json
from pathlib import Path
root=Path(__file__).resolve().parent.parent
profiles={
 'updated po16.json':root/'src/po16',
 'pfb4-1.json':root/'src/pfb4-1',
 'pfb4 - 2.json':root/'src/pfb4-2',
 'New VSN1R.json':root/'src/vsn1',
}
parser=argparse.ArgumentParser();parser.add_argument('--check',action='store_true');args=parser.parse_args()
for name,folder in profiles.items():
 path=root/'configs'/name;data=json.loads(path.read_text());changed=False
 for file in data['files']:
  filename=file['name']
  assert Path(filename).name==filename,'Unexpected bundled path'
  source=(root/'src/shared/pickup.lua') if filename=='pickup.lua' else folder/filename
  content=source.read_text()
  if file['content']!=content:
   if args.check:raise SystemExit(f'{name}: {filename} is out of date')
   file['content']=content;changed=True
  assert len(content.encode())<15000,f'{filename} exceeds the 15KB file target'
 for control in data['configs']:
  for event in control['events']:
   assert len(event['config'])<=908,f"{name}: event {event['event']} exceeds 908 chars"
 if changed:
  data['modifiedAt']=datetime.datetime.now(datetime.timezone.utc).isoformat()
  path.write_text(json.dumps(data,indent=2,ensure_ascii=False)+'\n')
 print(f'OK: {name}')
