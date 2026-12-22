/*
  nomilog_coaster — のみログの飲みすぎ警告に連動して光り、載せた物の重さを読めるコースター
  ボード: Seeed Studio XIAO ESP32-C3（FQBN esp32:esp32:XIAO_ESP32C3）

  配線
    D10 (GPIO10) -> WS2812B 8LED スティック 1本目 DIN、1本目 DOUT -> 2本目 DIN（合計 16 個）
    5V / GND     -> 2本のスティックの 5V / GND（並列）
    D3  (GPIO5)  -> 220Ω -> 単色 LED アノード、カソード -> GND（補助出力。付けなくても動く）
    BOOT (GPIO9) -> 基板上の BOOT ボタン。3 秒長押しで Wi-Fi 設定とコースターIDを消し、設定ポータルを開き直す
    3V3 / GND    -> AE-HX711-SIP CN1-1 VDD / CN1-6 GND
    D4  (GPIO6)  -> AE-HX711-SIP CN1-2 DAT
    D5  (GPIO7)  -> AE-HX711-SIP CN1-3 CLK
    ロードセル   -> EXC+: CN2-1 AVDD、EXC-: CN2-2 GND、SIG-: CN3-1 INNA、SIG+: CN3-2 INPA
    ストラッピングピン GPIO2 / GPIO8 は使わない

  必要ライブラリ: WiFiManager (tzapu), PubSubClient, Adafruit NeoPixel, ArduinoJson (v7)

  動作: 設定ポータル（AP 名 NomilogCoaster）で Wi-Fi とコースターIDを設定 → broker.hivemq.com:1883 の
  nomilog/<コースターID>/state を購読 → のみログが送る予定表 {"v":1,"t":UNIX秒,"tl":[[経過秒,段階,n,hot],...]}
  を NTP 時刻と照らして、今に当たる状態で光らせる。HX711 の重さはシリアルだけに表示し、光り方や通信には使わない。
*/
#include <WiFi.h>
#include <WiFiManager.h>
#include <PubSubClient.h>
#include <Adafruit_NeoPixel.h>
#include <ArduinoJson.h>
#include <Preferences.h>
#include <time.h>
#include <math.h>
#include "scale_logic.h"

#define NUM_PIXELS 16
// 明るさ上限 (0-255)。電流の目安 ≈ 個数 × 60mA × 上限/255（16 個を白で全点灯しても 80 なら約 300mA）
#define MAX_BRIGHTNESS 80

const uint8_t PIN_PIXELS = 10;  // D10
const uint8_t PIN_LED = 5;      // D3
const uint8_t PIN_BOOT = 9;     // BOOT ボタン（押すと LOW）
const uint8_t PIN_HX_DAT = 6;   // D4
const uint8_t PIN_HX_CLK = 7;   // D5

const char *AP_NAME = "NomilogCoaster";
const char *MQTT_HOST = "broker.hivemq.com";
const uint16_t MQTT_PORT = 1883;
const uint32_t WIFI_WAIT_MS = 30000;      // 保存済み Wi-Fi にこの時間つながらなければポータルを開く
const unsigned long PORTAL_RETRY_S = 180; // Wi-Fi 設定済みのときは、この秒数でポータルを閉じて接続をやり直す
const uint32_t RESET_HOLD_MS = 3000;
const uint32_t SCALE_NO_DATA_MS = 2000;
const uint32_t SCALE_PRINT_MS = 500;
const uint32_t SCALE_READ_INTERVAL_MS = 5;
const char *PREF_SCALE_ZERO = "scale_zero";
const char *PREF_SCALE_CPG = "scale_cpg";

// 段階の色（アプリの STAGES と同じ並び）
const uint32_t STAGE_COLORS[7] = {0x9C8F7B, 0xE3B341, 0xE89A3C, 0xE4762E, 0xD94F30, 0xC22F2F, 0xA62639};
const uint32_t COLOR_CAUTION = 0xFF7A00;  // 橙
const uint32_t COLOR_WARN = 0xFF0000;     // 赤
const uint32_t COLOR_PORTAL = 0x0040FF;   // 青
const uint32_t COLOR_WHITE = 0xFFFFFF;
const uint32_t COLOR_OK = 0x00FF00;       // 緑
const float NORMAL_LEVEL = 0.35f;         // 通常時の弱い点灯（色の強さ 0-1）
const uint8_t LED_WEAK = 24;              // 単色 LED の弱い点灯（PWM 0-255）

