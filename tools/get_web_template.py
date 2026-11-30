import urllib.request,ssl,struct,zlib,pathlib,time,sys
ctx=ssl.create_default_context(cafile='/etc/ssl/cert.pem') if pathlib.Path('/etc/ssl/cert.pem').exists() else ssl.create_default_context()
url='https://github.com/godotengine/godot/releases/download/4.5.1-stable/Godot_v4.5.1-stable_export_templates.tpz'
req=urllib.request.Request(url,method='HEAD')
with urllib.request.urlopen(req,context=ctx) as r: final=r.url
size=1355592535
def get(start,end):
 req=urllib.request.Request(final+'&chunk='+str(start),headers={'Range':f'bytes={start}-{end}'})
 with urllib.request.urlopen(req,context=ctx) as r:
  if r.status!=206: raise RuntimeError('Range unsupported '+str(r.status))
  return r.read()
tail=get(size-65536,size-1)
pos=tail.rfind(b'PK\x05\x06'); eocd=struct.unpack_from('<4s4H2IH',tail,pos); cdsize,offset=eocd[5:7]
cd=get(offset,offset+cdsize-1)
p=0
while p<len(cd) and cd[p:p+4]==b'PK\x01\x02':
 v=struct.unpack_from('<4s6H3I5H2I',cd,p); namelen,extra,comment=v[10:13]
 name=cd[p+46:p+46+namelen].decode(); compressed=v[8]; uncompressed=v[9]; loc=v[16]
 if name.endswith('web_nothreads_release.zip'):
  header=get(loc,loc+29); h=struct.unpack('<4s5H3I2H',header); start=loc+30+h[9]+h[10]
  data=get(start,start+compressed-1)
  if v[4]==8: data=zlib.decompress(data,-15)
  assert len(data)==uncompressed
  path=pathlib.Path(sys.argv[1] if len(sys.argv)>1 else 'web_nothreads_release.zip');path.parent.mkdir(parents=True,exist_ok=True);path.write_bytes(data);print('Downloaded',name,len(data))
 p+=46+namelen+extra+comment
