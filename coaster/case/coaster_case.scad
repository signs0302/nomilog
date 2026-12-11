// のみログ 光るコースター ケース（OpenSCAD 2021.01）
//
// 部品
//   base     : 底ケース。ロードセルの固定端を台座に下からネジ 2 本で留める。LED スティック・XIAO・HX711 を載せる。
//              XIAO は部品面を下に裏返して爪で押さえ、床の穴から BOOT ボタンを押せる。HX711 は床から浮いた台に載る。
//              床には水抜き穴がある。
//   top      : 上フレーム。ロードセルの可動端だけに上からネジ 2 本で留まる。平らな上面に同じ直径のアクリル円板を
//              全面に貼ってフタにする（上面に継ぎ目なし）。外周のスカートが底ケースの壁の外側にかぶさるが、触れない。
//   fit_test : 寸法合わせの試し刷り。
//   assembly / section : 部品のダミーを入れた組立図と断面図。
//
// 座標: 底ケースの中心が原点、底面が z=0。X がロードセルの長手方向で、固定端が -X 側、可動端が +X 側。
//       XIAO は +Y 側、HX711 は -Y 側。
//       STL は刷る向きで出る。base は底面が z=0。top は裏返しで、アクリルを貼る面が z=0（スカートが上に伸びる）。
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
ring_t = 2.5;       // 上フレームのリング（アクリルの下の輪）の厚さ
skirt_t = 2.0;      // スカートの肉厚（1.6 以上）
skirt_clear = 1.5;  // スカートの内面と底ケースの外壁の半径方向のすき間
skirt_overlap = 5;  // スカートが底ケースの壁の外側にかぶさる高さ（壁上端からスカート下端まで）
skirt_usb_clear = 1.0; // ストッパーまで沈めたときのスカート下端と USB 切り欠き上辺（とプラグ上面）のすき間
gap_light = 2.0;    // 底ケースの壁上端とリング下面のすき間（光はここからスカートの内側を通って下へ漏れる）
stop_gap = 1.0;     // 過荷重ストッパーのすき間（上フレーム・ビーム可動端がこれだけ下がると当たる）
clr_move = 2.0;     // 上フレームの梁と LED 台の水平すき間
fit = 0.3;          // 基板ポケット・LED 受けの片側余裕
elec_lift = 2.0;    // HX711 の台の高さ（基板を床から浮かせる量。XIAO は xiao_lift）
drain_d = 3.0;      // 床の水抜き穴の直径
drain_edge = 1.0;   // 水抜き穴の縁と壁の内面の距離
drain_angles = [0, 60, 120, 180, 240, 300];  // 水抜き穴の向き（+X から反時計回りの角度）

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
layer_h = 0.2;      // 座ぐりの天井をブリッジで刷るための段の厚さ（積層ピッチに合わせる）

/* [上板 アクリル] */
acr_t = 3;          // 厚さ。直径は上フレームの外径と同じ（導出値 acr_d）
open_d = 84;        // 上フレームの開口の直径（アクリルの下で光が抜ける範囲）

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

/* [XIAO ESP32-C3]（ピンヘッダなし。部品面を下に裏返して載せ、配線は上を向いた面からはんだ付けする） */
xiao_l = 21;        // 基板の長さ（USB の向き）
xiao_w = 17.8;      // 基板の幅
xiao_pcb_t = 1.2;   // 基板の厚さ
xiao_usb_h = 3.3;   // USB-C 口の外殻の高さ（部品面から外殻の外面まで）。口の中心はこの半分
xiao_usb_w = 9.0;   // USB-C 口の外殻の幅
xiao_usb_l = 7.35;  // USB-C 口の外殻の長さ
xiao_usb_out = 1.5; // USB-C 口が基板の端から出ている量
xiao_part_h = 2.5;  // USB-C 口以外の部品面の部品の高さ（アンテナのプラグを挿した U.FL 込み）
xiao_btn_e = 1.52;  // BOOT ボタンの中心から、USB と反対側の基板の端まで
xiao_btn_c = 4.45;  // BOOT ボタンの中心から基板の中心線まで（部品面を見て USB を上にすると左下）
xiao_btn_h = 1.5;   // ボタンの高さ（組立図のダミー用）
xiao_lift = 2.5;    // USB-C 口の外殻の下の台の高さ（床からのすき間）
xiao_claw = 0.5;    // 押さえの爪が基板の上面の縁に掛かる量
boot_hole_d = 4.0;  // 床の BOOT 穴の直径
boot_hole_off = 0.5;// BOOT 穴の中心をボタンの中心から USB 側へずらす量（奥の爪の根元を避ける）
xiao_x = 0;         // XIAO の中心の X 位置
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
hx_guide_h = 3;     // HX711 ガイドの高さ（台の上面から）

