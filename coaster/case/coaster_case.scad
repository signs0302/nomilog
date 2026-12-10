// のみログ 光るコースター ケース（OpenSCAD 2021.01）
//
// 部品
//   base     : 底ケース。ロードセルの固定端を台座に下からネジ 2 本で留める。LED スティック・XIAO・HX711 を載せる。
//   top      : 上フレーム。ロードセルの可動端だけに上からネジ 2 本で留まる。アクリル円板を段に落とし込む。
//   fit_test : 寸法合わせ用の試し刷り。
//   assembly / section : 部品のダミーを入れた組立図と断面図。
//
// 座標: 底ケースの中心が原点、底面が z=0。X がロードセルの長手方向で、固定端が -X 側、可動端が +X 側。
//       XIAO は +Y 側、HX711 は -Y 側。STL は刷る向き（base・top とも上面が上、底が z=0）で出る。
//
// 使い方: openscad -o stl/base.stl -D 'part="base"' coaster_case.scad
//         数字を直すときは下のパラメータを書き換えるか、-D で上書きする。

/* [表示] */
part = "assembly";      // "base" | "top" | "fit_test" | "assembly" | "section"
section_plane = "xz";   // section の切断面。"xz": ビームに沿った縦断面、"yz": ビームに直交する縦断面
section_pos = 0;        // 切断面の位置（xz なら y 座標、yz なら x 座標）。手前側を取り除く
section_depth = 0;      // 0: 奥をすべて残す、正の値: その厚さの薄切りだけ残す（断面の輪郭だけを見る）
explode = 0;            // assembly で上フレームを持ち上げて見せる量 [mm]

/* [全体] */
base_d = 110;       // 底ケースの外径
wall_t = 2.4;       // 外壁の厚さ
floor_t = 2.4;      // 底板の厚さ
eave = 2.0;         // 上フレームが底ケースの壁より外へ張り出す量（ひさし）
gap_light = 2.0;    // 底ケースの壁上端と上フレーム下面のすき間（ここから光が横に漏れる）
stop_gap = 1.0;     // 過荷重ストッパーのすき間（上フレーム・ビーム可動端がこれだけ下がると当たる）
clr_move = 2.0;     // 上フレームの梁と LED 台の水平すき間
fit = 0.3;          // 基板ポケット・LED 受けの片側余裕

/* [ロードセル SC133] */
lc_l = 80;          // 長さ
lc_w = 12.7;        // 幅
lc_h = 12.7;        // 高さ
lc_hole_a = 5;      // 端から 1 本目の穴の中心まで
lc_hole_b = 20;     // 端から 2 本目の穴の中心まで
lc_block = 24;      // 端から取付面の終わりまで（台座・上フレームが触れる長さ。中央のひずみ部に掛からないこと）
fixed_m = 5;        // 固定端（底ケース側）のネジ径 4 または 5
moving_m = 4;       // 可動端（上フレーム側）のネジ径 4 または 5
lc_cable_side = -1; // ケーブルが出る側面 -1: -Y 側（HX711 側）、+1: +Y 側（組立図のダミー用）
lc_cable_x = 10;    // 固定端からケーブル出口までの距離（組立図のダミー用）
ped_h = 4.0;        // 固定端の台座の高さ（ビーム下面と底板上面のすき間）
spacer = 2.0;       // 上フレーム梁の段: 可動端以外でのビーム上面とのすき間
reg_depth = 0.6;    // 可動端の位置決め溝の深さ（ビーム上端の角がはまる。0 で無し）
reg_clear = 0.2;    // 位置決め溝の片側余裕
chan_clear = 2.0;   // 上フレーム梁の溝とビーム側面の水平すき間（可動端以外）
strip_leg = 2.6;    // 上フレーム梁の脚（溝の両脇）の厚さ

