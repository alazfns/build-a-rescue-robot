# Lua 5.1 uyum ve parantez dengesi denetleyicisi (Claude yazdi). Kullanim: python tools/luacheck.py <dosya.lua>. Mantik hatasi yakalamaz.
import re,sys,glob
def strip(src):
    out=[];i=0;n=len(src)
    while i<n:
        c=src[i]
        if src.startswith('--',i):
            m=re.match(r'--\[(=*)\[',src[i:])
            if m:
                j=src.find(']'+m.group(1)+']',i); out.append('\n'*src[i:j].count('\n')); i=j+len(m.group(1))+2; continue
            j=src.find('\n',i); i=n if j<0 else j; continue
        m=re.match(r'\[(=*)\[',src[i:])
        if m:
            j=src.find(']'+m.group(1)+']',i); out.append('""'+'\n'*src[i:j].count('\n')); i=j+len(m.group(1))+2; continue
        if c in '"\'':
            j=i+1
            while src[j]!=c:
                if src[j]=='\\': j+=1
                if src[j]=='\n': raise SystemExit('unterminated string line %d'%(src[:i].count('\n')+1))
                j+=1
            out.append('""'); i=j+1; continue
        out.append(c); i+=1
    return ''.join(out)
bad=0
for f in sys.argv[1:]:
    s=strip(open(f,encoding='utf-8').read())
    stack=[]
    for ln,line in enumerate(s.split('\n'),1):
        for tok in re.findall(r'[A-Za-z_][A-Za-z0-9_]*|[(){}\[\]]|\+=|-=|\bcontinue\b',line):
            if tok in('function','if','do','repeat'): stack.append((tok,ln))
            elif tok in ('end','until'):
                if not stack: print(f,ln,'extra',tok); bad=1; continue
                o=stack.pop()
                if (tok=='until')!=(o[0]=='repeat'): print(f,ln,'mismatch',o,tok); bad=1
            elif tok in '({[': stack.append((tok,ln))
            elif tok in ')}]':
                o=stack.pop() if stack else None
                if not o or '({['.index(o[0]) != ')}]'.index(tok) if o and o[0] in '({[' else True: print(f,ln,'bracket',o,tok); bad=1
            elif tok in ('+=','-='): print(f,ln,'compound op'); 
    if stack: print(f,'unclosed',stack[-5:]); bad=1
    else: print('OK',f.split('src')[-1])
sys.exit(bad)
