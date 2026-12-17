"""Check authored English static inspector copy against the bundled RU catalog."""
from html.parser import HTMLParser
import json
from pathlib import Path
import re

root=Path(__file__).resolve().parents[1]
catalog=json.loads((root/'shared/ru-inspector.json').read_text())
texts=set()
class StaticCopy(HTMLParser):
    def __init__(self): super().__init__();self.hidden=0
    def handle_starttag(self,tag,attrs):
        if tag in ('script','style','title'): self.hidden+=1
    def handle_endtag(self,tag):
        if tag in ('script','style','title'): self.hidden-=1
    def handle_data(self,data):
        text=data.strip()
        if not self.hidden and re.search(r'[A-Za-z]',text): texts.add(text)

for file in (root/'plugins').glob('*/*.sdPlugin/inspector/*.html'):
    StaticCopy().feed(file.read_text())
missing=sorted(x for x in texts if not catalog.get(x))
assert not missing,missing
print(f'English/Russian: {len(texts)} authored static inspector strings accounted for')
