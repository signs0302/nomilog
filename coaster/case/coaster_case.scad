// のみログ 光るコースター ケース（OpenSCAD 2021.01）
//
// 部品
//   base     : 底ケース。ロードセルの固定端を台座に下からネジ 2 本で留める。LED スティック・XIAO・HX711 を載せる。
//              XIAO は部品面を下に裏返して爪で押さえ、床の穴から BOOT ボタンを押せる。HX711 は部品面を上にして床から浮かせた受けに載り、
//              -X の短辺を動かない押さえの下に入れ、+X の短辺をたわむ爪で押さえる。
//              LED スティックは台の溝に載り、外側の長辺を動かない押さえの下に入れ、内側（ビームの側）の長辺をたわむ爪で押さえる。
//              両端は止めの橋で長さ方向に止まる。
//              床には水抜き穴と、バッテリー段を留める M3 ネジのボス（下穴付きの円柱）がある。
//              +X・+Y の隅に中継基板（ユニバーサル基板を切ったもの）の受けがある。基板の ±Y の 2 辺を溝に入れて -X へ滑らせ、
//              -X の端を止めに当て、+X の端を -Y の溝の下の橋の上の突起で止める。
//              床には線の束を押し込んで留める短い溝が、経路の曲がり角と動く部品の近くにある。水抜き穴の上を線が渡る所の両端の溝は、
//              溝の底を台で上げて線を床から浮かせる。ロードセルの可動端の外には、線が可動端の下へ入らないようにする低い仕切りがある。
//              +Y 側の LED 台の外面には XIAO のアンテナを貼る。
//   top      : 上フレーム。ロードセルの可動端だけに上からネジ 2 本で留まる。平らな上面に同じ直径のアクリル円板を
//              全面に貼ってフタにする（上面に継ぎ目なし）。外周のスカートが底ケースの壁の外側にかぶさるが、触れない。
//              梁の溝は、ロードセルの中央の接着剤の範囲だけ深く広くしてある。
//   fit_test : 寸法合わせの試し刷り。
//   battery_tray : バッテリー段。段の裏から M3 なべ小ねじ 3 本を通し、底ケースの床のボスにねじ込んで留める。
//              外周の位置決めリムで底ケースの下端を囲む。リムと底ケースの外壁にある一組の刻みで回りの位置を合わせる。
//              薄型モバイルバッテリーを +Y 側（XIAO の USB 側）から差し込む。
//              底ケースの床がバッテリー室の天井になる。
//              内蔵ケーブルは差し込み口から出て XIAO の USB-C に挿さる。
//              固定端の M5 ネジ 2 本の真下に頭が通る抜き差し穴があり、バッテリーを抜けば段を付けたまま下からネジを緩める・抜く・入れ直すことができる。
//   assembly / section : 部品のダミーを入れた組立図と断面図。
//
// 座標: 底ケースの中心が原点、底面が z=0。X がロードセルの長手方向で、固定端が -X 側、可動端が +X 側。
//       XIAO は +Y 側、HX711 は -Y 側。バッテリー段は z<0。
//       STL は刷る向きで出る。base は底面が z=0。top は裏返しで、アクリルを貼る面が z=0（スカートが上に伸びる）。
//       battery_tray は床を下に寝かせる（z=0 が床の下面）。
//
// 使い方: openscad -o stl/base_v9.stl -D 'part="base"' coaster_case.scad
//         数字を直すときは下のパラメータを書き換えるか、-D で上書きする。

/* [表示] */
part = "assembly";      // "base" | "top" | "fit_test" | "battery_tray" | "battery_tray_view" | "assembly" | "section"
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
elec_lift = 2.0;    // HX711 の基板の裏面を床の上面から離す量の下限（床を流れる水に触れない。実際の高さは hx_lift。XIAO は xiao_lift）
drain_d = 3.0;      // 床の水抜き穴の直径
drain_edge = 1.0;   // 水抜き穴の縁と壁の内面の距離
drain_angles = [-30, -15, 0, 150, 165, 180, 195, 210];  // 水抜き穴の向き（+X から反時計回りの角度）。バッテリー室と段の窓を避ける

/* [薄型モバイルバッテリー] */
// 実測値。位置は、ラベル面（裏面）を上にし、ケーブルが出る短辺を奥に置いて見たときのもの
battery_l = 93.02;          // 長さ
battery_w = 63.80;          // 幅
battery_t = 5.12;           // 厚さ
battery_corner_r = 2.5;     // 角の丸み
battery_notch_w = 10;       // 奥の右の角の、プラグ収納の切り欠きの幅（短辺に沿う）
battery_notch_d = 14;       // 同じ切り欠きの奥行き（長辺に沿う）
battery_cable_e = 15;       // 内蔵ケーブルが奥の短辺の端面から出る位置（左の長辺から）
battery_cable_reach = 48.2; // ケーブルを真っ直ぐ伸ばしたときの、短辺の端面からプラグの先端までの距離
battery_cable_d = 2.0;      // 内蔵ケーブルの太さ（組立図のダミー用）
battery_port_e = [2.5, 11.5]; // 左の長辺の側面の充電口（Type-C、入力と出力 2）の範囲（奥の角から。刷った段に入れた写真から読んだ値）
battery_button_e = [14, 19];  // 左の長辺の側面の電源ボタンの範囲（奥の角から。同じ写真から読んだ値）
battery_led_c = 5;          // 残量ランプ（ラベル面に 4 個）の列の中心の、切り欠きの左の縁からの距離
battery_led_e = [2, 13];     // 残量ランプの列の範囲（奥の短辺から）
// 内蔵ケーブルの L 字プラグ。差し込み部は本体の長い辺から、ケーブルと直角に出る
plug_body_l = 17;           // 本体のケーブル方向の長さ
plug_body_w = 10;           // 本体の差し込み方向の奥行き
plug_body_t = 5.12;         // 本体の厚さ
plug_tip_l = 8;             // 差し込み部の突き出し
plug_tip_c = 8.5;           // 本体のケーブル側の端から差し込み部の中心まで
plug_insert = 6.5;          // 差し込み部が XIAO の USB-C 口の外殻の端から入る深さ
cable_lead = 2.0;           // ケーブルがバッテリーの端面とプラグの本体から真っ直ぐ出る長さ（経路の計算用）
// 充電に使うケーブルのプラグ
charge_plug_w = 12;         // プラグの外形の幅
charge_plug_h = 7;          // プラグの外形の厚さ

/* [バッテリー段] */
battery_label_down = true;  // true: ラベル面を下にして入れる（残量ランプが段の床の窓から見える）
battery_angle = 90;         // ケーブルが出る短辺が向く方向（+X から反時計回り）。その短辺の側が差し込み口
battery_x = 0;              // バッテリー室の中心の X
battery_y = 1.0;            // バッテリー室の中心の Y
battery_xy_clear = 0.2;     // 長さ・幅方向の片側すき間
battery_z_clear = 2.0;      // 厚さ方向のすき間（バッテリーの上）。印刷の誤差があっても底ケースの床を押し上げない量
tray_floor_t = 1.6;         // バッテリーの下の床の厚さ
tray_wall_min = 1.6;        // 差し込み口と反対の角（バッテリーの止め）に残す壁の最小の厚さ
tray_rim_drop = 1.5;        // 上面の外周の下がり（スカートから落ちる水を外へ流す）
tray_foot_w = 2.5;          // 押し出し窓の床の開口の外側に残す接地の輪の幅
tray_end_window_w = 24;     // 差し込み口と反対の短辺の、押し出し窓の幅
tray_end_window_l = 25;     // 押し出し窓の床の開口を、室の奥の端からバッテリーの下へ伸ばす長さ（指の腹を裏面に当てて滑らせる）
tray_end_window_chamfer = 0.6; // 押し出し窓の床の開口の縁の、上下の 45° の面取り
tray_side_window_e = [-5, 38]; // 左の長辺の側面の窓の範囲（奥の角から。負の値は角より先）。充電口とボタンを含み、床ごと外周まで開く
tray_port_clear = 2.0;      // 充電プラグの外形から、側面の窓の両端と底ケースの逃げの端までに最低限とるすき間（assert で確かめる）
charge_relief_far = 17.5;   // 底ケースの裏の充電プラグの逃げの、奥の角から遠い側の端（奥の角から）。角の側は底ケースの外周まで開く
tray_led_window_w = 6;      // 残量ランプの窓の幅
tray_led_window_m = 1;      // 残量ランプの窓をランプの列より長くする量（両端それぞれ）
tray_latch_v = -6;          // 床の板ばねの中心の、バッテリーの幅の中心からの距離（ケーブルの出口の側が正）
tray_latch_w = 9;           // 板ばねの幅
tray_latch_flex = 25;       // 板ばねの根元から爪の垂直な止め面まで（たわむ長さ）。先は段の外周まで伸びる。PLA で割れない長さにする
tray_latch_h = 3.5;         // 板ばねの爪の高さ
tray_latch_slot = 1.0;      // 板ばねの両脇のすき間（外周まで開く）
tray_latch_gap = 0.1;       // 奥に当てたバッテリーの端面と、爪の垂直な止め面のすき間（差し込み方向のガタ。0〜0.1）
tray_latch_ramp = 4.5;        // 爪の差し込み側の斜面の長さ
tray_latch_top = 0.8;       // 爪の上面の長さ
tray_rib_h = 0.25;          // 長辺のつぶれリブが室へ出る量
tray_rib_l = 3.0;           // つぶれリブの差し込み方向の長さ
tray_rib_chamfer = 1.2;     // つぶれリブの差し込み口側の面取り長さ
tray_rib_top_clear = 0.4;   // つぶれリブの上端とバッテリー上面の距離
tray_drain_d = 4.0;         // 段の水抜き穴の直径（底ケースの穴より大きくし、合わせ目に水を溜めない）
lc_access_d = 10.5;         // 固定端のネジを段の裏から緩める・抜く・入れ直す抜き差し穴の直径（段を貫通）。ネジの頭が通る太さにする。0 で作らない
// 段と底ケースの位置決め（留めるのは下の [段を留めるネジ]）: 段の外周に、底ケースの下端を囲む位置決めリムを立てる。
tray_rim_clear = 0.3;       // リムの内面と底ケースの外壁の半径方向のすき間
tray_rim_t = 1.4;           // リムの厚さ（半径方向）
tray_rim_h = 4.5;           // リムの上端の高さ（底ケースの底面から）
tray_rim_lead = 0.5;        // リムの上端の内側の 45° の面取り（底ケースを入れる案内）
base_chamfer = 0.9;         // 底ケースの下端の外周の 45° の面取り（最初の層のはみ出しを逃がす）
// ネジ穴の回りの位置を目で合わせる刻み。押し出し窓の +X 側で、段のリムと底ケースの外壁に同じ向きで付ける
align_mark_angle = -70;     // 刻みの向き（+X から反時計回り）
align_mark_w = 1.5;         // 刻みの円周方向の幅
align_mark_d = 0.5;         // 外面からの深さ
align_mark_h = 2.0;         // 刻みの高さ（底ケース側の上端は深さと同じ 45° の斜面）
pla_strain_max = 0.015;     // たわむ部品の根元の表面ひずみの上限（PLA）

/* [段を留めるネジ] */
// 段の裏の座ぐりから M3 なべ小ねじを入れ、段の通し穴と底ケースの床を通して、床と一体のボスの下穴にねじ込む。
// 締めると段の上面が底ケースの底面に押し付けられ、ボスは床へ押し付けられる向きに力を受ける（積層をはがす向きではない）
tray_screw_pts = [[40.5, -13.5], [-37, 33], [-37, -33]];   // ネジの中心 [x, y]。反時計回りの順に並べる（3 か 4 本）
tray_screw_d = 3;           // ネジの呼び径
tray_screw_len = 12;        // ネジの長さ（頭の下から。規格長さ）
tray_screw_head_d = 5.6;    // 頭の直径（なべ小ねじ M3）
tray_screw_head_k = 2.4;    // 頭の高さ
tray_screw_hole = 3.4;      // 段の通し穴の直径
tray_screw_seat_t = 4.0;    // 座ぐりの天井から段の上面までの厚さ（頭が当たる床。ブリッジの段の分は薄くなる）
tray_boss_top = 10;         // ボスの上端の高さ（底ケースの底面から）
tray_boss_cap = 1.0;        // 下穴の上に残すボスの天井の厚さ（下穴は貫通させない）
tray_screw_tip_clear = 1.0; // ネジ先と下穴の底のすき間の下限
tray_screw_pilot = 2.7;     // ネジを PLA に直接ねじ込む下穴の直径（床を通ってボスへ）
tray_boss_d = 7.5;          // ボスの外径（直接ねじ込むとき）
screw_insert = false;       // true: M3 の熱圧入インサートを底ケースの底面から入れる（下穴とボスの径をインサート用に）
insert_hole_d = 4.0;        // インサートの下穴の直径
insert_l = 5.7;             // インサートの長さ
insert_boss_d = 9;          // インサートを使うときのボスの外径
tray_wire_gap = 3.0;        // ボスと台座・LED 台・XIAO と HX711 の受けの間に残す配線の通り道の幅
tray_boss_lc_gap = 2.0;     // ボスとロードセルの水平すき間

/* [ロードセル SC133] */
lc_l = 80;          // 長さ
lc_w = 12.7;        // 幅
lc_h = 12.7;        // 高さ
lc_hole_a = 5;      // 端から 1 本目の穴の中心まで
lc_hole_b = 20;     // 端から 2 本目の穴の中心まで
lc_block = 24;      // 端から取付面の終わりまで（台座・上フレームが触れる長さ。中央のひずみ部に掛からないこと）
fixed_m = 5;        // 固定端（底ケース側）のネジ径 4 または 5
moving_m = 4;       // 可動端（上フレーム側）のネジ径 4 または 5
lc_cable_side = 1;  // ケーブルが出る側面 -1: -Y 側（HX711 側）、+1: +Y 側（XIAO 側）（組立図のダミーと線の経路用）
lc_cable_x = 27.5;  // 固定端の端からケーブル出口までの距離（実物は 25〜30。接着剤の範囲の中）
// 中央のひずみ部を覆う白い接着剤。上下に分かれていても上に全部あるものとし、側面にも同じ厚さで盛り上がるものとして扱う
glue_h = 1.65;      // 接着剤の盛り上がり（実測: 接着剤の一番高い所を上下にはさんで 14.4、本体 12.75）
glue_e = [28, 56];  // 接着剤の範囲（可動端の端から。データシートの 31〜53 に余裕を足した値）
glue_margin = 0.5;  // 沈めた上フレームと接着剤の間に残す余裕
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
st_t_min = 9.0;     // 上フレーム梁の厚さの最小（可動端の取付面からアクリル下面まで）。元の高さから 3.0mm 増やし、中継基板のソケットと線の逃げに余裕を持たせる
moving_len_use = 16;// 可動端に使うネジの長さ（頭の下から。手持ちの M4 × 16）
layer_h = 0.2;      // 座ぐりの天井をブリッジで刷るための段の厚さ（積層ピッチに合わせる）

/* [上板 アクリル] */
acr_t = 3;          // 厚さ。直径は上フレームの外径と同じ（導出値 acr_d）
open_d = 84;        // 上フレームの開口の直径（アクリルの下で光が抜ける範囲）

/* [LED スティック WS2812B 8 連（秋月 AE-WS2812B-STICK8。取り付け穴なし）] */
led_l = 51.0;       // 長さ（実測 51.01）
led_w = 10.0;       // 幅（実測）
led_t = 3.2;        // 厚さ（基板 + LED）
led_pcb_t = 1.6;    // 基板の厚さ
led_n = 8;          // LED の数（幅の中央に一列）
led_pitch = 6.35;   // LED のピッチ
led_end_c = 3.275;  // 端の LED の中心から基板の端まで
led_chip = 5;       // LED の外形（角）
led_cap_c = 1.5;    // 部品面のコンデンサの範囲（LED の中心から X の ±。各 LED の真横に 2 個。片方の長辺だけで、どちらの長辺かは決めない）
led_cap_e = [0.4, 2.2]; // コンデンサの範囲（長辺の縁から）
led_cap_h = 1.0;    // コンデンサの高さ
led_free_e = 1.0;   // LED と LED の中間で、長辺の縁から部品の無い幅
led_pad_e = 3.5;    // 裏のパッドとはんだ付けした線の範囲（両端から、全幅）。台・止め・爪でふさがない
led_solder = 2.5;   // パッドのはんだと線が基板の裏面から下へ出る量の上限
led_wire_d = 1.5;   // パッドにはんだ付けする線の被覆の外径の上限
led_cap_side = 1;   // 組立図のダミーのコンデンサの長辺（1: 外側、-1: 内側）
led_gap = 3.0;      // LED 上面とアクリル下面の距離
led_hold_l = 42;    // LED 台の棚の長さ（両端のパッドの範囲に掛からないよう短く）
led_hold_wall = 1.7;// LED 台の壁厚（スティックの中心 y=±19.95 と外面 y=±26.95 を変えずに、溝の幅を実物に合わせた分だけ厚い）
led_ledge = 1.0;    // スティックの縁を受ける棚の幅
led_lip = 1.2;      // 溝の壁の上端の、スティックの下面からの高さ（横の位置決め）
led_outer_top = 1.2;// +Y 側の台の外側の壁の上端の、スティックの下面からの高さ（外面にアンテナを貼る。led_lip と同じで、外側の壁を上へ伸ばさない）
// 押さえ・爪・止め。外側の長辺を動かない押さえの下に入れ、内側（ビームの側）の長辺をたわむ爪で押さえる。
// どちらも LED と LED の中間（コンデンサの無い所）に掛ける。番号は中間の番号（-X の端から 0〜6）
led_lip_i = [0, 3, 6];  // 動かない押さえ（外側の壁の上）
led_claw_i = [1, 5];    // たわむ爪（内側の壁を切り離した板）
led_claw = 0.5;     // 押さえと爪が基板の上面の縁に掛かる量（スティックが溝の中央にあるとき）
led_claw_w = 2.0;   // 押さえと爪の幅（X）
led_claw_t = 1.2;   // たわむ爪の板の厚さ（Y）
led_claw_flex = 12; // 爪の板の根元から基板の上面までの長さ
led_claw_slot = 0.8;// 爪の両脇のすき間
led_stop_t = 1.6;   // 両端の止めの橋の厚さ（X）
led_stop_z = 0.3;   // 止めの橋の下面の、スティックの下面からの高さ（線は橋の下から外へ出られる）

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
xiao_pin_c = 7.62;  // 長辺のピンの列の、基板の中心線からの距離（裏返すと 5V・GND・3V3・D10 の列が -X、D0〜D6 の列が +X）
xiao_pin_e0 = 2.97; // USB 側の端のピン（5V と D0）の中心の、USB 側の基板の端からの距離。ピッチ 2.54 で 7 本ずつ
xiao_lift = 2.5;    // USB-C 口の外殻の下の台の高さ（床からのすき間）
xiao_claw = 0.5;    // 押さえの爪が基板の上面の縁に掛かる量
boot_hole_d = 6.0;  // 床の BOOT 穴の直径
boot_hole_off = 0;  // BOOT 穴の中心をボタンの中心から USB 側へずらす量
boot_hole_offx = 0; // BOOT 穴の中心をボタンの中心から基板の中心線側へずらす量
xiao_x = 0;         // XIAO の中心の X 位置
usb_cut_w = 12.5;   // 壁の USB 切り欠きの幅（差すケーブルのプラグ外形 + 余裕）
usb_cut_h = 7.5;    // 壁の USB 切り欠きの高さ
usb_plug_h = 6.5;   // まっすぐの USB-C プラグの樹脂部分の厚さ（スカートとのすき間の計算用）

/* [HX711 基板 AE-HX711-SIP]（ピンヘッダと端子台なし。部品面を上にして、線を部品面から穴に差して裏ではんだ付けする） */
// 長辺を X に平行に、CN2・CN3（ロードセルの線）を -X、CN1（XIAO への線）を +X に向けて置く。
// 穴の位置は秋月の説明書（Ver.2023-12-19）の外形図の値。部品面を上にして CN2・CN3 を左に見たときの、基板の左下の角から測る
hx_l = 30.05;       // 基板の長さ（長辺。ノギスの実測。図では 30.0）
hx_w = 22.05;       // 基板の幅（短辺。ノギスの実測。図では 22.0）
hx_pcb_t = 1.6;     // 基板の厚さ
hx_cn23_x = 3.81;   // CN2・CN3 の穴の列の、左の短辺からの距離
hx_cn23_y = [3.45, 8.53, 13.61, 18.69];               // CN2・CN3 の穴の、下の長辺からの距離
hx_cn23_land = 3.0; // CN2・CN3 のランドの直径（端子台用の太い穴）
hx_cn1_x = 4.0;     // CN1 の穴の列の、右の短辺からの距離
hx_cn1_y = [4.55, 7.09, 9.63, 12.17, 14.71, 17.25];  // CN1 の穴の、下の長辺からの距離（2.54 ピッチ）
hx_cn1_land = 2.0;  // CN1 のランドの直径
hx_solder = 2.5;    // 裏に出るはんだの山と線の先の、基板の裏面からの高さの上限（線の先はこれ以下に切る）
hx_parts_h = 5;     // 部品面の部品と、はんだ付けした線の立ち上がりの高さ（部品面から。縁の帯を除いた範囲の箱として扱う）
hx_band_l = 1.5;    // 長辺の縁から、部品もランドも無い帯の幅
hx_band_s = 1.0;    // 短辺の縁から、部品もランドも無い帯の幅
hx_x = 0;           // HX711 の中心の X 位置（Y は LED 台の外面から決まる）
// 受け。-X の短辺を動かない押さえの下に入れ、+X の短辺をたわむ爪で押さえる。基板の下は長辺の縁の帯だけで支える
hx_lift = 9.0;      // 基板の裏面の、床の上面からの高さ。床から立つ爪の板の長さ（床から基板の上面まで）をこれで稼ぎ、ひずみを上限以下にする
hx_under = 3.0;     // 穴の列の下と基板の中央の下に、基板の裏面から空ける深さの下限
hx_rest = 1.0;      // 長辺の下の支えが、基板の縁から基板の下へ入る量（基板がポケットの中央にあるとき）
hx_claw = 0.5;      // 押さえと爪が基板の上面の縁に掛かる量（基板がポケットの中央にあるとき）
hx_claw_t = 1.2;    // たわむ爪の板の厚さ（X）
hx_lip_t = 4.0;     // 動かない押さえの柱の厚さ（X）
hx_claw_w = 4.0;    // 押さえと爪の幅（Y）
hx_claw_v = [-6, 6];// 押さえと爪の中心の Y（基板の中心から。-X と +X で同じ位置）
hx_guide_x = 8;     // -Y 側のガイドの範囲（基板の中心から X の ±）。外壁に近い両端は省く