Adafruit_NeoPixel strip(NUM_PIXELS, PIN_PIXELS, NEO_GRB + NEO_KHZ800);
WiFiManager wm;
WiFiManagerParameter *idParam = nullptr;
WiFiClient netClient;
PubSubClient mqtt(netClient);
Preferences prefs;

String coasterId;
String topic;
char clientId[24];

// ---- 予定表 ----
struct Point {
  uint32_t off;   // t からの経過秒
  int8_t stage;   // 0-6
  int16_t n;      // あと何杯。-1 = 記録なし
  uint8_t hot;    // 0/1
};
const int MAX_POINTS = 40;
Point points[MAX_POINTS];
int pointCount = 0;       // 0 = まだ受け取っていない
uint32_t planT = 0;       // 送信時刻（UNIX 秒）
uint32_t planRecvMs = 0;  // 受け取ったときの millis()

// ---- 接続状態 ----
enum Net : uint8_t { NET_WIFI, NET_PORTAL, NET_ONLINE };
Net net = NET_WIFI;
uint32_t netSince = 0;
uint32_t mqttNextTry = 0;
uint32_t mqttRetryMs = 2000;
bool mqttWasUp = false;
bool timeLogged = false;

// ---- 表示 ----
enum Show : uint8_t { SHOW_OFF, SHOW_NORMAL, SHOW_CAUTION, SHOW_WARN, SHOW_PORTAL, SHOW_CONNECTING, SHOW_CONNECTED, SHOW_RESET };
const char *SHOW_NAMES[] = {"off", "normal", "caution", "warning", "portal", "connecting", "connected", "reset"};
bool okFlash = false;
uint32_t okFlashAt = 0;
Show lastShow = SHOW_RESET;
int lastStage = -2;
uint32_t lastFrame = 0;

// ---- BOOT ボタン ----
uint32_t btnDownAt = 0;
bool resetPending = false;

// ---- はかり ----
namespace scale = nomilog_scale;
enum class Hx711ReadResult : uint8_t { NotReady, Data, DatStaysLow };
int32_t scaleSamples[scale::WINDOW_SIZE];
size_t scaleSampleCount = 0;
size_t scaleSampleNext = 0;
scale::WindowStats scaleWindow = {false, 0.0, 0, 0};
double scaleZeroPoint = 0.0;
double scaleCountsPerGram = scale::DEFAULT_COUNTS_PER_GRAM;
bool scaleZeroValid = false;
bool scaleZeroSaved = false;
bool scaleCalibrated = false;
bool scaleEverRead = false;
bool scaleMissing = false;
bool scaleInputOutOfRange = false;
bool scalePrintWeight = false;
scale::Hx711ResponseState scaleHxResponse = {0, false};
uint32_t scaleLastDataMs = 0;
uint32_t scaleLastReadAttemptMs = 0;
bool scaleReadAttempted = false;
uint32_t scaleDatHighSinceMs = 0;
bool scaleDatHighTracking = false;
uint32_t scaleLastPrintMs = 0;
uint32_t scaleRateAt = 0;
uint32_t scaleReadsInPeriod = 0;
float scaleReadsPerSecond = 0.0f;
char scaleCommandLine[64];
size_t scaleCommandLength = 0;
bool scaleCommandOverflow = false;

bool validId(const String &s) {
  if (s.length() < 6 || s.length() > 20) return false;
  for (size_t i = 0; i < s.length(); i++) {
    char c = s[i];
    if (!((c >= 'a' && c <= 'z') || (c >= '0' && c <= '9'))) return false;
  }
  return true;
}

bool timeSynced() { return time(nullptr) > 1700000000; }

bool needSetup() { return !wm.getWiFiIsSaved() || !validId(coasterId); }

/* ================= 予定表 ================= */

