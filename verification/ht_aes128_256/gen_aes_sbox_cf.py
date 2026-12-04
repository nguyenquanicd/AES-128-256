"""Generate composite-field (tower field) AES S-box variants as Verilog and check them exhaustively.

GF(2^8) of AES = GF(2)[x]/(x^8+x^4+x^3+x+1). Tower: GF(2^4) = GF(2)[z]/(z^4+z+1), GF(2^8) = GF(2^4)[X]/(X^2+X+L).
Inverse of aX+b: n = inv16(L a^2 + a b + b^2); (a n) X + ((a+b) n).
"""
import itertools
import sys

# ---------------------------------------------------------------- reference S-box
def gmul(a, b, poly=0x11B, w=8):
    r = 0
    while b:
        if b & 1:
            r ^= a
        a <<= 1
        if a >> w:
            a ^= poly
        b >>= 1
    return r


def ginv(a):
    if a == 0:
        return 0
    for b in range(1, 256):
        if gmul(a, b) == 1:
            return b


def affine(y):
    out = 0
    for i in range(8):
        bit = ((y >> i) ^ (y >> ((i + 4) % 8)) ^ (y >> ((i + 5) % 8)) ^ (y >> ((i + 6) % 8)) ^ (y >> ((i + 7) % 8)) ^ (0x63 >> i)) & 1
        out |= bit << i
    return out


SBOX = [affine(ginv(x)) for x in range(256)]
ISBOX = [0] * 256
for i, v in enumerate(SBOX):
    ISBOX[v] = i
assert SBOX[0] == 0x63 and SBOX[1] == 0x7C and SBOX[0x53] == 0xED

# ---------------------------------------------------------------- GF(16) and the tower
def mul16(a, b):
    return gmul(a, b, poly=0x13, w=4)


def inv16(a):
    if a == 0:
        return 0
    return next(b for b in range(1, 16) if mul16(a, b) == 1)


def tower_mul(p, q, lam):
    a1, b1 = p >> 4, p & 15
    a2, b2 = q >> 4, q & 15
    # (a1 X + b1)(a2 X + b2) with X^2 = X + lam
    aa = mul16(a1, a2)
    return ((mul16(a1, b2) ^ mul16(a2, b1) ^ aa) << 4) | (mul16(b1, b2) ^ mul16(aa, lam))


def tower_pow(p, e, lam):
    r = 0x01
    for _ in range(e):
        r = tower_mul(r, p, lam)
    return r


def find_iso(lam):
    """Return the 8x8 map columns T (AES basis x^i -> tower image) or None."""
    for beta in range(2, 256):
        # beta must be a root of x^8+x^4+x^3+x+1
        v = tower_pow(beta, 8, lam) ^ tower_pow(beta, 4, lam) ^ tower_pow(beta, 3, lam) ^ beta ^ 0x01
        if v != 0:
            continue
        cols = [tower_pow(beta, i, lam) for i in range(8)]
        # invertible?
        rows = {}
        span = {0}
        for c in cols:
            span |= {s ^ c for s in span}
        if len(span) == 256:
            return cols
    return None


def apply(cols, x):
    r = 0
    for i in range(8):
        if (x >> i) & 1:
            r ^= cols[i]
    return r


def invert_map(cols):
    inv = [0] * 256
    for x in range(256):
        inv[apply(cols, x)] = x
    return [inv[1 << i] for i in range(8)]  # columns of the inverse map


def compose(c1, c2):
    """columns of x -> c1(c2(x))"""
    return [apply(c1, c2[i]) for i in range(8)]


def build(lam):
    cols = find_iso(lam)
    if cols is None:
        return None
    inv_cols = invert_map(cols)
    # check the inversion identity in the tower
    for x in range(1, 256):
        t = apply(cols, x)
        a, b = t >> 4, t & 15
        n = inv16(mul16(mul16(a, a), lam) ^ mul16(a, b) ^ mul16(b, b))
        r = (mul16(a, n) << 4) | mul16(a ^ b, n)
        if apply(inv_cols, r) != ginv(x):
            return None
    return cols, inv_cols


