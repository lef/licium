#!/usr/bin/env python3
"""Independent literal reader for the TLC text trace; does not invoke TLC."""

from hashlib import sha256
import json
from pathlib import Path
import re
import sys


def require(condition, reason):
    if not condition:
        raise ValueError(reason)


def read(path):
    require(path.is_file() and not path.is_symlink(), f"not a regular file: {path}")
    return path.read_bytes()


TOKEN = re.compile(r'\s*("(?:[^"\\]|\\.)*"|<<|>>|\|->|:>|@@|[][{}(),]|[\w-]+)', re.ASCII)


def parse(text):
    """Decode only the finite TLC data types emitted in this model's trace."""
    text = text.rstrip()
    tokens = []
    pos = 0
    while pos < len(text):
        match = TOKEN.match(text, pos)
        require(match, f"unsupported TLC value near {text[pos:pos + 70]!r}")
        tokens.append(match[1])
        pos = match.end()
    tokens.append(None)
    i = 0

    def pop(expect=None):
        nonlocal i
        token = tokens[i]
        require(token is not None and (expect is None or token == expect),
                f"expected {expect}, got {token}")
        i += 1
        return token

    def fields(close, separator, item):
        values = []
        if tokens[i] != close:
            values.append(item())
            while tokens[i] == separator:
                pop(separator)
                values.append(item())
        pop(close)
        return values

    def mapping(close, sep, arrow):
        def pair():
            key = value() if arrow == ':>' else pop()
            pop(arrow)
            return key, value()

        pairs = fields(close, sep, pair)
        out = dict(pairs)
        require(len(out) == len(pairs), 'duplicate mapping key')
        return out

    def value():
        t = pop()
        if t == '<<':
            return tuple(fields('>>', ',', value))
        if t == '{':
            members = fields('}', ',', value)
            out = frozenset(members)
            require(len(out) == len(members), 'duplicate set member')
            return out
        if t == '[':
            return mapping(']', ',', '|->')
        if t == '(':
            return mapping(')', '@@', ':>')
        if t.startswith('"'):
            return json.loads(t)
        if t in ('TRUE', 'FALSE'):
            return t == 'TRUE'
        if t == 'NoRecord':
            return None
        return int(t)

    out = value()
    require(tokens[i] is None, 'trailing TLC tokens')
    return out


def tsv(data):
    return frozenset(tuple(row.split('\t')) for row in data.decode('ascii').splitlines())


