"""Generate tb_vectors.svh for tb_des_core.sv from the independent DES/TDES model (des_model.py).
Usage: python -I gen_vec.py <out.svh> [seed]"""
import random, sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', '..', 'doc', 'des_tdes_research', 'cavp'))
import des_model as m

def enc_blocks(cipher, ko, mode, dec, keys, iv, blocks):
    k1, k2, k3 = keys
    if ko: k3 = k1
    def blk(b, d):
        if cipher == 0:
            ks = m.subkeys(k1)
            return m.des_block(b, ks[::-1] if d else ks)
        return m.tdes_block(b, k1, k2, k3, d)
    out = []
    if mode == 0:
        out = [blk(b, dec) for b in blocks]
    elif mode == 1:
        prev = iv
        for b in blocks:
            if not dec:
                prev = blk(b ^ prev, 0); out.append(prev)
            else:
                out.append(blk(b, 1) ^ prev); prev = b
    else:
        ctr = iv
        for b in blocks:
            out.append(b ^ blk(ctr, 0))
            lo = ((ctr & 0xFFFFFFFF) + 1) & 0xFFFFFFFF
            ctr = (ctr & ~0xFFFFFFFF) | lo
    return out

def emit(f, name, cipher, ko, mode, dec, keys, iv, blocks, exp, extra=''):
    key256 = (keys[0] << 192) | (keys[1] << 128) | (keys[2] << 64)
    f.write("  begin\n    tc_cipher = %d; tc_ko = %d; tc_mode = %d; tc_dec = %d;\n" % (cipher, ko, mode, dec))
    f.write("    tc_key = 256'h%064X; tc_iv = 128'h%032X; tc_n = %d;\n" % (key256, iv << 64, len(blocks)))
    for i, (b, e) in enumerate(zip(blocks, exp)):
        f.write("    tc_in[%d] = 64'h%016X; tc_exp[%d] = 64'h%016X;\n" % (i, b, i, e))
    f.write('    run_case("%s");\n  end\n' % name)

def weak_keys():
    import re
    txt = open(os.path.join(HERE, '..', '..', '..', 'doc', 'shared', 'references', 'md_doc', 'nist_sp_800_67r2_tdea.md'), encoding='utf-8').read()
    idx = [mo.start() for mo in re.finditer('Weak Keys', txt)]
    seg = txt[idx[-1]: idx[-1] + 4500]
    toks = re.findall(r'\b[0-9A-F]{16}\b|\b[0-9A-F]{8} [0-9A-F]{8}\b', seg)
    keys = sorted(set(int(x.replace(' ', ''), 16) for x in toks))
    assert len(keys) == 64, len(keys)
    return keys

def main():
    keys = weak_keys()
    body = (",\n").join("    64'h%016X" % k for k in keys)
    with open(os.path.join(os.path.dirname(os.path.abspath(sys.argv[1])), 'tb_weak.svh'), 'w') as wf:
        wf.write("  localparam logic [63:0] WEAK_KEYS [0:63] = '{\n" + body + "\n  };\n")
    out = sys.argv[1]; seed = int(sys.argv[2]) if len(sys.argv) > 2 else 1
    rnd = random.Random(seed)
    with open(out, 'w') as f:
        # NIST known answer: key 0123456789ABCDEF, P 4E6F772069732074 -> 3FA40E8A984D4815
        k = 0x0123456789ABCDEF
        emit(f, 'nist_kat_des_ecb_enc', 0, 0, 0, 0, (k, 0x1111111111111111, 0x2222222222222222), 0, [0x4E6F772069732074], [0x3FA40E8A984D4815])
        for cipher, ko in ((0, 0), (1, 0), (1, 1)):
            for mode in (0, 1, 2):
                if mode == 2: mode = 4
                for dec in (0, 1):
                    for n in (1, 2, 3, 4, 5, 8, 9):
                        keys = tuple(rnd.getrandbits(64) | 0x0101010101010101 for _ in range(3))
                        # distinct, non-weak enough: random keys
                        iv = rnd.getrandbits(64)
                        if mode == 4: iv &= ~0xFFFFFFFF; iv |= rnd.getrandbits(32) & 0x7FFFFFFF
                        blocks = [rnd.getrandbits(64) for _ in range(n)]
                        exp = enc_blocks(cipher, ko, mode, dec, keys, iv, blocks)
                        emit(f, 'c%d_ko%d_m%d_d%d_n%d' % (cipher, ko, mode, dec, n), cipher, ko, mode, dec, keys, iv, blocks, exp)
if __name__ == '__main__': main()