def affine_cols():
    return [affine(1 << i) ^ affine(0) for i in range(8)]


def inv_affine_cols():
    # inverse of the linear part of the affine map
    cols = affine_cols()
    return invert_map(cols)


def emit_matrix(name, cols, comment):
    """verilog function: y = M x  as XOR of input bits"""
    lines = [f"  // {comment}", f"  function automatic logic [7:0] {name}(input logic [7:0] i_x);", "    logic [7:0] w_y;", "    begin"]
    for r in range(8):
        terms = [f"i_x[{c}]" for c in range(8) if (cols[c] >> r) & 1]
        lines.append(f"      w_y[{r}] = {' ^ '.join(terms) if terms else chr(49)+chr(39)+'b0'};")
    lines += [f"      {name} = w_y;", "    end", "  endfunction", ""]
    return "\n".join(lines)


def emit_mul16():
    return """  // GF(2^4) multiply, polynomial z^4+z+1
  function automatic logic [3:0] f_mul16(input logic [3:0] i_a, input logic [3:0] i_b);
    logic [3:0] w_r;
    logic [3:0] w_a;
    begin
      w_r = 4'h0;
      w_a = i_a;
      for (int k = 0; k < 4; k++) begin
        if (i_b[k])
          w_r = w_r ^ w_a;
        w_a = {w_a[2:0], 1'b0} ^ (w_a[3] ? 4'h3 : 4'h0);
      end
      f_mul16 = w_r;
    end
  endfunction
"""


def emit_inv16():
    rows = []
    for v in range(16):
        rows.append(f"      4'h{v:x}: f_inv16 = 4'h{inv16(v):x};")
    return "  // GF(2^4) inverse (0 maps to 0)\n  function automatic logic [3:0] f_inv16(input logic [3:0] i_a);\n    begin\n      case (i_a)\n" + "\n".join(rows) + "\n      default: f_inv16 = 4'h0;\n      endcase\n    end\n  endfunction\n"


def module_text(name, lam, cols, inv_cols, mode):
    """mode: 'fwd', 'inv', 'both'"""
    a_cols = affine_cols()
    ia_cols = inv_affine_cols()
    t_fwd = cols                               # x -> tower
    t_dec = compose(cols, ia_cols)             # s -> tower(A^-1 s) (constant handled outside)
    o_fwd = compose(a_cols, inv_cols)          # tower -> A * T^-1 (+0x63 outside)
    o_dec = inv_cols
    iac = apply(ia_cols, 0x63)                 # A^-1 applied to the affine constant
    txt = ["`timescale 1ns/1ps", "", f"module {name} (", "  input  wire  [7:0] i_x,"]
    if mode == "both":
        txt.append("  input  wire        i_dec,")
    txt += ["  output logic [7:0] o_y", ");", ""]
    txt.append(emit_mul16())
    txt.append(emit_inv16())
    txt.append(emit_matrix("f_in_fwd", t_fwd, "AES basis to tower basis"))
    txt.append(emit_matrix("f_in_dec", t_dec, "tower basis of A^-1 (inverse S-box input)"))
    txt.append(emit_matrix("f_out_fwd", o_fwd, "tower basis to AES basis, then the linear part of the affine map"))
    txt.append(emit_matrix("f_out_dec", o_dec, "tower basis to AES basis"))
    txt += ["  logic [7:0] w_u;", "  logic [3:0] w_a;", "  logic [3:0] w_b;", "  logic [3:0] w_n;", "  logic [7:0] w_v;", ""]
    if mode == "fwd":
        txt.append("  assign w_u = f_in_fwd(i_x);")
    elif mode == "inv":
        txt.append(f"  assign w_u = f_in_dec(i_x ^ 8'h63) ;")
    else:
        txt.append("  assign w_u = i_dec ? f_in_dec(i_x ^ 8'h63) : f_in_fwd(i_x);")
    txt += [
        "  assign w_a = w_u[7:4];",
        "  assign w_b = w_u[3:0];",
        f"  assign w_n = f_inv16(f_mul16(f_mul16(w_a, w_a), 4'h{lam:x}) ^ f_mul16(w_a, w_b) ^ f_mul16(w_b, w_b));",
        "  assign w_v = {f_mul16(w_a, w_n), f_mul16(w_a ^ w_b, w_n)};",
    ]
    if mode == "fwd":
        txt.append("  assign o_y = f_out_fwd(w_v) ^ 8'h63;")
    elif mode == "inv":
        txt.append("  assign o_y = f_out_dec(w_v);")
    else:
        txt.append("  assign o_y = i_dec ? f_out_dec(w_v) : (f_out_fwd(w_v) ^ 8'h63);")
    txt += ["", "endmodule", ""]
    return "\n".join(txt)