/* [ネジ] */
hole_m4 = 4.4;      // M4 クリアランス穴
hole_m5 = 5.4;      // M5 クリアランス穴
head_d_m4 = 8.0;    // M4 頭の直径（なべ小ねじ）
head_k_m4 = 3.1;    // M4 頭の高さ
head_d_m5 = 9.5;    // M5 頭の直径
head_k_m5 = 3.7;    // M5 頭の高さ
cb_extra_d = 1.0;   // 座ぐり径 = 頭径 + これ
cb_extra_k = 0.4;   // 座ぐり深さ = 頭高さ + これ（頭が面から沈む量）
under_head = 2.5;   // 上フレームの座ぐりの下に残す厚さ
st_t_min = 6.0;     // 上フレーム梁の厚さの最小（可動端の取付面からアクリル下面まで）
layer_h = 0.2;      // 底面の座ぐりの天井をブリッジで刷るための段の厚さ（積層ピッチに合わせる）

/* [上板 アクリル] */
acr_d = 90;         // 直径
acr_t = 3;          // 厚さ
acr_clear = 0.4;    // 段の片側余裕
acr_ledge = 3;      // アクリルの縁を受ける段の幅
ledge_t = 2;        // 段の厚さ
acr_proud = 0;      // アクリル上面を上フレーム上面より出す量

/* [LED スティック WS2812B 8 連] */
led_l = 51;         // 長さ
led_w = 10.2;       // 幅
led_t = 3.2;        // 厚さ（基板 + LED）
led_pcb_t = 1.6;    // 基板の厚さ
led_gap = 3.0;      // LED 上面とアクリル下面の距離
led_hold_l = 40;    // LED 台の長さ（両端のパッドに掛からないよう led_l より短く）
led_hold_wall = 1.6;// LED 台の壁厚
led_ledge = 1.0;    // スティックの縁を受ける棚の幅
led_lip = 1.2;      // スティックの横を押さえる縁の高さ（棚の上）

/* [XIAO ESP32-C3] */
xiao_l = 21;        // 長さ（USB の向き）
xiao_w = 17.8;      // 幅
xiao_h = 8;         // ピンヘッダ込みの高さ（底板上面から一番上まで）
xiao_usb_zc = 6.4;  // USB-C 口の中心の高さ（底板上面から）
xiao_usb_out = 1.3; // USB-C 口が基板の端から出ている量
xiao_x = 0;         // XIAO の中心の X 位置
xiao_guide_h = 4;   // XIAO ガイドの高さ
usb_cut_w = 12.5;   // 壁の USB 切り欠きの幅（差すケーブルのプラグ外形 + 余裕）
usb_cut_h = 7.5;    // 壁の USB 切り欠きの高さ
usb_plug_w = 12;    // 組立図のプラグ外形（ダミー用）
usb_plug_h = 6.5;

/* [HX711 基板 AE-HX711-SIP] */
hx_l = 26;          // 長さ
hx_w = 16;          // 幅
hx_h = 4;           // 寝かせたときの高さ
hx_extra = 2;       // ポケットの追加余裕（片側、fit に足す）
hx_x = 0;           // HX711 の中心の X 位置
hx_guide_h = 3;     // HX711 ガイドの高さ

/* [Hidden] */
eps = 0.01;
$fn = 48;
fn_l = 180;

// ---------------- 導出値 ----------------
Rb = base_d / 2;                    // 底ケース外半径
Ri = Rb - wall_t;                   // 底ケース内半径
Rt = Rb + eave;                     // 上フレーム外半径

function hole_d(m) = m == 5 ? hole_m5 : hole_m4;
function head_d(m) = m == 5 ? head_d_m5 : head_d_m4;
function head_k(m) = m == 5 ? head_k_m5 : head_k_m4;
function cb_d(m) = head_d(m) + cb_extra_d;
function cb_k(m) = head_k(m) + cb_extra_k;

lc_x0 = -lc_l / 2;                  // 固定端
lc_x1 = lc_l / 2;                   // 可動端
fixed_holes = [lc_x0 + lc_hole_a, lc_x0 + lc_hole_b];
moving_holes = [lc_x1 - lc_hole_a, lc_x1 - lc_hole_b];
pad_x0 = lc_x1 - lc_block;          // 上フレームがビームに触れる範囲の始まり