/* [中継基板（秋月 C タイプのユニバーサル基板を 3 穴 × 8 穴に切る）] */
// +X・+Y の隅（LED スティック 1 本目の +X 端と外壁の間）に、8 穴の向きを Y、3 穴の向きを X にして置く。
// ±Y の 2 辺を溝に入れて -X へ滑らせ、-X の端を止めに当てる。+X の端（差し込んだ側）は、-Y の溝の下の橋の上の突起が止める。
// ピンヘッダは基板に立て、-X の列に J2（LED スティック 1 本目）、中央の列に J1（XIAO）、+X の列に J3（HX711）を Y の向きに並べる。
// 鍵は付けず、逆向きに差しても電源と GND が入れ替わらず、5V が 3.3V の端子に入らない並びにする（hub_conn）
hub_n = [3, 8];         // 穴の数 [X（差し込む向き）, Y（溝に入る向き）]
hub_pitch = 2.54;       // 穴のピッチ
hub_pcb_t = 1.6;        // 基板の厚さ
hub_w = 20.0;           // 溝に入る向きの幅（8 穴 = 20.32 で切り、溝に入る 2 辺をやすりで仕上げる）
hub_w_tol = 0.25;       // 幅の誤差（±）
hub_l_tol = 0.5;        // 差し込む向きの長さの誤差（±。3 穴 = 7.62 で切ったまま）
hub_lift = 3.0;         // 基板の裏面の、床の上面からの高さ
hub_x0 = 27.9;          // 基板の -X の端（止めに当てる端）の X
hub_yc = 19.5;          // 基板の中心の Y
hub_back = 2.5;         // 裏に出るピンの足とはんだの山の、基板の裏面からの高さ
hub_pad_d = 2.0;        // 裏のランドとはんだの山の直径
hdr_base_h = 2.54;      // ピンヘッダの樹脂の台の高さ
hdr_pin = 6.0;          // 台の上のピンの長さ
sock_h = 8.5;           // ピンソケットの本体の高さ
sock_mate = 11.1;       // 差した状態の、基板の上面からソケット本体の上端まで
wire_room = 4.0;        // ソケットの上の、曲げた足と線の逃げ
hub_room_clear = 0.5;   // 線の逃げの上端と、沈めた上フレーム（リング・梁）の下面のすき間の下限
// 溝（基板の ±Y の 2 辺）。溝の底は基板の中心から ±(hub_w + hub_slot_gap) / 2
hub_slot_gap = 0.4;     // 溝の底どうしの距離と基板の幅の差（いちばん広い基板でも 0.15 残る）
hub_slot_h = 0.4;       // 基板の上面と溝の天井のすき間（サポートなしで刷る天井の水平な所の、先の垂れの分を含む）
hub_lip = 1.6;          // 溝の天井（上の押さえ）が溝の底から内側へ出る量
hub_lip_flat = 0.8;     // そのうち天井が水平な所（先は 45° に上がる）
hub_lip_t = 1.0;        // 天井の厚さ
hub_jaw = 2.3;          // 下の支えの、溝の底から内側の端まで（裏のはんだに掛からない）
hub_wall_t = 1.5;       // 溝の外側の壁の厚さ
hub_stop_t = 1.6;       // -X の止めの厚さ
hub_entry_l = 5.0;      // +Y の溝の下の支えを、差し込み口の外へ伸ばす長さ（基板を置いてから滑らせる所）
// 抜け止め: -Y の溝の底に沿って X に渡した細い橋（両端を柱で支える）の上に突起がある。基板を差すときは突起が基板の裏に押されて
// 橋がたわみ、基板の +X の端が通り過ぎると戻って端の裏の角を止める。-Y の下の支えは橋の内側に別に立てる
hub_det_gap = 0.5;      // 溝の底（外側の壁）から橋まで
hub_det_w = 0.8;        // 橋の幅（Y）
hub_det_h = 0.4;        // 橋の厚さ（Z。積層 2 層）
hub_det_drop = 0.3;     // 橋の上面と基板の裏面の距離（橋は基板を支えない）
hub_det_bump = 0.65;    // 突起が基板の裏面より上へ出る量（差すときの橋のたわみ）
hub_det_span = 16;      // 橋の両端の柱の間
hub_det_post = 1.5;     // 柱の長さ（X）
hub_det_ramp = 1.2;     // 突起の +X 側の斜面の長さ
hub_det_top = 0.3;      // 突起の上面の長さ
hub_jaw_gap = 0.5;      // -Y 側の、橋と下の支えのすき間

/* [線の束と留める溝] */
wire_d = 1.0;           // 耐熱電子ワイヤー AWG28 の被覆の外径（設計値。実測は約 0.9）
lc_wire_d = 0.9;        // ロードセルの線 1 本の外径（設計値。データシートは φ0.8）
clip_l = 4.0;           // 留める溝の長さ（線に沿う向き）
clip_wall = 1.0;        // 溝の壁の厚さ
clip_lip = 0.4;         // 溝の壁の上端の返し（内側へ出る量）。線を上から押し込むと返しを越えて入り、指でつまめば抜ける
clip_clear = 0.1;       // 溝の幅の、並べた線の幅に足す量
ant_clip_lip = 0.3;     // アンテナのケーブル（1 本）の溝の返し。1 本だけを押し込むので、返しの間を広く取る
ant_clip_clear = 0.2;   // アンテナのケーブルの溝の幅の、ケーブルの外径に足す量
// 束ごとの床の上の経路（XY の点の列。始めと終わりで床から上がる）
j1_floor = [[30.0, 33.65], [13.25, 33.65], [13.25, 37.14]];                        // J1 ⇔ XIAO（6 本を 3 本 × 2 段）
// J3 ⇔ HX711 の CN1（4 本を 2 本 × 2 段）。ロードセルの可動端の外（ビームの端と外壁の間）を -Y へ下り、段を留める +X のボスの
// +X 側で -15° の水抜き穴の上を渡り、ボスと -30° の水抜き穴の間を -X へ、-Y 側の LED 台の +X 端の外を回って HX711 の +X 端へ。
// 2 点目から 3 点目までは、溝の底を台で上げた 2 つの溝（clips の 5 番目の値）で線を床から浮かせ、水抜き穴の上をふさがない
j3_floor = [[48.087, 16.0], [46.3, -6.2], [46.3, -20.1], [46.1, -21.7], [35.0, -22.1], [31.0, -30.0], [20.5, -30.0]];
j3_raise = 2.0;         // 水抜き穴の上を渡る区間（j3_floor の 2 点目から 3 点目まで）で、線の下面を床の上面から上げる量（溝の台の高さ）
j3_ramp = 4.0;          // 線が床と台の高さの間を上がり下りする長さ（2 点目の手前と 4 点目の先）
j3_guard_x = 41.5;      // 可動端の外の仕切りの -X 面（可動端の端面 x = 40 から離す）
j3_guard_y = [-6.8, 9.0]; // 仕切りの Y 範囲（可動端の幅を両側で越える。-Y の端は段を留めるボスとの間に tray_wire_gap を残す所まで）
j3_guard_t = 1.2;       // 仕切りの厚さ
j3_guard_h = 4.0;       // 仕切りの、床の上面からの高さ（ビームの下面の高さまで）
led_floor = [[-23.75, 19.95], [-44.75, 19.95], [-44.75, -19.95], [-23.75, -19.95]];  // LED スティック 1 本目 ⇒ 2 本目（3 本を 2 段）
lc_floor = [[-12.5, 10.6], [-41.95, 10.6], [-41.95, -11.0], [-36.0, -24.0], [-30.0, -31.0], [-21.8, -31.0]];  // ロードセル ⇒ HX711 の CN2・CN3（4 本を 2 本 × 2 段）
ant_floor = [[-2.0, 28.2], [-22.0, 28.2], [-22.0, 39.0], [-13.0, 39.0], [-13.0, 30.5]];   // アンテナのケーブル
// 留める溝 [x, y, 線の向き（度）, 束（0: J1, 2: J3, 3: LED 1→2, 4: ロードセル, 5: アンテナ）, 溝の底の台の高さ（省くと 0）]
clips = [[24.0, 33.65, 0, 0], [18.5, 33.65, 0, 0],
         [47.838, 12.9, -94.6, 2], [47.202, 5.0, -94.6, 2], [46.3, -8.2, -90, 2, j3_raise], [46.3, -18.1, -90, 2, j3_raise],
         [38.5, -21.9739, -177.94, 2], [33.0, -26.05, -116.86, 2], [26.0, -30.0, 180, 2],
         [-32.0, 19.95, 0, 3], [-32.0, -19.95, 0, 3],
         [-16.0, 10.6, 0, 4], [-32.0, 10.6, 0, 4], [-40.3481, -14.5, -65.41, 4], [-25.5, -31.0, 0, 4],
         [-22.0, 32.0, 90, 5], [-17.5, 39.0, 0, 5], [-13.0, 35.0, 90, 5]];
corr_clip_y = 5.0;      // 固定端の外を回る LED 1→2 とロードセルの線を並べて留める溝の中心の Y（ロードセルの線の +X 側の壁は台座の -X の面）

/* [アンテナ（XIAO ESP32-C3 付属のフィルムアンテナ）] */
// +Y 側の LED 台の外面（y = led_y + 台の外面の半幅）に、長さを X に向け、ケーブルの付け根を -X の端に向けて貼る
ant_l = 40.0;           // 長さ
ant_h = 20.0;           // 幅
ant_t = 0.2;            // 厚さ
ant_root = [6, 6, 1.5]; // ケーブルの付け根の範囲 [長さの向き, 幅の向き, 厚さ]（-X の端の、幅の中ほど）
ant_x0 = -20.0;         // -X の端の X
ant_z0 = 2.9;           // 下の端の、底面からの高さ
ant_cable_d = 1.13;     // ケーブルの外径
ant_cable_l = 80;       // ケーブルの長さ
ant_route_max = 70;     // プラグから付け根までの経路の長さの上限（余裕を見る）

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
z_hb = floor_t + hx_lift;           // HX711 の基板の裏面
z_ht = z_hb + hx_pcb_t;             // HX711 の基板の部品面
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
// 接着剤の逃げ（上フレームの梁の溝を、接着剤の範囲だけビームの上面と側面から glue_clear 離す）
glue_clear = glue_h + stop_gap + glue_margin;
glue_x = [lc_x1 - glue_e[1], lc_x1 - glue_e[0]];   // 接着剤の範囲の X
z_glue_ceil = z_lct + glue_clear;                  // 逃げの天井
glue_hw = lc_w / 2 + glue_clear;                   // 逃げの半幅

xiao_yf = sqrt(Ri * Ri - pow(xiao_w / 2, 2)) - fit;   // XIAO 基板の USB 側の端の Y
xiao_yb = xiao_yf - xiao_l;                           // XIAO 基板の奥（USB と反対側）の端の Y
// XIAO の受け（基板の中心線からの X、奥の端からの Y）。部品の無い所だけに触れる
// 奥の爪は RESET 側と中央寄りの 2 本。中央のすき間からアンテナ線を出し、BOOT 穴の上を空ける。
xc_claws = [[-5.5, -2.8], [-1.2, 0.9]];
xc_stop_x0 = 7.8;                   // 奥のストッパー（基板の奥の端を受ける）の内端
xc_post_x0 = 7.85;                  // 奥の角の受けの内端（ボタンより外、角のピンより奥）
xc_post_y = [0.6, 1.9];             // 奥の角の受けの範囲（奥の端から）
xc_lip = [usb_cut_w / 2 + 0.2, 7.9];// USB 側の押さえ（壁から張り出す）の範囲
// 裏返しなので、部品面から見て左にある BOOT は +X 側に来る
boot_x = xiao_x + xiao_btn_c;
boot_y = xiao_yb + xiao_btn_e;
boot_hole_y = boot_y + boot_hole_off;
boot_hole_c = xiao_btn_c - boot_hole_offx;  // BOOT 穴の中心（基板の中心線から）
boot_hole_x = xiao_x + boot_hole_c;
// HX711 の受け（X・Y は基板の中心から）。-Y 側の LED 台の外面が基板の +Y の長辺の位置決めになる
led_face_y = -(led_y + led_hold_w / 2);   // -Y 側の LED 台の外面
hx_ix = hx_l / 2 + fit;             // ポケットの X の半分（押さえと爪の内面）
hx_iy = hx_w / 2 + fit;             // ポケットの Y の半分（LED 台の外面と -Y 側のガイドの内面）
hx_y = led_face_y - hx_iy;          // 基板の中心の Y
hx_ox0 = hx_ix + hx_lip_t;          // 受けの -X 側の端（押さえの柱の外面）
hx_ox1 = hx_ix + hx_claw_t;         // 受けの +X 側の端（爪の板の外面）

// ---- バッテリー段 ----
function dist3(a, b) = norm([a[0] - b[0], a[1] - b[1], a[2] - b[2]]);
function path_len(pts, i = 0) = i >= len(pts) - 1 ? 0 : dist3(pts[i], pts[i + 1]) + path_len(pts, i + 1);
function rounded_rect_sd(p, l, w, r) =     // 角丸長方形（中心が原点、l が X）までの符号付き距離。内側が負
  let (qx = abs(p[0]) - (l / 2 - r), qy = abs(p[1]) - (w / 2 - r), ox = max(qx, 0), oy = max(qy, 0))
  sqrt(ox * ox + oy * oy) + min(max(qx, qy), 0) - r;

battery_inner_l = battery_l + 2 * battery_xy_clear;   // バッテリー室の長さ
battery_inner_w = battery_w + 2 * battery_xy_clear;   // バッテリー室の幅
battery_inner_r = battery_corner_r + battery_xy_clear;
tray_slot_h = battery_t + battery_z_clear;            // バッテリー室の高さ（天井は底ケースの床の下面）
tray_h = tray_floor_t + tray_slot_h;                  // 段が底ケースの下へ増やす高さ
battery_mz = battery_label_down ? -1 : 1;             // ラベル面を下にすると、ラベル面を上にして見た左右が入れ替わる
battery_zc = -tray_slot_h + battery_t / 2;            // 床に載ったバッテリーの厚さの中心
battery_seat = -battery_xy_clear;                     // 奥の止めに当てたバッテリーの中心の、室の中心からのずれ
bu_end = battery_seat + battery_l / 2;                // 差し込んだバッテリーのケーブル側の端面（室の中心から）
// バッテリーの局所座標（u: ケーブルの短辺の向き、v: ラベル面を上にして見た左、w: ラベル面の法線。原点はバッテリーの中心）
// から組立座標へ
function battery_world(u, v, w = 0) = let (us = u + battery_seat, vs = battery_mz * v) [
  battery_x + us * cos(battery_angle) - vs * sin(battery_angle),
  battery_y + us * sin(battery_angle) + vs * cos(battery_angle),
  battery_zc + battery_mz * w];
// 組立座標の点から、バッテリー室の局所座標 [u, v] へ（原点は室の中心、v はラベル面を上にして見た左）
function tray_local(p) = let (dx = p[0] - battery_x, dy = p[1] - battery_y) [
  dx * cos(battery_angle) + dy * sin(battery_angle),
  battery_mz * (-dx * sin(battery_angle) + dy * cos(battery_angle))];

// 窓（室の局所座標の u の範囲）
side_u0 = bu_end - tray_side_window_e[1];             // 側面の窓
side_u1 = bu_end - tray_side_window_e[0];
side_v0 = battery_w / 2 - battery_xy_clear;          // 側面の窓で段を外周まで開ける境（バッテリーの側面。バッテリーが横へ寄った分も含める）
port_c = (battery_port_e[0] + battery_port_e[1]) / 2;              // 充電口の中心（奥の角から）
charge_plug_e = [port_c - charge_plug_w / 2, port_c + charge_plug_w / 2];   // 充電プラグの外形の範囲（奥の角から）
port_cut_w = charge_plug_w + 2 * tray_port_clear;                  // 充電プラグの外形の両側に tray_port_clear を足した幅（側面の窓に含める範囲）
charge_relief_z = battery_zc + battery_z_clear + charge_plug_h / 2 + 0.3;  // 底ケースの裏の充電プラグの逃げの天井
led_v = -battery_w / 2 + battery_notch_w + battery_led_c;          // 残量ランプの列（ラベル面を上にして見た右寄り）
led_u0 = bu_end - battery_led_e[1] - tray_led_window_m;
led_u1 = bu_end - battery_led_e[0] + tray_led_window_m;
// 床の板ばね。爪の止め面は床から上端まで垂直で、差し込んだバッテリーの端面のすぐ外にある（バッテリーに触れず、上へ押さない）。
// 差し込み側は緩い斜面。板ばねの先は差し込み口の床を段の外周まで伸び、底ケースの壁より外の部分を指で押し下げて外す
latch_u_stop = bu_end + tray_latch_gap;                                     // 垂直な止め面
latch_u_root = latch_u_stop - tray_latch_flex;                              // 板ばねの根元
latch_engagement = tray_latch_h - battery_z_clear;                          // 組立時にバッテリーが浮ける量を引いた実効掛かり（止め面はすべて垂直）
// 押し出し窓の床の開口（室の局所座標の u の範囲の、バッテリー側の端）
end_window_u1 = -battery_inner_l / 2 + tray_end_window_l;
latch_strain = 1.5 * tray_floor_t * tray_latch_h / pow(tray_latch_flex, 2); // 止め面を爪の高さだけ押し下げたときの根元表面ひずみ 3tδ/(2L²)
function tray_world(q) = [battery_x + q[0] * cos(battery_angle) - battery_mz * q[1] * sin(battery_angle),
                          battery_y + q[0] * sin(battery_angle) + battery_mz * q[1] * cos(battery_angle)];   // tray_local の逆
function line_r_u(c, d, r) = let (b = c * d) -b + sqrt(b * b - c * c + r * r);  // 点 c から向き d に進んで半径 r に達する距離
latch_dir = [cos(battery_angle), sin(battery_angle)];
latch_tab = min([for (s = [-1, 1]) let (c = tray_world([0, tray_latch_v + s * tray_latch_w / 2]))
  line_r_u(c, latch_dir, Rt) - line_r_u(c, latch_dir, Rb)]);                // 板ばねの先が底ケースの壁より外に出る長さ
latch_len = line_r_u(tray_world([0, tray_latch_v]), latch_dir, Rt) - latch_u_root;   // 根元から外周までの長さ（中心線）
latch_tip_strain = 3 * tray_floor_t * tray_latch_h * latch_len /
  (pow(tray_latch_flex, 2) * (3 * latch_len - tray_latch_flex));           // 先を押して止め面を爪の高さだけ下げたときの根元ひずみ
latch_tip_drop = tray_latch_h * 2 * pow(latch_len, 3) / (pow(tray_latch_flex, 2) * (3 * latch_len - tray_latch_flex));  // そのときの先の下がり
// 段の裏の「B」は、床の板ばねを避けて穴の +X 側に置く
tray_b_x = boot_hole_x + boot_hole_d / 2 + 3.3;
// 長辺のつぶれリブ。側面窓の奥側（差し込み口寄り）と、奥の角寄りに左右 2 本ずつ置く
tray_rib_u = [side_u0 - tray_rib_l / 2 - 0.5, -battery_inner_l / 2 + 8];
tray_rib_z_h = battery_t - tray_rib_top_clear;
tray_rib_interference = 2 * tray_rib_h - 2 * battery_xy_clear;

// 段の開口（バッテリー室と差し込み口、押し出し窓、側面の窓）から m 以内か
function in_tray_opening(p, m) = let (q = tray_local(p), u = q[0], v = q[1])
  (abs(v) < battery_inner_w / 2 + m && u > -battery_inner_l / 2 - m) ||
  (u < -battery_inner_l / 2 + m && abs(v) < tray_end_window_w / 2 + m) ||
  (v > side_v0 - m && u > side_u0 - m && u < side_u1 + m);

// 角の位置（組立座標の半径）。差し込み口と反対の角は止めの壁を残し、差し込み口の側はバッテリーの角
tray_stop_r = max([for (s = [-1, 1])
  norm([battery_x + (-battery_inner_l / 2 + battery_inner_r) * cos(battery_angle) - s * (battery_inner_w / 2 - battery_inner_r) * sin(battery_angle),
        battery_y + (-battery_inner_l / 2 + battery_inner_r) * sin(battery_angle) + s * (battery_inner_w / 2 - battery_inner_r) * cos(battery_angle)])
  + battery_inner_r]);
battery_open_r = max([for (s = [-1, 1])
  let (p = battery_world(battery_l / 2 - battery_corner_r, s * (battery_w / 2 - battery_corner_r))) norm([p[0], p[1]]) + battery_corner_r]);

// 内蔵ケーブル: 端面から真っ直ぐ出て、差し込み口の床の上を通り、底ケースの下の縁の外で上がって L 字プラグの本体へ入る
cable_exit = battery_world(battery_l / 2, battery_w / 2 - battery_cable_e, 0);
cable_a = battery_world(battery_l / 2 + cable_lead, battery_w / 2 - battery_cable_e, 0);
plug_side = cable_exit[0] >= xiao_x ? 1 : -1;        // プラグの本体からケーブルが出る向き（X の符号）
plug_front_y = xiao_yf + xiao_usb_out + plug_tip_l - plug_insert;   // 本体の、差し込み部が出る面
plug_x0 = min(xiao_x + plug_side * plug_tip_c, xiao_x + plug_side * (plug_tip_c - plug_body_l));   // 本体の X の範囲
plug_entry = [xiao_x + plug_side * plug_tip_c, plug_front_y + plug_body_w / 2, z_usb];   // ケーブルが本体に入る所
cable_f = [plug_entry[0] + plug_side * cable_lead, plug_entry[1], z_usb];
cable_b = [cable_f[0], sqrt(pow(Rb + battery_cable_d, 2) - pow(cable_f[0], 2)), -1];  // 底ケースの下の縁の外（差し込み口の中）
cable_pts = [cable_exit, cable_a, cable_b, cable_f, plug_entry];
cable_len = path_len(cable_pts);                     // バッテリーの端面からプラグの本体までのケーブルの長さ
cable_need = cable_len + plug_body_l;                // 真っ直ぐ伸ばしたときに必要な、端面からプラグの先端までの距離
// 差し込み口の床の上を通るケーブルと、板ばね（脇のすき間を含む）の横の距離
latch_cable_gap = min([for (p = [cable_exit, cable_a, cable_b]) abs(tray_local(p)[1] - tray_latch_v)])
  - tray_latch_w / 2 - tray_latch_slot - battery_cable_d / 2;

// BOOT 穴とバッテリー（負ならバッテリーの下）
boot_local = tray_local([boot_hole_x, boot_hole_y]);
boot_battery_gap = rounded_rect_sd(boot_local - [battery_seat, 0], battery_l, battery_w, battery_corner_r) - boot_hole_d / 2;