def lut_module(name, table):
    rows = [f"      8'h{i:02x}: o_y = 8'h{table[i]:02x};" for i in range(256)]
    return "`timescale 1ns/1ps\nmodule %s (input wire [7:0] i_x, output logic [7:0] o_y);\n  always_comb begin\n    case (i_x)\n%s\n      default: o_y = 8'h00;\n    endcase\n  end\nendmodule\n" % (name, "\n".join(rows))


HEADER = """/*
 * Project      : AES-128/AES-256 ECB/CBC/CFB/OFB/CTR
 * Author       : Nguyen Hung Quan (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-12-03
 * Description  : AES S-box, forward, inverse or both. PARA_AES_SBOX_IMPL = 0 uses the 256-entry
 *                tables, PARA_AES_SBOX_IMPL = 1 uses the composite-field (tower field) form:
 *                input map, inversion in GF(2^4) pairs, output map. The inverse S-box shares the
 *                GF inversion with the forward S-box (only the two linear maps differ).
 *                Generated by verification/ht_aes128_256/gen_aes_sbox_cf.py; the exhaustive check
 *                is tb_aes128_256_sbox.sv (all 256 inputs, every implementation and direction).
 */
"""


def indent(txt, n):
    pad = " " * n
    return "\n".join((pad + l) if l.strip() else l for l in txt.split("\n"))


def matrix_fn(name, cols, comment):
    lines = [f"// {comment}", f"function automatic logic [7:0] {name}(input logic [7:0] i_value);", "  logic [7:0] w_mat;", "  begin"]
    for r in range(8):
        terms = [f"i_value[{c}]" for c in range(8) if (cols[c] >> r) & 1]
        lines.append(f"    w_mat[{r}] = {' ^ '.join(terms)};")
    lines += [f"    {name} = w_mat;", "  end", "endfunction", ""]
    return "\n".join(lines)


def table_fn(name, table):
    rows = []
    for v in range(16):
        word = "".join(f"{table[v * 16 + k]:02x}" for k in range(16))
        rows.append(f"    4'h{v:x}: w_row = 128'h{word};")
    return "\n".join([
        f"function automatic logic [7:0] {name}(input logic [7:0] i_value);",
        "  logic [127:0] w_row;",
        "  begin",
        "    w_row = '0;",
        "    case (i_value[7:4])",
        *rows,
        "    default: w_row = '0;",
        "    endcase",
        f"    {name} = w_row[{{~i_value[3:0], 3'b111}} -: LPARA_AES_BYTE_W];",
        "  end",
        "endfunction",
        ""])