// 受け取った JSON を検査して予定表を置き換える。v が 1 でない・形式が不正なら何もしない
void onMessage(char *, byte *payload, unsigned int length) {
  JsonDocument doc;
  if (deserializeJson(doc, (const char *)payload, length)) {
    Serial.println("[recv] ignored: not JSON");
    return;
  }
  JsonObjectConst root = doc.as<JsonObjectConst>();
  JsonArrayConst tl = root["tl"].as<JsonArrayConst>();
  if (root.isNull() || !root["v"].is<int>() || root["v"].as<int>() != 1 || !root["t"].is<uint32_t>() ||
      tl.isNull() || tl.size() == 0 || tl.size() > MAX_POINTS) {
    Serial.println("[recv] ignored: unexpected format");
    return;
  }
  Point tmp[MAX_POINTS];
  int count = 0;
  for (JsonVariantConst item : tl) {
    JsonArrayConst e = item.as<JsonArrayConst>();
    if (e.isNull() || e.size() != 4 || !e[0].is<uint32_t>() || !e[1].is<int>() || !e[2].is<int>() || !e[3].is<int>()) {
      Serial.println("[recv] ignored: bad timeline entry");
      return;
    }
    uint32_t off = e[0].as<uint32_t>();
    int stage = e[1].as<int>(), n = e[2].as<int>(), hot = e[3].as<int>();
    bool orderOk = count == 0 ? off == 0 : off >= tmp[count - 1].off;
    if (!orderOk || stage < 0 || stage > 6 || n < -1 || n > 9999 || (hot != 0 && hot != 1)) {
      Serial.println("[recv] ignored: bad timeline entry");
      return;
    }
    tmp[count++] = {off, (int8_t)stage, (int16_t)n, (uint8_t)hot};
  }
  memcpy(points, tmp, sizeof(Point) * count);
  pointCount = count;
  planT = root["t"].as<uint32_t>();
  planRecvMs = millis();
  Serial.printf("[recv] timeline with %d point(s), first: stage %d, n %d, hot %d\n",
                count, points[0].stage, points[0].n, points[0].hot);
}

// 今の時刻に当たる変化点。予定表が無ければ nullptr。時刻未取得の間は受け取った時点からの経過で進める
const Point *currentPoint(bool &isLast) {
  if (pointCount == 0) return nullptr;
  int64_t elapsed = timeSynced() ? (int64_t)time(nullptr) - (int64_t)planT
                                 : (int64_t)((millis() - planRecvMs) / 1000);
  int i = 0;
  while (i + 1 < pointCount && (int64_t)points[i + 1].off <= elapsed) i++;
  isLast = (i == pointCount - 1);
  return &points[i];
}

Show planShow(int &stage) {
  bool isLast = false;
  const Point *p = currentPoint(isLast);
  if (!p || p->n < 0 || (isLast && p->stage == 0)) return SHOW_OFF;  // 記録なし / 予定表の最後を過ぎて段階 0
  stage = p->stage;
  if (p->hot) return SHOW_WARN;
  if (p->n <= 1) return SHOW_CAUTION;
  return SHOW_NORMAL;
}

/* ================= LED ================= */

uint32_t scaled(uint32_t rgb, float level) {
  return strip.Color((uint8_t)(((rgb >> 16) & 0xFF) * level), (uint8_t)(((rgb >> 8) & 0xFF) * level),
                     (uint8_t)((rgb & 0xFF) * level));
}

// 0 → 1 → 0 を periodMs ごとに繰り返す
float breathe(uint32_t now, uint32_t periodMs) {
  float x = (float)(now % periodMs) / (float)periodMs;
  return 0.5f - 0.5f * cosf(2.0f * PI * x);
}

// 飲酒中の表示（通常・注意・警告）は、接続状態の表示より優先する
Show decideShow(uint32_t now, int &stage) {
  stage = -1;
  if (resetPending) return SHOW_RESET;
  if (okFlash) {
    if (now - okFlashAt < 1000) return SHOW_CONNECTED;
    okFlash = false;
  }
  Show s = planShow(stage);
  if (s != SHOW_OFF) return s;
  stage = -1;
  if (net == NET_PORTAL) return SHOW_PORTAL;
  if (net != NET_ONLINE || !mqtt.connected()) return SHOW_CONNECTING;
  return SHOW_OFF;
}

void drawLeds(Show s, int stage, uint32_t now) {
  strip.clear();
  uint8_t duty = 0;
  switch (s) {
    case SHOW_NORMAL:  // その段階の色で弱く常時点灯
      strip.fill(scaled(STAGE_COLORS[stage], NORMAL_LEVEL));
      duty = LED_WEAK;
      break;
    case SHOW_CAUTION: {  // 橙でゆっくり呼吸（3 秒周期）
      float b = breathe(now, 3000);
      strip.fill(scaled(COLOR_CAUTION, 0.05f + 0.95f * b));
      duty = Adafruit_NeoPixel::gamma8((uint8_t)(255 * b));
      break;
    }
    case SHOW_WARN: {  // 赤で速い点滅（0.6 秒周期）
      bool on = (now % 600) < 300;
      if (on) strip.fill(scaled(COLOR_WARN, 1.0f));
      duty = on ? 255 : 0;
      break;
    }
    case SHOW_PORTAL: {  // 青でゆっくり呼吸。単色 LED は 2 回点滅を繰り返す
      float b = breathe(now, 3000);
      strip.fill(scaled(COLOR_PORTAL, 0.05f + 0.95f * b));
      uint32_t ph = now % 2000;
      duty = (ph < 120 || (ph >= 300 && ph < 420)) ? 255 : 0;
      break;
    }
    case SHOW_CONNECTING:  // 白 1 灯が端から端へ流れる。単色 LED は短く弱く光る
      strip.setPixelColor((now / 70) % NUM_PIXELS, scaled(COLOR_WHITE, 0.25f));
      duty = (now % 1200) < 100 ? LED_WEAK : 0;
      break;
    case SHOW_CONNECTED:  // 接続できた直後に緑を 1 秒
      strip.fill(scaled(COLOR_OK, 1.0f));
      duty = 255;
      break;
    case SHOW_RESET:  // 設定を消した。ボタンを離すと再起動
      strip.fill(scaled(COLOR_WHITE, 0.3f));
      duty = 255;
      break;
    default:
      break;
  }
  strip.show();
  ledcWrite(PIN_LED, duty);
}