z_lc = floor_t + ped_h;             // ビーム下面
z_lct = z_lc + lc_h;                // ビーム上面（上フレームの取付面）
st_t = max(st_t_min, cb_k(moving_m) + under_head);
z_acr = z_lct + st_t;               // アクリル下面
z_top = z_acr + acr_t - acr_proud;  // 上フレーム上面
z_tb = z_lct - reg_depth;           // 上フレーム下面
z_wall = z_tb - gap_light;          // 底ケース壁の上端
z_stop = z_tb - stop_gap;           // リング下ストッパーの上端
z_ledge = z_acr - ledge_t;          // アクリル受けの段の下面
z_led_top = z_acr - led_gap;        // LED 上面
z_sb = z_led_top - led_t;           // スティック下面

r_open = acr_d / 2 - acr_ledge;     // 上フレーム開口の半径
r_pocket = acr_d / 2 + acr_clear;   // アクリルの段の半径
r_inner_bot = r_open + (z_ledge - z_tb);  // 開口の内面を 45° で広げたときの下端半径

strip_w = lc_w + 2 * (chan_clear + strip_leg);                         // 上フレーム梁の幅
led_y = strip_w / 2 + clr_move + led_hold_wall + fit + led_w / 2;      // スティック中心の Y
led_hold_w = led_w + 2 * fit + 2 * led_hold_wall;

xiao_yf = sqrt(Ri * Ri - pow(xiao_w / 2, 2)) - fit;   // XIAO 基板の USB 側の端の Y
hx_pocket_w = hx_w + 2 * (fit + hx_extra);
hx_y = -(led_y + led_hold_w / 2 + 1.5 + 1.6 + hx_pocket_w / 2);

stop_angles = [45, 135, 225, 315];
stop_w = 8;         // リング下ストッパーの幅（円周方向）
stop_depth = 4;     // リング下ストッパーの奥行き（壁から内側へ）
beam_stop_x = lc_x1 - (lc_hole_a + lc_hole_b) / 2;  // ビーム可動端下ストッパーの位置（2 穴の間）

// ネジ長さ（なべ小ねじ・ボタンボルトなど頭の下からの長さ）
std_len = [6, 8, 10, 12, 14, 15, 16, 18, 20, 25];
// 使える範囲: ねじ込み 1.5d 以上、先端がビームの反対面から出ない。おすすめ: その範囲でねじ込み 1.8d 以上の最短
function pick_len(lmin, lmax) =
  let (c = [for (l = std_len) if (l >= lmin && l <= lmax) l]) len(c) > 0 ? c[0] : -1;
fixed_grip = z_lc - cb_k(fixed_m);              // 頭の下からビーム下面まで
fixed_lmin = fixed_grip + 1.5 * fixed_m;
fixed_lmax = fixed_grip + lc_h - 1;             // 先端がビーム上面から 1mm 以上沈む
moving_grip = st_t - cb_k(moving_m);            // 頭の下からビーム上面まで
moving_lmin = moving_grip + 1.5 * moving_m;
moving_lmax = moving_grip + lc_h - 0.5;
fixed_len = pick_len(fixed_grip + 1.8 * fixed_m, fixed_lmax);
moving_len = pick_len(moving_grip + 1.8 * moving_m, moving_lmax);

// ---------------- 検査 ----------------
assert(fixed_m == 4 || fixed_m == 5, "fixed_m は 4 か 5");
assert(moving_m == 4 || moving_m == 5, "moving_m は 4 か 5");
assert(z_lc - cb_k(fixed_m) >= 2.0, "底面の座ぐりの上に残る厚さが 2mm 未満。ped_h か floor_t を増やす");
assert(gap_light >= stop_gap, "gap_light は stop_gap 以上にする（壁上端より先にストッパーが当たるように）");
assert(z_sb > xiao_h + floor_t, "LED スティックが XIAO より低い");
assert(lc_x1 + 1 < Ri, "ロードセルが底ケースに収まらない");
assert(r_pocket + 2 < Rt, "アクリルが上フレームに収まらない");
assert(fixed_len > 0 && moving_len > 0, "規格長さのネジが選べない");