/* [Hidden] */
eps = 0.01;
$fn = 48;
fn_l = 180;

// ---------------- 導出値 ----------------
Rb = base_d / 2;                    // 底ケース外半径
Ri = Rb - wall_t;                   // 底ケース内半径
Rs = Rb + skirt_clear;              // スカート内半径
Rt = Rs + skirt_t;                  // 上フレーム外半径
acr_d = 2 * Rt;                     // アクリル円板の直径（上フレームの外径と同じ）
r_open = open_d / 2;                // 上フレーム開口の半径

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

// 高さ。アクリル下面（= 上フレーム上面）は、梁の厚さと、スカートが沈んでも USB に掛からない高さの大きい方で決まる
z_elec = floor_t + elec_lift;       // HX711 の台の上面
z_xr = floor_t + xiao_lift;         // XIAO の USB-C 口の外殻の下面（台の上面）
z_xb = z_xr + xiao_usb_h;           // XIAO 基板の部品面（下を向いた面）
z_xt = z_xb + xiao_pcb_t;           // XIAO 基板の上面（配線をはんだ付けする面）
z_usb = z_xr + xiao_usb_h / 2;      // USB-C 口の中心
z_usb_top = z_usb + usb_cut_h / 2;  // USB 切り欠きの上辺
z_plug_top = z_usb + usb_plug_h / 2;// 挿したプラグの上面
z_lc = floor_t + ped_h;             // ビーム下面
z_lct = z_lc + lc_h;                // ビーム上面（上フレームの取付面）
st_t = max(st_t_min, cb_k(moving_m) + under_head);
z_skb_min = max(z_usb_top, z_plug_top) + skirt_usb_clear + stop_gap;     // スカート下端の下限
z_acr = max(z_lct + st_t, z_skb_min + skirt_overlap + gap_light + ring_t);  // アクリル下面 = 上フレーム上面
z_top = z_acr + acr_t;              // 全体の上面（アクリル上面）
z_rb = z_acr - ring_t;              // リング下面
z_wall = z_rb - gap_light;          // 底ケース壁の上端
z_skb = z_wall - skirt_overlap;     // スカート下端
z_tb = z_lct - reg_depth;           // 上フレーム梁の下面
z_stop = z_rb - stop_gap;           // リング下ストッパーの上端
z_led_top = z_acr - led_gap;        // LED 上面
z_sb = z_led_top - led_t;           // スティック下面

strip_w = lc_w + 2 * (chan_clear + strip_leg);                         // 上フレーム梁の幅
led_y = strip_w / 2 + clr_move + led_hold_wall + fit + led_w / 2;      // スティック中心の Y
led_hold_w = led_w + 2 * fit + 2 * led_hold_wall;