void serviceLeds() {
  uint32_t now = millis();
  if (now - lastFrame < 20) return;
  lastFrame = now;
  int stage;
  Show s = decideShow(now, stage);
  if (s != lastShow || stage != lastStage) {
    if (stage >= 0) Serial.printf("[show] %s (stage %d)\n", SHOW_NAMES[s], stage);
    else Serial.printf("[show] %s\n", SHOW_NAMES[s]);
    lastShow = s;
    lastStage = stage;
  }
  drawLeds(s, stage, now);
}

/* ================= Wi-Fi / ポータル ================= */

void onSaveParams() {
  String v = idParam->getValue();
  idParam->setValue("", 32);  // 次にポータルを開いたとき ID が入力欄に残らないようにする
  v.trim();
  v.toLowerCase();
  if (v.length() == 0) return;  // 空欄なら今の ID のまま
  if (!validId(v)) {
    Serial.println("[id] ignored: use 6-20 lowercase letters or digits");
    return;
  }
  coasterId = v;
  prefs.putString("id", coasterId);
  pointCount = 0;  // 前の ID で受け取った予定表は捨てる
  Serial.printf("[id] coaster id saved (%u chars)\n", (unsigned)coasterId.length());
}

void beginWifi() {
  WiFi.mode(WIFI_STA);
  WiFi.begin();  // 保存済みの Wi-Fi 情報で接続
  net = NET_WIFI;
  netSince = millis();
  Serial.println("[wifi] connecting");
}

void startPortal() {
  bool setup = needSetup();
  wm.setConfigPortalTimeout(setup ? 0 : PORTAL_RETRY_S);
  wm.startConfigPortal(AP_NAME);
  net = NET_PORTAL;
  netSince = millis();
  Serial.printf("[portal] open: join Wi-Fi \"%s\"%s\n", AP_NAME, setup ? "" : " (closes in 3 min)");
}

void onWifiUp() {
  net = NET_ONLINE;
  Serial.printf("[wifi] connected, IP %s\n", WiFi.localIP().toString().c_str());
  configTime(0, 0, "pool.ntp.org", "time.google.com");  // UTC のまま使う
  mqttNextTry = millis();
  mqttRetryMs = 2000;
}

/* ================= MQTT ================= */

void serviceMqtt() {
  if (mqtt.connected()) {
    mqtt.loop();
    return;
  }
  uint32_t now = millis();
  if (mqttWasUp) {
    mqttWasUp = false;
    Serial.println("[mqtt] disconnected");
    mqttNextTry = now;
    mqttRetryMs = 2000;
  }
  if ((int32_t)(now - mqttNextTry) < 0) return;
  topic = String("nomilog/") + coasterId + "/state";
  Serial.println("[mqtt] connecting");
  if (mqtt.connect(clientId) && mqtt.subscribe(topic.c_str(), 0)) {
    Serial.println("[mqtt] connected and subscribed");
    mqttWasUp = true;
    mqttRetryMs = 2000;
    okFlash = true;
    okFlashAt = millis();
  } else {
    Serial.printf("[mqtt] connect failed (state %d), retry in %lu s\n", mqtt.state(), (unsigned long)(mqttRetryMs / 1000));
    mqtt.disconnect();
    mqttNextTry = millis() + mqttRetryMs;
    mqttRetryMs = min<uint32_t>(mqttRetryMs * 2, 60000);
  }
}