// 位置決めリムと、回りの位置を合わせる刻み（r は中心からの距離、z は底ケースの底面から、角度は度）
rim_r0 = Rb + tray_rim_clear;                         // リムの内面
rim_r1 = rim_r0 + tray_rim_t;                         // リムの外面
function arc_deg(len, r) = len / r * 180 / PI;        // 半径 r の円弧の長さ len の角度
align_mark_base_a = arc_deg(align_mark_w, Rb);        // 底ケース側の刻みの角度幅
align_mark_rim_a = arc_deg(align_mark_w, rim_r1);     // リム側の刻みの角度幅
align_mark_base_z0 = tray_rim_h + 0.3;                // リムの上端から少し離して見えるようにする
align_mark_p = rim_r1 * [cos(align_mark_angle), sin(align_mark_angle)];
function seg_pts(p0, p1, n = 10) = [for (i = [0 : n]) p0 + (p1 - p0) * i / n];
cable_xy_pts = [for (i = [0 : len(cable_pts) - 2], p = seg_pts(cable_pts[i], cable_pts[i + 1])) [p[0], p[1]]];
total_h_with_tray = tray_h + z_top;

stop_angles = [45, 135, 225, 315];
stop_w = 8;         // リング下ストッパーの幅（円周方向）
stop_depth = 4;     // リング下ストッパーの奥行き（壁から内側へ）
beam_stop_x = lc_x1 - (lc_hole_a + lc_hole_b) / 2;  // ビーム可動端下ストッパーの位置（2 穴の間）
r_strip = Ri - stop_depth;          // 上フレーム梁の端の半径

guide_t = 1.6;      // XIAO・HX711 ガイドの壁厚
ped_w = lc_w + 4;   // 固定端の台座の幅
ped_x1 = max(lc_x0 + lc_block, fixed_holes[1] + cb_d(fixed_m) / 2 + 1.2);  // 台座の +X 端

// ---- LED スティックの台（X はスティックの中心から。Y はスティックの中心から外側が正、内側（ビームの側）が負） ----
led_iw = led_w / 2 + fit;                 // 溝の半幅（壁の内面）
led_ow = led_iw + led_hold_wall;          // 台の外面の半幅（= led_hold_w / 2）
led_stop_x = led_l / 2 + fit;             // 両端の止めの橋の内面
led_fx = led_stop_x + led_stop_t;         // 台の両端（止めの橋の外面）
led_zt = z_sb + led_pcb_t;                // 基板の上面
led_mid_x = [for (i = [0 : led_n - 2]) -led_l / 2 + led_end_c + (i + 0.5) * led_pitch];   // LED と LED の中間
led_lip_x = [for (i = led_lip_i) led_mid_x[i]];
led_claw_x = [for (i = led_claw_i) led_mid_x[i]];
led_claw_d = led_claw + fit;              // 入れる・外すときの、基板の上面の高さでの爪のたわみ（スティックが爪の側へ寄ったとき）
led_claw_strain = 1.5 * led_claw_t * led_claw_d / pow(led_claw_flex, 2);   // 根元の表面ひずみ 3tδ/(2L²)
led_claw_top = led_zt + 2 * led_claw + fit + 0.2;   // 爪の上端（差し込み側の 45° の斜面の上）
led_lip_top = led_zt + led_claw + 0.9;              // 押さえの上端
led_stop_top = led_zt + 0.9;                        // 止めの橋の上端
function led_ext_z(x, zsb) = zsb + led_stop_z - (led_fx - abs(x));   // 棚の端から止めの橋まで伸ばした横の壁の下面（45°）
led_cap_gap = led_pitch / 2 - led_cap_c - led_claw_w / 2 - fit;   // 押さえと爪から、スティックが長さ方向に寄ったときのコンデンサまで（X）
led_chip_gap = (led_w - led_chip) / 2 - led_claw_d;              // 押さえと爪の先から LED まで（Y。スティックが寄ったとき）
led_pad_gap = led_l / 2 - led_pad_e - fit - led_hold_l / 2;      // 棚の端から、長さ方向に寄ったスティックのパッドの範囲まで
led_claw_room = led_hold_l / 2 - led_hold_wall - (max([for (x = led_claw_x) abs(x)]) + led_claw_w / 2 + led_claw_slot);  // 爪の脇のすき間から台の端の壁まで
led_wire_room = led_stop_x - led_hold_l / 2;   // パッドの範囲の下に空く長さ（棚の端から止めの橋まで。線はここから下へ、橋の下から外へ出る）
led_end_led_gap = led_stop_x - (led_l / 2 - led_end_c + led_chip / 2 + fit);   // 止めの橋から、寄ったスティックの端の LED まで
led_hold_in = led_y - led_ow - strip_w / 2;    // 台の内面と上フレームの梁の水平すき間

// ---- 中継基板（組立座標） ----
hub_zb = floor_t + hub_lift;                  // 基板の裏面
hub_zt = hub_zb + hub_pcb_t;                  // 基板の上面
hub_sock_z0 = hub_zt + sock_mate - sock_h;    // ソケット本体の下端
hub_sock_top = hub_zt + sock_mate;            // ソケット本体の上端
hub_room_top = hub_sock_top + wire_room;      // 線の逃げの上端
hub_l = hub_n[0] * hub_pitch;                 // 差し込む向きの長さ（切ったまま）
hub_x1 = hub_x0 + hub_l;                      // +X の端（長さが中央の値のとき）
hub_col_x = [for (i = [0 : hub_n[0] - 1]) hub_x0 + (i + 0.5) * hub_pitch];                // 列の X
hub_row_y = [for (k = [0 : hub_n[1] - 1]) hub_yc + (k - (hub_n[1] - 1) / 2) * hub_pitch]; // 行の Y
hub_slot_y = (hub_w + hub_slot_gap) / 2;      // 溝の底の、基板の中心からの距離
hub_play = hub_slot_gap + hub_w_tol;          // 基板の縁と溝の底の距離の最大（いちばん狭い基板を反対側へ寄せたとき）
hub_ylo = hub_yc - hub_slot_y;                // -Y の溝の底
hub_yhi = hub_yc + hub_slot_y;                // +Y の溝の底
hub_zc = hub_zt + hub_slot_h;                 // 溝の天井
// コネクタ [名前, 列, 最初の行, ピンの並び（Y の小さい方から）]。J2 と J3 は J1 の隣の列にあり、裏の配線は隣り合う穴をつなぐだけで交差しない
hub_conn = [["J2", 0, 2, ["5V", "GND", "DIN"]],
            ["J1", 1, 1, ["3V3", "5V", "GND", "D4", "D10", "D5"]],
            ["J3", 2, 1, ["3V3", "GND", "DAT", "CLK"]]];
function conn_y0(c) = hub_row_y[c[2]] - hub_pitch / 2;
function conn_y1(c) = hub_row_y[c[2] + len(c[3]) - 1] + hub_pitch / 2;
function conn_yc(c) = (conn_y0(c) + conn_y1(c)) / 2;
hub_sock_y = [min([for (c = hub_conn) conn_y0(c)]), max([for (c = hub_conn) conn_y1(c)])];   // ソケットが並ぶ Y の範囲
// 逆向きに差したとき、それぞれのピンに来る相手の線。電源（5V・3V3）と GND が入れ替わらず、5V が 3.3V の端子に入らないことを確かめる
function net_dom(n) = n == "5V" || n == "DIN" || n == "D10" ? 5 : n == "GND" ? 0 : 3;   // 5: 5V 系（LED の DIN は 5V 系の入力）、3: 3.3V 系
function rev_bad(c) = len([for (i = [0 : len(c[3]) - 1]) let (a = c[3][i], b = c[3][len(c[3]) - 1 - i])
  if (((a == "5V" || a == "3V3") && b == "GND") || (a == "5V" && b != "5V" && net_dom(b) == 3 && b != "D10")) 1]);
hub_shift = hub_play / 2;                     // 基板の中心が溝の中で Y へ動ける量
// 抜け止め
hub_det_xc = hub_x1 + hub_l_tol + 0.1;        // 突起の止め面（-X を向く垂直な面）。いちばん長い基板の +X の端から 0.1
hub_det_load = hub_det_xc + hub_det_top / 2;  // 差すときに基板が突起を押す所
hub_det_x = [hub_det_load - hub_det_span / 2, hub_det_load + hub_det_span / 2];   // 橋の両端（柱の内面）
hub_det_a = min(hub_det_load - hub_det_x[0], hub_det_x[1] - hub_det_load);
hub_det_b = max(hub_det_load - hub_det_x[0], hub_det_x[1] - hub_det_load);
hub_det_strain = 1.5 * hub_det_span * hub_det_h * hub_det_bump / (pow(hub_det_a, 2) * hub_det_b);   // 両端を固定した橋を突起の所で押し下げたときの根元の表面ひずみ
hub_det_engage = hub_det_bump - hub_slot_h;   // 基板が溝の天井まで浮いても残る掛かり
hub_det_y = [hub_ylo + hub_det_gap, hub_ylo + hub_det_gap + hub_det_w];   // 橋の Y の範囲
hub_det_overlap = hub_det_y[1] - hub_play - hub_ylo;   // 基板がいちばん +Y へ寄ったときに、突起が基板の +X の端の裏に掛かる幅
hub_jaw_lo = [hub_det_y[1] + hub_jaw_gap, hub_ylo + hub_jaw];   // -Y 側の下の支えの Y の範囲
hub_zbt = hub_zb - hub_det_drop;              // 橋の上面
hub_det_window = hub_zbt - hub_det_h - floor_t;   // 橋の下の空き
hub_lip_overlap = hub_lip_flat - hub_play;    // 溝の天井の水平な所が基板に掛かる量の最小
// いちばん狭い基板を溝の底に寄せたとき、縁の次の行（1 行目・6 行目）の、裏のランドの縁と下の支えの端、ピンヘッダの台の縁と天井の端
hub_edge_row = (hub_w - hub_w_tol) / 2 - ((hub_n[1] - 1) / 2 - 1) * hub_pitch;   // 縁の次の行の中心と基板の縁の距離
hub_pad_jaw_gap = hub_edge_row - hub_pad_d / 2 - hub_jaw;
hub_hdr_lip_gap = hub_edge_row - hub_pitch / 2 - hub_lip;
// ソケットと線の逃げ
hub_sock_strip_gap = hub_sock_y[0] - hub_shift - strip_w / 2;    // ソケットの -Y の端と、上フレームの梁の側面
hub_room_ring_gap = z_rb - stop_gap - hub_room_top;               // 線の逃げの上端と、沈めたリングの下面
hub_room_acr_gap = z_acr - stop_gap - hub_room_top;               // 同じく沈めたアクリルの下面
hub_led_gap = hub_x0 - led_fx;                // ソケットと LED 台の止めの橋（X）
hub_lc_gap = hub_ylo - hub_wall_t - lc_w / 2; // -Y の溝の外側の壁とロードセルの側面
// 置き方: 基板の -X の端を溝の入口から 1 mm 入れて寝かせたときの、+X・+Y の角の半径
hub_place_r = norm([hub_det_xc - 1 + hub_l, hub_yc + hub_w / 2]);
hub_box = [hub_x0 - hub_stop_t, hub_ylo - hub_wall_t, hub_det_x[1] + hub_det_post, hub_yhi + hub_wall_t];   // 受けの外形

// ---- 線の束（組立座標。断面は横 bw × 縦 bt の円板として経路に沿って動かす） ----
function fz(t) = floor_t + t / 2 + 0.05;      // 床に置いた束の中心の高さ
function lift3(p2, z) = [for (p = p2) [p[0], p[1], z]];
bw = [3 * wire_d, 3 * wire_d, 2 * wire_d, 2 * wire_d, 2 * lc_wire_d, ant_cable_d];   // 束の幅 [J1, J2, J3, LED 1→2, ロードセル, アンテナ]
bt = [2 * wire_d, wire_d, 2 * wire_d, 2 * wire_d, 2 * lc_wire_d, ant_cable_d];       // 束の高さ
// XIAO のピン（裏返した向き。5V・GND・3V3・D10 は -X の列、D4・D5 は +X の列）
function xiao_pin(k, s) = [xiao_x + s * xiao_pin_c, xiao_yf - xiao_pin_e0 - k * hub_pitch];
xiao_pins = [["5V", xiao_pin(0, -1)], ["GND", xiao_pin(1, -1)], ["3V3", xiao_pin(2, -1)], ["D10", xiao_pin(3, -1)],
             ["D4", xiao_pin(4, 1)], ["D5", xiao_pin(5, 1)]];
hx_claw_z = z_ht + 2 * hx_claw + fit + 0.3;   // HX711 の爪の上端
j_z = hub_sock_top + wire_d / 2 + 0.05;       // ソケットの上で横へ曲げた足の線の高さ
j1_z = hub_sock_top + wire_d + bt[0] / 2 + 0.1;   // J1 の束（J2 の線の上を通る）
j1_pts = concat([[hub_col_x[1], hub_row_y[1], j1_z], [j1_floor[0][0], hub_row_y[1], j1_z], [j1_floor[0][0], j1_floor[0][1], j1_z]],
                lift3(j1_floor, fz(bt[0])),
                [[j1_floor[len(j1_floor) - 1][0], j1_floor[len(j1_floor) - 1][1], z_xt + bt[0] / 2 + 0.1],
                 [xiao_x + xiao_pin_c, j1_floor[len(j1_floor) - 1][1], z_xt + bt[0] / 2 + 0.1]]);
j2_pts = [[hub_col_x[0], conn_yc(hub_conn[0]), j_z], [led_l / 2 + bw[1] / 2 + 0.1, conn_yc(hub_conn[0]), j_z]];
j3_z = hub_sock_top + bt[2] / 2 + 0.05;       // J3 の束（ソケットの上で横へ曲げ、+X へ出す）
j3_zr = fz(bt[2]) + j3_raise;                 // 台で浮かせる区間の束の中心の高さ
j3_in = (j3_floor[1] - j3_floor[0]) / norm(j3_floor[1] - j3_floor[0]);   // 浮かせる区間へ入る向き
j3_dir = (j3_floor[2] - j3_floor[1]) / norm(j3_floor[2] - j3_floor[1]);  // 浮かせる区間の向き
j3_out = (j3_floor[4] - j3_floor[3]) / norm(j3_floor[4] - j3_floor[3]);   // 浮かせる区間を出て床へ下りる向き
j3_ext = bw[2] / 2 + 0.2;                     // 台の端の外で、線が台の高さのまま進む長さ（束の丸みが台の角に掛からない）
j3_last = j3_floor[len(j3_floor) - 1];
// 2 点目の手前 j3_ext から 4 点目までは台の高さ。その前後の j3_ramp で床と台の高さの間を上がり下りする
j3_pts = concat([[hub_col_x[2], conn_yc(hub_conn[2]), j3_z], [j3_floor[0][0], j3_floor[0][1], j3_z]],
                lift3([j3_floor[0], j3_floor[1] - (j3_ramp + j3_ext) * j3_in], fz(bt[2])),
                lift3([j3_floor[1] - j3_ext * j3_in, j3_floor[1], j3_floor[2], j3_floor[3]], j3_zr),
                lift3(concat([j3_floor[3] + j3_ramp * j3_out], [for (i = [4 : len(j3_floor) - 1]) j3_floor[i]]), fz(bt[2])),
                [[j3_last[0], j3_last[1], hx_claw_z + 0.5 + bt[2] / 2], [hx_x + hx_l / 2 + 2.0, hx_y + 2.3, hx_claw_z + 0.5 + bt[2] / 2]]);
// 経路の上の点（検査用。線分ごとに n 等分）
function seg_samples(p, n = 40) = concat([for (i = [0 : len(p) - 2], k = [0 : n - 1]) p[i] + (p[i + 1] - p[i]) * k / n], [p[len(p) - 1]]);
j3_floor_s = concat(seg_samples([j3_floor[0], j3_floor[1]]), seg_samples([for (i = [2 : len(j3_floor) - 1]) j3_floor[i]]));   // 床に置く区間
j3_raised_s = seg_samples([j3_floor[1], j3_floor[2]]);   // 台で浮かせる区間
j3_all_s = concat(j3_floor_s, j3_raised_s);
j3_end_gap = min([for (q = j3_all_s) if (abs(q[1]) <= lc_w / 2 + bw[2] / 2) q[0]]) - bw[2] / 2 - lc_x1;   // ロードセルの可動端の端面から束まで
j3_guard_wire_gap = min([for (q = j3_all_s) if (q[1] >= j3_guard_y[0] - bw[2] / 2 && q[1] <= j3_guard_y[1] + bw[2] / 2) q[0]])
                    - bw[2] / 2 - (j3_guard_x + j3_guard_t);                                                     // 仕切りから束まで
j3_raised_clips = [for (c = clips) if (len(c) > 4 && c[4] > 0) c];
// 台付きの溝が、浮かせる区間の上に区間と同じ向きで載り、両端が区間の中にあるか
j3_raised_bad = len([for (c = j3_raised_clips) let (v = [c[0], c[1]] - j3_floor[1], t = v * j3_dir, off = abs(v[0] * j3_dir[1] - v[1] * j3_dir[0]))
  if (c[3] != 2 || abs(c[4] - j3_raise) > eps || off > 0.01 || t < clip_l / 2 - eps || t > norm(j3_floor[2] - j3_floor[1]) - clip_l / 2 + eps ||
      abs(cos(c[2]) - j3_dir[0]) + abs(sin(c[2]) - j3_dir[1]) > 0.001) 1]);
j3_raised_t = [for (c = j3_raised_clips) ([c[0], c[1]] - j3_floor[1]) * j3_dir];   // 台付きの溝の中心の、浮かせる区間の始まりからの距離
j3_raised_l = norm(j3_floor[2] - j3_floor[1]);                                      // 浮かせる区間の長さ
led_pad_c = led_l / 2 - led_pad_e / 2;        // 裏のパッドの範囲の中ほど（X）
led_pts = concat([[-led_pad_c, led_y, z_sb - led_solder - bt[3] / 2 - 0.05]], lift3(led_floor, fz(bt[3])),
                 [[-led_pad_c, -led_y, z_sb - led_solder - bt[3] / 2 - 0.05]]);
lc_exit = [lc_x0 + lc_cable_x, lc_cable_side * (lc_w / 2 + glue_h + bw[4] / 2 + 0.05), z_lc + lc_h / 2];   // ケーブルが接着剤の外へ出た所
lc_pts = concat([lc_exit, [lc_exit[0], lc_floor[0][1], lc_exit[2]]], lift3(lc_floor, fz(bt[4])),
                [[lc_floor[len(lc_floor) - 1][0], lc_floor[len(lc_floor) - 1][1], hx_lip_z0() + 0.6 + bt[4] / 2],
                 [hx_x - hx_l / 2 - 2.0, hx_y + 0.2, hx_lip_z0() + 0.6 + bt[4] / 2]]);
function hx_lip_z0() = z_ht + hx_claw + 0.9;  // HX711 の -X の押さえの上端
ant_face_y = led_y + led_ow;                  // アンテナを貼る面（+Y 側の LED 台の外面）
ant_zc = ant_z0 + ant_h / 2;
ant_ufl = [xiao_x, xiao_yb + 1.4, z_xb - xiao_part_h / 2];   // XIAO のアンテナのプラグ
ant_gap_x = xiao_x + (xc_claws[0][1] + xc_claws[1][0]) / 2;  // 奥の 2 本の爪の間
ant_pts = concat([[ant_gap_x, xiao_yb + 0.4, ant_ufl[2]], [ant_gap_x, ant_floor[0][1], ant_ufl[2]]], lift3(ant_floor, fz(bt[5])),
                 [[ant_x0 + ant_root[0] / 2, ant_face_y + ant_root[2] + bw[5] / 2 + 0.05, ant_zc]]);
ant_route = path_len(concat([ant_ufl], ant_pts));   // プラグから付け根までの経路
// 束の長さ（コネクタのソケットの上端の中ほどから、いちばん遠い相手のはんだ付け点まで。床に下りる所と上がる所を含む）
function far_d(p, q) = max([for (a = q) norm([p[0] - a[0], p[1] - a[1], p[2] - a[2]])]);
j1_len = path_len(concat([[hub_col_x[1], conn_yc(hub_conn[1]), hub_sock_top]], j1_pts))
         + far_d(j1_pts[len(j1_pts) - 1], [for (p = xiao_pins) [p[1][0], p[1][1], z_xt]]);
j2_len = path_len(concat([[hub_col_x[0], conn_yc(hub_conn[0]), hub_sock_top]], j2_pts))
         + far_d(j2_pts[1], [for (s = [-1, 1]) [led_pad_c, led_y + s * led_w * 0.3, z_sb]]);
j3_len = path_len(concat([[hub_col_x[2], conn_yc(hub_conn[2]), hub_sock_top]], j3_pts))
         + far_d(j3_pts[len(j3_pts) - 1], [for (y = [hx_cn1_y[0], hx_cn1_y[len(hx_cn1_y) - 1]]) [hx_x + hx_l / 2 - hx_cn1_x, hx_y - hx_w / 2 + y, z_ht]]);
led12_len = path_len(concat([[-led_pad_c, led_y, z_sb]], led_pts, [[-led_pad_c, -led_y, z_sb]])) + led_w * 0.6;
lc_len = path_len(concat(lc_pts)) + far_d(lc_pts[len(lc_pts) - 1],
         [for (y = [hx_cn23_y[0], hx_cn23_y[len(hx_cn23_y) - 1]]) [hx_x - hx_l / 2 + hx_cn23_x, hx_y - hx_w / 2 + y, z_ht]]);
// 留める溝の外形 [x0, y0, x1, y1]（水抜き穴との距離の確認用。向きを回した長方形を囲む）
function clip_lip_b(i) = i == 5 ? ant_clip_lip : clip_lip;         // 束ごとの返し（5: アンテナのケーブル）
function clip_clear_b(i) = i == 5 ? ant_clip_clear : clip_clear;   // 束ごとの、溝の幅に足す量
function clip_iw(i) = bw[i] + clip_clear_b(i);
function clip_rect(c) = let (hw = clip_iw(c[3]) / 2 + clip_wall, hl = clip_l / 2, ca = abs(cos(c[2])), sa = abs(sin(c[2])))
  [c[0] - hl * ca - hw * sa, c[1] - hl * sa - hw * ca, c[0] + hl * ca + hw * sa, c[1] + hl * sa + hw * ca];
corr_x = [lc_x0 - 1, lc_x0 - 1 - clip_iw(4), lc_x0 - 1 - clip_iw(4) - clip_wall * 0.8,
          lc_x0 - 1 - clip_iw(4) - clip_wall * 0.8 - clip_iw(3), lc_x0 - 1 - clip_iw(4) - clip_wall * 0.8 - clip_iw(3) - clip_wall];
  // 固定端の外の溝の X の境 [台座の面, ロードセル側の溝の外, 仕切りの外, LED 側の溝の外, 外の壁の外]
corr_rect = [corr_x[4], corr_clip_y - clip_l / 2, corr_x[0], corr_clip_y + clip_l / 2];

