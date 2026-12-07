"""Generate tb_acc_vectors.svh for tb_des_acc.sv from independent models.

DES and Triple DES come from doc/des_tdes_research/cavp/des_model.py (tables typed from FIPS 46-3 and
checked with the NIST CAVP vectors); AES comes from verification/ht_aes128_256/aes128_256_ref.py. The
RTL is never read. Usage: python -I gen_acc_vec.py <out.svh> [seed]

Every message is emitted as a block that fills the byte arrays of the testbench and calls run_msg.
Bytes of a stream are in transmission order: a DES block is 8 bytes, byte 0 the most significant.
"""
import os
import random
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'doc', 'des_tdes_research', 'cavp'))
sys.path.insert(0, os.path.join(ROOT, 'verification', 'ht_aes128_256'))
sys.path.insert(0, os.path.join(ROOT, 'verification', 'ht_aes_gcm_acc_des', 'core'))
import des_model as m          # noqa: E402
import aes128_256_ref as aes   # noqa: E402
import gen_vec as core         # noqa: E402  (weak key list and the DES/TDES mode functions)

WEAK = core.weak_keys()


def be(x, n):
    return x.to_bytes(n, 'big')


def des_msg(cipher, ko, mode, dec, keys, iv, data):
    """Return the result bytes of a DES (cipher 1 in the register, 0 here) or Triple DES message."""
    nb = (len(data) + 7) // 8
    pad = data + bytes(nb * 8 - len(data))
    blocks = [int.from_bytes(pad[8 * i:8 * i + 8], 'big') for i in range(nb)]
    exp = core.enc_blocks(cipher, ko, mode, dec, keys, iv, blocks)
    out = b''.join(be(v, 8) for v in exp)
    return out[:len(data)]


def aes_msg(mode, dec, key, iv16, data):
    nb = (len(data) + 15) // 16
    pad = data + bytes(nb * 16 - len(data))
    out = b''
    if mode == 0:
        for i in range(nb):
            blk = pad[16 * i:16 * i + 16]
            out += aes.dec_block(blk, key) if dec else aes.enc_block(blk, key)
    elif mode == 1:
        prev = iv16
        for i in range(nb):
            blk = pad[16 * i:16 * i + 16]
            if not dec:
                x = bytes(a ^ b for a, b in zip(blk, prev))
                prev = aes.enc_block(x, key)
                out += prev
            else:
                x = aes.dec_block(blk, key)
                out += bytes(a ^ b for a, b in zip(x, prev))
                prev = blk
    else:
        ctr = int.from_bytes(iv16, 'big')
        for i in range(nb):
            ks = aes.enc_block(be(ctr, 16), key)
            blk = pad[16 * i:16 * i + 16]
            out += bytes(a ^ b for a, b in zip(blk, ks))
            lo = ((ctr & 0xFFFFFFFF) + 1) & 0xFFFFFFFF
            ctr = (ctr & ~0xFFFFFFFF) | lo
    return out[:len(data)]


def flags_of(cipher, ko, keys, dec=0):
    """Expected des_sts flags: bit0 wk1, bit1 wk2, bit2 wk3, bit3 kdeg, bit4 klim (REQ-SEC-103: a
    two-key bundle that encrypts reaches the limit at its first block; short messages never reach 2^20)."""
    k1, k2, k3 = keys
    if ko:
        k3 = k1
    def strip(k):
        out = 0
        for byte in range(8):
            out = (out << 7) | (((k >> (56 - 8 * byte)) & 0xFF) >> 1)
        return out
    wk = set(strip(k) for k in WEAK)
    f = 0
    if strip(k1) in wk:
        f |= 1
    if cipher == 1:
        if strip(k2) in wk:
            f |= 2
        if strip(k3) in wk:
            f |= 4
        a, b, c = strip(k1), strip(k2), strip(k3)
        if ko:
            if a == b:
                f |= 8
        elif a == b or b == c or a == c:
            f |= 8
        if ko and not dec:
            f |= 16
    return f