def emit_rtl(path):
    lam = cols = inv_cols = None
    for l in range(1, 16):
        r = build(l)
        if r:
            lam, (cols, inv_cols) = l, r
            break
    a_cols = affine_cols()
    ia_cols = inv_affine_cols()
    t_dec = compose(cols, ia_cols)
    o_fwd = compose(a_cols, inv_cols)
    o_dec = inv_cols
    out = [HEADER + "`timescale 1ns/1ps", "",
      "module m_aes128_256_sbox #(",
      "  // Parameter Description: S-box implementation; 0 = 256-entry table, 1 = composite field.",
      "  // Parameter values: 0 or 1; default is 0.",
      "  // Parameter unit: none",
      "  parameter logic [31:0] PARA_AES_SBOX_IMPL = 0,",
      "  // Parameter Description: S-box direction; 0 = forward and inverse selected by i_dec,",
      "  // 1 = forward only, 2 = inverse only.",
      "  // Parameter values: 0, 1 or 2; default is 0.",
      "  // Parameter unit: none",
      "  parameter logic [31:0] PARA_AES_SBOX_DIR = 0,",
      "  localparam logic [31:0] LPARA_AES_BYTE_W = 8",
      ") (",
      "  input  wire  [7:0] i_x,",
      "  input  wire        i_dec,",
      "  output logic [7:0] o_y",
      ");", "",
      "  // Internal signal declarations",
      "  logic       w_dec;",
      "  logic [7:0] w_fwd;",
      "  logic [7:0] w_inv;", "",
      "  // The direction control is a constant when only one direction is built.",
      "  assign w_dec = (PARA_AES_SBOX_DIR == 32'd2) ? 1'b1 : ((PARA_AES_SBOX_DIR == 32'd1) ? 1'b0 : i_dec);", "",
      "  if (PARA_AES_SBOX_IMPL == 32'd0) begin : gen_table",
      indent("// Forward table: the row selects the high nibble and the column the low nibble.\n" + table_fn("f_sbox_fwd", SBOX), 4),
      indent("// Inverse table.\n" + table_fn("f_sbox_inv", ISBOX), 4),
      "    assign w_fwd = (PARA_AES_SBOX_DIR == 32'd2) ? 8'h00 : f_sbox_fwd(i_x);",
      "    assign w_inv = (PARA_AES_SBOX_DIR == 32'd1) ? 8'h00 : f_sbox_inv(i_x);",
      "    assign o_y   = w_dec ? w_inv : w_fwd;",
      "  end else begin : gen_composite",
      "    // GF(2^8) = GF(2^4)[X] / (X^2 + X + L) with L = 4'h%x and GF(2^4) = GF(2)[z] / (z^4 + z + 1)." % lam,
      "    logic [7:0] w_u;", "    logic [3:0] w_a;", "    logic [3:0] w_b;", "    logic [3:0] w_n;", "    logic [7:0] w_v;", "",
      indent(emit_mul16().replace("  ", "", 1), 4).replace("\n      ", "\n    ").rstrip() if False else indent("\n".join(l[2:] if l.startswith("  ") else l for l in emit_mul16().split("\n")), 4),
      indent("\n".join(l[2:] if l.startswith("  ") else l for l in emit_inv16().split("\n")), 4),
      indent(matrix_fn("f_map_in_fwd", cols, "AES basis to tower basis"), 4),
      indent(matrix_fn("f_map_in_dec", t_dec, "tower basis of the inverse affine map; the constant 8'h63 is removed before it"), 4),
      indent(matrix_fn("f_map_out_fwd", o_fwd, "tower basis to AES basis followed by the linear part of the affine map"), 4),
      indent(matrix_fn("f_map_out_dec", o_dec, "tower basis to AES basis"), 4),
      "    assign w_u = w_dec ? f_map_in_dec(i_x ^ 8'h63) : f_map_in_fwd(i_x);",
      "    assign w_a = w_u[7:4];",
      "    assign w_b = w_u[3:0];",
      "    // Inversion of a X + b: n = inv(L a^2 + a b + b^2), result (a n) X + ((a + b) n).",
      "    assign w_n = f_inv16(f_mul16(f_mul16(w_a, w_a), 4'h%x) ^ f_mul16(w_a, w_b) ^ f_mul16(w_b, w_b));" % lam,
      "    assign w_v = {f_mul16(w_a, w_n), f_mul16(w_a ^ w_b, w_n)};",
      "    assign w_fwd = (PARA_AES_SBOX_DIR == 32'd2) ? 8'h00 : (f_map_out_fwd(w_v) ^ 8'h63);",
      "    assign w_inv = (PARA_AES_SBOX_DIR == 32'd1) ? 8'h00 : f_map_out_dec(w_v);",
      "    assign o_y   = w_dec ? w_inv : w_fwd;",
      "  end", "", "endmodule", ""]
    with open(path, "w", newline="\n") as fh:
        fh.write("\n".join(out))
    print("wrote", path, "lambda", lam)


if __name__ == "__main__":
    emit_rtl(sys.argv[1])