void serviceNet() {
  switch (net) {
    case NET_WIFI:
      if (WiFi.status() == WL_CONNECTED) {
        onWifiUp();
      } else if (millis() - netSince > WIFI_WAIT_MS) {
        Serial.println("[wifi] could not connect");
        startPortal();
      }
      break;
    case NET_PORTAL:
      if (wm.process()) {  // ポータルで Wi-Fi を設定してつながった（ポータルは閉じている）
        if (validId(coasterId)) onWifiUp();
        else {
          Serial.println("[id] coaster id not set");
          startPortal();
        }
      } else if (!wm.getConfigPortalActive()) {  // 時間切れで閉じた
        beginWifi();
      }
      break;
    case NET_ONLINE:
      if (WiFi.status() != WL_CONNECTED) {
        Serial.println("[wifi] disconnected");
        mqtt.disconnect();
        mqttWasUp = false;
        net = NET_WIFI;  // 自動再接続を待つ
        netSince = millis();
      } else {
        serviceMqtt();
      }
      break;
  }
}

/* ================= はかり ================= */

Hx711ReadResult readHx711(int32_t &value, uint32_t &raw) {
  if (digitalRead(PIN_HX_DAT) != LOW) return Hx711ReadResult::NotReady;

  raw = 0;
  noInterrupts();
  for (uint8_t i = 0; i < 24; ++i) {
    digitalWrite(PIN_HX_CLK, HIGH);
    delayMicroseconds(1);
    raw = (raw << 1) | (digitalRead(PIN_HX_DAT) == HIGH ? 1u : 0u);
    digitalWrite(PIN_HX_CLK, LOW);
    delayMicroseconds(1);
  }
  digitalWrite(PIN_HX_CLK, HIGH);  // 25 パルス目: 次も A チャンネル、ゲイン 128
  delayMicroseconds(1);
  digitalWrite(PIN_HX_CLK, LOW);
  interrupts();
  delayMicroseconds(2);

  if (digitalRead(PIN_HX_DAT) != HIGH) return Hx711ReadResult::DatStaysLow;

  raw &= 0x00FFFFFFu;
  value = scale::signExtend24(raw);
  return Hx711ReadResult::Data;
}

bool scaleWindowReady() {
  return scaleSampleCount == scale::WINDOW_SIZE && scaleWindow.valid;
}

bool scaleWindowStable() {
  return !scaleInputOutOfRange && scaleWindowReady() && scale::isStable(scaleWindow, scaleCountsPerGram);
}

void addScaleSample(int32_t value) {
  scaleSamples[scaleSampleNext] = value;
  scaleSampleNext = (scaleSampleNext + 1) % scale::WINDOW_SIZE;
  if (scaleSampleCount < scale::WINDOW_SIZE) ++scaleSampleCount;
  scaleWindow = scale::windowStats(scaleSamples, scaleSampleCount);

  if (!scaleZeroValid && scaleWindowStable()) {
    scaleZeroPoint = scaleWindow.median;
    scaleZeroValid = true;
    scaleZeroSaved = false;
    Serial.printf("[scale] zero set from first stable window: %.1f (not saved)\n", scaleZeroPoint);
  }
}

bool scaleHasCurrentData(uint32_t now) {
  return scaleEverRead && !scaleMissing && !scaleHxResponse.notResponding &&
         now - scaleLastDataMs < SCALE_NO_DATA_MS;
}

const char *scaleDataState(uint32_t now) {
  if (scaleHxResponse.notResponding) return "no";
  if (!scaleEverRead) return scaleMissing ? "no" : "waiting";
  return scaleHasCurrentData(now) ? "yes" : "no";
}

void printScaleReading() {
  if (!scaleHasCurrentData(millis()) || !scaleWindowReady() || !scaleZeroValid) {
    Serial.println("[scale] weight=n/a, spread=n/a, stable=no, median=n/a");
    return;
  }
  double weight = scale::weightGrams(scaleWindow.median, scaleZeroPoint, scaleCountsPerGram);
  double spread = scale::spreadGrams(scaleWindow, scaleCountsPerGram);
  Serial.printf("[scale] weight=%.1f g, spread=%.2f g, stable=%s, median=%.1f\n",
                weight, spread, scaleWindowStable() ? "yes" : "no", scaleWindow.median);
}