// 床の上の部品の外形 [x0, y0, x1, y1]（水抜き穴を避ける範囲）
floor_parts = [
  [lc_x0 - 1, -ped_w / 2, ped_x1, ped_w / 2],                                      // 台座
  [lc_x0, -lc_w / 2, lc_x1, lc_w / 2],                                              // ロードセル
  [beam_stop_x - 3, -4, beam_stop_x + 3, 4],                                        // ビーム下ストッパー
  for (s = [-1, 1]) [-led_fx, s * led_y - led_hold_w / 2, led_fx, s * led_y + led_hold_w / 2],  // LED 台（両端の止めの橋まで）とスティック
  [xiao_x - xiao_w / 2 - fit - guide_t, xiao_yb - guide_t - 0.1, xiao_x + xiao_w / 2 + fit + guide_t, Rb],  // XIAO の受け
  [hx_x - hx_ox0, -Ri, hx_x + hx_ox1, hx_y + hx_iy],                               // HX711 の受け（-Y 側の支えは外壁まで）
  hub_box,                                                                          // 中継基板の受け
  [j3_guard_x, j3_guard_y[0], j3_guard_x + j3_guard_t, j3_guard_y[1]],               // J3 が可動端の下へ入るのを防ぐ仕切り
  corr_rect                                                                         // 固定端の外の、線を留める溝
];
floor_clip_rects = [for (c = clips) clip_rect(c)];   // 線を留める溝
drain_r = Ri - drain_edge - drain_d / 2;   // 水抜き穴の中心の半径
drain_pts = [for (a = drain_angles) [drain_r * cos(a), drain_r * sin(a)]];
j3_drain_floor_gap = min([for (q = j3_floor_s, d = drain_pts) norm(q - d)]) - drain_d / 2 - bw[2] / 2;   // 床に置く J3 の束から水抜き穴の縁まで
j3_raised_drains = [for (i = [0 : len(drain_pts) - 1]) if (min([for (q = j3_raised_s) norm(q - drain_pts[i])]) < drain_d / 2 + bw[2] / 2) drain_angles[i]];   // 浮かせて渡る水抜き穴
function rect_dist(p, r) =
  let (dx = max(r[0] - p[0], 0, p[0] - r[2]), dy = max(r[1] - p[1], 0, p[1] - r[3])) sqrt(dx * dx + dy * dy);
function rot2(p, a) = [p[0] * cos(a) + p[1] * sin(a), -p[0] * sin(a) + p[1] * cos(a)];   // -a 回す
xiao_ix = xiao_w / 2 + fit;
xc_claw_y = [-0.2 - 1.2, xiao_claw];                 // 奥の端を 0 とした爪の平面範囲
boot_claw_gap = min([for (r = xc_claws)
  rect_dist([boot_hole_c, xiao_btn_e], [r[0], xc_claw_y[0], r[1], xc_claw_y[1]])]) - boot_hole_d / 2;
boot_post_gap = rect_dist([boot_hole_c, xiao_btn_e],
  [xc_post_x0, xc_post_y[0], xiao_ix, xc_post_y[1]]) - boot_hole_d / 2;
boot_stop_gap = rect_dist([boot_hole_c, xiao_btn_e],
  [xc_stop_x0, -guide_t, xiao_ix, -0.1]) - boot_hole_d / 2;
xc_claw_total_w = (xc_claws[0][1] - xc_claws[0][0]) + (xc_claws[1][1] - xc_claws[1][0]);
drain_gap = min(concat(
  [for (p = drain_pts, r = concat(floor_parts, floor_clip_rects)) rect_dist(p, r)],
  [for (p = drain_pts, a = stop_angles) rect_dist(rot2(p, a), [Ri - stop_depth, -stop_w / 2, Rb, stop_w / 2])]
)) - drain_d / 2;                          // 水抜き穴の縁から一番近い部品までの距離

// ---- HX711 の受けの検査値（X・Y は基板の中心から） ----
hx_clear = [hx_ix - hx_l / 2, led_face_y - (hx_y + hx_w / 2), (hx_y - hx_w / 2) - (hx_y - hx_iy)];  // 片側すき間 [X, +Y（LED 台の外面）, -Y（ガイド）]
hx_rest_rng = [hx_rest - fit, hx_rest + fit];        // 長辺の下の支えが基板の下へ入る量（基板がポケットの中で寄ったときの最小と最大）
hx_claw_rng = [hx_claw - fit, hx_claw + fit];        // 押さえと爪が基板の上面の縁に掛かる量（同じく最小と最大）
// 穴のランド [x, y, 直径]
hx_lands = concat(
  [for (y = hx_cn23_y) [-hx_l / 2 + hx_cn23_x, -hx_w / 2 + y, hx_cn23_land]],
  [for (y = hx_cn1_y) [hx_l / 2 - hx_cn1_x, -hx_w / 2 + y, hx_cn1_land]]);
hx_land_edge = [min([for (p = hx_lands) hx_l / 2 - abs(p[0]) - p[2] / 2]),    // ランドの縁から短辺まで
                min([for (p = hx_lands) hx_w / 2 - abs(p[1]) - p[2] / 2])];   // ランドの縁から長辺まで
// 押さえ（-X）と爪（+X）の平面範囲。基板の上へは、基板が寄ったときの最大の掛かりまで入るとして扱う
hx_claw_rects = [for (s = [-1, 1], v = hx_claw_v)
  [s < 0 ? -hx_ox0 : hx_l / 2 - hx_claw_rng[1], v - hx_claw_w / 2,
   s < 0 ? -hx_l / 2 + hx_claw_rng[1] : hx_ox1, v + hx_claw_w / 2]];
hx_claw_land_gap = min([for (p = hx_lands, r = hx_claw_rects) rect_dist([p[0], p[1]], r) - p[2] / 2]);   // 押さえと爪からランドの縁まで
hx_parts_claw_gap = hx_band_s - hx_claw_rng[1];      // 押さえと爪の先から部品と線の箱まで（X）
hx_rest_solder_gap = hx_band_l - hx_rest_rng[1];     // 長辺の下の支えの先から、裏のはんだの山の範囲まで（Y）
hx_claw_rail_gap = hx_w / 2 - hx_rest - max([for (v = hx_claw_v) abs(v)]) - hx_claw_w / 2;   // 爪と長辺の下の支えの間（Y）
// 爪: 床から立つ板が +X へ倒れる片持ち。床の上面が根元で、基板の上面の角を押さえる所までの長さでひずみを見る
hx_flex_l = hx_lift + hx_pcb_t;                      // 爪の板の、床の上面から基板の上面までの長さ
hx_claw_d = hx_claw + fit;                           // 基板を入れる・外すときの、基板の上面の高さでの爪のたわみ（基板が爪の側へ寄ったとき）
hx_claw_strain = 1.5 * hx_claw_t * hx_claw_d / pow(hx_flex_l, 2);   // 根元の表面ひずみ 3tδ/(2L²)
hx_claw_top = z_ht + 2 * hx_claw + fit + 0.3;        // 爪の上端（差し込み側の 45° の斜面の上）
hx_lip_top = z_ht + hx_claw + 0.9;                   // 押さえの上端
hx_claw_top_d = hx_claw_d * (1 + 1.5 * (hx_claw_top - z_ht) / hx_flex_l);   // そのときの爪の上端のたわみ
// 外壁・LED 台まで
hx_pocket_wall_gap = min([for (s = [-1, 1]) Ri - norm([hx_x + s * hx_ix, hx_y - hx_iy])]);   // ポケットの -Y の角から外壁の内面まで
hx_claw_wall_gap = min(concat(
  [for (v = hx_claw_v, e = [-1, 1]) Ri - norm([hx_x - hx_ox0, hx_y + v + e * hx_claw_w / 2])],                   // 押さえの柱の外の角
  [for (v = hx_claw_v, e = [-1, 1]) Ri - norm([hx_x + hx_ox1 + hx_claw_top_d, hx_y + v + e * hx_claw_w / 2])]));  // たわませた爪の外面
hx_guide_t_min = sqrt(Ri * Ri - pow(abs(hx_x) + hx_guide_x, 2)) + (hx_y - hx_iy);   // -Y 側のガイドの厚さ（両端の、外壁の内面まで）
hx_claw_led_gap = led_face_y - (hx_y + max([for (v = hx_claw_v) v]) + hx_claw_w / 2);   // 押さえと爪から LED 台の外面まで
hx_parts_ring_gap = z_rb - stop_gap - (z_ht + hx_parts_h);   // 部品と線の箱の上と、沈めた上フレームのリングの下面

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
moving_len = moving_len_use;                    // 可動端は手持ちの長さを使う（使える範囲は moving_lmin〜moving_lmax）
moving_bite = moving_len - moving_grip;         // 可動端のねじ込み
moving_tip_gap = lc_h - moving_bite;            // 可動端のネジ先からビームの下面まで

// ---- 段を留めるネジ（z は底ケースの底面から） ----
tray_hole_d = screw_insert ? insert_hole_d : tray_screw_pilot;   // 底ケースの下穴（床の下面からボスへ）
tray_boss_dd = screw_insert ? insert_boss_d : tray_boss_d;       // ボスの外径
tray_screw_cb_d = tray_screw_head_d + cb_extra_d;                // 段の座ぐりの直径
tray_screw_cb_k = tray_h - tray_screw_seat_t;                    // 段の座ぐりの深さ（段の裏面から）
tray_screw_tip = tray_screw_len - tray_screw_seat_t;             // ネジ先の高さ
tray_pilot_depth = tray_boss_top - tray_boss_cap;                // 下穴の底の高さ
tray_screw_bite = tray_screw_tip - floor_t;                      // ボス（床より上）へのねじ込み
tray_screw_bite_all = screw_insert ? min(tray_screw_tip, insert_l) : tray_screw_tip;   // 底ケース（床とボス、またはインサート）へのねじ込み
tray_screw_lmin = tray_screw_seat_t + (screw_insert ? insert_l : floor_t + 5);   // 使える長さの下限
tray_screw_lmax = tray_screw_seat_t + tray_pilot_depth - tray_screw_tip_clear;   // 使える長さの上限（ネジ先が下穴の底に当たらない）
tray_screw_len_pick = pick_len(tray_screw_lmin, tray_screw_lmax);
tray_screw_ids = [0 : len(tray_screw_pts) - 1];
// 段の開口（室の局所座標の長方形 [u0, v0, u1, v1]）: バッテリー室と差し込み口、押し出し窓、側面の窓（バッテリーの側面から外を
// 床ごと外周まで）、残量ランプの窓、床の板ばねとその脇のすき間
tray_open_rects = [
  [-battery_inner_l / 2, -battery_inner_w / 2, 2 * Rt, battery_inner_w / 2],
  [-battery_inner_l / 2 - Rt, -tray_end_window_w / 2, end_window_u1, tray_end_window_w / 2],
  [side_u0, side_v0, side_u1, 2 * Rt],
  [led_u0, led_v - tray_led_window_w / 2, led_u1, led_v + tray_led_window_w / 2],
  [latch_u_root, tray_latch_v - tray_latch_w / 2 - tray_latch_slot, 2 * Rt, tray_latch_v + tray_latch_w / 2 + tray_latch_slot]];
// 側面の窓の所で欠けた接地の外形（机に接する段の裏面）の凸包の辺。窓の差し込み口から遠い側（u=side_u0、既定の向きでは -Y 側）の端の
// 外周上の点と、差し込み口の側でバッテリーの側面の線（v=side_v0）が外周と交わる点を結ぶ
side_dir_v = tray_world([0, 1]) - tray_world([0, 0]);                       // 室の局所座標の v の向き（組立座標）
side_foot_c = tray_world([side_u0, side_v0]);                               // 窓の端とバッテリーの側面の線の交点
side_foot_p = [side_foot_c + line_r_u(side_foot_c, side_dir_v, Rt) * side_dir_v,
               side_foot_c + line_r_u(side_foot_c, latch_dir, Rt) * latch_dir];
side_foot_hull_r = abs(cross2(side_foot_p[0], side_foot_p[1])) / norm(side_foot_p[1] - side_foot_p[0]);   // その辺から中心までの距離
// 段の側（座ぐりの縁から）
tray_screw_r_max = max([for (p = tray_screw_pts) norm(p)]);
tray_screw_open_gap = min([for (p = tray_screw_pts, q = tray_open_rects) rect_dist(tray_local(p), q)]) - tray_screw_cb_d / 2;
tray_screw_rim_gap = rim_r0 - tray_screw_r_max - tray_screw_cb_d / 2;
tray_screw_drain_gap = min([for (p = tray_screw_pts, d = drain_pts) norm(p - d)]) - tray_screw_cb_d / 2 - tray_drain_d / 2;
tray_screw_boot_gap = min([for (p = tray_screw_pts) norm(p - [boot_hole_x, boot_hole_y])])
  - max(tray_screw_cb_d, tray_boss_dd) / 2 - boot_hole_d / 2;
tray_screw_b_gap = min([for (p = tray_screw_pts) norm(p - [tray_b_x, boot_hole_y])]) - tray_screw_cb_d / 2 - 4;
tray_screw_cable_gap = min([for (p = tray_screw_pts, c = cable_xy_pts) norm(p - c)]) - max(tray_screw_cb_d, tray_boss_dd) / 2 - battery_cable_d / 2;
tray_screw_plug_gap = min([for (p = tray_screw_pts)
  rect_dist(p, [plug_x0, plug_front_y - plug_tip_l, plug_x0 + plug_body_l, plug_front_y + plug_body_w])]) - max(tray_screw_cb_d, tray_boss_dd) / 2;
align_mark_screw_gap = min([for (p = tray_screw_pts) norm(p - align_mark_p)]) - tray_screw_cb_d / 2 - align_mark_w / 2;
// 底ケースの側（ボスの外面、下穴の縁から）
tray_boss_lc_dist = min([for (p = tray_screw_pts) rect_dist(p, floor_parts[1])]) - tray_boss_dd / 2;
tray_boss_parts_dist = min([for (p = tray_screw_pts, i = [0 : len(floor_parts) - 1]) if (i != 1) rect_dist(p, floor_parts[i])]) - tray_boss_dd / 2;
tray_boss_drain_gap = min([for (p = tray_screw_pts, d = drain_pts) norm(p - d)]) - tray_boss_dd / 2 - drain_d / 2;
tray_pilot_wall = Rb - tray_screw_r_max - tray_hole_d / 2;      // 下穴と底ケースの外面の間の肉
tray_pilot_m5_gap = min([for (p = tray_screw_pts, x = fixed_holes) norm(p - [x, 0])]) - cb_d(fixed_m) / 2 - tray_hole_d / 2;
// ネジが中心を囲むか: 反時計回りに隣り合うネジを結ぶ辺と中心の距離（負なら中心が辺の外）
function cross2(a, b) = a[0] * b[1] - a[1] * b[0];
tray_screw_center_gap = min([for (i = tray_screw_ids) let (p = tray_screw_pts[i], q = tray_screw_pts[(i + 1) % len(tray_screw_pts)])
  cross2(p, q) / norm(q - p)]);

// ---- 固定端の M5 ネジの抜き差し穴（段を貫通。中心は底ケースの M5 の座ぐりと同じ） ----
lc_access = lc_access_d > 0;
lc_access_pts = [for (x = fixed_holes) [x, 0]];
// バッテリー室（差し込み口を含む）までの符号付き距離（室の局所座標。内側が負）
function tray_cavity_sd(q) = min(rounded_rect_sd(q, battery_inner_l, battery_inner_w, battery_inner_r),
                                 rounded_rect_sd(q - [Rt, 0], 2 * Rt, battery_inner_w, 0));
lc_access_cav = [for (p = lc_access_pts) tray_cavity_sd(tray_local(p))];   // 穴の中心からバッテリー室の壁まで（内側が負）
// 室の中に収まる、室から 1.2mm 以上離れる、室の壁の面を 0.4mm 以上越える（薄い壁もごく浅い切り欠きも残さない）のどれか
lc_access_cav_ok = [for (c = lc_access_cav) c + lc_access_d / 2 <= 0 || c - lc_access_d / 2 >= 1.2 || lc_access_d / 2 - abs(c) >= 0.4];
function str_join(l, sep, i = 0) = i >= len(l) ? "" : str(i > 0 ? sep : "", l[i], str_join(l, sep, i + 1));
lc_access_cav_txt = str_join([for (i = [0 : len(lc_access_pts) - 1]) let (c = lc_access_cav[i], r = lc_access_d / 2)
  str("x=", lc_access_pts[i][0], " は",
      c + r <= 0 ? str("室の中（縁から壁まで ", -c - r, "）")
      : c - r >= 0 ? str("室の外（縁から壁まで ", c - r, "）")
      : str("室の壁へ ", r - abs(c), " 食い込む"))], "、");
// 穴の縁から（つぶれリブ、室のほかの開口、段の座ぐり、段の水抜き穴、BOOT 穴、裏面の「B」、底ケースの底面の縁）
lc_access_rib_gap = min([for (p = lc_access_pts, u = tray_rib_u) let (q = tray_local(p))
  rect_dist([q[0], abs(q[1])], [u - tray_rib_l / 2, battery_inner_w / 2 - tray_rib_h, u + tray_rib_l / 2, battery_inner_w / 2 + 0.05])]) - lc_access_d / 2;
lc_access_open_gap = min([for (p = lc_access_pts, i = [1 : len(tray_open_rects) - 1]) rect_dist(tray_local(p), tray_open_rects[i])]) - lc_access_d / 2;
lc_access_screw_gap = min([for (p = lc_access_pts, t = tray_screw_pts) norm(p - t)]) - lc_access_d / 2 - tray_screw_cb_d / 2;
lc_access_drain_gap = min([for (p = lc_access_pts, d = drain_pts) norm(p - d)]) - lc_access_d / 2 - tray_drain_d / 2;
lc_access_boot_gap = min([for (p = lc_access_pts) norm(p - [boot_hole_x, boot_hole_y])]) - lc_access_d / 2 - boot_hole_d / 2;
lc_access_b_gap = min([for (p = lc_access_pts) norm(p - [tray_b_x, boot_hole_y])]) - lc_access_d / 2 - 4;
lc_access_min_gap = min(lc_access_rib_gap, lc_access_open_gap, lc_access_screw_gap, lc_access_drain_gap, lc_access_boot_gap, lc_access_b_gap);
lc_access_edge_gap = Rb - base_chamfer - max([for (p = lc_access_pts) norm(p)]) - lc_access_d / 2;
lc_access_head_clear = lc_access_d - head_d(fixed_m);        // ネジの頭が通るときの余裕（直径の差）
lc_access_web = lc_hole_b - lc_hole_a - lc_access_d;           // 2 つの穴の間に残る床の幅

j3_boss_gap = min([for (q = j3_all_s, p = tray_screw_pts) norm(q - p)]) - tray_boss_dd / 2 - bw[2] / 2;   // J3 の束から段を留めるボスまで
j3_wall_gap = Ri - max([for (q = j3_all_s) norm(q)]) - bw[2] / 2;                                     // J3 の束から外壁の内面まで

// ---------------- 検査 ----------------
assert(fixed_m == 4 || fixed_m == 5, "fixed_m は 4 か 5");
assert(moving_m == 4 || moving_m == 5, "moving_m は 4 か 5");
assert(z_lc - cb_k(fixed_m) >= 2.0, "底面の座ぐりの上に残る厚さが 2mm 未満。ped_h か floor_t を増やす");
assert(gap_light > stop_gap, "gap_light は stop_gap より大きくする（壁上端より先にストッパーが当たるように）");
assert(z_sb > z_xt + 3, "LED スティックが XIAO に近すぎる（上面の配線の場所が無い）");
assert(lc_x1 + 1 < Ri, "ロードセルが底ケースに収まらない");
assert(fixed_len > 0 && moving_len > 0, "規格長さのネジが選べない");
assert(moving_len >= moving_lmin - eps && moving_len <= moving_lmax + eps,
       "可動端のネジ（moving_len_use）が、ねじ込み 1.5d 以上でネジ先がビームの下面から 0.5mm 以上沈む範囲にない（梁の厚さか座ぐりを直す）");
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
assert(boot_hole_x == boot_x && boot_hole_y == boot_y && boot_hole_off == 0 && boot_hole_offx == 0,
       "BOOT 穴の中心がボタンの中心と一致しない");
assert(boot_claw_gap >= 0.5 - eps, "BOOT 穴と奥の爪の距離が 0.5mm 未満");
assert(boot_post_gap >= 0.3 - eps, "BOOT 穴と奥の角の受けの距離が 0.3mm 未満");
assert(boot_stop_gap >= 0.3 - eps, "BOOT 穴と奥のストッパーの距離が 0.3mm 未満");
assert(xc_post_x0 >= xiao_btn_c + 1.5 + 0.3, "奥の角の受けがボタンに掛かる");
assert(xiao_ix - xc_post_x0 >= 1.2, "奥の角の受けが細すぎる");
assert(xc_claw_total_w >= 4.8 - eps, "奥の爪の合計幅が元の 2 本分より狭い");
assert(xc_claws[1][0] - xc_claws[0][1] >= 1.5, "奥の爪の間にアンテナ線を出すすき間が無い");
assert(max([for (r = xc_claws, x = r) abs(x)]) <= xiao_w / 2 - 3,
       "奥の爪が基板の長辺のキャスタレーションに近すぎる");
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
assert(drain_gap >= 1.0, "水抜き穴が台座・基板の受け・LED 台・ストッパーの真下に掛かる");
// HX711 の受け
assert(min(hx_clear) >= 0.2 && max(hx_clear) <= 0.4, "HX711 のポケットの片側すき間（X、LED 台の外面、-Y のガイド）が 0.2〜0.4mm でない");
assert(hx_lift >= elec_lift, "HX711 の基板の裏面が床に近すぎる（床を流れる水に触れる）");
assert(hx_under > hx_solder && hx_lift >= hx_under, "HX711 の穴の列の下と基板の中央の下に、基板の裏面から hx_under 以上の逃げが無い");
assert(hx_land_edge[0] >= hx_band_s && hx_land_edge[1] >= hx_band_l, "HX711 のランドが縁の帯に入る（穴の位置か帯の幅が不正）");
assert(hx_rest_rng[1] <= hx_band_l && hx_rest_rng[0] >= 0.5,
       "HX711 の長辺の下の支えが長辺の縁の帯からはみ出すか、基板が寄ったときに基板の下へ 0.5mm 以上入らない");
assert(hx_rest_solder_gap >= 0, "HX711 の長辺の下の支えが裏のはんだの山の範囲に掛かる");
assert(hx_claw_rng[1] <= hx_band_s && hx_claw_rng[0] >= 0.15,
       "HX711 の押さえと爪が短辺の縁の帯からはみ出すか、基板が寄ったときに縁に 0.15mm 以上掛からない");
