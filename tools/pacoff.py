#!/usr/bin/env python3
# pacoff.py <kernel>... : (field offset, PAC discriminator) pairs from "add Xd, Xn, #off ; movk Xd, #disc, lsl #48"
# (address-diversified signed fields). The discriminator is a hash of the field's name, so it is the same in every
# kernel; the offset next to it is where that field lives in this kernel.
import sys, struct, collections
import numpy as np
def words(path):
    d = open(path, 'rb').read(); n = struct.unpack_from('<I', d, 16)[0]; o = 32; out = []
    for _ in range(n):
        cmd, cs = struct.unpack_from('<II', d, o)
        if cmd == 0x19 and d[o+8:o+24].split(b'\0')[0] == b'__TEXT_EXEC':
            va, vs, fo, fs = struct.unpack_from('<4Q', d, o + 24); out.append(np.frombuffer(d, dtype='<u4', count=fs // 4, offset=fo))
        o += cs
    return np.concatenate(out)
def pairs(path):
    w = words(path).astype(np.int64); a, b = w[:-1], w[1:]
    isadd = (a & 0xffc00000) == 0x91000000            # add Xd, Xn, #imm12
    ismovk = (b & 0xffe00000) == 0xf2e00000           # movk Xd, #imm16, lsl #48
    same = (a & 31) == (b & 31)
    idx = np.nonzero(isadd & ismovk & same)[0]
    c = collections.Counter()
    for i in idx: c[(int((a[i] >> 10) & 0xfff), int((b[i] >> 5) & 0xffff))] += 1
    return c
if __name__ == '__main__':
    ref = pairs(sys.argv[1]); want = [int(x, 16) for x in sys.argv[2].split(',')]
    discs = {}
    for off in want:
        cand = sorted(((n, d) for (o, d), n in ref.items() if o == off), reverse=True)[:4]
        discs[off] = cand; print('reference: offset 0x%x -> discriminators %s' % (off, ', '.join('0x%04x x%d' % (d, n) for n, d in cand)))
    for path in sys.argv[3:]:
        p = pairs(path); print(path.split('/')[-2])
        for off in want:
            for n0, d in discs[off][:3]:
                hits = sorted(((n, o) for (o, dd), n in p.items() if dd == d), reverse=True)[:4]
                print('   disc 0x%04x (ref offset 0x%x): %s' % (d, off, ', '.join('0x%x x%d' % (o, n) for n, o in hits) or 'not found'))