void printScaleStatus() {
  uint32_t now = millis();
  const char *calibration = scaleCalibrated ? "calibrated" : "default, uncalibrated";
  const char *hx711 = scaleHxResponse.notResponding ? "not-responding-DAT-low" : "normal";
  if (scaleHasCurrentData(now) && scaleWindowReady() && scaleZeroValid) {
    double weight = scale::weightGrams(scaleWindow.median, scaleZeroPoint, scaleCountsPerGram);
    double spread = scale::spreadGrams(scaleWindow, scaleCountsPerGram);
    Serial.printf("[scale] data=%s, hx711=%s, zero=%.1f (%s), counts/g=%.6f (%s), weight=%.1f g, spread=%.2f g, stable=%s, rate=%.1f/s\n",
                  scaleDataState(now), hx711, scaleZeroPoint, scaleZeroSaved ? "saved" : "automatic",
                  scaleCountsPerGram, calibration, weight, spread, scaleWindowStable() ? "yes" : "no",
                  scaleReadsPerSecond);
  } else {
    if (scaleZeroValid) {
      Serial.printf("[scale] data=%s, hx711=%s, zero=%.1f (%s), counts/g=%.6f (%s), weight=n/a, spread=n/a, stable=no, rate=%.1f/s\n",
                    scaleDataState(now), hx711, scaleZeroPoint, scaleZeroSaved ? "saved" : "automatic",
                    scaleCountsPerGram, calibration, scaleReadsPerSecond);
    } else {
      Serial.printf("[scale] data=%s, hx711=%s, zero=unset, counts/g=%.6f (%s), weight=n/a, spread=n/a, stable=no, rate=%.1f/s\n",
                    scaleDataState(now), hx711, scaleCountsPerGram, calibration, scaleReadsPerSecond);
    }
  }
}

void tareScale() {
  if (!scaleHasCurrentData(millis())) {
    Serial.println("[scale] tare rejected: no current data");
    return;
  }
  if (!scaleWindowReady()) {
    Serial.println("[scale] tare rejected: waiting for 10 readings");
    return;
  }
  if (!scaleWindowStable()) {
    Serial.println("[scale] tare rejected: readings are not stable");
    return;
  }
  if (prefs.putDouble(PREF_SCALE_ZERO, scaleWindow.median) == 0) {
    Serial.println("[scale] tare rejected: could not save zero point");
    return;
  }
  scaleZeroPoint = scaleWindow.median;
  scaleZeroValid = true;
  scaleZeroSaved = true;
  Serial.printf("[scale] zero point saved: %.1f\n", scaleZeroPoint);
}

void calibrateScale(double grams) {
  if (!scaleZeroValid) {
    Serial.println("[scale] calibration rejected: set zero with t first");
    return;
  }
  if (!scaleHasCurrentData(millis())) {
    Serial.println("[scale] calibration rejected: no current data");
    return;
  }
  if (!scaleWindowReady()) {
    Serial.println("[scale] calibration rejected: waiting for 10 readings");
    return;
  }
  if (!scaleWindowStable()) {
    Serial.println("[scale] calibration rejected: readings are not stable");
    return;
  }
  scale::CalibrationResult result = scale::calculateCalibration(
      scaleWindow.median, scaleZeroPoint, grams, scale::DEFAULT_COUNTS_PER_GRAM * scale::MIN_CALIBRATION_GRAMS);
  if (result.status == scale::CalibrationStatus::DifferenceTooSmall) {
    Serial.println("[scale] calibration rejected: zero-to-weight difference is less than 20 g at the default scale");
    return;
  }
  if (result.status != scale::CalibrationStatus::Ok) {
    Serial.println("[scale] calibration rejected: enter a positive number of grams");
    return;
  }
  if (prefs.putDouble(PREF_SCALE_CPG, result.countsPerGram) == 0) {
    Serial.println("[scale] calibration rejected: could not save calibration");
    return;
  }
  scaleCountsPerGram = result.countsPerGram;
  scaleCalibrated = true;
  Serial.printf("[scale] calibration saved: %.6f counts/g\n", scaleCountsPerGram);
}

void resetScaleSettings() {
  prefs.remove(PREF_SCALE_ZERO);
  prefs.remove(PREF_SCALE_CPG);
  scaleZeroPoint = 0.0;
  scaleCountsPerGram = scale::DEFAULT_COUNTS_PER_GRAM;
  scaleZeroValid = false;
  scaleZeroSaved = false;
  scaleCalibrated = false;
  scaleSampleCount = 0;
  scaleSampleNext = 0;
  scaleWindow = {false, 0.0, 0, 0};
  Serial.printf("[scale] settings cleared; using default %.6f counts/g\n", scaleCountsPerGram);
}