assert(hx_parts_claw_gap >= 0 && hx_claw_land_gap >= 0.5, "HX711 の押さえと爪が部品と線の箱か、ランドに近すぎる");
assert(hx_claw_strain <= pla_strain_max, "HX711 の爪をたわませたときの根元ひずみが PLA の上限を超える（hx_lift を上げるか hx_claw_t を薄くする）");
assert(hx_claw_t >= 0.8 && hx_lip_t >= 3 * hx_claw_t, "HX711 の爪の板が薄すぎるか、押さえの柱が爪に対して細すぎる（爪の 3 倍以上の厚さで動かない押さえにする）");
assert(hx_claw_rail_gap >= 1.0, "HX711 の爪が長辺の下の支えに近すぎる（つながると爪がたわめない）");
assert(hx_guide_x + 1 <= hx_l / 2 - hx_claw_rng[1], "HX711 の -Y 側のガイドが長すぎる");
assert(hx_pocket_wall_gap >= 0.3, "HX711 の基板の -Y の角が外壁に近すぎる");
assert(hx_guide_t_min >= guide_t, "HX711 の -Y 側のガイドの両端が、外壁との間で guide_t より薄い");
assert(hx_claw_wall_gap >= 1.0, "HX711 の押さえか、たわませた爪が外壁に近すぎる");
assert(hx_claw_led_gap >= 1.0, "HX711 の押さえと爪が LED 台に近すぎる");
assert(hx_parts_ring_gap >= 1.0, "HX711 の部品と線の箱が、沈めた上フレームのリングに近すぎる");
// LED スティックの台
assert(led_hold_wall >= 1.6, "LED 台の壁が 1.6mm 未満");
assert(led_hold_in >= clr_move - eps, "LED 台と上フレームの梁の水平すき間が clr_move 未満");
assert(led_pad_gap >= 0.5, "LED 台の棚が、長さ方向に寄ったスティックの裏のパッドの範囲に近すぎる");
assert(len([for (i = concat(led_lip_i, led_claw_i)) if (i < 0 || i > led_n - 2) 1]) == 0, "LED スティックの押さえと爪の番号が LED の中間の範囲の外");
assert(led_claw_d <= led_free_e && led_claw - fit >= 0.15,
       "LED スティックの押さえと爪が、LED の中間の部品の無い縁の帯からはみ出すか、スティックが寄ったときに 0.15mm 以上掛からない");
assert(led_cap_gap >= 0.2, "LED スティックの押さえと爪が、長さ方向に寄ったスティックのコンデンサに近すぎる");
assert(led_chip_gap >= 1.0, "LED スティックの押さえと爪が LED に近すぎる");
assert(led_claw_strain <= pla_strain_max, "LED スティックの爪をたわませたときの根元ひずみが PLA の上限を超える（led_claw_flex を長くする）");
assert(led_claw_t >= 0.8, "LED スティックの爪の板が薄すぎる");
assert(led_claw_room >= 1.0, "LED スティックの爪の脇のすき間が台の端の壁に近すぎる");
assert(max([for (x = led_lip_x) abs(x)]) + led_claw_w / 2 <= led_hold_l / 2, "LED スティックの押さえが台の棚の範囲からはみ出す");
assert(max(led_claw_top, led_lip_top, led_stop_top) <= z_led_top + eps, "LED スティックの押さえ・爪・止めの上端が LED の上面より高い");
assert(led_zt - led_claw_flex >= floor_t + 1.0, "LED スティックの爪の根元が床に近すぎる");
assert(led_stop_z >= 0 && led_pcb_t - led_stop_z >= 1.0, "止めの橋がスティックの端面に 1mm 以上掛からない");
assert(led_ext_z(led_hold_l / 2, z_sb) >= floor_t + 1.0, "止めの橋まで伸ばした壁の下面が床に近すぎる");
assert(led_wire_room >= led_wire_d + 1.0, "パッドの範囲の下に、線を下へ出す空きが無い");
assert(led_end_led_gap >= 0.5, "止めの橋が端の LED に近すぎる");
// 上フレームの梁の、接着剤の逃げ
assert(z_glue_ceil - z_lct >= glue_h + stop_gap + glue_margin - eps, "接着剤の逃げの天井とビームの上面の距離が、盛り上がり + 沈み + 余裕より小さい");
assert(glue_hw - lc_w / 2 >= glue_h + stop_gap + glue_margin - eps, "接着剤の逃げの側面とビームの側面の距離が、盛り上がり + 沈み + 余裕より小さい");
assert(z_acr - z_glue_ceil >= 2.0, "接着剤の逃げの所に残る梁の天井が 2mm 未満");
assert(strip_w / 2 - glue_hw >= 1.2, "接着剤の逃げの両脇に残る梁の脚が 1.2mm 未満");
assert(glue_x[0] >= lc_x0 + lc_block - eps && glue_x[1] <= lc_x1 - lc_block + eps && glue_x[0] >= lc_x0 - chan_clear,
       "接着剤の範囲が、固定端か可動端の取付面に掛かる");
assert(glue_x[1] + 1 <= min(moving_holes) - cb_d(moving_m) / 2, "接着剤の逃げが可動端の座ぐりに近すぎる");
// バッテリー段
assert(battery_l > battery_w && battery_t > 0 && 2 * battery_corner_r < battery_w, "バッテリーの寸法が不正");
assert(battery_xy_clear >= 0.15 && battery_z_clear >= 0.7,
       "バッテリーのすき間が小さすぎる（片側 0.15、厚さ方向 0.7 以上。厚さ方向が足りないと印刷の誤差で底ケースの床を押し上げる）");
assert(tray_floor_t >= 1.2, "段の床が薄すぎる");
assert(tray_stop_r <= Rt - tray_wall_min + eps, "差し込み口と反対の角の壁が薄すぎる（バッテリーを中心へ寄せる）");
assert(battery_open_r <= Rt + eps, "差し込み口の側のバッテリーの角が上フレーム（φ117）からはみ出す");
assert(tray_end_window_w < battery_w - 2 * battery_corner_r - 2, "押し出し窓が広すぎてバッテリーが抜け落ちる");
// 押し出し窓の床の開口（バッテリーの下へ伸ばした部分）
assert(tray_end_window_w - 2 * tray_end_window_chamfer >= 20, "押し出し窓の床の開口が指より狭い（面取りの間で 20mm 以上）");
assert(tray_end_window_l >= 20 && end_window_u1 <= 0, "押し出し窓の床の開口のバッテリーの下への長さが不正（20mm 以上、室の中心まで）");
assert(2 * tray_end_window_chamfer < tray_floor_t, "押し出し窓の縁の面取りが段の床の厚さに対して大きすぎる");
assert((battery_inner_w - tray_end_window_w) / 2 >= 15, "押し出し窓の両脇に残る床が狭い（バッテリーを支えられない）");
assert(!battery_label_down || norm([max(0, led_u0 - end_window_u1),
         max(0, abs(led_v) - tray_end_window_w / 2 - tray_led_window_w / 2)]) >= 1.0, "押し出し窓が残量ランプの窓に近すぎる");
assert(latch_u_root - end_window_u1 >= 1.0, "押し出し窓が板ばねに近すぎる");
assert(battery_inner_w / 2 - tray_rib_h - tray_end_window_w / 2 >= 1.0, "押し出し窓がつぶれリブに近すぎる");
assert(len([for (p = drain_pts) if (rect_dist(tray_local(p), [-battery_inner_l / 2 - Rt, -tray_end_window_w / 2, end_window_u1, tray_end_window_w / 2])
         < tray_drain_d / 2 + 1) 1]) == 0, "水抜き穴が押し出し窓に掛かる");
assert(rect_dist(boot_local, [-battery_inner_l / 2 - Rt, -tray_end_window_w / 2, end_window_u1, tray_end_window_w / 2]) >= boot_hole_d / 2 + 1,
       "BOOT 穴が押し出し窓に近すぎる");
assert(rect_dist(tray_local([tray_b_x, boot_hole_y]), [-battery_inner_l / 2 - Rt, -tray_end_window_w / 2, end_window_u1, tray_end_window_w / 2]) >= 4,
       "段の裏の「B」が押し出し窓に近すぎる");
assert(tray_side_window_e[0] <= port_c - port_cut_w / 2 &&
       tray_side_window_e[1] >= max(battery_button_e[1] + 1, port_c + port_cut_w / 2),
       "側面の窓が充電口とボタンを含まない");
assert(side_u0 >= -battery_inner_l / 2 + 15, "側面の窓が長すぎてバッテリーを案内できない");
assert(battery_notch_w < battery_w / 2 && battery_cable_e < battery_w - battery_notch_w, "切り欠きかケーブルの出口の位置が不正");
assert(cable_need <= battery_cable_reach, "内蔵ケーブルが XIAO の USB-C 口に届かない");
assert(abs(tray_local(cable_b)[1]) <= battery_inner_w / 2 - battery_cable_d && tray_local(cable_b)[0] >= bu_end,
       "内蔵ケーブルが差し込み口の外を通る");
assert(plug_tip_l > plug_insert && plug_body_t <= usb_plug_h, "L 字プラグの寸法が不正");
assert(z_usb - plug_body_t / 2 >= 1, "L 字プラグが段に近すぎる");
assert(z_usb + plug_body_t / 2 + skirt_usb_clear <= z_skb - stop_gap + eps, "ストッパーまで沈めたスカートが L 字プラグに掛かる");
assert(floor_t - charge_relief_z >= 1.0, "充電プラグの逃げで底ケースの床が薄くなりすぎる");
assert(charge_relief_far >= port_c + charge_plug_w / 2 + tray_port_clear,
       "底ケースの裏の充電プラグの逃げの端が、充電プラグの外形の端に近すぎる（charge_relief_far が充電口の中心 + プラグの幅の半分 + tray_port_clear 未満）");
assert(len(drain_angles) >= 2, "水抜き穴は最低 2 個");
assert(len([for (p = drain_pts) if (in_tray_opening(p, tray_drain_d / 2 + 1)) 1]) == 0,
       "水抜き穴がバッテリー室・差し込み口・窓に掛かる");
// 位置決めリムと合わせ印
assert(tray_rim_clear >= 0.2, "リムと底ケースの外壁のすき間が 0.2mm 未満");
assert(tray_rim_t >= 1.2 && tray_rim_lead <= tray_rim_t - 0.6, "リムが薄すぎるか上端の面取りが大きすぎる");
assert(base_chamfer >= 0.6, "底ケースの下端の面取りが 0.6mm 未満（最初の層のはみ出しを逃がせない）");
assert(tray_rim_h + 1 <= z_skb - stop_gap, "ストッパーまで沈めたスカートが段の位置決めリムに近すぎる");
assert(align_mark_w >= 1.0 && align_mark_d > 0 && align_mark_h >= align_mark_d,
       "合わせ印の幅・深さ・高さが不正");
assert(wall_t - align_mark_d >= 1.6, "底ケースの合わせ印の奥に残る壁が 1.6mm 未満");
assert(tray_rim_t - align_mark_d >= 0.8, "リムの合わせ印が深すぎる");
assert(align_mark_base_z0 >= tray_rim_h + 0.2 && align_mark_base_z0 + align_mark_h + 1 <= z_skb - stop_gap,
       "底ケースの合わせ印がリムか沈めたスカートに近すぎる");
assert(!in_tray_opening(align_mark_p, align_mark_w / 2 + 0.5), "合わせ印が差し込み口か窓に掛かる");
assert(align_mark_screw_gap >= 1.0, "合わせ印が段の座ぐりに近すぎる");
assert(latch_engagement >= 1.4, "板ばねの爪の、浮いたバッテリーの端面に掛かる垂直な止め面が 1.4mm 未満");
assert(tray_latch_gap >= 0 && tray_latch_gap <= 0.1, "爪の垂直な止め面とバッテリーの端面のすき間（差し込み方向のガタ）は 0〜0.1mm");
assert(latch_strain <= pla_strain_max && latch_tip_strain <= pla_strain_max,
       "板ばねを爪の高さだけ押し下げたときの根元ひずみが PLA の上限を超える（tray_latch_flex を長くする）");
assert(tray_latch_ramp >= tray_latch_h, "板ばねの差し込み側の斜面が急すぎる");
assert(latch_tab >= 2.5, "板ばねの先が底ケースの壁の外に 2.5mm 以上出ない（指で押し下げられない）");
assert(latch_cable_gap >= 1.0, "板ばねが内蔵ケーブルの通り道に近すぎる");
assert(!battery_label_down || norm([max(0, latch_u_root - led_u1),
         max(0, abs(led_v - tray_latch_v) - tray_latch_w / 2 - tray_latch_slot - tray_led_window_w / 2)]) >= 1.0,
       "板ばねが残量ランプの窓に近すぎる");
assert(rect_dist(tray_local([tray_b_x, boot_hole_y]),
         [latch_u_root, tray_latch_v - tray_latch_w / 2 - tray_latch_slot, 2 * Rt, tray_latch_v + tray_latch_w / 2 + tray_latch_slot]) >= 3.0,
       "段の裏の「B」が板ばねに近すぎる");
assert(tray_latch_v - tray_latch_w / 2 >= -battery_w / 2 + battery_notch_w + 1 && tray_latch_v + tray_latch_w / 2 <= battery_w / 2 - 1,
       "板ばねの爪がバッテリーの端面（切り欠きの外）に掛からない");
assert(abs(boot_local[1] - tray_latch_v) >= tray_latch_w / 2 + tray_latch_slot + boot_hole_d / 2 + 0.5 ||
       boot_local[0] <= latch_u_root - boot_hole_d / 2 - 0.5, "BOOT 穴が板ばねに掛かる");
assert(!battery_label_down || abs(boot_local[1] - led_v) >= tray_led_window_w / 2 + boot_hole_d / 2 + 1 ||
       boot_local[0] < led_u0 - boot_hole_d / 2 - 1 || boot_local[0] > led_u1 + boot_hole_d / 2 + 1, "BOOT 穴が残量ランプの窓に掛かる");
assert(tray_rib_h >= 0.2 && tray_rib_h <= 0.3 && tray_rib_l > tray_rib_chamfer,
       "つぶれリブの突出量または面取り寸法が不正");
assert(tray_rib_z_h > 0 && tray_rib_interference > 0 && tray_rib_interference <= 0.2,
       "つぶれリブがバッテリーを軽くつぶして保持する寸法になっていない");
assert(tray_rib_u[0] + tray_rib_l / 2 <= side_u0 - 0.3,
       "差し込み口側のつぶれリブが側面の窓に掛かる");
assert(tray_rib_u[1] - tray_rib_l / 2 >= -battery_inner_l / 2 + battery_inner_r,
       "奥のつぶれリブがバッテリー室の角丸に掛かる");
// 段を留めるネジ
assert(len(tray_screw_pts) >= 3 && len(tray_screw_pts) <= 4, "段を留めるネジは 3 か 4 本");
assert(tray_screw_center_gap >= 5, "段を留めるネジが中心を囲まない（反時計回りの順で、隣り合うネジを結ぶ辺が中心から 5mm 以上離れること）");
assert(len([for (l = std_len) if (l == tray_screw_len) 1]) == 1, "段を留めるネジの長さが規格長さでない");
assert(tray_screw_hole >= tray_screw_d + 0.3 && tray_screw_cb_d >= tray_screw_head_d + 0.6, "段の通し穴か座ぐりがネジに対して小さい");
assert(tray_screw_seat_t - 2 * layer_h >= 1.2, "座ぐりの上に残る段の床（ブリッジの段を除く）が 1.2mm 未満");
assert(tray_screw_cb_k - tray_screw_head_k >= 0.5, "ネジの頭が段の裏面から 0.5mm 以上沈まない");
assert(screw_insert || tray_screw_bite >= 5, "ボス（床より上）へのねじ込みが 5mm 未満");
assert(!screw_insert || tray_screw_tip >= insert_l, "ネジ先がインサートの奥の端まで届かない");
assert(!screw_insert || tray_pilot_depth >= insert_l + 1, "インサートの下穴がインサートより 1mm 以上深くない");
assert(tray_screw_tip + tray_screw_tip_clear <= tray_pilot_depth + eps, "ネジ先が下穴の底に当たる（ボスを突き抜ける）");
assert(tray_screw_len >= tray_screw_lmin - eps && tray_screw_len <= tray_screw_lmax + eps, "段を留めるネジの長さが使える範囲の外");
assert(tray_boss_cap >= 0.8, "下穴の上に残るボスの天井が 0.8mm 未満");
assert(screw_insert || tray_boss_d >= 7, "ボスの外径が 7mm 未満");
assert((tray_boss_dd - tray_hole_d) / 2 >= 2.0, "ボスの下穴のまわりの肉厚が 2mm 未満");
assert(tray_pilot_wall >= 1.2, "下穴と底ケースの外面の間の肉が 1.2mm 未満");
assert(tray_screw_r_max + tray_screw_cb_d / 2 <= Rt - tray_foot_w, "段の座ぐりが段の外周に近すぎる");
assert(tray_boss_top + 1 <= min(z_tb, z_rb) - stop_gap, "ボスが沈めた上フレームに近すぎる");
assert(tray_screw_open_gap >= 1.2, "段の座ぐりとバッテリー室・差し込み口・窓・板ばねの間の壁が 1.2mm 未満");
assert(tray_screw_rim_gap >= 1.0, "段の座ぐりが位置決めリムに近すぎる");
assert(tray_screw_drain_gap >= 1.0 && tray_boss_drain_gap >= 1.0, "段の座ぐりかボスが水抜き穴に近すぎる");
assert(tray_screw_boot_gap >= 1.0 && tray_screw_b_gap >= 0, "段の座ぐりかボスが BOOT 穴か「B」に近すぎる");
assert(tray_screw_cable_gap >= 1.0 && tray_screw_plug_gap >= 1.0, "段の座ぐりかボスが内蔵ケーブルか L 字プラグに近すぎる");
assert(tray_boss_lc_dist >= tray_boss_lc_gap, "ボスがロードセルに近すぎる");
assert(tray_boss_parts_dist >= tray_wire_gap, "ボスと台座・LED 台・XIAO と HX711 の受けの間に配線の通り道が残らない");
assert(tray_pilot_m5_gap >= 1.0, "下穴が固定端の M5 ネジの座ぐりに近すぎる");
// 固定端のネジの抜き差し穴
assert(!lc_access || lc_access_d >= head_d(fixed_m) + 0.6, "固定端のネジの抜き差し穴が細すぎる（ネジの頭が通るよう、頭の径 + 0.6mm 以上）");
assert(!lc_access || lc_access_web >= 2.0, "固定端のネジの 2 つの抜き差し穴の間に残る床が 2mm 未満");
assert(!lc_access || lc_access_rib_gap >= 1.0, "固定端のネジの抜き差し穴がつぶれリブに近すぎる");
assert(!lc_access || lc_access_open_gap >= 1.0, "固定端のネジの抜き差し穴が押し出し窓・側面の窓・残量ランプの窓・板ばねに近すぎる");
assert(!lc_access || lc_access_screw_gap >= 1.0, "固定端のネジの抜き差し穴が段を留めるネジの座ぐりに近すぎる");
assert(!lc_access || lc_access_drain_gap >= 1.0, "固定端のネジの抜き差し穴が段の水抜き穴に近すぎる");
assert(!lc_access || (lc_access_boot_gap >= 1.0 && lc_access_b_gap >= 1.0), "固定端のネジの抜き差し穴が BOOT 穴か段の裏の「B」に近すぎる");
assert(!lc_access || len([for (ok = lc_access_cav_ok) if (!ok) 1]) == 0,
       "固定端のネジの抜き差し穴がバッテリー室の壁に半端に掛かる（室の中に収めるか、室から 1.2mm 以上離すか、室の壁へ 0.4mm 以上食い込ませる）");
assert(!lc_access || lc_access_edge_gap >= 0, "固定端のネジの抜き差し穴が底ケースの底面（下端の面取りの内側）からはみ出す");
// 中継基板
assert(len(hub_conn) == 3 && len([for (c = hub_conn) len(c[3])]) == 3 &&
       len(hub_conn[0][3]) != len(hub_conn[1][3]) && len(hub_conn[1][3]) != len(hub_conn[2][3]) && len(hub_conn[0][3]) != len(hub_conn[2][3]),
       "J1・J2・J3 の極数がそろっていて、差し間違えられる");
assert(len([for (c = hub_conn) if (c[2] < 1 || c[2] + len(c[3]) > hub_n[1] - 1 || c[1] < 0 || c[1] >= hub_n[0]) 1]) == 0,
       "ピンヘッダが基板の縁の行（溝に入る行）か、基板の外に掛かる");
assert(len([for (c = hub_conn) if (rev_bad(c) > 0) 1]) == 0, "逆向きに差すと、電源と GND が入れ替わるか、5V が 3.3V の端子に入るピンの並びがある");
assert(hub_lift >= hub_back + 0.5, "中継基板の裏のピンとはんだの山が床に近すぎる（裏面は床から 3.0mm 以上）");
assert(hub_lift >= 3.0, "中継基板の裏面が床から 3.0mm 未満");
assert(hub_room_ring_gap >= hub_room_clear - eps && hub_room_acr_gap >= hub_room_clear - eps,
       "中継基板のソケットと線の逃げが、沈めた上フレームのリングかアクリルに近すぎる（梁を厚くする）");
assert(hub_sock_strip_gap >= hub_room_clear - eps, "中継基板のソケットが、上フレームの梁の側面に近すぎる");
assert(hub_led_gap >= 0.5 - eps, "中継基板のソケットが、LED 台の +X の止めの橋に近すぎる");
assert(hub_lc_gap >= 1.0, "中継基板の受けの -Y の壁がロードセルの側面に近すぎる");
assert(hub_lip_overlap >= 0.15 - eps, "溝の天井の水平な所が、いちばん狭い基板に 0.15mm 以上掛からない");
assert(hub_jaw - hub_play >= 1.0, "溝の下の支えが、いちばん狭い基板に 1mm 以上掛からない");
assert(hub_pad_jaw_gap >= 0.2 - eps, "溝の下の支えが、裏のランドとはんだの山に近すぎる");
assert(hub_hdr_lip_gap >= 0.3, "溝の天井がピンヘッダの台に近すぎる");
assert(hub_det_strain <= pla_strain_max, "中継基板の抜け止めの橋をたわませたときの根元ひずみが PLA の上限を超える（hub_det_span を長くする）");
assert(hub_det_engage >= 0.25 - eps, "基板が溝の天井まで浮くと、抜け止めの突起の掛かりが 0.25mm 未満になる");
assert(hub_det_overlap >= 0.5, "基板が横へ寄ったときに、抜け止めの突起が基板の端の裏に 0.5mm 以上掛からない");
assert(hub_det_window >= hub_det_bump + 0.5, "抜け止めの橋の下に、橋がたわむ空きが足りない");
assert(hub_jaw_lo[1] - hub_jaw_lo[0] >= 0.5 - eps, "-Y 側の下の支えが細すぎる");
assert(hub_det_gap >= 0.5 - eps && hub_jaw_gap >= 0.5 - eps, "抜け止めの橋の両脇のすき間が 0.5mm 未満（0.4mm のノズルでは隣とつながり、橋がたわまない）");
assert(hub_det_x[0] - hub_det_post <= hub_x0 && hub_det_x[0] >= hub_x0, "抜け止めの橋の -X の柱が止めにつながらないか、基板の下に入る");
assert(hub_place_r <= Ri - 0.5, "中継基板を差し込み口の前に置く場所が外壁に近すぎる");
assert(max(norm([hub_box[2], hub_det_y[1]]), norm([hub_det_xc, hub_yhi + hub_wall_t]), norm([hub_det_xc + hub_entry_l, hub_yhi])) <= Ri - 1,
       "中継基板の受けが外壁に近すぎる");
// 線を留める溝と束
assert(len([for (c = clips) let (r = clip_rect(c)) if (rect_dist(c, [-Rb, -Rb, Rb, Rb]) > 0 || norm([max(abs(r[0]), abs(r[2])), max(abs(r[1]), abs(r[3]))]) > Ri + 3) 1]) == 0,
       "線を留める溝が底ケースの外にはみ出す");
