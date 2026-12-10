import sys
src=open(__import__('os').path.join(__import__('os').path.dirname(__file__),'prices.py')).read().split("rows=[]")[0]
exec(src)
want=sys.argv[2]
for x,d in inst.items():
    t=d.get('Text')
    if t is None: continue
    p=path(x)
    if want.lower() in p.lower():
        tt=t.decode('utf8','replace').replace('\n',' ')
        if tt.strip(): print(p,'=>',tt[:80])