echo(str("全体外径 ", 2 * Rt, " mm / 全体高さ ", z_top, " mm"));
echo(str("底ケース 外径 ", base_d, " 高さ ", z_wall, " / 上フレーム 外径 ", 2 * Rt, " 厚さ ", z_top - z_tb));
echo(str("固定端 M", fixed_m, " ネジ長 ", fixed_len, " mm（範囲 ", fixed_lmin, "〜", fixed_lmax, "）"));
echo(str("可動端 M", moving_m, " ネジ長 ", moving_len, " mm（範囲 ", moving_lmin, "〜", moving_lmax, "）"));
echo(str("z: ビーム下面 ", z_lc, " ビーム上面 ", z_lct, " 上フレーム下面 ", z_tb, " 壁上端 ", z_wall,
         " LED 下面 ", z_sb, " LED 上面 ", z_led_top, " アクリル下面 ", z_acr));
echo(str("スティック中心 y=±", led_y, " / 梁の幅 ", strip_w, " / XIAO 端 y=", xiao_yf, " / HX711 中心 y=", hx_y));

// ================================================================
// 底ケース
// ================================================================
module base(stops = true) {
  bch = 0.6;  // 底の外周の面取り
  difference() {
    union() {
      rotate_extrude($fn = fn_l)
        polygon([[0, 0], [Rb - bch, 0], [Rb, bch], [Rb, z_wall], [Ri, z_wall], [Ri, floor_t], [0, floor_t]]);
      intersection() {
        cylinder(r = Ri + wall_t / 2, h = z_top, $fn = fn_l);
        union() {
          pedestal();
          if (stops) { beam_stop(); ring_stops(); }
          for (s = [-1, 1]) translate([0, s * led_y, 0]) led_holder(led_hold_l, floor_t, z_sb);
          translate([xiao_x, 0, 0]) xiao_cradle(floor_t, xiao_yf);
          translate([hx_x, hx_y, 0]) hx_cradle(floor_t);
        }
      }
    }
    for (x = fixed_holes) translate([x, 0, 0]) screw_cut_from_bottom(fixed_m, z_lc);
    usb_cut();
  }
}

// 固定端の台座。取付面は端から lc_block まで。座ぐりを収めるために先へ伸ばした部分は 1mm 下げる
module pedestal() {
  pw = lc_w + 4;
  x_contact = lc_x0 + lc_block;
  x_body = max(x_contact, fixed_holes[1] + cb_d(fixed_m) / 2 + 1.2);
  translate([lc_x0 - 1, -pw / 2, 0]) cube([x_contact - lc_x0 + 1, pw, z_lc]);
  if (x_body > x_contact)
    translate([x_contact - eps, -pw / 2, 0]) cube([x_body - x_contact + eps, pw, z_lc - 1]);
}

// ビーム可動端の下のストッパー
module beam_stop() {
  translate([beam_stop_x - 3, -4, 0]) cube([6, 8, z_lc - stop_gap]);
}

// 上フレームのリングの下のストッパー（壁に付いた柱）
module ring_stops() {
  for (a = stop_angles) rotate([0, 0, a])
    translate([Ri - stop_depth, -stop_w / 2, 0]) cube([stop_depth + wall_t / 2, stop_w, z_stop]);
}