assert(min([for (c = clips, p = tray_screw_pts) rect_dist(p, clip_rect(c))]) - tray_boss_dd / 2 >= 0.5, "線を留める溝が段を留めるネジのボスに近すぎる");
assert(rect_dist([boot_hole_x, boot_hole_y], corr_rect) > boot_hole_d && min([for (c = clips) rect_dist([boot_hole_x, boot_hole_y], clip_rect(c))]) >= boot_hole_d / 2 + 1,
       "線を留める溝が BOOT 穴に近すぎる");
assert(len([for (c = clips) let (r = clip_rect(c), top = floor_t + (len(c) > 4 ? c[4] : 0) + bt[c[3]] + 0.1 + clip_lip_b(c[3]) + 0.2)
         if (r[0] < lc_x1 && r[2] > lc_x0 && r[1] < lc_w / 2 && r[3] > -lc_w / 2 && top + 0.5 > z_lc - stop_gap) 1]) == 0,
       "ビームの下にある溝が、沈めたビームの下面に近すぎる");
assert(j3_end_gap >= 2.0, "J3 の線の束とロードセルの可動端の端面の間が 2mm 未満");
assert(j3_guard_x >= lc_x1 + 1.0 && j3_guard_wire_gap >= 1.0, "J3 の仕切りが可動端の端面か線の束に近すぎる");
assert(j3_guard_y[0] <= -lc_w / 2 - 0.3 && j3_guard_y[1] >= lc_w / 2 + 1.0, "J3 の仕切りが可動端の幅を覆わない");
assert(j3_guard_h >= bt[2] + 1.0 && floor_t + j3_guard_h <= z_tb - stop_gap - 1.0, "J3 の仕切りが線の束より低いか、沈めた上フレームの梁に近すぎる");
assert(j3_boss_gap >= 0.3 && j3_wall_gap >= 0.3, "J3 の線の束が段を留めるボスか外壁に近すぎる");
assert(j3_drain_floor_gap >= 0.3, "床に置く J3 の線の束が水抜き穴に掛かる（掛かる所は台付きの溝で浮かせる区間に入れる）");
assert(j3_raise >= drain_d / 2 + 0.5, "水抜き穴の上を渡る J3 の線の、床からの高さが足りない（穴の半径とたるみ 0.5mm 以上）");
assert(j3_raised_bad == 0 && len(j3_raised_clips) >= 2 && abs(min(j3_raised_t) - clip_l / 2) < eps && abs(max(j3_raised_t) - (j3_raised_l - clip_l / 2)) < eps,
       "J3 を浮かせる区間の両端に、区間と同じ向きの台付きの溝が無い");
assert((j3_floor[3] - j3_floor[2]) * j3_dir >= j3_ext - eps, "J3 の線が、台付きの溝を出てすぐに床へ下りる（束が台の角に掛かる）");
assert(clip_lip >= 0.2 && clip_lip <= 0.4 && ant_clip_lip >= 0.2 && ant_clip_lip <= 0.4, "溝の返しは 0.2〜0.4mm（押し込めて、指でつまめば抜ける量）");
// アンテナ
assert(z_sb + led_outer_top <= z_led_top - 0.2 + eps && led_outer_top >= led_lip, "アンテナを貼る壁の上端が LED の上面に近すぎる");
assert(ant_z0 >= floor_t + 0.3 && ant_z0 + ant_h <= z_sb + led_outer_top - 0.2 + eps &&
       ant_x0 >= -led_hold_l / 2 + 0.5 && ant_x0 + ant_l <= led_hold_l / 2 + eps - 0.5,
       "アンテナが LED 台の外面の平らな所（台の棚の範囲、床の上から外側の壁の上端まで）に収まらない");
assert(xiao_yb - 0.2 - 1.2 - (xiao_claw + fit) - (ant_face_y + ant_t) >= 0.5, "XIAO の奥の爪をたわませたときに、アンテナに近すぎる");
assert(ant_x0 + ant_root[0] <= xiao_x - xiao_w / 2 - fit - guide_t - 1.0 || ant_face_y + ant_root[2] <= xiao_yb - 0.2 - 1.2 - (xiao_claw + fit) - 0.5,
       "アンテナのケーブルの付け根（厚さ ant_root[2]）が XIAO の受けと奥の爪に近すぎる（付け根を XIAO の受けの横の外に置く）");
assert(ant_face_y - lc_w / 2 >= 5, "アンテナとロードセルが 5mm 以上離れない");
assert(ant_route <= ant_route_max && ant_route <= ant_cable_l - 10, "アンテナのケーブルの経路が長すぎる");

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
echo(str("可動端 M", moving_m, " ネジ長 ", moving_len, " mm（範囲 ", moving_lmin, "〜", moving_lmax, "、頭の下からビームの上面まで ", moving_grip,
         "、ねじ込み ", moving_bite, "、ネジ先からビームの下面まで ", moving_tip_gap, "）"));
echo(str("XIAO（裏返し）: USB 外殻の下面 ", z_xr, " 部品面 ", z_xb, " 上面 ", z_xt, " USB 中心 ", z_usb,
         " / BOOT ボタンと穴の中心 x=", boot_hole_x, " y=", boot_hole_y, "（φ", boot_hole_d, "）"));
echo(str("BOOT 穴の縁から: 奥の爪 ", boot_claw_gap, " / 角の受け ", boot_post_gap,
         " / 奥のストッパー ", boot_stop_gap, " mm / 奥の爪 ", xc_claws));
echo(str("z: HX711 の基板の裏面 ", z_hb, " USB 中心 ", z_usb, " ビーム下面 ", z_lc, " ビーム上面 ", z_lct, " 梁の下面 ", z_tb,
         " 壁上端 ", z_wall, " リング下面 ", z_rb, " LED 下面 ", z_sb, " LED 上面 ", z_led_top, " アクリル下面 ", z_acr));
echo(str("スティック中心 y=±", led_y, " / 梁の幅 ", strip_w, " / XIAO 端 y=", xiao_yf, " / HX711 中心 y=", hx_y));
echo(str("HX711: 基板 ", hx_l, " × ", hx_w, " × ", hx_pcb_t, " 中心 (", hx_x, ", ", hx_y, ") 裏面 z=", z_hb, " 部品面 z=", z_ht,
         " / ポケット x=", hx_x - hx_ix, "〜", hx_x + hx_ix, " y=", hx_y - hx_iy, "〜", hx_y + hx_iy, "（+Y は LED 台の外面）片側すき間 ", hx_clear,
         " / 長辺の下の支え: 縁から ", hx_rest, "（寄ったとき ", hx_rest_rng[0], "〜", hx_rest_rng[1], "）中央の下の逃げ ", hx_lift,
         " / -Y 側のガイド x=±", hx_guide_x, " 両端の厚さ ", hx_guide_t_min));
echo(str("HX711 の押さえ（-X）と爪（+X）: y=", [for (v = hx_claw_v) hx_y + v], " 幅 ", hx_claw_w, " 掛かり ", hx_claw,
         "（寄ったとき ", hx_claw_rng[0], "〜", hx_claw_rng[1], "）上端 押さえ z=", hx_lip_top, " 爪 z=", hx_claw_top,
         " / 爪 厚さ ", hx_claw_t, " 長さ ", hx_flex_l, " たわみ ", hx_claw_d, "（上端 ", hx_claw_top_d, "）根元ひずみ ", hx_claw_strain * 100, " %",
         " / すき間: ランド ", hx_claw_land_gap, " 部品の箱 ", hx_parts_claw_gap, " 支え ", hx_claw_rail_gap,
         " 外壁（角 ", hx_pocket_wall_gap, " 押さえと爪 ", hx_claw_wall_gap, "）LED 台 ", hx_claw_led_gap,
         " / 部品の箱と沈めたリング ", hx_parts_ring_gap));
echo(str("LED 台: スティック ", led_l, " × ", led_w, " 中心 y=±", led_y, " 下面 z=", z_sb, " 上面 z=", led_zt, " LED 上面 z=", z_led_top,
         " / 溝 幅 ", 2 * led_iw, "（片側すき間 ", fit, "）台の外面 y=±", led_y + led_ow, " 内面と梁 ", led_hold_in,
         " / 棚 x=±", led_hold_l / 2, "（寄ったスティックのパッドの範囲まで ", led_pad_gap, "）/ 止めの橋 内面 x=±", led_stop_x,
         " 厚さ ", led_stop_t, " z=", z_sb + led_stop_z, "〜", led_stop_top, "（端の LED まで ", led_end_led_gap,
         "）壁の下面 z=", led_ext_z(led_hold_l / 2, z_sb), "（x=±", led_hold_l / 2, "）〜", z_sb + led_stop_z, " / 線を下へ出す空き ", led_wire_room));
echo(str("LED 台の押さえ（外側）x=", led_lip_x, " 上端 z=", led_lip_top, " / 爪（内側）x=", led_claw_x, " 上端 z=", led_claw_top,
         " / 幅 ", led_claw_w, " 掛かり ", led_claw, "（寄ったとき ", led_claw - fit, "〜", led_claw_d, "）コンデンサまで ", led_cap_gap,
         " LED まで ", led_chip_gap, " / 爪 厚さ ", led_claw_t, " 長さ ", led_claw_flex, "（根元 z=", led_zt - led_claw_flex, "）たわみ ", led_claw_d,
         " 根元ひずみ ", led_claw_strain * 100, " %"));
echo(str("接着剤の逃げ: x=", glue_x[0], "〜", glue_x[1], " 天井 z=", z_glue_ceil, "（ビームの上面から ", z_glue_ceil - z_lct,
         "、接着剤の上面から沈めて ", z_glue_ceil - stop_gap - (z_lct + glue_h), "）半幅 ", glue_hw, "（ビームの側面から ", glue_hw - lc_w / 2,
         "）/ 残る天井 ", z_acr - z_glue_ceil, " 脚 ", strip_w / 2 - glue_hw, " / ほかの溝の天井 z=", z_lct + spacer));
echo(str("水抜き穴 φ", drain_d, " × ", len(drain_angles), " 中心の半径 ", drain_r, " 部品までの最小距離 ", drain_gap));
echo(str("バッテリー ", battery_l, " × ", battery_w, " × ", battery_t, " mm / ", battery_label_down ? "ラベル面を下" : "ラベル面を上",
         "、ケーブルの短辺を ", battery_angle, "° の向き（差し込み口）/ 室の中心 (", battery_x, ", ", battery_y, ")"));
echo(str("バッテリー段 φ", 2 * Rt, " × ", tray_h, " mm（刷る高さ ", tray_h + tray_rim_h, "）/ 全高 ", total_h_with_tray,
         " mm / 止めの角の壁 ", Rt - tray_stop_r, " / 差し込み口側のバッテリーの角の半径 ", battery_open_r));
echo(str("内蔵ケーブル: 経路 ", cable_len, " + プラグ本体 ", plug_body_l, " = ", cable_need, " / 届く距離 ", battery_cable_reach,
         "（余り ", battery_cable_reach - cable_need, "）/ プラグのケーブルは ", plug_side > 0 ? "+X" : "-X", " へ出る"));
echo(str("ケーブルの出口 ", cable_exit, " / 充電口の中心 ", battery_world(battery_l / 2 - port_c, battery_w / 2),
         " / ボタンの中心 ", battery_world(battery_l / 2 - (battery_button_e[0] + battery_button_e[1]) / 2, battery_w / 2),
         " / 残量ランプの窓の中心 ", battery_world((led_u0 + led_u1) / 2 - battery_seat, led_v)));
echo(str("側面の窓: 奥の角から ", tray_side_window_e[0], "〜", tray_side_window_e[1], "（", tray_world([side_u0, side_v0]), "〜", tray_world([side_u1, side_v0]),
         "）、バッテリーの側面の線から外を床ごと外周まで開ける / 充電口 ", battery_port_e[0], "〜", battery_port_e[1], "（中心 ", port_c,
         "）ボタン ", battery_button_e[0], "〜", battery_button_e[1],
         " / 充電プラグ（幅 ", charge_plug_w, "）は角から ", charge_plug_e[0], "〜", charge_plug_e[1],
         "、窓の端まで 角の側 ", charge_plug_e[0] - tray_side_window_e[0], " 反対側 ", tray_side_window_e[1] - charge_plug_e[1],
         " / 底ケースの逃げ: 角から ", charge_relief_far, " の所から外周まで、天井 z=", charge_relief_z, "、プラグの端まで ", charge_relief_far - charge_plug_e[1],
         " / 接地の外形の凸包の辺から中心まで ", side_foot_hull_r, "（外周の半径 ", Rt, "、辺の両端 ", side_foot_p[0], " ", side_foot_p[1], "）"));
echo(str("BOOT 穴とバッテリーの縁の距離 ", boot_battery_gap,
         boot_battery_gap < 0 ? "（バッテリーの下。バッテリーを抜いて押す）" : "（バッテリーを入れたまま押せる）"));
echo(str("位置決めリム: 内面 r=", rim_r0, "（底ケースとのすき間 ", tray_rim_clear, "）/ 厚さ ", tray_rim_t,
         " 高さ ", tray_rim_h, " 上端内側の面取り ", tray_rim_lead,
         " / 底ケースの下端の面取り ", base_chamfer));
echo(str("合わせ印: ", align_mark_angle, "° / 幅 ", align_mark_w, " 深さ ", align_mark_d, " 高さ ", align_mark_h,
         " / 底ケース側 z=", align_mark_base_z0, "〜", align_mark_base_z0 + align_mark_h,
         " 壁の残り ", wall_t - align_mark_d, " / 座ぐりまで ", align_mark_screw_gap));
echo(str("押し出し窓: 幅 ", tray_end_window_w, "（床の開口の面取りの間 ", tray_end_window_w - 2 * tray_end_window_chamfer,
         "）/ 床の開口は室の奥の端からバッテリーの下へ ", tray_end_window_l, "（u=", -battery_inner_l / 2, "〜", end_window_u1,
         "、y=", tray_world([-battery_inner_l / 2, 0])[1], "〜", tray_world([end_window_u1, 0])[1], "）"));
echo(str("バッテリー板ばね: 中心 v=", tray_latch_v, " 幅 ", tray_latch_w, " 厚さ ", tray_floor_t, " 根元から止め面 ", tray_latch_flex,
         " 根元から外周 ", latch_len, " / 爪の高さ ", tray_latch_h, "（止め面は垂直、バッテリーの端面とのすき間 ", tray_latch_gap,
         "）/ 実効掛かり ", latch_engagement, " / 根元ひずみ ", latch_strain * 100, " %（先を押したとき ", latch_tip_strain * 100,
         " %、先の下がり ", latch_tip_drop, "）/ 壁の外に出る長さ ", latch_tab, " / ケーブルまで ", latch_cable_gap,
         " / 根元の位置 y=", tray_world([latch_u_root, tray_latch_v])[1]));
echo(str("つぶれリブ: u=", tray_rib_u, " 左右各 2 本 / 突出 ", tray_rib_h,
         " / 横方向の合計つぶし代 ", tray_rib_interference, " / 高さ ", tray_rib_z_h));
echo(str("段を留めるネジ M", tray_screw_d, " × ", tray_screw_len, "（なべ小ねじ、頭 φ", tray_screw_head_d, " × ", tray_screw_head_k,
         "）", len(tray_screw_pts), " 本: 中心 ", tray_screw_pts, " / 向き ", [for (p = tray_screw_pts) atan2(p[1], p[0])],
         "° / 半径 ", [for (p = tray_screw_pts) norm(p)], " / 中心からネジを結ぶ辺まで ", tray_screw_center_gap));
echo(str("段: 通し穴 φ", tray_screw_hole, " 座ぐり φ", tray_screw_cb_d, " 深さ ", tray_screw_cb_k, "（裏面から）/ 座ぐりの上の床 ",
         tray_screw_seat_t, "（ブリッジの段を除いて ", tray_screw_seat_t - 2 * layer_h, "）/ 頭が裏面から沈む量 ", tray_screw_cb_k - tray_screw_head_k));
echo(str("底ケース: ", screw_insert ? "インサート用の下穴 φ" : "下穴 φ", tray_hole_d, " 深さ ", tray_pilot_depth,
         " / ボス φ", tray_boss_dd, " 上端 z=", tray_boss_top, "（床から ", tray_boss_top - floor_t, "）天井 ", tray_boss_cap,
         " / ネジ先 z=", tray_screw_tip, "（下穴の底まで ", tray_pilot_depth - tray_screw_tip, "）/ ねじ込み ボスへ ", tray_screw_bite,
         "、床とボスへ ", tray_screw_tip, screw_insert ? str("、インサートに ", tray_screw_bite_all) : "",
         " / 使える長さ ", tray_screw_lmin, "〜", tray_screw_lmax, "（規格長さで ", tray_screw_len_pick, "）"));
echo(str("ネジのすき間: 段の開口まで ", tray_screw_open_gap, " 位置決めリム ", tray_screw_rim_gap, " 水抜き穴（段）", tray_screw_drain_gap,
         "（底ケース）", tray_boss_drain_gap, " BOOT 穴 ", tray_screw_boot_gap, " ケーブル ", tray_screw_cable_gap,
         " L 字プラグ ", tray_screw_plug_gap, " / ボスとロードセル ", tray_boss_lc_dist, " ほかの台 ", tray_boss_parts_dist,
         " / 下穴と外面 ", tray_pilot_wall, " M5 の座ぐり ", tray_pilot_m5_gap));
echo(str("固定端のネジの抜き差し穴: ", !lc_access ? "なし" :
         str("φ", lc_access_d, "（ネジの頭 φ", head_d(fixed_m), " との差 ", lc_access_head_clear, "）中心 ", lc_access_pts,
             "（座ぐり φ", cb_d(fixed_m), " と同じ中心）/ 穴の間の床 ", lc_access_web, " / ", lc_access_cav_txt,
             " / すき間: つぶれリブ ", lc_access_rib_gap, " 窓・開口・板ばね ", lc_access_open_gap, " 段の座ぐり ", lc_access_screw_gap,
             " 水抜き穴 ", lc_access_drain_gap, " BOOT 穴 ", lc_access_boot_gap, " 「B」 ", lc_access_b_gap,
             "（最小 ", lc_access_min_gap, "）/ 底面の縁まで ", lc_access_edge_gap)));
echo(str("中継基板: ", hub_n[0], " 穴 × ", hub_n[1], " 穴（", hub_l, " × ", hub_n[1] * hub_pitch, "、溝に入る 2 辺を幅 ", hub_w, " ±", hub_w_tol,
         " に仕上げる）/ x=", hub_x0, "〜", hub_x1, " y=", hub_yc - hub_w / 2, "〜", hub_yc + hub_w / 2, " 裏面 z=", hub_zb, " 上面 z=", hub_zt,
         " / 列の X ", hub_col_x, " 行の Y ", hub_row_y));
echo(str("中継基板のコネクタ: ", [for (c = hub_conn) str(c[0], " ", len(c[3]), " 極（x=", hub_col_x[c[1]], " y=", conn_y0(c), "〜", conn_y1(c), "）", c[3])],
         " / ソケットの上端 z=", hub_sock_top, " 線の逃げの上端 z=", hub_room_top,
         " / すき間: 沈めたリング ", hub_room_ring_gap, " 沈めたアクリル ", hub_room_acr_gap, " 上フレームの梁の側面 ", hub_sock_strip_gap,
         " LED 台の止めの橋 ", hub_led_gap));
echo(str("中継基板の受け: 溝の底 y=", hub_ylo, " と ", hub_yhi, "（基板の縁と溝の底 0〜", hub_play, "）天井 z=", hub_zc, "（水平な所の掛かり ",
         hub_lip_overlap, "〜", hub_lip_flat, "）下の支え 溝の底から ", hub_jaw, "（はんだまで ", hub_pad_jaw_gap, "）天井と台 ", hub_hdr_lip_gap,
         " / 止め x=", hub_x0 - hub_stop_t, "〜", hub_x0, " / -Y の壁とロードセル ", hub_lc_gap, " / 置く所の角の半径 ", hub_place_r));
echo(str("中継基板の抜け止め: 橋 x=", hub_det_x[0], "〜", hub_det_x[1], " y=", hub_det_y[0], "〜", hub_det_y[1], " 厚さ ", hub_det_h,
         " 上面 z=", hub_zbt, "（下の空き ", hub_det_window, "）/ 突起 止め面 x=", hub_det_xc, " 高さ（基板の裏面から）", hub_det_bump,
         " 浮いたときの掛かり ", hub_det_engage, " 横の掛かり ", hub_det_overlap, " / 根元ひずみ ", hub_det_strain * 100, " %"));
echo(str("線の束の長さ（コネクタからいちばん遠いはんだ付け点まで）: J1 ", j1_len, " J2 ", j2_len, " J3 ", j3_len,
         " / LED 1→2 ", led12_len, " / ロードセル ", lc_len, " / アンテナのケーブルの経路 ", ant_route, "（長さ ", ant_cable_l, "）"));
echo(str("線を留める溝 ", len(clips) + 1, " か所: ", [for (c = clips) [c[0], c[1]]], " と固定端の外 x=", corr_x[4], "〜", corr_x[0], " y=", corr_rect[1], "〜", corr_rect[3]));
echo(str("J3 の経路（床）: ", j3_floor, " / 床へ下ろす所 ", j3_floor[0], "（ソケットの上 z=", j3_z, "）/ 台で浮かせる区間 ", j3_floor[1], "〜", j3_floor[2],
         "（線の下面は床から ", j3_raise, "、渡る水抜き穴 ", j3_raised_drains, "°）/ すき間: 可動端の端面 ", j3_end_gap, " 仕切り ", j3_guard_wire_gap,
         " 床に置く所と水抜き穴 ", j3_drain_floor_gap, " 段のボス ", j3_boss_gap, " 外壁 ", j3_wall_gap));
echo(str("J3 の仕切り: x=", j3_guard_x, "〜", j3_guard_x + j3_guard_t, " y=", j3_guard_y[0], "〜", j3_guard_y[1], " 床から高さ ", j3_guard_h,
         "（上端 z=", floor_t + j3_guard_h, "、可動端の端面から ", j3_guard_x - lc_x1, "、段のボスまで ", tray_boss_parts_dist, "）"));
echo(str("アンテナ: x=", ant_x0, "〜", ant_x0 + ant_l, " z=", ant_z0, "〜", ant_z0 + ant_h, " 面 y=", ant_face_y, "（LED 台の外面 z=", floor_t, "〜", z_sb + led_outer_top,
         "、LED 上面 ", z_led_top, "）/ 爪とのすき間 ", xiao_yb - 0.2 - 1.2 - (xiao_claw + fit) - (ant_face_y + ant_t), " / ロードセルまで ", ant_face_y - lc_w / 2));

