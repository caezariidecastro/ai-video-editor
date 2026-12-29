import argparse,json,zipfile,re,sys
sys.stdout.reconfigure(encoding='utf-8')
from pathlib import Path
root=Path(__file__).resolve().parents[2]
record=root/'reports/skills-install/20261229'
parser=argparse.ArgumentParser();parser.add_argument('repository');parser.add_argument('paths',nargs='+');args=parser.parse_args()
repo=next(r for r in json.loads((record/'repositories.json').read_text(encoding='utf-8-sig')) if r['repository']==args.repository)
with zipfile.ZipFile(repo['archive']) as archive:
    prefix=archive.namelist()[0].split('/')[0]+'/'
    for rel in args.paths:
        key=prefix+rel
        if key not in archive.namelist():print('MISSING',rel);continue
        text=archive.read(key).decode('utf-8-sig')
        target=record/'reviews'/args.repository.replace('/','--')/rel
        target.parent.mkdir(parents=True,exist_ok=True);target.write_text(text,encoding='utf-8')
        print('\nSOURCE:',args.repository,rel,'\n'+text)