// LED スティックの台。長さ l、中が空洞の箱で、上の棚にスティックの縁が載り、縁で横を押さえる
module led_holder(l, z0, zsb) {
  ow = led_hold_w;
  iw = led_w + 2 * fit;
  difference() {
    translate([-l / 2, -ow / 2, 0]) cube([l, ow, zsb + led_lip]);
    translate([-l / 2 - 1, -iw / 2, zsb]) cube([l + 2, iw, led_lip + 1]);
    hull() {
      translate([-l / 2 + led_hold_wall, -iw / 2, z0]) cube([l - 2 * led_hold_wall, iw, max(eps, zsb - led_ledge - z0)]);
      translate([-l / 2 + led_hold_wall, -iw / 2 + led_ledge, z0]) cube([l - 2 * led_hold_wall, iw - 2 * led_ledge, zsb - z0 + eps]);
    }
  }
}

// XIAO のガイド。yf は基板の USB 側の端。USB 側は開けて壁（または試し刷りの壁）に当てる
module xiao_cradle(z0, yf) {
  t = 1.6;
  ix = xiao_w / 2 + fit;
  iy0 = yf - xiao_l - fit;
  iy1 = yf + 4;
  h = z0 + xiao_guide_h;
  difference() {
    translate([-ix - t, iy0 - t, 0]) cube([2 * ix + 2 * t, iy1 - iy0 + t, h]);
    translate([-ix, iy0, z0]) cube([2 * ix, iy1 - iy0 + 1, h]);
    translate([-ix - t - 1, iy0 + 4, z0]) cube([2 * ix + 2 * t + 2, xiao_l - 8, h]);  // 横の配線口
    translate([-4, iy0 - t - 1, z0]) cube([8, t + 2, h]);                               // 後ろの配線口
  }
}

// HX711 のガイド。四隅の L 字で位置を決め、四辺の中央は配線口
module hx_cradle(z0) {
  t = 1.6;
  ix = hx_l / 2 + fit + hx_extra;
  iy = hx_pocket_w / 2;
  h = z0 + hx_guide_h;
  difference() {
    translate([-ix - t, -iy - t, 0]) cube([2 * ix + 2 * t, 2 * iy + 2 * t, h]);
    translate([-ix, -iy, z0]) cube([2 * ix, 2 * iy, h]);
    translate([-ix - t - 1, -iy + 4, z0]) cube([2 * ix + 2 * t + 2, 2 * iy - 8, h]);
    translate([-ix + 5, -iy - t - 1, z0]) cube([2 * ix - 10, 2 * iy + 2 * t + 2, h]);
  }
}

// 底面から入れるネジの穴。座ぐりの天井は 2 段のブリッジで刷れる形にする
module screw_cut_from_bottom(m, h) {
  hd = hole_d(m);
  cd = cb_d(m);
  ck = cb_k(m);
  translate([0, 0, -eps]) cylinder(d = hd, h = h + 2 * eps);
  translate([0, 0, -eps]) cylinder(d = cd, h = ck + eps);
  translate([-hd / 2, -cd / 2, ck - eps]) cube([hd, cd, layer_h + eps]);
  translate([-hd / 2, -hd / 2, ck - eps]) cube([hd, hd, 2 * layer_h + eps]);
}

module usb_cut() {
  translate([xiao_x - usb_cut_w / 2, Ri - 4, floor_t + xiao_usb_zc - usb_cut_h / 2])
    cube([usb_cut_w, wall_t + 8, usb_cut_h]);
}