xiao_yf = sqrt(Ri * Ri - pow(xiao_w / 2, 2)) - fit;   // XIAO 基板の USB 側の端の Y
xiao_yb = xiao_yf - xiao_l;                           // XIAO 基板の奥（USB と反対側）の端の Y
// XIAO の受け（基板の中心線からの X、奥の端からの Y）。部品の無い所だけに触れる
xc_claw = [3.0, 5.4];               // 奥の爪（BOOT・RESET ボタンの上で基板の奥の縁を押さえる）
xc_stop_x0 = 6.0;                   // 奥のストッパー（基板の奥の端を受ける）の内端
xc_post_x0 = 6.6;                   // 奥の角の受けの内端（ボタンより外、角のピンより奥）
xc_post_y = [0.6, 1.9];             // 奥の角の受けの範囲（奥の端から）
xc_lip = [usb_cut_w / 2 + 0.2, 7.9];// USB 側の押さえ（壁から張り出す）の範囲
// 裏返しなので、部品面から見て左にある BOOT は +X 側に来る
boot_x = xiao_x + xiao_btn_c;
boot_y = xiao_yb + xiao_btn_e;
boot_hole_y = boot_y + boot_hole_off;
hx_pocket_w = hx_w + 2 * (fit + hx_extra);
hx_y = -(led_y + led_hold_w / 2 + 1.5 + 1.6 + hx_pocket_w / 2);

stop_angles = [45, 135, 225, 315];
stop_w = 8;         // リング下ストッパーの幅（円周方向）
stop_depth = 4;     // リング下ストッパーの奥行き（壁から内側へ）
beam_stop_x = lc_x1 - (lc_hole_a + lc_hole_b) / 2;  // ビーム可動端下ストッパーの位置（2 穴の間）
r_strip = Ri - stop_depth;          // 上フレーム梁の端の半径

guide_t = 1.6;      // XIAO・HX711 ガイドの壁厚
ped_w = lc_w + 4;   // 固定端の台座の幅
ped_x1 = max(lc_x0 + lc_block, fixed_holes[1] + cb_d(fixed_m) / 2 + 1.2);  // 台座の +X 端

// 床の上の部品の外形 [x0, y0, x1, y1]（水抜き穴を避ける範囲）
led_fx = max(led_l, led_hold_l) / 2;
floor_parts = [
  [lc_x0 - 1, -ped_w / 2, ped_x1, ped_w / 2],                                      // 台座
  [lc_x0, -lc_w / 2, lc_x1, lc_w / 2],                                              // ロードセル
  [beam_stop_x - 3, -4, beam_stop_x + 3, 4],                                        // ビーム下ストッパー
  for (s = [-1, 1]) [-led_fx, s * led_y - led_hold_w / 2, led_fx, s * led_y + led_hold_w / 2],  // LED 台とスティック
  [xiao_x - xiao_w / 2 - fit - guide_t, xiao_yb - guide_t - 0.1, xiao_x + xiao_w / 2 + fit + guide_t, Rb],  // XIAO の受け
  [hx_x - hx_l / 2 - fit - hx_extra - guide_t, hx_y - hx_pocket_w / 2 - guide_t,
   hx_x + hx_l / 2 + fit + hx_extra + guide_t, hx_y + hx_pocket_w / 2 + guide_t]    // HX711 の台
];
drain_r = Ri - drain_edge - drain_d / 2;   // 水抜き穴の中心の半径
drain_pts = [for (a = drain_angles) [drain_r * cos(a), drain_r * sin(a)]];
function rect_dist(p, r) =
  let (dx = max(r[0] - p[0], 0, p[0] - r[2]), dy = max(r[1] - p[1], 0, p[1] - r[3])) sqrt(dx * dx + dy * dy);
function rot2(p, a) = [p[0] * cos(a) + p[1] * sin(a), -p[0] * sin(a) + p[1] * cos(a)];   // -a 回す
drain_gap = min(concat(
  [for (p = drain_pts, r = floor_parts) rect_dist(p, r)],
  [for (p = drain_pts, a = stop_angles) rect_dist(rot2(p, a), [Ri - stop_depth, -stop_w / 2, Rb, stop_w / 2])]
)) - drain_d / 2;                          // 水抜き穴の縁から一番近い部品までの距離

led_r = sqrt(pow(led_l / 2, 2) + pow(led_y + led_w / 2, 2));   // スティックの角の半径

// ネジ長さ（なべ小ねじ・ボタンボルトなど頭の下からの長さ）
std_len = [6, 8, 10, 12, 14, 15, 16, 18, 20, 25];
// 使える範囲: ねじ込み 1.5d 以上、先端がビームの反対面から出ない。おすすめ: その範囲でねじ込み 1.8d 以上の最短
function pick_len(lmin, lmax) =
  let (c = [for (l = std_len) if (l >= lmin && l <= lmax) l]) len(c) > 0 ? c[0] : -1;