def emit(f, name, kind, cipher, ko, mode, dec, keybytes, ivbytes, data, exp, flags, keynew=1, extra=''):
    f.write('  begin\n')
    f.write('    m_kind = %d; m_cipher = %d; m_ko = %d; m_mode = %d; m_dec = %d; m_keynew = %d; m_len = %d; m_flags = 5\'h%02X;\n'
            % (kind, cipher, ko, mode, dec, keynew, len(data), flags))
    for i, b in enumerate(keybytes):
        f.write('    m_key[%d] = 8\'h%02X;' % (i, b))
    f.write('\n')
    for i, b in enumerate(ivbytes):
        f.write('    m_iv[%d] = 8\'h%02X;' % (i, b))
    f.write('\n')
    for i, (a, e) in enumerate(zip(data, exp)):
        f.write('    m_in[%d] = 8\'h%02X; m_exp[%d] = 8\'h%02X;' % (i, a, i, e))
        if i % 4 == 3:
            f.write('\n')
    f.write('\n    run_msg("%s");\n  end\n' % name)


def rnd_key(rnd):
    # random keys with distinct 56-bit parts; weak keys are not expected from 64 random bits
    return rnd.getrandbits(64) | 0x0101010101010101


def main():
    out = sys.argv[1]
    seed = int(sys.argv[2]) if len(sys.argv) > 2 else 1
    rnd = random.Random(seed)
    with open(out, 'w') as f:
        # KIND 0: message that must be accepted and compared; the register cipher code is cipher + 1 for DES.
        # DES known answer (NIST): key 0123456789ABCDEF, P 4E6F772069732074 -> 3FA40E8A984D4815
        k = 0x0123456789ABCDEF
        keys = (k, 0, 0)
        kb = be(k, 8) + bytes(24)
        emit(f, 'des_kat_ecb', 0, 0, 0, 0, 0, kb[:24], bytes(16), bytes.fromhex('4E6F772069732074'),
             bytes.fromhex('3FA40E8A984D4815'), flags_of(0, 0, keys))
        lens = (8, 16, 24, 40, 64, 72)
        for cipher, ko in ((0, 0), (1, 0), (1, 1)):
            for mode in (0, 1, 4):
                for dec in (0, 1):
                    for n in (lens[rnd.randrange(len(lens))], lens[rnd.randrange(len(lens))]):
                        keys = tuple(rnd_key(rnd) for _ in range(3))
                        iv = rnd.getrandbits(64)
                        if mode == 4:
                            iv = (iv & ~0xFFFFFFFF) | (rnd.getrandbits(32) & 0x7FFFFFFF)
                        data = bytes(rnd.getrandbits(8) for _ in range(n))
                        exp = des_msg(cipher, ko, mode, dec, keys, iv, data)
                        keybytes = be(keys[0], 8) + be(keys[1], 8) + be(keys[2], 8)
                        emit(f, 'c%d_ko%d_m%d_d%d_n%d' % (cipher, ko, mode, dec, n), 0, cipher, ko, mode, dec,
                             keybytes, be(iv, 8) + bytes(8), data, exp, flags_of(cipher, ko, keys, dec))
        # CTR with a final partial block (bytes not a multiple of 8)
        for cipher, ko in ((0, 0), (1, 0)):
            for n in (5, 13, 20):
                keys = tuple(rnd_key(rnd) for _ in range(3))
                iv = (rnd.getrandbits(64) & ~0xFFFFFFFF) | 0x00000010
                data = bytes(rnd.getrandbits(8) for _ in range(n))
                exp = des_msg(cipher, ko, 4, 0, keys, iv, data)
                keybytes = be(keys[0], 8) + be(keys[1], 8) + be(keys[2], 8)
                emit(f, 'ctr_part_c%d_n%d' % (cipher, n), 0, cipher, ko, 4, 0, keybytes, be(iv, 8) + bytes(8), data, exp,
                     flags_of(cipher, ko, keys))
        # Key checks: weak key (single DES), weak key2 (TDES), equal keys (kdeg)
        wk = WEAK[rnd.randrange(64)]
        keys = (wk, 0, 0)
        data = bytes(rnd.getrandbits(8) for _ in range(16))
        emit(f, 'weak_des_k1', 0, 0, 0, 0, 0, be(wk, 8) + bytes(16), bytes(16), data,
             des_msg(0, 0, 0, 0, keys, 0, data), flags_of(0, 0, keys))
        keys = (rnd_key(rnd), WEAK[rnd.randrange(64)], rnd_key(rnd))
        emit(f, 'weak_tdes_k2', 0, 1, 0, 1, 0, be(keys[0], 8) + be(keys[1], 8) + be(keys[2], 8), be(0x1122334455667788, 8) + bytes(8),
             data, des_msg(1, 0, 1, 0, keys, 0x1122334455667788, data), flags_of(1, 0, keys))
        k1 = rnd_key(rnd)
        keys = (k1, k1, rnd_key(rnd))
        emit(f, 'kdeg_tdes_k1k2', 0, 1, 0, 0, 0, be(keys[0], 8) + be(keys[1], 8) + be(keys[2], 8), bytes(16), data,
             des_msg(1, 0, 0, 0, keys, 0, data), flags_of(1, 0, keys))
        keys = (rnd_key(rnd), rnd_key(rnd), rnd_key(rnd))
        emit(f, 'clean_tdes_after_flags', 0, 1, 0, 0, 0, be(keys[0], 8) + be(keys[1], 8) + be(keys[2], 8), bytes(16), data,
             des_msg(1, 0, 0, 0, keys, 0, data), flags_of(1, 0, keys))
        # AES messages with the DES cipher code 0: the AES path is unchanged (kind 1 -> cipher register 0)
        akey = bytes.fromhex('2b7e151628aed2a6abf7158809cf4f3c')
        pt = bytes.fromhex('6bc1bee22e409f96e93d7e117393172a') + bytes.fromhex('ae2d8a571e03ac9c9eb76fac45af8e51')
        iv = bytes.fromhex('000102030405060708090a0b0c0d0e0f')
        for mode, dec in ((0, 0), (0, 1), (1, 0), (1, 1), (4, 0)):
            emit(f, 'aes128_m%d_d%d' % (mode, dec), 1, 0, 0, mode, dec, akey + bytes(16), iv, pt,
                 aes_msg(mode, dec, akey, iv, pt), 0)
        akey = bytes(rnd.getrandbits(8) for _ in range(16))
        pt = bytes(rnd.getrandbits(8) for _ in range(48))
        emit(f, 'aes128_rand_ctr', 1, 0, 0, 4, 0, akey + bytes(16), iv, pt, aes_msg(4, 0, akey, iv, pt), 0)
        # DES again after AES, same register state (cipher switching)
        keys = tuple(rnd_key(rnd) for _ in range(3))
        data = bytes(rnd.getrandbits(8) for _ in range(40))
        iv = rnd.getrandbits(64)
        emit(f, 'des_after_aes', 0, 1, 0, 1, 1, be(keys[0], 8) + be(keys[1], 8) + be(keys[2], 8), be(iv, 8) + bytes(8),
             data, des_msg(1, 0, 1, 1, keys, iv, data), flags_of(1, 0, keys))

        # Usage limit of Triple DES encryption (REQ-SEC-103): the block count is set near 2^20 by a deposit.
        # Same key bundle without key_new keeps the count; decryption is not counted; key_new clears it.
        keys = tuple(rnd_key(rnd) for _ in range(3))
        kb = be(keys[0], 8) + be(keys[1], 8) + be(keys[2], 8)
        iv = bytes(16)
        def lim_msg(name, dec, n, keynew, flags):
            data = bytes(rnd.getrandbits(8) for _ in range(n))
            emit(f, name, 0, 1, 0, 0, dec, kb, iv, data, des_msg(1, 0, 0, dec, keys, 0, data), flags, keynew)
        lim_msg('lim_count_start', 0, 16, 1, flags_of(1, 0, keys))
        f.write("  dep_cnt(21'h0FFFFD);\n")
        lim_msg('lim_reached_in_msg', 0, 40, 0, flags_of(1, 0, keys) | 16)
        lim_msg('lim_saturated', 0, 8, 0, flags_of(1, 0, keys) | 16)
        lim_msg('lim_cleared_by_key_new', 0, 8, 1, flags_of(1, 0, keys))
        f.write("  dep_cnt(21'h0FFFFF);\n")
        lim_msg('lim_decrypt_not_counted', 1, 16, 0, flags_of(1, 0, keys))
        lim_msg('lim_exact_boundary', 0, 8, 0, flags_of(1, 0, keys) | 16)


if __name__ == '__main__':
    main()