// ================================================================
// 上フレーム（組立位置で作る。刷るときは下面が z=0 になるよう下げる）
// ================================================================
module top_frame() {
  tch = 0.8;  // 上面外周の面取り
  difference() {
    union() {
      rotate_extrude($fn = fn_l) polygon([
        [r_inner_bot, z_tb], [Rt, z_tb], [Rt, z_top - tch], [Rt - tch, z_top],
        [r_pocket, z_top], [r_pocket, z_acr], [r_open, z_acr], [r_open, z_ledge]]);
      intersection() {
        translate([-Rt, -strip_w / 2, z_tb]) cube([2 * Rt, strip_w, z_acr - z_tb]);
        translate([0, 0, z_tb - 1]) cylinder(r = r_inner_bot + 0.5, h = z_acr - z_tb + 2, $fn = fn_l);
      }
    }
    // 可動端以外: ビームの上と横にすき間を作る溝（spacer の段）
    translate([lc_x0 - chan_clear, -(lc_w / 2 + chan_clear), z_tb - 1])
      cube([pad_x0 - (lc_x0 - chan_clear), lc_w + 2 * chan_clear, z_lct + spacer - z_tb + 1]);
    // 可動端: ビーム上端がはまる位置決め溝
    if (reg_depth > 0)
      translate([pad_x0 - eps, -(lc_w / 2 + reg_clear), z_tb - 1])
        cube([lc_x1 + 1 - pad_x0 + eps, lc_w + 2 * reg_clear, reg_depth + 1]);
    // 可動端のネジ穴と座ぐり（上から）
    for (x = moving_holes) translate([x, 0, 0]) {
      translate([0, 0, z_tb - 1]) cylinder(d = hole_d(moving_m), h = z_top - z_tb + 2);
      translate([0, 0, z_acr - cb_k(moving_m)]) cylinder(d = cb_d(moving_m), h = cb_k(moving_m) + acr_t + 1);
    }
    // 水切り溝（下面、壁の外側の位置）
    rotate_extrude($fn = fn_l)
      translate([Rb + eave / 2 - 0.5, z_tb - 1]) square([1.0, 1.8]);
  }
}

// ================================================================
// 寸法合わせの試し刷り
// ================================================================
ft_t = 1.2;    // 板の厚さ
module fit_test() {
  bw = lc_w + 2 * reg_clear;          // ロードセル受けの内幅
  bl = lc_l + 2 * fit;                // 内側の長さ
  rail = 1.6;
  rh = 2.0;
  ow = bw + 2 * rail;
  ol = bl + 2 * rail;
  gy = -4;                            // 下段の部品の上端
  // 下段の配置（X 方向に並べる）
  xw = xiao_w + 2 * fit + 3.2;
  hw = hx_l + 2 * (fit + hx_extra) + 3.2;
  lw = led_hold_w;
  gap = (ol - xw - hw - lw) / 2;
  x_xiao = -ol / 2 + xw / 2;
  x_hx = x_xiao + xw / 2 + gap + hw / 2;
  x_led = x_hx + hw / 2 + gap + lw / 2;
  xiao_depth = xiao_l + fit + 1.6 + wall_t;
  hx_depth = hx_pocket_w + 3.2;
  depth = max(xiao_depth, hx_depth, 14);
  difference() {
    union() {
      // 板
      translate([-ol / 2, gy - depth, 0]) cube([ol, depth - gy + ow, ft_t]);
      // ロードセル受け（両端の穴位置・全長・幅）
      translate([0, ow / 2, 0]) difference() {
        translate([-ol / 2, -ow / 2, 0]) cube([ol, ow, ft_t + rh]);
        translate([-bl / 2, -bw / 2, ft_t]) cube([bl, bw, rh + 1]);
      }
      // XIAO: USB 側の壁（切り欠き付き）とガイド
      translate([x_xiao, 0, 0]) {
        yf = gy - depth + wall_t + fit;   // USB 側の基板端（-Y 向き）
        mirror([0, 1, 0]) translate([0, -yf, 0]) xiao_cradle(ft_t, 0);
        difference() {
          translate([-xw / 2, gy - depth, 0]) cube([xw, wall_t, ft_t + xiao_usb_zc + usb_cut_h / 2 + 2]);
          translate([-usb_cut_w / 2, gy - depth - 1, ft_t + xiao_usb_zc - usb_cut_h / 2]) cube([usb_cut_w, wall_t + 2, usb_cut_h]);
        }
      }
      // HX711 ガイド
      translate([x_hx, gy - depth + hx_depth / 2, 0]) hx_cradle(ft_t);
      // LED 受け（棚と縁の部分だけ）
      translate([x_led, gy - depth + 7, 0]) rotate([0, 0, 90]) led_holder(12, ft_t, ft_t + led_ledge + 2);
    }
    // ロードセルのネジ穴
    translate([0, ow / 2, 0]) {
      for (x = fixed_holes) translate([x, 0, -1]) cylinder(d = hole_d(fixed_m), h = ft_t + 2);
      for (x = moving_holes) translate([x, 0, -1]) cylinder(d = hole_d(moving_m), h = ft_t + 2);
      // 刻印: 固定端 F / 可動端 M とネジ径
      translate([lc_x0 + (lc_hole_a + lc_hole_b) / 2, 0, ft_t - 0.4])
        linear_extrude(1) text(str("F", fixed_m), size = 4, halign = "center", valign = "center");
      translate([lc_x1 - (lc_hole_a + lc_hole_b) / 2, 0, ft_t - 0.4])
        linear_extrude(1) text(str("M", moving_m), size = 4, halign = "center", valign = "center");
    }
  }
}