def main(repo, run):
    raw = run / 'raw'
    require(not (raw / 'pending').exists(), 'pending recorder')
    trace = read(raw / 'stdout')
    stderr = read(raw / 'stderr')
    require(read(raw / 'streams.sha256') ==
            f'{sha256(trace).hexdigest()}  stdout\n{sha256(stderr).hexdigest()}  stderr\n'.encode(),
            'raw stream manifest mismatch')
    require(read(raw / 'exit') == read(run / 'scope.exit') == b'12\n', 'not a TLC target stop')
    require(stderr == read(raw / 'recorder-stderr') == read(run / 'scope.stderr') == b'',
            'unexpected TLC, recorder, or scope stderr')
    trace = trace.decode('utf-8')
    errors = re.findall(r'^Error: (.*)$', trace, re.M)
    require(errors == ['Invariant NoThreeMatchingCompletions is violated.',
                       'The behavior up to this point is:'], f'unexpected error lines: {errors}')

    def asset(path, digest):
        data = read(repo / path)
        require(sha256(data).hexdigest() == digest, f'oracle asset differs: {path}')
        return data

    fixture_pins = {
        'base': '815cefa5aad35e8407ec768343174598583719a2a1ccec92dbdfcb34e2f213ba',
        'peer-d': '8ce2aa9c4e5fbbeeb0b1859ec5d560dd693cb385ad6f6bb15467d924477ea10a',
        'peer-e': '98ae4fbf785fe40d562f3e23235bc5c4b782bdc77fc08b30fe11f600861e41ac',
    }
    fixture = {key: tsv(asset(f'model/six-peer-conflict/fixtures/{key}.tsv', digest))
               for key, digest in fixture_pins.items()}
    complete = asset('model/core-reference-semantics-preparation/cycle-01/p4/oracle/complete.tsv',
                     'ffb38865f415bbe361a69e8235b78829d04294651f2ac9acda91f71dbdaf4bad')
    universe = frozenset().union(*fixture.values())
    require(len(universe) == 10 and all(len(row) == 10 for row in universe), 'fixture row shape')
    initial_d = fixture['base'] | fixture['peer-d']
    initial_e = fixture['base'] | fixture['peer-e']
    root_order = ('r-d', 'r-e')
    root_ids = frozenset(root_order)
    root_rows = frozenset(row for row in universe if row[0] in root_ids)
    member_ids = frozenset(member for row in root_rows for member in row[8].split(','))
    member_rows = frozenset(row for row in universe if row[0] in member_ids)
    require(len(root_rows) == 2 and len(member_ids) == len(member_rows) == 7, 'fixture cut shape')
    relation = tsv(complete)
    require(len(relation) == 2 and len(complete) == 89, 'fixture result shape')

    split = re.split(r'^State (\d+): [^\n]*\n', trace, flags=re.M)
    require(split[1::2] == [str(n) for n in range(1, 24)], 'trace state sequence differs')
    last = None
    initial = {'A': initial_d, 'B': initial_e, 'C': initial_d}
    phases = ('unused', 'unused', 'unused', 'open', 'applied', 'ready', 'done')
    for step, part in enumerate(split[2::2]):
        state = {}
        lines = re.split(r'^/\\ (\w+) = ', part.split('\n\n', 1)[0], flags=re.M)
        require(lines[0] == '', f'missing assignments at state {step + 1}')
        for name, value in zip(lines[1::2], lines[2::2]):
            require(name not in state, f'duplicate variable {name}')
            state[name] = parse(value)
        require(state['scheduleStep'] == step, 'scheduler index differs')
        require(set(state['attempts']) == set(state['seals']) == {'C1', 'B1', 'A1'}, 'slot set differs')
        require(set(state['inventory']) == set(state['seen']) == {'A', 'B', 'C'}, 'peer set differs')
        for idx, peer in enumerate('CBA'):
            slot = peer + '1'
            n = step - (2 + 7 * idx)
            expected_rows = initial[peer]
            missing = universe - expected_rows
            if n >= 0:
                expected_rows |= frozenset(row for row in missing if row[1] == 'root')
            if n >= 1:
                expected_rows = universe
            require(state['inventory'][peer] == expected_rows, f'{peer}: inventory at step {step}')
            require(state['seen'][peer] == (n >= 2), f'{peer}: duplicate at step {step}')
            a = state['attempts'][slot]
            require(a['phase'] == ('unused' if n < 0 else phases[min(n, 6)]), f'{slot}: phase at step {step}')
            require(state['seals'][slot] == (a if n >= 6 else None), f'{slot}: seal at step {step}')
            if n >= 6 and last is not None and n > 6:
                require(a == last['attempts'][slot], f'{slot}: completed record changed')
        require((state['claim'] is None) == (step == 0), 'Issue at wrong step')
        require(len(state['validationTrace']) == (1 if step else 0), 'Issue trace count')
        if step > 1:
            require(state['claim'] == last['claim'] and state['validationTrace'] == last['validationTrace'],
                    'claim or validation trace changed after Issue')
        last = state

    for peer in 'CBA':
        slot = peer + '1'
        a = last['attempts'][slot]
        request = a['request']
        require((request['peer'], request['slot']) == (peer, slot), f'{slot}: owner or slot')
        require(request['rootOrder'] == root_order and request['rootIds'] == root_ids
                and request['pinText'] == 'r-d,r-e', f'{slot}: request roots or pin')
        require(a['localAtResolveRows'] == universe and a['availabilityAtOpenRows'] == universe,
                f'{slot}: resolve/open inventory')
        require(a['consumedRootRows'] == root_rows and a['resolvedRootRows'] == root_rows,
                f'{slot}: resolved/consumed roots')
        require(a['consumedMemberRows'] == member_rows and a['consumedMemberIds'] == member_ids
                and a['localHeldMemberRows'] == member_rows and a['localMissingMembers'] == frozenset()
                and a['borrowedRows'] is None, f'{slot}: selected/consumed members')
        require(a['resultPresent'] is True and a['resultRelation'] == relation,
                f'{slot}: observed result relation')
        stdout = a['stdout'].encode('ascii')
        require(stdout == complete and a['stderr'] == '' and a['status'] == 0,
                f'{slot}: observed output bytes or status')
        frozen = set(('request', 'appliedClaim', 'localAtResolveRows', 'localAtResolveIds',
                      'resolvedRootRows', 'resolvedMembers', 'resolvedMemberIds', 'localHeldMemberRows',
                      'localHeldMemberIds', 'localMissingMembers', 'heldMemberRows', 'heldMemberIds',
                      'borrowedRows', 'borrowedIds', 'consumedRootRows', 'consumedMemberRows', 'consumedMemberIds'))
        require(set(a['resultInput']) == frozen and all(a[key] == a['resultInput'][key] for key in frozen),
                f'{slot}: frozen result input')
        print(f'{slot} owner={peer}: done, seal=attempt, roots=2, members=7, inventory=10, '
              f'relation={len(relation)}, stdout={len(stdout)}B sha256={sha256(stdout).hexdigest()}, stderr=0B status=0')
    print('Verified 23 raw trace states with original modeled actions ordered C/B/A; one shared history.')
    print('Raw stdout SHA-256:', sha256(trace.encode('utf-8')).hexdigest())


if __name__ == '__main__':
    if len(sys.argv) != 3:
        sys.exit('usage: read-trace.py REPO_ROOT DURABLE_RUN_DIRECTORY')
    try:
        main(*(Path(arg) for arg in sys.argv[1:]))
    except (ValueError, KeyError, TypeError, OSError) as error:
        sys.exit(f'Witness readback refused: {error}')
