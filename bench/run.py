#!/usr/bin/env python3
"""Run from the repo root after `make`: python3 bench/run.py"""
import os, subprocess as sp, tempfile, time
d = os.path.dirname(os.path.abspath(__file__)); tmp = tempfile.mkdtemp()
build = {'CAP': [d+'/../capc', '-o', '{o}', d+'/{n}.cap'],
         'C': ['gcc', '-O2', '-o', '{o}', d+'/{n}.c'],
         'Rust': ['rustc', '-O', '-o', '{o}', d+'/{n}.rs']}
print('| Benchmark | CAP | C | Rust |\n|---|---|---|---|')
for n in ['loop', 'fib', 'print', 'array', 'struct', 'float']:
    row, outs = [], {}
    for lang, cmd in build.items():
        o = f'{tmp}/{n}_{lang}'
        r = sp.run([a.format(o=o, n=n) for a in cmd], capture_output=True, text=True)
        if r.returncode:
            row.append('build failed'); print(r.stdout + r.stderr); continue
        best = 9e9
        for _ in range(5):
            with open(o+'.out', 'w') as f:
                t = time.perf_counter(); c = sp.run([o], stdout=f).returncode
                best = min(best, time.perf_counter() - t)
        outs[lang] = open(o+'.out').read()
        row.append(f'{best*1000:.0f} ms' if c == 0 else f'exit {c}')
    print(f'| {n} | ' + ' | '.join(row) + ' |')
    if len(set(outs.values())) > 1:
        print('OUTPUT DIFFERS', n, {k: v[-60:] for k, v in outs.items()})