void handleScaleCommand(const char *line) {
  scale::ParsedCommand command = scale::parseCommandLine(line);
  switch (command.type) {
    case scale::CommandType::Empty:
      return;
    case scale::CommandType::ToggleWeight:
      scalePrintWeight = !scalePrintWeight;
      scaleLastPrintMs = millis();
      Serial.printf("[scale] continuous weight output %s\n", scalePrintWeight ? "on" : "off");
      return;
    case scale::CommandType::Tare:
      tareScale();
      return;
    case scale::CommandType::Calibrate:
      if (command.error != scale::CommandError::None) {
        Serial.println("[scale] calibration rejected: use c <positive grams>");
      } else {
        calibrateScale(command.grams);
      }
      return;
    case scale::CommandType::Status:
      printScaleStatus();
      return;
    case scale::CommandType::ResetScale:
      resetScaleSettings();
      return;
    case scale::CommandType::Help:
      Serial.println("[scale] commands: w=toggle weight, t=tare, c <grams>=calibrate, s=status, x=clear scale settings, ?=help");
      return;
    default:
      Serial.println("[scale] unknown command; enter ? for help");
      return;
  }
}

void serviceScaleSerial() {
  uint8_t handled = 0;
  while (Serial.available() > 0 && handled < 32) {
    ++handled;
    char c = static_cast<char>(Serial.read());
    if (c == '\r' || c == '\n') {
      if (scaleCommandOverflow) {
        Serial.println("[scale] unknown command; enter ? for help");
      } else {
        scaleCommandLine[scaleCommandLength] = '\0';
        handleScaleCommand(scaleCommandLine);
      }
      scaleCommandLength = 0;
      scaleCommandOverflow = false;
    } else if (!scaleCommandOverflow) {
      if (scaleCommandLength + 1 < sizeof(scaleCommandLine)) {
        scaleCommandLine[scaleCommandLength++] = c;
      } else {
        scaleCommandOverflow = true;
      }
    }
  }
}

void serviceScale() {
  uint32_t now = millis();
  if (digitalRead(PIN_HX_DAT) == HIGH) {
    if (!scaleDatHighTracking) {
      scaleDatHighTracking = true;
      scaleDatHighSinceMs = now;
    }
  } else {
    scaleDatHighTracking = false;
  }

  if (!scaleReadAttempted || now - scaleLastReadAttemptMs >= SCALE_READ_INTERVAL_MS) {
    scaleReadAttempted = true;
    scaleLastReadAttemptMs = now;

    int32_t value;
    uint32_t raw;
    Hx711ReadResult result = readHx711(value, raw);
    if (result == Hx711ReadResult::DatStaysLow) {
      scaleDatHighTracking = false;
      scale::Hx711ResponseTransition transition = scale::updateHx711Response(scaleHxResponse, false);
      if (transition == scale::Hx711ResponseTransition::EnteredNoResponse) {
        scaleMissing = false;
        Serial.println("[scale] DAT stays low; check HX711 power, CLK and DAT wiring");
      }
    } else if (result == Hx711ReadResult::Data) {
      scaleDatHighTracking = true;
      scaleDatHighSinceMs = now;
      scale::Hx711ResponseTransition transition = scale::updateHx711Response(scaleHxResponse, true);
      if (transition == scale::Hx711ResponseTransition::Recovered) {
        Serial.println("[scale] DAT returned high; HX711 response resumed");
      }
      if (scaleMissing) {
        scaleMissing = false;
        Serial.println("[scale] data resumed");
      }
      scaleEverRead = true;
      scaleLastDataMs = now;
      ++scaleReadsInPeriod;

      bool outOfRange = raw == 0x007FFFFFu || raw == 0x00800000u;
      if (outOfRange != scaleInputOutOfRange) {
        scaleInputOutOfRange = outOfRange;
        if (outOfRange) Serial.println("[scale] input out of range; check load cell wiring");
        else Serial.println("[scale] input back in range");
      }
      addScaleSample(value);
    }
  }

  now = millis();
  if (!scaleHxResponse.notResponding && scaleDatHighTracking && !scaleMissing &&
      now - scaleDatHighSinceMs >= SCALE_NO_DATA_MS) {
    scaleMissing = true;
    Serial.println("[scale] no data for 2 s; check HX711 wiring");
  }
  uint32_t rateElapsed = now - scaleRateAt;
  if (rateElapsed >= 1000) {
    scaleReadsPerSecond = scaleReadsInPeriod * 1000.0f / rateElapsed;
    scaleReadsInPeriod = 0;
    scaleRateAt = now;
  }
  if (scalePrintWeight && now - scaleLastPrintMs >= SCALE_PRINT_MS) {
    scaleLastPrintMs = now;
    printScaleReading();
  }
}