// ================================================================
// 部品のダミー（組立図・断面図・干渉確認用）
// ================================================================
c_base = [0.85, 0.85, 0.82];
c_top = [0.95, 0.55, 0.2];
c_acr = [0.6, 0.85, 1.0, 0.35];

module lc_dummy_fixed() {   // 固定端ブロック（端から lc_block まで）
  difference() {
    translate([lc_x0, -lc_w / 2, z_lc]) cube([lc_block, lc_w, lc_h]);
    for (x = fixed_holes) translate([x, 0, z_lc - 1]) cylinder(d = fixed_m, h = lc_h + 2);
  }
}
module lc_dummy_moving() {  // ひずみ部と可動端
  difference() {
    translate([lc_x0 + lc_block, -lc_w / 2, z_lc]) cube([lc_l - lc_block, lc_w, lc_h]);
    for (x = moving_holes) translate([x, 0, z_lc - 1]) cylinder(d = moving_m, h = lc_h + 2);
    // ひずみ部の穴（見た目）
    for (x = [-5, 5]) translate([x, lc_w / 2 + 1, z_lc + lc_h / 2]) rotate([90, 0, 0]) cylinder(d = 7, h = lc_w + 2);
    translate([-5, -lc_w / 2 - 1, z_lc + lc_h / 2 - 1]) cube([10, lc_w + 2, 2]);
  }
}
module lc_cable() {
  translate([lc_x0 + lc_cable_x, lc_cable_side * lc_w / 2, z_lc + lc_h / 2])
    rotate([lc_cable_side * -90, 0, 0]) cylinder(d = 3, h = 6);
}

module screw(m, l) {   // 頭の座面が z=0、軸が +z
  translate([0, 0, -head_k(m)]) cylinder(d = head_d(m), h = head_k(m));
  cylinder(d = m, h = l);
}
module fixed_screws() {
  for (x = fixed_holes) translate([x, 0, cb_k(fixed_m)]) screw(fixed_m, fixed_len);
}
module moving_screws() {
  for (x = moving_holes) translate([x, 0, z_acr - cb_k(moving_m)]) mirror([0, 0, 1]) screw(moving_m, moving_len);
}

module led_pcbs() {
  for (s = [-1, 1]) translate([-led_l / 2, s * led_y - led_w / 2, z_sb]) cube([led_l, led_w, led_pcb_t]);
}
module led_chips() {
  for (s = [-1, 1], i = [0 : 7])
    translate([-led_l / 2 + led_l / 16 + i * led_l / 8 - 2.5, s * led_y - 2.5, z_sb + led_pcb_t]) cube([5, 5, led_t - led_pcb_t]);
}