// ================================================================
// 底ケース
// ================================================================
module base(stops = true) {
  bch = base_chamfer;  // 底の外周の面取り
  difference() {
    union() {
      rotate_extrude($fn = fn_l)
        polygon([[0, 0], [Rb - bch, 0], [Rb, bch], [Rb, z_wall], [Ri, z_wall], [Ri, floor_t], [0, floor_t]]);
      intersection() {
        cylinder(r = Ri + wall_t / 2, h = z_top, $fn = fn_l);
        union() {
          pedestal();
          if (stops) { beam_stop(); ring_stops(); }
          translate([0, led_y, 0]) led_holder(floor_t, z_sb, led_outer_top);
          translate([0, -led_y, 0]) mirror([0, 1, 0]) led_holder(floor_t, z_sb);
          translate([xiao_x, 0, 0]) xiao_cradle(floor_t, xiao_yf, 4);
          translate([hx_x, hx_y, 0]) hx_cradle(floor_t, Rb, eps);
          tray_screw_bosses();
          hub_holder();
          j3_guard();
          wire_clips();
        }
      }
    }
    for (x = fixed_holes) translate([x, 0, 0]) screw_cut_from_bottom(fixed_m, z_lc);
    usb_cut();
    drain_holes();
    translate([xiao_x, 0, 0]) boot_cut(floor_t, xiao_yf);
    charge_plug_relief();
    plug_body_relief();
    base_alignment_mark_cut();
    tray_screw_pilots();
  }
}

// 段を留めるネジのボス。床と一体の円柱で、壁の近くのものは壁につながる
module tray_screw_bosses() {
  for (p = tray_screw_pts) translate([p[0], p[1], 0]) cylinder(d = tray_boss_dd, h = tray_boss_top);
}