/* ================= BOOT ボタン ================= */

void serviceButton() {
  bool down = digitalRead(PIN_BOOT) == LOW;
  if (resetPending) {
    // 押したまま再起動するとダウンロードモードに入るので、離されてから再起動する
    if (!down) {
      Serial.println("[reset] restarting");
      Serial.flush();
      ESP.restart();
    }
    return;
  }
  if (!down) {
    btnDownAt = 0;
    return;
  }
  uint32_t now = millis();
  if (btnDownAt == 0) {
    btnDownAt = now | 1;
    return;
  }
  if (now - btnDownAt >= RESET_HOLD_MS) {
    resetPending = true;
    Serial.println("[reset] Wi-Fi settings and coaster id cleared, release the button");
    mqtt.disconnect();
    prefs.remove("id");
    wm.resetSettings();
  }
}

/* ================= setup / loop ================= */

void setup() {
  Serial.begin(115200);
  pinMode(PIN_BOOT, INPUT_PULLUP);
  pinMode(PIN_HX_DAT, INPUT_PULLUP);
  pinMode(PIN_HX_CLK, OUTPUT);
  digitalWrite(PIN_HX_CLK, LOW);
  ledcAttach(PIN_LED, 5000, 8);
  ledcWrite(PIN_LED, 0);
  strip.begin();
  strip.setBrightness(MAX_BRIGHTNESS);
  strip.clear();
  strip.show();

  prefs.begin("nomilog", false);
  coasterId = prefs.getString("id", "");
  if (!validId(coasterId)) coasterId = "";
  if (coasterId.length()) Serial.printf("[id] coaster id: %u chars\n", (unsigned)coasterId.length());
  else Serial.println("[id] coaster id not set");

  if (prefs.isKey(PREF_SCALE_ZERO)) {
    double savedZero = prefs.getDouble(PREF_SCALE_ZERO, 0.0);
    if (std::isfinite(savedZero)) {
      scaleZeroPoint = savedZero;
      scaleZeroValid = true;
      scaleZeroSaved = true;
      Serial.printf("[scale] saved zero point: %.1f\n", scaleZeroPoint);
    }
  }
  if (!scaleZeroValid) Serial.println("[scale] zero point not saved; waiting for first stable window");

  if (prefs.isKey(PREF_SCALE_CPG)) {
    double savedCounts = prefs.getDouble(PREF_SCALE_CPG, scale::DEFAULT_COUNTS_PER_GRAM);
    if (std::isfinite(savedCounts) && savedCounts != 0.0) {
      scaleCountsPerGram = savedCounts;
      scaleCalibrated = true;
      Serial.printf("[scale] saved calibration: %.6f counts/g\n", scaleCountsPerGram);
    }
  }
  if (!scaleCalibrated) {
    Serial.printf("[scale] calibration not saved; using default %.6f counts/g\n", scaleCountsPerGram);
  }
  scaleLastDataMs = millis();
  scaleRateAt = scaleLastDataMs;

  uint64_t mac = ESP.getEfuseMac();
  snprintf(clientId, sizeof(clientId), "nmlc-%04x%08x", (unsigned)(mac >> 32) & 0xFFFF, (unsigned)(mac & 0xFFFFFFFF));
  mqtt.setServer(MQTT_HOST, MQTT_PORT);
  mqtt.setCallback(onMessage);
  mqtt.setBufferSize(1536);
  mqtt.setSocketTimeout(5);

  WiFi.mode(WIFI_STA);
  wm.setDebugOutput(false);  // シリアルには自前の 1 行ログだけを出す
  idParam = new WiFiManagerParameter("cid", "コースターID（のみログの設定画面に表示される小文字英数字）", "", 32,
                                     coasterId.length() ? "placeholder='空欄なら今のIDのまま' autocapitalize='none' autocorrect='off'"
                                                        : "autocapitalize='none' autocorrect='off'");
  wm.addParameter(idParam);
  wm.setSaveParamsCallback(onSaveParams);
  wm.setConfigPortalBlocking(false);
  wm.setTitle("Nomilog Coaster");
  std::vector<const char *> menu = {"wifi"};
  wm.setMenu(menu);

  if (needSetup()) startPortal();
  else beginWifi();
}

void loop() {
  serviceButton();
  serviceScale();
  serviceScaleSerial();
  if (!resetPending) serviceNet();
  if (!timeLogged && timeSynced()) {
    timeLogged = true;
    Serial.println("[time] NTP time acquired");
  }
  serviceLeds();
}