xiao_pcb_top = floor_t + xiao_usb_zc - 1.6;
module xiao_headers() {
  for (s = [-1, 1])
    translate([xiao_x + s * (xiao_w / 2 - 1.4) - 1.27, xiao_yf - xiao_l + 1.6, floor_t]) cube([2.54, xiao_l - 3.2, xiao_pcb_top - 1 - floor_t]);
}
module xiao_pcb() {
  translate([xiao_x - xiao_w / 2, xiao_yf - xiao_l, xiao_pcb_top - 1]) cube([xiao_w, xiao_l, 1]);
}
module xiao_parts() {   // USB-C 口と上面の部品
  translate([xiao_x - 4.5, xiao_yf - 7.35 + xiao_usb_out, xiao_pcb_top]) cube([9, 7.35, 3.2]);
  translate([xiao_x - 5, xiao_yf - xiao_l + 3, xiao_pcb_top]) cube([10, 9, floor_t + xiao_h - xiao_pcb_top]);
}
module xiao_dummy() { xiao_headers(); xiao_pcb(); xiao_parts(); }
module usb_shell() {
  translate([xiao_x - 4.1, xiao_yf + xiao_usb_out - 6.5, floor_t + xiao_usb_zc - 1.25]) cube([8.2, 6.5, 2.5]);
}
module usb_plug() {     // プラグの樹脂部分
  translate([xiao_x - usb_plug_w / 2, xiao_yf + xiao_usb_out, floor_t + xiao_usb_zc - usb_plug_h / 2]) cube([usb_plug_w, 22, usb_plug_h]);
}
module hx_pcb() {
  translate([hx_x - hx_l / 2, hx_y - hx_w / 2, floor_t]) cube([hx_l, hx_w, 1.6]);
}
module hx_parts() {
  translate([hx_x - 3, hx_y - 2, floor_t + 1.6]) cube([6, 5, hx_h - 1.6]);
  translate([hx_x - hx_l / 2 + 1, hx_y + hx_w / 2 - 3, floor_t + 1.6]) cube([hx_l - 2, 2.5, hx_h - 1.6]);
}
module hx_dummy() { hx_pcb(); hx_parts(); }
module acrylic() {
  translate([0, 0, z_acr]) cylinder(d = acr_d, h = acr_t, $fn = fn_l);
}

// 断面図: 手前側を取り除く
module halfspace() {
  big = 400;
  d = section_depth > 0 ? section_depth : big;
  if (section_plane == "yz") translate([section_pos, -big / 2, -big / 2]) cube([d, big, big]);
  else translate([-big / 2, section_pos, -big / 2]) cube([big, d, big]);
}
module cutc() {
  if (part == "section") intersection() { children(); halfspace(); }
  else children();
}
// 色を付けて形状を確定させてから表示する（プレビューでの欠けや切断面のちらつきを防ぐ）
module cp(c) { color(c) render() cutc() children(); }

module assembly() {
  c_screw = [0.4, 0.4, 0.45];
  c_black = [0.12, 0.12, 0.12];
  c_metal = [0.62, 0.62, 0.65];
  cp(c_base) base();
  translate([0, 0, explode]) {
    cp(c_top) top_frame();
    cp(c_screw) moving_screws();
    translate([0, 0, explode * 0.6]) cp(c_acr) acrylic();
  }
  cp([0.75, 0.77, 0.8]) { lc_dummy_fixed(); lc_dummy_moving(); }
  cp([0.97, 0.97, 0.97]) translate([-7, -lc_w / 2 - 0.3, z_lc + 2]) cube([14, lc_w + 0.6, lc_h - 4]);
  cp(c_black) lc_cable();
  cp(c_screw) fixed_screws();
  cp([0.1, 0.45, 0.2]) led_pcbs();
  cp([1, 1, 0.92]) led_chips();
  cp(c_black) xiao_headers();
  cp([0.1, 0.2, 0.55]) xiao_pcb();
  cp(c_metal) { xiao_parts(); usb_shell(); }
  cp([0.25, 0.25, 0.28]) usb_plug();
  cp([0.2, 0.5, 0.25]) hx_pcb();
  cp(c_black) hx_parts();
}

// ================================================================
if (part == "base") color(c_base) render() base();
else if (part == "top") color(c_top) render() translate([0, 0, -z_tb]) top_frame();
else if (part == "fit_test") color(c_base) render() fit_test();
else if (part == "assembly" || part == "section") assembly();