// ボスの下穴（インサートを使うときはインサートの穴）。底面から入り、上は貫通させない（天井は小さなブリッジ）
module tray_screw_pilots() {
  for (p = tray_screw_pts) translate([p[0], p[1], -1]) cylinder(d = tray_hole_d, h = tray_pilot_depth + 1);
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

// LED スティックの台。原点はスティックの中心（XY）。+Y 側の台の向きで作り、-Y 側は鏡映しにする（局所の +Y が外側、-Y がビームの側）。
// z0 は床（試し刷りでは板）の上面、zsb はスティックの下面。
//   箱（x=±led_hold_l/2）: 中が空洞で、上の棚にスティックの長辺の縁が載り、溝の壁で横の位置が決まる。棚は裏のパッドの範囲に掛からない
//   止めの橋（両端）    : 横の壁を棚の端から伸ばし（下面は 45°）、その先を橋でつなぐ。橋はスティックの端面を受け、下は開いている
//   外側の押さえ        : 外側の壁の上の動かない押さえ。下面の 45° で基板の外側の長辺の上の角を押さえる
//   内側の爪            : 内側の壁を両脇のすき間で切り離した、床から立つ板の先。ビームの側へ倒れてたわみ、内側の長辺の上の角を押さえる
// 押さえと爪は LED と LED の中間の縁だけに掛かる。下面の 45°、棚の 45°、壁の下面の 45° と橋で、サポートなしで刷れる。
module led_holder(z0, zsb, outer_top = led_lip) {   // outer_top: 外側の壁の上端の、スティックの下面からの高さ（アンテナを貼る台だけ高くする）
  hl = led_hold_l / 2;
  iw = led_iw;
  ow = led_ow;
  zt = zsb + led_pcb_t;               // 基板の上面
  zw = zsb + led_lip;                 // 溝の壁の上端
  zr = zt - led_claw_flex;            // 爪の根元
  zs = zsb + led_stop_z;              // 止めの橋の下面
  c = led_claw;
  f = fit;
  e = led_w / 2 - c;                  // 押さえと爪の先（スティックが中央にあるとき、縁から c 内側）
  lip_top = zt + (led_lip_top - led_zt);      // 押さえ・爪・止めの橋の上端（基板の上面から本体と同じ高さ）
  claw_top = zt + (led_claw_top - led_zt);
  stop_top = zt + (led_stop_top - led_zt);
  difference() {
    union() {
      // 棚の範囲の箱
      difference() {
        translate([-hl, -ow, 0]) cube([2 * hl, 2 * ow, zw]);
        translate([-hl - 1, -iw, zsb]) cube([2 * hl + 2, 2 * iw, zw]);
        hull() {
          translate([-hl + led_hold_wall, -iw, z0]) cube([2 * hl - 2 * led_hold_wall, 2 * iw, max(eps, zsb - led_ledge - z0)]);
          translate([-hl + led_hold_wall, -iw + led_ledge, z0]) cube([2 * hl - 2 * led_hold_wall, 2 * iw - 2 * led_ledge, zsb - z0 + eps]);
        }
      }
      // 外側の壁を上へ伸ばす（外面にアンテナを貼る台）
      if (outer_top > led_lip) translate([-hl, iw, 0]) cube([2 * hl, ow - iw, zsb + outer_top]);
      // 両端: 横の壁を止めの橋まで伸ばす（下面は 45° で上がる）。橋は両側の壁をつなぐ
      for (m = [0, 1]) mirror([m, 0, 0]) {
        for (y = [iw, -ow]) translate([0, y + led_hold_wall, 0]) rotate([90, 0, 0]) linear_extrude(led_hold_wall)
          polygon([[hl - eps, led_ext_z(hl - eps, zsb)], [led_fx, zs], [led_fx, zw], [hl - eps, zw]]);
        translate([led_stop_x, -ow, zs]) cube([led_stop_t, 2 * ow, stop_top - zs]);
      }
      // 外側の押さえ（動かない）
      for (x = led_lip_x) translate([x - led_claw_w / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(led_claw_w)
        polygon([[ow, zw - 1], [iw, zw - 1], [iw, zt - f], [e, zt + c], [e, lip_top], [ow, lip_top]]);
    }
    // 内側の爪の両脇のすき間と、板の外側（板を壁より薄くする分）。棚も切り離す
    for (x = led_claw_x)
      translate([x - led_claw_w / 2 - led_claw_slot, -ow - 1, zr]) cube([led_claw_w + 2 * led_claw_slot, ow + 1 - (iw - led_ledge - 0.5), zw]);
  }
  // 内側の爪（根元は壁の zr の高さ）
  for (x = led_claw_x) translate([x - led_claw_w / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(led_claw_w)
    polygon([[-(iw + led_claw_t), zr - eps], [-iw, zr - eps], [-iw, zt - f], [-e, zt + c], [-e, zt + c + 0.2],
             [-iw, claw_top], [-(iw + led_claw_t), claw_top]]);
}

// XIAO の受け。XIAO は部品面を下に裏返し、USB を +Y に向ける。X は基板の中心線から。
// z0 は床（または試し刷りの板）の上面、yf は基板の USB 側の端、reach は USB 側の押さえを壁へつなげる長さ。
//   USB-C 口の外殻の下の台  : 基板の USB 側を支える
//   奥の角の受け             : 部品とピンの無い奥の 2 隅の下面を支える
//   横のガイド・奥のストッパー: 横と奥の位置を決め、USB を差す力を受ける（基板の上面より 0.3mm 低い）
//   USB 側の押さえ（2 か所） : 壁から張り出し、下面の 45° で基板の USB 側の上の角を押さえる
//   奥の爪（2 か所）         : RESET 側と中央寄りのたわむ爪で、基板の奥の上の角を押さえる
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
    // USB 側の押さえ
    translate([xc_lip[0], 0, 0]) rotate([90, 0, 90]) linear_extrude(xc_lip[1] - xc_lip[0]) polygon([
      [yf - c, zt + c], [yf + reach, zt - reach], [yf + reach, zt + c + 0.9], [yf - c, zt + c + 0.9]]);
  }
  // 奥の爪（-Y へたわむ片持ちの板）。BOOT 穴を避け、RESET 側と中央寄りに置く
  for (r = xc_claws)
    translate([r[0], 0, 0]) rotate([90, 0, 90]) linear_extrude(r[1] - r[0]) polygon([
      [yh - 1.2, 0], [yh, 0], [yh, zt - 0.2], [yb + c, zt + c], [yb + c, zt + c + 0.3],
      [yh, zt + c + 0.3 + (yb + c - yh)], [yh - 1.2, zt + c + 0.3 + (yb + c - yh)]]);
  // USB-C 口の外殻の下の台
  translate([-(xiao_usb_w / 2 - 0.5), yf + xiao_usb_out - xiao_usb_l + 0.3, 0])
    cube([xiao_usb_w - 1, xiao_usb_l - xiao_usb_out - 0.5, zr]);
}

// 床の BOOT 穴と、床の裏の「B」の刻印（下から見て読める向き）。th は床（板）の厚さ、yf は基板の USB 側の端
module boot_cut(th, yf) {
  hx = boot_hole_c;
  hy = yf - xiao_l + xiao_btn_e + boot_hole_off;
  translate([hx, hy, -1]) cylinder(d = boot_hole_d, h = th + 2);
  translate([hx - boot_hole_d / 2 - 3.0, hy, -1]) mirror([1, 0, 0])
    linear_extrude(1 + 0.6) text("B", size = 5, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
}

// HX711 の受け。原点は基板の中心（XY）、z0 は床（試し刷りでは板）の上面。基板は部品面を上にし、長辺を X に、CN2・CN3 を -X に向ける。
// ym は -Y 側の支えとガイドをポケットから外へ伸ばす長さ（底ケースでは外壁につなげる）。yp は +Y 側の支えを外へ伸ばす長さで、
// 底ケースでは eps（LED 台の外面につなげ、その面で +Y の位置を決める）、試し刷りでは guide_t（+Y 側にもガイドを立てる）。
//   長辺の下の支え（±Y の 2 本） : 長辺の縁の帯の下だけで基板を支える。穴の列の下と基板の中央の下は床まで空く
//   -Y 側のガイド                : 中央寄り（x=±hx_guide_x）だけ。外壁につながり、上端は基板の上面より 0.3mm 低い
//   -X の押さえ（2 か所）        : 動かない柱。下面の 45° で、基板の -X の短辺の上の角を押さえる
//   +X の爪（2 か所）            : 床から立つ板が +X へ倒れてたわむ。下面の 45° で +X の短辺の上の角を押さえ、上面の 45° で基板を受け入れる
// 押さえと爪は短辺の縁の帯だけに掛かり、ランドと部品に触れない。両端の上は開いていて、線は基板の上から外へ出る。
// 押さえと爪の下面は 45° なのでサポートなしで刷れる。
module hx_cradle(z0, ym, yp) {
  a = hx_l / 2;
  b = hx_w / 2;
  zb = z0 + hx_lift;                  // 基板の裏面
  zt = zb + hx_pcb_t;                 // 基板の部品面
  c = hx_claw;
  f = fit;
  hg = zt - 0.3;                      // ガイドの上端
  // 長辺の下の支え
  translate([-hx_ix, b - hx_rest, 0]) cube([2 * hx_ix, hx_rest + f + yp, zb]);
  translate([-hx_ix, -hx_iy - ym, 0]) cube([2 * hx_ix, ym + f + hx_rest, zb]);
  // ガイド
  translate([-hx_guide_x, -hx_iy - ym, 0]) cube([2 * hx_guide_x, ym, hg]);
  if (yp > eps) translate([-hx_guide_x, hx_iy, 0]) cube([2 * hx_guide_x, yp, hg]);
  for (v = hx_claw_v) translate([0, v + hx_claw_w / 2, 0]) rotate([90, 0, 0]) linear_extrude(hx_claw_w) {
    // -X の押さえ
    polygon([[-hx_ox0, 0], [-hx_ix, 0], [-hx_ix, zt - f], [-a + c, zt + c], [-a + c, zt + c + 0.9], [-hx_ox0, zt + c + 0.9]]);
    // +X の爪
    polygon([[hx_ox1, 0], [hx_ix, 0], [hx_ix, zt - f], [a - c, zt + c], [a - c, zt + c + 0.3],
             [hx_ix, zt + 2 * c + f + 0.3], [hx_ox1, zt + 2 * c + f + 0.3]]);
  }
}

// 中継基板の受け（組立座標。床の上面は floor_t）。基板の ±Y の 2 辺を溝に入れ、+X から -X へ滑らせて -X の止めに当てる。
//   溝         : 外側の壁と天井（上の押さえ）と下の支え。天井は溝の底から hub_lip_flat まで水平で、先は 45° に上がる。
//                天井の +X の端は 45° に面取りして、基板の -X の端を入れやすくする
//   -X の止め  : 基板の -X の端を受ける
//   抜け止め   : -Y の溝の底に沿う細い橋。両端の柱で支え、上に突起がある。突起の -X の面は垂直で、差し込んだ基板の +X の端の裏の角を止める。
//                +X の面は斜面で、差すときは基板の裏に押されて橋がたわむ。外すときは突起を上から押し下げて基板を +X へ引き出す
//   置く所     : +Y の下の支えを差し込み口の外へ hub_entry_l だけ伸ばす（基板を置いてから -X へ押す）
// 天井の下面は水平な所が 0.8mm 張り出すだけで、先は 45°。橋は両端の柱の間をブリッジで刷る。サポートなしで刷れる。
module hub_holder() {
  x0 = hub_x0;
  xe = hub_det_xc;                    // 溝の入口（突起の止め面と同じ X）
  zl = hub_zc + hub_lip_t;            // 壁と天井の上端
  rise = hub_lip - hub_lip_flat;      // 天井の 45° の部分の高さ
  difference() {
    union() {
      // -X の止め（上端は基板の上面より 0.2 低い。縁の列のピンヘッダの台に触れない）
      translate([x0 - hub_stop_t, hub_ylo - hub_wall_t, 0]) cube([hub_stop_t, hub_yhi - hub_ylo + 2 * hub_wall_t, hub_zt - 0.2]);
      for (s = [-1, 1]) {
        yb = s > 0 ? hub_yhi : hub_ylo;
        // 外側の壁
        translate([x0 - hub_stop_t, s > 0 ? yb : yb - hub_wall_t, 0]) cube([xe - x0 + hub_stop_t, hub_wall_t, zl]);
        // 天井
        translate([x0 - eps, 0, 0]) rotate([90, 0, 90]) linear_extrude(xe - x0 + eps) polygon([
          [yb, hub_zc], [yb - s * hub_lip_flat, hub_zc], [yb - s * hub_lip, hub_zc + rise], [yb - s * hub_lip, zl], [yb + s * eps, zl], [yb + s * eps, hub_zc]]);
      }
      // +Y の下の支え（差し込み口の外へ伸ばす）
      translate([x0 - eps, hub_yhi - hub_jaw, 0]) cube([xe + hub_entry_l - x0 + eps, hub_jaw + eps, hub_zb]);
      // -Y の下の支え（橋の内側）
      translate([x0 - eps, hub_jaw_lo[0], 0]) cube([xe - x0 + eps, hub_jaw_lo[1] - hub_jaw_lo[0], hub_zb]);
      // 抜け止めの橋と両端の柱
      translate([hub_det_x[0] - eps, hub_det_y[0], hub_zbt - hub_det_h]) cube([hub_det_span + 2 * eps, hub_det_w, hub_det_h]);
      for (x = [hub_det_x[0] - hub_det_post, hub_det_x[1]]) translate([x, hub_det_y[0], 0]) cube([hub_det_post, hub_det_w, hub_zbt]);
      // 突起
      translate([0, hub_det_y[1], 0]) rotate([90, 0, 0]) linear_extrude(hub_det_w) polygon([
        [hub_det_xc, hub_zbt - eps], [hub_det_xc, hub_zb + hub_det_bump], [hub_det_xc + hub_det_top, hub_zb + hub_det_bump],
        [hub_det_xc + hub_det_top + hub_det_ramp, hub_zbt - eps]]);
    }
    // 天井の +X の端の面取り（入口を広げる）
    translate([0, hub_yhi + hub_wall_t + 1, 0]) rotate([90, 0, 0]) linear_extrude(hub_yhi - hub_ylo + 2 * hub_wall_t + 2) polygon([
      [xe - 1.0, hub_zc - eps], [xe + 1, hub_zc - eps], [xe + 1, hub_zc + 2.0]]);
  }
}

// 線を留める溝（床から立つ 2 枚の壁。上端に内側へ返し（clip_lip_b）が出ていて、下面は 45°）。c = [x, y, 線の向き, 束, 台の高さ]
// 台の高さ（5 番目の値）があれば、溝の底を床からその高さの台で上げ、線を床から浮かせる（水抜き穴の上を渡る所の両端）
module wire_clip(c) {
  iw = clip_iw(c[3]);
  lip = clip_lip_b(c[3]);
  t = bt[c[3]];
  r = len(c) > 4 ? c[4] : 0;
  h = r + t + 0.1 + lip + 0.2;
  translate([c[0], c[1], floor_t - eps]) rotate([0, 0, c[2]]) rotate([90, 0, 90]) linear_extrude(clip_l, center = true) {
    for (s = [-1, 1]) polygon([[s * iw / 2, 0], [s * (iw / 2 + clip_wall), 0], [s * (iw / 2 + clip_wall), h + eps],
      [s * (iw / 2 - lip), h + eps], [s * (iw / 2 - lip), r + t + 0.1 + lip], [s * iw / 2, r + t + 0.1]]);
    if (r > 0) translate([-iw / 2 - eps, 0]) square([iw + 2 * eps, r + eps]);
  }
}
// 固定端の外で、ロードセルの線（台座の側）と LED 1→2 の線（外側）を並べて留める溝。ロードセル側の溝の +X の壁は台座の -X の面
module corridor_clip() {
  tl = bt[4];
  td = bt[3];
  h = max(td, tl) + 0.1 + clip_lip + 0.2;   // 壁の上端は高いほうの束の返しの上
  translate([0, corr_clip_y + clip_l / 2, floor_t - eps]) rotate([90, 0, 0]) linear_extrude(clip_l) {
    polygon([[corr_x[2], 0], [corr_x[1], 0], [corr_x[1], tl + 0.1], [corr_x[1] + clip_lip, tl + 0.1 + clip_lip], [corr_x[1] + clip_lip, h + eps],
             [corr_x[2] - clip_lip, h + eps], [corr_x[2] - clip_lip, td + 0.1 + clip_lip], [corr_x[2], td + 0.1]]);
    polygon([[corr_x[4], 0], [corr_x[3], 0], [corr_x[3], td + 0.1], [corr_x[3] + clip_lip, td + 0.1 + clip_lip], [corr_x[3] + clip_lip, h + eps],
             [corr_x[4], h + eps]]);
  }
}
module wire_clips() {
  for (c = clips) wire_clip(c);
  corridor_clip();
}

// ロードセルの可動端の外の低い仕切り。J3 の束が溝から外れて床の上で動いても、可動端の下へ入りにくくする
module j3_guard() {
  translate([j3_guard_x, j3_guard_y[0], floor_t - eps])
    cube([j3_guard_t, j3_guard_y[1] - j3_guard_y[0], j3_guard_h + eps]);
}

// 座ぐり付きのネジ穴（座ぐりの口が z=0、穴が +z へ）。座ぐりの天井は 2 段のブリッジで刷れる形にする
module screw_cut_from_bottom(m, h) {
  counterbore_cut(hole_d(m), cb_d(m), cb_k(m), h);
}
// 穴径 hd、座ぐり径 cd、座ぐり深さ ck、穴の長さ h
module counterbore_cut(hd, cd, ck, h) {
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

// 回りの位置を合わせる縦の刻み。上端は深さと同じ 45° の斜面にして、底面を下にサポートなしで刷れる
module base_alignment_mark_cut() {
  rotate([0, 0, align_mark_angle - align_mark_base_a / 2])
    rotate_extrude(angle = align_mark_base_a, $fn = fn_l) polygon([
      [Rb - align_mark_d, align_mark_base_z0], [Rb + 1, align_mark_base_z0],
      [Rb + 1, align_mark_base_z0 + align_mark_h + 1], [Rb - align_mark_d, align_mark_base_z0 + align_mark_h - align_mark_d]]);
}

// 底ケースの裏の、充電プラグの逃げ（プラグの外形がバッテリーの厚さより厚い分）。バッテリーの側面の線から外の、
// 奥の角から charge_relief_far の所から側面の窓の角の側の端まで。角の側は底ケースの外周まで開く
module charge_plug_relief() {
  tray_frame() translate([bu_end - charge_relief_far, side_v0, -1])
    cube([side_u1 - (bu_end - charge_relief_far), Rt, charge_relief_z + 1]);
}

// USB 切り欠きのまわりの外壁を、L 字プラグの本体の面より 0.4 だけ引っ込める
module plug_body_relief() {
  y0 = plug_front_y - 0.4;
  translate([plug_x0 - 1, y0, z_usb - plug_body_t / 2 - 0.5]) cube([plug_body_l + 2, Rb + 1 - y0, plug_body_t + 1]);
}

// ================================================================
// バッテリー段。組立では底ケースの下面が z=0 で、段は -Z へ伸びる。底ケースの床がバッテリー室の天井になる。
// STL は床を下に寝かせる。バッテリー室は上が開いているので、長いブリッジもサポートも要らない。
// ================================================================
module rounded_rect_2d(l, w, r) {   // 中心が原点、l が X
  hull() for (x = [-l / 2 + r, l / 2 - r], y = [-w / 2 + r, w / 2 - r]) translate([x, y]) circle(r = r);
}

// バッテリー室の局所座標（u が X、ラベル面を上にして見た左が Y）に置く。XY だけを動かす
module tray_frame() {
  translate([battery_x, battery_y, 0]) rotate([0, 0, battery_angle])
    if (battery_label_down) mirror([0, 1, 0]) children(); else children();
}

// 段の外形。上面は底ケースの外周から外へ下がる
module tray_body() {
  rotate_extrude($fn = fn_l) polygon([[0, -tray_h], [Rt, -tray_h], [Rt, -tray_rim_drop], [Rb, 0], [0, 0]]);
}

// 底ケースの下端を囲む位置決めリム。差し込み口と窓の所だけ、後の差分で開く
module tray_rim() {
  rotate_extrude($fn = fn_l) rim_profile(rim_r1, tray_rim_h, tray_rim_lead);
}

// リムの断面（r-z）。内面は rim_r0、外面は ro、上端は h で、上端の内側を c だけ 45° に面取りする。下端は段の下面
module rim_profile(ro, h, c) {
  polygon([[rim_r0, -tray_h], [ro, -tray_h], [ro, h], [rim_r0 + c, h], [rim_r0, h - c]]);
}

// リム外面の上端に開いた合わせ印。底ケースの刻みと同じ向きで、印刷時に天井ができない
module tray_alignment_mark_cut() {
  rotate([0, 0, align_mark_angle - align_mark_rim_a / 2])
    rotate_extrude(angle = align_mark_rim_a, $fn = fn_l) polygon([
      [rim_r1 - align_mark_d, tray_rim_h - align_mark_h], [rim_r1 + 1, tray_rim_h - align_mark_h],
      [rim_r1 + 1, tray_rim_h + 1], [rim_r1 - align_mark_d, tray_rim_h + 1]]);
}

// バッテリー室と、ケーブルの短辺の側の差し込み口（外周まで開く。床は残す）。リムも同じ所で切る
module tray_cavity() {
  translate([0, 0, -tray_slot_h]) linear_extrude(tray_slot_h + tray_rim_h + 1) tray_frame() {
    rounded_rect_2d(battery_inner_l, battery_inner_w, battery_inner_r);
    translate([0, -battery_inner_w / 2]) square([2 * Rt, battery_inner_w]);
  }
}

module tray_windows() {
  tray_frame() {
    // 押し出し窓（差し込み口と反対の短辺）
    translate([-battery_inner_l / 2 - Rt, -tray_end_window_w / 2, -tray_slot_h]) cube([Rt + eps, tray_end_window_w, tray_slot_h + tray_rim_h + 1]);
    // 側面の窓（充電口と電源ボタン）。床より上はリムも切る
    translate([side_u0, battery_inner_w / 2 - eps, -tray_slot_h]) cube([side_u1 - side_u0, Rt, tray_slot_h + tray_rim_h + 1]);
    // 側面の窓の範囲は、バッテリーの側面（バッテリーが横へ寄った分も含める）から外を、床も含めて段の厚さ全体で外周まで開ける。
    // 床も接地の輪も残さないので、バッテリーより厚い充電プラグが窓のどこでも通り、窓の下から指が入る
    translate([side_u0, side_v0, -tray_h - 1]) cube([side_u1 - side_u0, Rt, tray_h + 2]);
    // 残量ランプの窓（ランプを下に向けたときだけ）
    if (battery_label_down)
      translate([led_u0, led_v - tray_led_window_w / 2, -tray_h - 1]) cube([led_u1 - led_u0, tray_led_window_w, tray_floor_t + 2]);
  }
  tray_end_floor_cut();
}

// 押し出し窓の床の開口の平面形（組立座標の XY）。d だけ内側へ縮める
module end_window_outline(d) {
  intersection() {
    circle(r = Rt - tray_foot_w - d, $fn = fn_l);
    tray_frame() translate([-battery_inner_l / 2 - Rt, -tray_end_window_w / 2 + d])
      square([Rt + tray_end_window_l - d, tray_end_window_w - 2 * d]);
  }
}

// 押し出し窓の床の開口。外周の接地の輪の内側から、室の奥の端を越えてバッテリーの下へ tray_end_window_l だけ伸びる。
// 下から入れた指の腹をバッテリーの裏面に当て、差し込み口の方へ滑らせる。縁は上下とも 45° の面取り
// （下の面取りは張り出し 45°、上の面取りは上向きで、どちらもサポートなしで刷れる）。窓の両脇の床はバッテリーを支える
module tray_end_floor_cut() {
  c = tray_end_window_chamfer;
  zb = -tray_h;
  zt = -tray_slot_h;
  hull() {
    translate([0, 0, zb - 1]) linear_extrude(1) end_window_outline(0);
    translate([0, 0, zb + c]) linear_extrude(eps) end_window_outline(c);
  }
  translate([0, 0, zb + c]) linear_extrude(zt - zb - 2 * c) end_window_outline(c);
  hull() {
    translate([0, 0, zt - c - eps]) linear_extrude(eps) end_window_outline(c);
    translate([0, 0, zt]) linear_extrude(1) end_window_outline(0);
  }
}

// 長辺の内壁から 0.25mm 出る縦のつぶれリブ。差し込み口側の端は斜めにして引っ掛かりを防ぐ
module tray_crush_ribs() {
  for (u = tray_rib_u, s = [-1, 1]) let (
    u0 = u - tray_rib_l / 2,
    u1 = u + tray_rib_l / 2,
    vw = s * battery_inner_w / 2,
    vo = vw + s * 0.05,
    vi = vw - s * tray_rib_h
  ) tray_frame() translate([0, 0, -tray_slot_h]) linear_extrude(tray_rib_z_h)
      polygon([[u0, vo], [u1, vo], [u1 - tray_rib_chamfer, vi], [u0, vi]]);
}

// 床の板ばねの両脇のすき間（床を貫通）。根元は奥で、差し込み口の側は段の外周まで開く
module tray_latch_cut() {
  s = tray_latch_slot;
  tray_frame() translate([0, tray_latch_v, 0]) difference() {
    translate([latch_u_root, -tray_latch_w / 2 - s, -tray_h - 1]) cube([2 * Rt, tray_latch_w + 2 * s, tray_floor_t + 1 + eps]);
    translate([latch_u_root - 1, -tray_latch_w / 2, -tray_h - 2]) cube([2 * Rt + 2, tray_latch_w, tray_floor_t + 4]);
  }
}

// 板ばねの爪。止め面（奥の側）は床から上端まで垂直で、奥に当てたバッテリーの端面から tray_latch_gap だけ外にある。
// 斜面でバッテリーを押さないので、バッテリーを上へ持ち上げる力が出ない。差し込み側は緩い斜面。
// 段が机に載っている間は板ばねが下がれず、バッテリーは抜けない
module tray_latch_bump() {
  s = latch_u_stop;
  h = tray_latch_h;
  tray_frame() translate([0, tray_latch_v + tray_latch_w / 2, -tray_slot_h - eps]) rotate([90, 0, 0])
    linear_extrude(tray_latch_w) polygon([[s, 0], [s, h], [s + tray_latch_top, h],
                                          [s + tray_latch_top + tray_latch_ramp, 0]]);
}

module battery_tray_assembled() {
  difference() {
    union() {
      difference() {
        union() { tray_body(); tray_rim(); }
        tray_cavity();
        tray_windows();
        tray_alignment_mark_cut();
        tray_latch_cut();
      }
      tray_crush_ribs();
      tray_latch_bump();
    }
    // 水抜き穴。底ケースの穴の真下を貫通して机へ抜く
    for (p = drain_pts) translate([p[0], p[1], -tray_h - 1]) cylinder(d = tray_drain_d, h = tray_h + 2);
    // BOOT 穴（バッテリーを抜いたときに、底ケースの穴と一直線に通る）と、裏面の「B」（下から見て読める向き。板ばねを避けて +X 側）
    translate([boot_hole_x, boot_hole_y, -tray_h - 1]) cylinder(d = boot_hole_d, h = tray_h + 2);
    translate([tray_b_x, boot_hole_y, -tray_h - 1]) mirror([1, 0, 0])
      linear_extrude(1 + 0.6) text("B", size = 5, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
    tray_screw_cuts();
    tray_lc_access_cuts();
  }
}

// 段を留めるネジの通し穴と、裏面からの座ぐり（頭を沈める）。床を下にして刷るので、座ぐりの天井は 2 段のブリッジ
module tray_screw_cuts() {
  for (p = tray_screw_pts) translate([p[0], p[1], -tray_h])
    counterbore_cut(tray_screw_hole, tray_screw_cb_d, tray_screw_cb_k, tray_h + 0.5);
}

// 固定端の M5 ネジの抜き差し穴。底ケースの座ぐりの真下で段の厚さ全体を縦に貫通する（縦穴なのでサポート不要）。
// x=-20 の穴はバッテリー室の床に、x=-35 の穴は室の -X 側の壁の中に開く。ネジの頭が通るので、段を付けたままネジを緩める・抜く・入れ直すことができる
module tray_lc_access_cuts() {
  if (lc_access) for (p = lc_access_pts) translate([p[0], p[1], -tray_h - 1]) cylinder(d = lc_access_d, h = tray_h + 2);
}

module battery_tray_print() {   // 床の下面を z=0 にして寝かせる
  translate([0, 0, tray_h]) battery_tray_assembled();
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
    // 接着剤の範囲だけ、溝の天井と側面をビームから glue_clear 離す（裏返して刷ると上が開いた溝なので、サポートは要らない）
    translate([glue_x[0], -glue_hw, -h_strip - 1])
      cube([glue_x[1] - glue_x[0], 2 * glue_hw, h_strip - (z_acr - z_glue_ceil) + 1]);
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
  hw = hx_ox0 + hx_ox1 + 2;           // HX711 の受け（+X 側に爪がたわむ分を空ける）
  gap = ol - xw - hw;
  assert(gap >= 2, "試し刷りの下段の部品が板に並ばない");
  x_xiao = -ol / 2 + xw / 2;
  x_hx = x_xiao + xw / 2 + gap + hx_ox0;          // HX711 の基板の中心
  // 上段: ロードセル受けの奥に、本体と同じ LED 台（溝・棚・押さえ・爪・両端の止めの橋）を全長で置く。
  // 爪の根元から上は本体と同じ形で、爪の根元の下の壁だけ低い。爪（内側）はロードセル受けの側
  led_zsb = ft_t + 1.0 + led_claw_flex - led_pcb_t;   // スティックの下面（爪の根元を板の上面から 1mm）
  led_cy = ow + 3 + led_ow;                         // スティックの中心の Y
  assert(2 * led_fx <= ol, "試し刷りの LED 台が板に収まらない");
  xiao_depth = xiao_l + fit + 1.6 + wall_t;
  hx_depth = 2 * (hx_iy + guide_t);
  depth = max(xiao_depth, hx_depth, 14);
  ft_xiao_y = gy - depth + wall_t + fit;          // XIAO 基板の USB 側の端（-Y 向き）
  ft_usb_z = ft_t + xiao_lift + xiao_usb_h / 2;   // USB-C 口の中心の高さ
  difference() {
    union() {
      // 板
      translate([-ol / 2, gy - depth, 0]) cube([ol, depth - gy + led_cy + led_ow + 1, ft_t]);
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
      // HX711 の受け: 本体と同じ支え・押さえ・爪。+Y 側は LED 台の外面の代わりにガイドを立てる
      translate([x_hx, gy - depth + hx_depth / 2, 0]) hx_cradle(ft_t, guide_t, guide_t);
      // LED 台（全長）
      translate([0, led_cy, 0]) led_holder(ft_t, led_zsb);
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
c_tray = [0.36, 0.38, 0.42];
c_battery = [0.18, 0.2, 0.23];
c_wire = [[0.95, 0.55, 0.1], [0.85, 0.15, 0.15], [0.2, 0.4, 0.9], [0.6, 0.3, 0.8], [0.15, 0.6, 0.3], [0.3, 0.3, 0.32]];   // 束の色 [J1, J2, J3, LED 1→2, ロードセル, アンテナ]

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
module lc_cable() {   // ロードセルのケーブル（接着剤の中の出口から HX711 の -X の端の上まで）
  bundle(concat([[lc_exit[0], lc_cable_side * lc_w / 2, lc_exit[2]]], lc_pts), bw[4], bt[4]);
}

// 線の束。断面は横 w × 縦 t の円板（縦の部分は直径 w の円柱）
module bundle(pts, w, t) {
  for (i = [0 : len(pts) - 2]) hull() {
    translate(pts[i]) cylinder(d = w, h = t, center = true, $fn = 16);
    translate(pts[i + 1]) cylinder(d = w, h = t, center = true, $fn = 16);
  }
}
module bundle_j1() bundle(j1_pts, bw[0], bt[0]);
module bundle_j2() bundle(j2_pts, bw[1], bt[1]);
module bundle_j3() bundle(j3_pts, bw[2], bt[2]);
module bundle_led() bundle(led_pts, bw[3], bt[3]);
module bundle_lc() bundle(lc_pts, bw[4], bt[4]);
module bundle_ant() bundle(ant_pts, bw[5], bt[5]);
module wire_bundles() { bundle_j1(); bundle_j2(); bundle_j3(); bundle_led(); bundle_lc(); bundle_ant(); }

// 中継基板のダミー（基板、裏のはんだの山、ピンヘッダの台とピン、差したソケット、線の逃げ）
module hub_board_dummy() {
  translate([hub_x0, hub_yc - hub_w / 2, hub_zb]) cube([hub_l, hub_w, hub_pcb_t]);
}
module hub_back_dummy() {
  for (c = hub_conn, k = [0 : len(c[3]) - 1])
    translate([hub_col_x[c[1]], hub_row_y[c[2] + k], hub_zb - hub_back]) cylinder(d = hub_pad_d, h = hub_back + eps, $fn = 16);
}
module hub_header_dummy() {
  for (c = hub_conn) {
    translate([hub_col_x[c[1]] - hub_pitch / 2, conn_y0(c), hub_zt]) cube([hub_pitch, conn_y1(c) - conn_y0(c), hdr_base_h]);
    for (k = [0 : len(c[3]) - 1]) translate([hub_col_x[c[1]] - 0.32, hub_row_y[c[2] + k] - 0.32, hub_zt]) cube([0.64, 0.64, hdr_base_h + hdr_pin]);
  }
}
module hub_socket_dummy() {
  for (c = hub_conn) translate([hub_col_x[c[1]] - hub_pitch / 2, conn_y0(c), hub_sock_z0]) cube([hub_pitch, conn_y1(c) - conn_y0(c), sock_h]);
}
module hub_room_dummy() {   // 曲げた足と線の逃げ（ソケットの上 wire_room）
  translate([hub_x0, hub_sock_y[0], hub_sock_top]) cube([hub_l, hub_sock_y[1] - hub_sock_y[0], wire_room]);
}
module hub_dummy() { hub_board_dummy(); hub_back_dummy(); hub_header_dummy(); hub_socket_dummy(); hub_room_dummy(); }

// アンテナ（+Y 側の LED 台の外面に貼る）と、ケーブルの付け根
module antenna_dummy() {
  translate([ant_x0, ant_face_y + 0.01, ant_z0]) cube([ant_l, ant_t, ant_h]);
  translate([ant_x0, ant_face_y + 0.01, ant_zc - ant_root[1] / 2]) cube([ant_root[0], ant_root[2], ant_root[1]]);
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
module tray_screws() {   // 段を留めるネジ。頭の座面が座ぐりの天井に当たる
  for (p = tray_screw_pts) translate([p[0], p[1], -tray_screw_seat_t]) {
    translate([0, 0, -tray_screw_head_k]) cylinder(d = tray_screw_head_d, h = tray_screw_head_k);
    cylinder(d = tray_screw_d, h = tray_screw_len);
  }
}

// LED スティック。ys は外側の向き（+1: +Y 側の台、-1: -Y 側の台）
led_xc = [for (i = [0 : led_n - 1]) -led_l / 2 + led_end_c + i * led_pitch];   // LED の中心
module led_pcbs() {
  for (s = [-1, 1]) translate([-led_l / 2, s * led_y - led_w / 2, z_sb]) cube([led_l, led_w, led_pcb_t]);
}
module led_chips() {
  for (s = [-1, 1], x = led_xc)
    translate([x - led_chip / 2, s * led_y - led_chip / 2, led_zt]) cube([led_chip, led_chip, led_t - led_pcb_t]);
}
module led_caps(side = led_cap_side) {   // 部品面のコンデンサ（side: 1 は外側の長辺、-1 は内側の長辺）
  for (s = [-1, 1], x = led_xc) translate([x - led_cap_c, 0, led_zt])
    if (s * side > 0) translate([0, s * led_y + led_w / 2 - led_cap_e[1], 0]) cube([2 * led_cap_c, led_cap_e[1] - led_cap_e[0], led_cap_h]);
    else translate([0, s * led_y - led_w / 2 + led_cap_e[0], 0]) cube([2 * led_cap_c, led_cap_e[1] - led_cap_e[0], led_cap_h]);
}
module led_solder() {    // 両端の裏のパッドのはんだと線（パッドの範囲の全幅、裏面から led_solder）
  for (s = [-1, 1], m = [-1, 1]) translate([m > 0 ? led_l / 2 - led_pad_e : -led_l / 2, s * led_y - led_w / 2, z_sb - led_solder])
    cube([led_pad_e, led_w, led_solder]);
}
// ロードセルの中央の接着剤（上面と側面へ glue_h 盛り上がる範囲を箱で。干渉確認用）と、組立図で見せる盛り上がりの部分
module lc_glue() {
  translate([glue_x[0], -lc_w / 2 - glue_h, z_lc]) cube([glue_x[1] - glue_x[0], lc_w + 2 * glue_h, lc_h + glue_h]);
}
module lc_glue_shell() {
  difference() {
    lc_glue();
    translate([glue_x[0] - 1, -lc_w / 2, z_lc - 1]) cube([glue_x[1] - glue_x[0] + 2, lc_w, lc_h + 1]);
  }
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
module usb_shell() {     // L 字プラグの差し込み部。-Y を向いて XIAO の USB-C 口へ真っ直ぐ入る
  translate([xiao_x - 4.15, plug_front_y - plug_tip_l, z_usb - 1.25]) cube([8.3, plug_tip_l, 2.5]);
}
module usb_plug() {     // L 字プラグの本体。ケーブルは横（plug_side の向き）から入る
  translate([plug_x0, plug_front_y, z_usb - plug_body_t / 2]) cube([plug_body_l, plug_body_w, plug_body_t]);
}
// HX711（部品面が上、CN2・CN3 が -X）。部品・線・はんだは、縁の帯を除いた範囲の箱として扱う
module hx_pcb() {      // 基板
  translate([hx_x - hx_l / 2, hx_y - hx_w / 2, z_hb]) cube([hx_l, hx_w, hx_pcb_t]);
}
module hx_land_marks() {   // 穴のランド（部品面。見た目だけ）
  for (p = hx_lands) translate([hx_x + p[0], hx_y + p[1], z_ht]) cylinder(d = p[2], h = 0.1, $fn = 24);
}
module hx_parts() {    // 部品面の部品と、はんだ付けした線の立ち上がり（部品面から hx_parts_h）
  translate([hx_x - hx_l / 2 + hx_band_s, hx_y - hx_w / 2 + hx_band_l, z_ht])
    cube([hx_l - 2 * hx_band_s, hx_w - 2 * hx_band_l, hx_parts_h]);
}
module hx_solder() {   // 裏に出るはんだの山と線の先（裏面から hx_solder）
  translate([hx_x - hx_l / 2 + hx_band_s, hx_y - hx_w / 2 + hx_band_l, z_hb - hx_solder])
    cube([hx_l - 2 * hx_band_s, hx_w - 2 * hx_band_l, hx_solder]);
}
module hx_dummy() { hx_pcb(); hx_parts(); hx_solder(); }
module acrylic() {
  translate([0, 0, z_acr]) cylinder(d = acr_d, h = acr_t, $fn = fn_l);
}

// バッテリー。局所座標（ラベル面を上、ケーブルの短辺を +X、原点は中心）で作り、差し込んだ位置へ置く。pull は差し込み口へ引き出す量
module battery_place(pull = 0) {
  translate([battery_x + pull * cos(battery_angle), battery_y + pull * sin(battery_angle), battery_zc])
    rotate([0, 0, battery_angle]) translate([battery_seat, 0, 0]) rotate([battery_label_down ? 180 : 0, 0, 0]) children();
}
module battery_body() {
  difference() {
    translate([0, 0, -battery_t / 2]) linear_extrude(battery_t) rounded_rect_2d(battery_l, battery_w, battery_corner_r);
    // 奥の右の角の、プラグ収納の切り欠き
    translate([battery_l / 2 - battery_notch_d, -battery_w / 2 - 1, -battery_t]) cube([battery_notch_d + 1, battery_notch_w + 1, 2 * battery_t]);
    // 左の長辺の充電口
    translate([battery_l / 2 - (battery_port_e[0] + battery_port_e[1]) / 2 - 4.5, battery_w / 2 - 2, -1.6]) cube([9, 3, 3.2]);
  }
}
module battery_button() {
  translate([battery_l / 2 - battery_button_e[1], battery_w / 2 - 0.3, -1.2]) cube([battery_button_e[1] - battery_button_e[0], 0.8, 2.4]);
}
module battery_leds() {
  n = 4;
  for (i = [0 : n - 1])
    translate([battery_l / 2 - battery_led_e[0] - (i + 0.5) * (battery_led_e[1] - battery_led_e[0]) / n, led_v, battery_t / 2 - 0.2])
      cylinder(d = 2.2, h = 0.4, $fn = 16);
}

module cable_segment(p0, p1, d = 3.2) {
  hull() {
    translate(p0) sphere(d = d, $fn = 24);
    translate(p1) sphere(d = d, $fn = 24);
  }
}
module battery_cable_dummy() {   // 端面から差し込み口の床の上を通り、底ケースの下の縁の外で上がって L 字プラグへ
  for (i = [0 : len(cable_pts) - 2]) cable_segment(cable_pts[i], cable_pts[i + 1], battery_cable_d);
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
  exploded = explode > 5;                  // 分解図ではバッテリーを差し込み口から引き出し、ケーブルとプラグを描かない
  tray_drop = explode * 0.45;
  pull = exploded ? explode * 1.5 : 0;
  translate([0, 0, -tray_drop]) {
    cp(c_tray) battery_tray_assembled();
    cp(c_metal) tray_screws();   // 段の色と見分けられるよう明るい金属色
    cp(c_battery) battery_place(pull) battery_body();
    cp([0.85, 0.85, 0.88]) battery_place(pull) battery_button();
    cp([0.3, 0.75, 1.0]) battery_place(pull) battery_leds();
  }
  if (!exploded) {
    cp([0.08, 0.08, 0.1]) battery_cable_dummy();
    cp(c_metal) usb_shell();
    cp([0.25, 0.25, 0.28]) usb_plug();
  }
  cp(c_base) base();
  translate([0, 0, explode]) {
    cp(c_top) top_frame();
    cp(c_screw) moving_screws();
    translate([0, 0, explode * 0.6]) cp(c_acr) acrylic();
  }
  cp([0.75, 0.77, 0.8]) { lc_dummy_fixed(); lc_dummy_moving(); }
  cp([0.97, 0.97, 0.97]) lc_glue_shell();
  cp(c_wire[4]) lc_cable();
  cp(c_screw) fixed_screws();
  cp([0.2, 0.55, 0.3]) hub_board_dummy();
  cp([0.6, 0.6, 0.62]) hub_back_dummy();
  cp(c_black) hub_header_dummy();
  cp([0.25, 0.25, 0.27]) hub_socket_dummy();
  cp(c_wire[0]) bundle_j1();
  cp(c_wire[1]) bundle_j2();
  cp(c_wire[2]) bundle_j3();
  cp(c_wire[3]) bundle_led();
  cp(c_wire[5]) bundle_ant();
  cp([0.9, 0.72, 0.3]) antenna_dummy();
  cp([0.1, 0.45, 0.2]) led_pcbs();
  cp([1, 1, 0.92]) led_chips();
  cp([0.75, 0.6, 0.35]) led_caps();
  cp([0.6, 0.6, 0.62]) led_solder();
  cp(c_black) xiao_chips();
  cp([0.1, 0.2, 0.55]) xiao_pcb();
  cp(c_metal) xiao_parts();
  cp([0.2, 0.5, 0.25]) hx_pcb();
  cp(c_black) hx_parts();
  cp([0.55, 0.55, 0.58]) hx_solder();
}

// ================================================================
if (part == "base") color(c_base) render() base();
else if (part == "top") color(c_top) render() rotate([180, 0, 0]) top_frame_local();
else if (part == "fit_test") color(c_base) render() fit_test();
else if (part == "battery_tray") color(c_tray) render() battery_tray_print();
else if (part == "battery_tray_view") color(c_tray) render() battery_tray_assembled();
else if (part == "assembly" || part == "section") assembly();