fixed_grip = z_lc - cb_k(fixed_m);              // 頭の下からビーム下面まで
fixed_lmin = fixed_grip + 1.5 * fixed_m;
fixed_lmax = fixed_grip + lc_h - 1;             // 先端がビーム上面から 1mm 以上沈む
moving_grip = z_acr - z_lct - cb_k(moving_m);   // 頭の下からビーム上面まで
moving_lmin = moving_grip + 1.5 * moving_m;
moving_lmax = moving_grip + lc_h - 0.5;
fixed_len = pick_len(fixed_grip + 1.8 * fixed_m, fixed_lmax);
moving_len = pick_len(moving_grip + 1.8 * moving_m, moving_lmax);

// ---------------- 検査 ----------------
assert(fixed_m == 4 || fixed_m == 5, "fixed_m は 4 か 5");
assert(moving_m == 4 || moving_m == 5, "moving_m は 4 か 5");
assert(z_lc - cb_k(fixed_m) >= 2.0, "底面の座ぐりの上に残る厚さが 2mm 未満。ped_h か floor_t を増やす");
assert(gap_light > stop_gap, "gap_light は stop_gap より大きくする（壁上端より先にストッパーが当たるように）");
assert(z_sb > z_xt + 3, "LED スティックが XIAO に近すぎる（上面の配線の場所が無い）");
assert(lc_x1 + 1 < Ri, "ロードセルが底ケースに収まらない");
assert(fixed_len > 0 && moving_len > 0, "規格長さのネジが選べない");
// スカート
assert(skirt_t >= 1.6, "スカートの肉厚は 1.6mm 以上にする");
assert(skirt_clear >= 1.0, "スカートと底ケースの外壁のすき間が 1mm 未満");
assert(skirt_overlap > 0, "スカートが底ケースの壁にかぶらない");
assert(z_skb - stop_gap >= z_usb_top + skirt_usb_clear - eps, "沈めたときスカートが USB 切り欠きに掛かる");
assert(z_skb - stop_gap >= z_plug_top + skirt_usb_clear - eps, "沈めたときスカートが USB プラグに掛かる");
assert(z_skb - stop_gap >= 1, "沈めたときスカートが机に近すぎる");
assert(z_usb_top + 1 <= z_wall, "USB 切り欠きが壁の上端に近すぎる");
assert(z_usb - usb_cut_h / 2 >= floor_t + 0.3, "USB 切り欠きの下辺が床に掛かる。xiao_lift を増やす");
// XIAO（裏返し）と BOOT 穴
assert(xiao_usb_h - xiao_part_h >= 0.5, "USB-C 口の台より下に部品が出る");
assert(boot_hole_d / 2 - boot_hole_off >= 1.0, "BOOT 穴がボタンの中心から外れすぎる（1mm 以上の余裕を残す）");
assert(xiao_btn_e + boot_hole_off - boot_hole_d / 2 >= -0.1, "BOOT 穴が奥の爪の根元に掛かる");
assert(xc_post_x0 >= xiao_btn_c + boot_hole_d / 2 + 0.1, "BOOT 穴が奥の角の受けに掛かる");
assert(xc_post_x0 >= xiao_btn_c + 1.5 + 0.3, "奥の角の受けがボタンに掛かる");
assert(xc_claw[1] + 0.6 <= xc_stop_x0, "奥の爪とストッパーの間のすき間が無い");
assert(xc_lip[0] > usb_cut_w / 2 && xc_lip[1] < xiao_w / 2 - 0.5, "USB 側の押さえが USB 切り欠きか基板の角に掛かる");
assert(xiao_yb - guide_t - 0.1 - 1.0 > led_y + led_hold_w / 2, "XIAO の受けが LED 台に近すぎる（奥の爪が逃げられない）");
// 上フレームのリングと梁
assert(ring_t >= 2, "リングが薄すぎる（2mm 以上）");
assert(r_open + 1 <= Ri - stop_depth, "開口が大きすぎてリングがストッパーに載らない");
assert(r_open >= led_r + 1, "開口が LED スティックを覆いきれない");
assert(r_strip >= r_open + 2, "梁がリングにつながらない");
assert(r_strip + clr_move <= Ri, "梁の端が底ケースの壁に近すぎる");
// 床
assert(drain_r + drain_d / 2 <= Ri - 0.5, "水抜き穴が床からはみ出す");
assert(drain_gap >= 1.0, "水抜き穴が台座・基板・LED 台・ストッパーの真下に掛かる");

