import re, subprocess, sys
folder, commit = sys.argv[1], sys.argv[2]
body = open(folder + '/body.md', encoding='utf-8').read()
spec = open('docs/specs/bolt-test.md', encoding='utf-8').read()

def section(start, end):
    a = spec.index(start) + len(start)
    return spec[a:spec.index(end, a)].strip()

def unwrap(text):
    """A line that goes on in the next one becomes one line, as GitHub breaks lines in a pull request."""
    out = []
    for line in text.split('\n'):
        starts = re.match(r'^(\d+\.|-|\||#|\s*$)', line)
        if out and not starts and out[-1].strip():
            out[-1] += ' ' + line.strip()
        else:
            out.append(line)
    return '\n'.join(out)

pc = unwrap(section('### With mouse and keyboard', '### As a phone'))
phone = unwrap(section('### As a phone', '### What I would like to hear'))
hear = unwrap(section('### What I would like to hear', '## Still needs a real phone'))
real = unwrap(section('## Still needs a real phone', '## Sounds'))
steps = f'''## Try it in Studio with mouse and keyboard

{pc}

## Try it again as a phone

Stay in the same window. If you closed it, do steps 1 and 2 above again first.

{phone}

## What I would like to hear

{hear}

If both work and it feels good to you, merge this pull request. If something looks or feels wrong, write what, and don't merge yet.

## Still needs a real phone

{real}

🤖 Generated with [Claude Code](https://claude.com/claude-code)'''
link = f'https://github.com/Eimux420/cold-start/blob/{commit}/docs/specs/'
body = body.replace('(LAPTOP)', f'({link}bolt-test-laptop.jpg?raw=true)')
body = body.replace('(PHONE)', f'({link}bolt-test-phone.jpg?raw=true)')
body = body.replace('(GHOST)', f'({link}bolt-test-ghost.jpg?raw=true)')
body = body.replace('STEPS', steps)
left = re.findall(r'\b(?:WORKS_\w+|TWO_\w+|LAPTOP|PHONE|GHOST|STEPS)\b', body)
dashes = [l for l in body.split('\n') if '—' in l or '–' in l or ' -- ' in l]
open(folder + '/final.md', 'w', encoding='utf-8', newline='\n').write(body + '\n')
print('still open:', left, '| dashes:', dashes, '|', len(body), 'characters')
