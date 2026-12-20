"""Set default glTF node transforms to sample zero of Idle. Leave inverse bind matrices intact."""
import struct,json
from pathlib import Path

def set_idle(path):
 raw=Path(path).read_bytes()
 assert raw[:4]==b'glTF' and raw[16:20]==b'JSON'
 n=struct.unpack_from('<I',raw,12)[0]
 doc=json.loads(raw[20:20+n])
 binary=raw[20+n:]
 assert binary[4:8]==b'BIN\x00'
 action=next(a for a in doc['animations'] if a['name']=='Idle')
 for c in action['channels']:
  target=c['target']
  key=target['path']
  if key not in ('rotation','translation','scale'):continue
  sampler=action['samplers'][c['sampler']]
  assert sampler.get('interpolation')!='CUBICSPLINE'
  accessor=doc['accessors'][sampler['output']]
  assert accessor['componentType']==5126
  view=doc['bufferViews'][accessor['bufferView']]
  offset=8+view.get('byteOffset',0)+accessor.get('byteOffset',0)
  doc['nodes'][target['node']][key]=struct.unpack_from('<4f' if key=='rotation' else '<3f',binary,offset)
 header=json.dumps(doc,separators=(',',':'),allow_nan=False).encode()
 header+=b' '*(-len(header)%4)
 Path(path).write_bytes(struct.pack('<4sIII4s',b'glTF',2,20+len(header)+len(binary),len(header),b'JSON')+header+binary)

if __name__=='__main__':
 for p in Path('game/assets/heroes').glob('*.glb'):
  set_idle(p)