echo(str("全体 外径 ", 2 * Rt, " mm / 高さ ", z_top, " mm（底面からアクリル上面まで）"));
echo(str("アクリル円板 φ", acr_d, " × ", acr_t, " mm（上フレームの上面に全面で貼る）"));
echo(str("底ケース 外径 ", base_d, " 壁の高さ ", z_wall, " ストッパー上端 ", z_stop,
         " / 上フレーム 外径 ", 2 * Rt, " 厚さ ", z_acr - min(z_tb, z_skb), "（リング ", ring_t, "）"));
echo(str("スカート 下端 z=", z_skb, " 長さ（上面から） ", z_acr - z_skb, " 壁へのかぶり ", skirt_overlap,
         " 半径すき間 ", skirt_clear, " 肉厚 ", skirt_t));
echo(str("ストッパーまで沈めたとき: スカート下端と USB 切り欠き上辺 ", z_skb - stop_gap - z_usb_top,
         " プラグ上面 ", z_skb - stop_gap - z_plug_top, " 机 ", z_skb - stop_gap,
         " / リング下面と壁上端 ", gap_light - stop_gap));
echo(str("固定端 M", fixed_m, " ネジ長 ", fixed_len, " mm（範囲 ", fixed_lmin, "〜", fixed_lmax, "）"));
echo(str("可動端 M", moving_m, " ネジ長 ", moving_len, " mm（範囲 ", moving_lmin, "〜", moving_lmax, "）"));
echo(str("XIAO（裏返し）: USB 外殻の下面 ", z_xr, " 部品面 ", z_xb, " 上面 ", z_xt, " USB 中心 ", z_usb,
         " / BOOT ボタン x=", boot_x, " y=", boot_y, "（穴 φ", boot_hole_d, " 中心 y=", boot_hole_y, "）"));
echo(str("z: HX711 の台の上面 ", z_elec, " USB 中心 ", z_usb, " ビーム下面 ", z_lc, " ビーム上面 ", z_lct, " 梁の下面 ", z_tb,
         " 壁上端 ", z_wall, " リング下面 ", z_rb, " LED 下面 ", z_sb, " LED 上面 ", z_led_top, " アクリル下面 ", z_acr));
echo(str("スティック中心 y=±", led_y, " / 梁の幅 ", strip_w, " / XIAO 端 y=", xiao_yf, " / HX711 中心 y=", hx_y));
echo(str("水抜き穴 φ", drain_d, " × ", len(drain_angles), " 中心の半径 ", drain_r, " 部品までの最小距離 ", drain_gap));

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
          translate([xiao_x, 0, 0]) xiao_cradle(floor_t, xiao_yf, 4);
          translate([hx_x, hx_y, 0]) hx_cradle(z_elec);
        }
      }
    }
    for (x = fixed_holes) translate([x, 0, 0]) screw_cut_from_bottom(fixed_m, z_lc);
    usb_cut();
    drain_holes();
    translate([xiao_x, 0, 0]) boot_cut(floor_t, xiao_yf);
  }
}

// 固定端の台座。取付面は端から lc_block まで。座ぐりを収めるために先へ伸ばした部分は 1mm 下げる
module pedestal() {
  x_contact = lc_x0 + lc_block;
  translate([lc_x0 - 1, -ped_w / 2, 0]) cube([x_contact - lc_x0 + 1, ped_w, z_lc]);
  if (ped_x1 > x_contact)
    translate([x_contact - eps, -ped_w / 2, 0]) cube([ped_x1 - x_contact + eps, ped_w, z_lc - 1]);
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

// XIAO の受け。XIAO は部品面を下に裏返し、USB を +Y に向ける。X は基板の中心線から。
// z0 は床（または試し刷りの板）の上面、yf は基板の USB 側の端、reach は USB 側の押さえを壁へつなげる長さ。
//   USB-C 口の外殻の下の台  : 基板の USB 側を支える
//   奥の角の受け             : 部品とピンの無い奥の 2 隅の下面を支える
//   横のガイド・奥のストッパー: 横と奥の位置を決め、USB を差す力を受ける（基板の上面より 0.3mm 低い）
//   USB 側の押さえ（2 か所） : 壁から張り出し、下面の 45° で基板の USB 側の上の角を押さえる
//   奥の爪（2 か所）         : たわむ爪で、BOOT・RESET の上で基板の奥の上の角を押さえる
// 爪と押さえの下面は 45° なのでサポートなしで刷れる。基板の上面の配線（ピンの穴）には触れない。
module xiao_cradle(z0, yf, reach) {
  t = guide_t;
  ix = xiao_w / 2 + fit;              // ガイドの内面
  yb = yf - xiao_l;                   // 基板の奥の端
  zr = z0 + xiao_lift;                // USB-C 口の外殻の下面
  zb = zr + xiao_usb_h;               // 基板の部品面
  zt = zb + xiao_pcb_t;               // 基板の上面
  hg = zt - 0.3;                      // ガイドとストッパーの上端
  yh = yb - 0.2;                      // 奥の爪の内面
  c = xiao_claw;
  for (m = [0, 1]) mirror([m, 0, 0]) {
    // 横のガイド（中ほどは配線口）
    difference() {
      translate([ix, yb - 0.1 - (t - 0.1), 0]) cube([t, yf + reach - (yb - t), hg]);
      translate([ix - 1, yb + 4, z0]) cube([t + 2, xiao_l - 8, hg]);
    }
    // 奥のストッパー
    translate([xc_stop_x0, yb - 0.1 - (t - 0.1), 0]) cube([ix - xc_stop_x0 + eps, t - 0.1, hg]);
    // 奥の角の受け
    translate([xc_post_x0, yb + xc_post_y[0], 0]) cube([ix - xc_post_x0 + eps, xc_post_y[1] - xc_post_y[0], zb]);
    // 奥の爪（-Y へたわむ片持ちの板）
    translate([xc_claw[0], 0, 0]) rotate([90, 0, 90]) linear_extrude(xc_claw[1] - xc_claw[0]) polygon([
      [yh - 1.2, 0], [yh, 0], [yh, zt - 0.2], [yb + c, zt + c], [yb + c, zt + c + 0.3],
      [yh, zt + c + 0.3 + (yb + c - yh)], [yh - 1.2, zt + c + 0.3 + (yb + c - yh)]]);
    // USB 側の押さえ
    translate([xc_lip[0], 0, 0]) rotate([90, 0, 90]) linear_extrude(xc_lip[1] - xc_lip[0]) polygon([
      [yf - c, zt + c], [yf + reach, zt - reach], [yf + reach, zt + c + 0.9], [yf - c, zt + c + 0.9]]);
  }
  // USB-C 口の外殻の下の台
  translate([-(xiao_usb_w / 2 - 0.5), yf + xiao_usb_out - xiao_usb_l + 0.3, 0])
    cube([xiao_usb_w - 1, xiao_usb_l - xiao_usb_out - 0.5, zr]);
}

// 床の BOOT 穴と、床の裏の「B」の刻印（下から見て読める向き）。th は床（板）の厚さ、yf は基板の USB 側の端
module boot_cut(th, yf) {
  hx = xiao_btn_c;
  hy = yf - xiao_l + xiao_btn_e + boot_hole_off;
  translate([hx, hy, -1]) cylinder(d = boot_hole_d, h = th + 2);
  translate([hx - boot_hole_d / 2 - 3.0, hy, -1]) mirror([1, 0, 0])
    linear_extrude(1 + 0.6) text("B", size = 5, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
}

// HX711 のガイド。z0 は基板を置く面の高さで、その下は台として埋まる。四隅の L 字で位置を決め、四辺の中央は配線口
module hx_cradle(z0) {
  t = guide_t;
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

// 座ぐり付きのネジ穴（座ぐりの口が z=0、穴が +z へ）。座ぐりの天井は 2 段のブリッジで刷れる形にする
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
  translate([xiao_x - usb_cut_w / 2, xiao_yf + 0.2, z_usb - usb_cut_h / 2])
    cube([usb_cut_w, Rb + 1 - xiao_yf, usb_cut_h]);
}

// 床の水抜き穴
module drain_holes() {
  for (p = drain_pts) translate([p[0], p[1], -1]) cylinder(d = drain_d, h = floor_t + 2);
}

// ================================================================
// 上フレーム。上面（アクリルを貼る面）を z=0 として下向きに作り、組立では z_acr へ上げ、刷るときは裏返す
// ================================================================
module top_frame() { translate([0, 0, z_acr]) top_frame_local(); }

module top_frame_local() {
  h_ring = ring_t;                  // 上面からリング下面まで
  h_skirt = z_acr - z_skb;          // 上面からスカート下端まで
  h_strip = z_acr - z_tb;           // 上面から梁の下面まで
  h_chan = z_acr - (z_lct + spacer);// 上面から梁の溝の天井まで
  difference() {
    union() {
      // リングとスカート。上面は平らで、アクリルを全面に貼る
      rotate_extrude($fn = fn_l) polygon([
        [r_open, -h_ring], [Rs, -h_ring], [Rs, -h_skirt], [Rt, -h_skirt], [Rt, 0], [r_open, 0]]);
      // 梁（ビームの上を通り、両端でリングにつながる）
      intersection() {
        translate([-Rt, -strip_w / 2, -h_strip]) cube([2 * Rt, strip_w, h_strip]);
        translate([0, 0, -h_strip - 1]) cylinder(r = r_strip, h = h_strip + 2, $fn = fn_l);
      }
    }
    // 可動端以外: ビームの上と横にすき間を作る溝（spacer の段）
    translate([lc_x0 - chan_clear, -(lc_w / 2 + chan_clear), -h_strip - 1])
      cube([pad_x0 - (lc_x0 - chan_clear), lc_w + 2 * chan_clear, h_strip - h_chan + 1]);
    // 可動端: ビーム上端がはまる位置決め溝
    if (reg_depth > 0)
      translate([pad_x0 - eps, -(lc_w / 2 + reg_clear), -h_strip - 1])
        cube([lc_x1 + 1 - pad_x0 + eps, lc_w + 2 * reg_clear, reg_depth + 1]);
    // 可動端のネジ穴と座ぐり（上から。頭はアクリルの下に隠れる。裏返して刷るので座ぐりの天井はブリッジの段付き）
    for (x = moving_holes) translate([x, 0, 0]) mirror([0, 0, 1])
      screw_cut_from_bottom(moving_m, h_strip + 1);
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
  ft_xiao_y = gy - depth + wall_t + fit;          // XIAO 基板の USB 側の端（-Y 向き）
  ft_usb_z = ft_t + xiao_lift + xiao_usb_h / 2;   // USB-C 口の中心の高さ
  difference() {
    union() {
      // 板
      translate([-ol / 2, gy - depth, 0]) cube([ol, depth - gy + ow, ft_t]);
      // ロードセル受け（両端の穴位置・全長・幅）
      translate([0, ow / 2, 0]) difference() {
        translate([-ol / 2, -ow / 2, 0]) cube([ol, ow, ft_t + rh]);
        translate([-bl / 2, -bw / 2, ft_t]) cube([bl, bw, rh + 1]);
      }
      // XIAO（裏返し）: 本体と同じ受け・爪・押さえと、USB 切り欠き付きの壁。USB は -Y 向き（180° 回す。鏡像にはしない）
      translate([x_xiao, ft_xiao_y, 0]) rotate([0, 0, 180]) {
        xiao_cradle(ft_t, 0, fit + wall_t);
        difference() {
          translate([-xw / 2, fit, 0]) cube([xw, wall_t, ft_usb_z + usb_cut_h / 2 + 2]);
          translate([-usb_cut_w / 2, fit - 1, ft_usb_z - usb_cut_h / 2]) cube([usb_cut_w, wall_t + 2, usb_cut_h]);
        }
      }
      // HX711 ガイド
      translate([x_hx, gy - depth + hx_depth / 2, 0]) hx_cradle(ft_t);
      // LED 受け（棚と縁の部分だけ）
      translate([x_led, gy - depth + 7, 0]) rotate([0, 0, 90]) led_holder(12, ft_t, ft_t + led_ledge + 2);
    }
    // XIAO の BOOT 穴と「B」の刻印
    translate([x_xiao, ft_xiao_y, 0]) rotate([0, 0, 180]) boot_cut(ft_t, 0);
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

// XIAO は裏返し（部品面が下）。部品の位置は Seeed の KiCad データ（XIAO ESP32C3 v1.3）から
module xiao_pcb() {
  translate([xiao_x - xiao_w / 2, xiao_yb, z_xb]) cube([xiao_w, xiao_l, xiao_pcb_t]);
}
module xiao_parts() {   // USB-C 口の外殻
  translate([xiao_x - xiao_usb_w / 2, xiao_yf + xiao_usb_out - xiao_usb_l, z_xr]) cube([xiao_usb_w, xiao_usb_l, xiao_usb_h]);
}
module xiao_chips() {   // ESP32-C3、BOOT（+X）と RESET（-X）のボタン、アンテナのプラグを挿した U.FL
  translate([xiao_x - 2.39 - 2.5, xiao_yf - 11.16 - 2.5, z_xb - 0.9]) cube([5, 5, 0.9]);
  for (s = [1, -1]) translate([xiao_x + s * xiao_btn_c - 1.5, boot_y - 1.3, z_xb - xiao_btn_h]) cube([3.0, 2.6, xiao_btn_h]);
  translate([xiao_x, xiao_yb + 1.4, z_xb - xiao_part_h]) cylinder(d = 2.6, h = xiao_part_h);
}
module xiao_dummy() { xiao_pcb(); xiao_parts(); xiao_chips(); }
module usb_shell() {
  translate([xiao_x - 4.1, xiao_yf + xiao_usb_out - 6.5, z_usb - 1.25]) cube([8.2, 6.5, 2.5]);
}
module usb_plug() {     // プラグの樹脂部分
  translate([xiao_x - usb_plug_w / 2, xiao_yf + xiao_usb_out, z_usb - usb_plug_h / 2]) cube([usb_plug_w, 22, usb_plug_h]);
}
module hx_pcb() {
  translate([hx_x - hx_l / 2, hx_y - hx_w / 2, z_elec]) cube([hx_l, hx_w, 1.6]);
}
module hx_parts() {
  translate([hx_x - 3, hx_y - 2, z_elec + 1.6]) cube([6, 5, hx_h - 1.6]);
  translate([hx_x - hx_l / 2 + 1, hx_y + hx_w / 2 - 3, z_elec + 1.6]) cube([hx_l - 2, 2.5, hx_h - 1.6]);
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
  cp(c_black) xiao_chips();
  cp([0.1, 0.2, 0.55]) xiao_pcb();
  cp(c_metal) { xiao_parts(); usb_shell(); }
  cp([0.25, 0.25, 0.28]) usb_plug();
  cp([0.2, 0.5, 0.25]) hx_pcb();
  cp(c_black) hx_parts();
}

// ================================================================
if (part == "base") color(c_base) render() base();
else if (part == "top") color(c_top) render() rotate([180, 0, 0]) top_frame_local();
else if (part == "fit_test") color(c_base) render() fit_test();
else if (part == "assembly" || part == "section") assembly();
