// YatriCard / Janyatra ESP32 Validator Firmware
// Hardware: ESP32 + MFRC522 RFID + NEO-6M GPS + SSD1306 OLED + Buzzer
// PlatformIO: platformio.ini in firmware/

#include <WiFi.h>
#include <Firebase_ESP_Client.h>
#include <MFRC522.h>
#include <TinyGPS++.h>
#include <ArduinoJson.h>
#include <Wire.h>
#include <Adafruit_GFX.h>
#include <Adafruit_SSD1306.h>

// ========== CONFIGURATION ==========
// Wi-Fi and Firebase credentials live in secrets.h, which is gitignored. Copy
// secrets.h.example to secrets.h and fill it in. Never commit real credentials
// (and see the security note there: the FIREBASE_AUTH legacy secret is a
// full-admin key that must be replaced with a per-device credential + App Check
// before production).
#include "secrets.h"

// ========== PIN DEFINITIONS ==========
// RFID MFRC522 (SPI)
#define RFID_SS    21
#define RFID_RST   22
#define RFID_MOSI  23
#define RFID_MISO  19
#define RFID_SCK   18

// GPS NEO-6M (UART2)
#define GPS_RX     16  // ESP32 RX2 <- GPS TX
#define GPS_TX     17  // ESP32 TX2 -> GPS RX

// OLED SSD1306 (I2C)
#define OLED_SDA   4
#define OLED_SCL   5
#define OLED_RST   -1  // Shared with ESP32 reset

// Buzzer
#define BUZZER_PIN 2

// ========== OBJECTS ==========
MFRC522 rfid(RFID_SS, RFID_RST);
TinyGPSPlus gps;
HardwareSerial gpsSerial(2);
Adafruit_SSD1306 display(128, 64, &Wire, OLED_RST);
FirebaseData fbdo;
FirebaseAuth auth;
FirebaseConfig config;

String validatorId = "val_001";
String busId = "bus_001";
unsigned long lastGpsSend = 0;
String lastCardUid = "";
unsigned long lastTapTime = 0;
String lastTapEvent = "";

void setup() {
  Serial.begin(115200);
  gpsSerial.begin(9600, SERIAL_8N1, GPS_RX, GPS_TX);
  
  // OLED
  Wire.begin(OLED_SDA, OLED_SCL);
  if (!display.begin(SSD1306_SWITCHCAPVCC, 0x3C)) {
    Serial.println("OLED init failed");
  }
  display.clearDisplay();
  display.setTextSize(1);
  display.setTextColor(WHITE);
  showMsg("Starting...");

  // RFID
  SPI.begin(RFID_SCK, RFID_MISO, RFID_MOSI, RFID_SS);
  rfid.PCD_Init();
  rfid.PCD_SetAntennaGain(rfid.RxGain_max);

  // Buzzer
  pinMode(BUZZER_PIN, OUTPUT);
  digitalWrite(BUZZER_PIN, LOW);

  // WiFi
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  showMsg("WiFi...");
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
  Serial.println("\nWiFi connected: " + WiFi.localIP().toString());

  // Firebase
  config.host = FIREBASE_HOST;
  config.signer.tokens.legacy_token = FIREBASE_AUTH;
  Firebase.begin(&config, &auth);
  Firebase.reconnectWiFi(true);
  
  showMsg("Ready\nTap Card");
  Serial.println("System ready");
}

void loop() {
  // Feed GPS
  while (gpsSerial.available()) {
    gps.encode(gpsSerial.read());
  }

  // Send GPS location every 5 seconds
  if (millis() - lastGpsSend > 5000 && gps.location.isValid()) {
    sendLocation();
    lastGpsSend = millis();
  }

  // Check RFID
  if (!rfid.PICC_IsNewCardPresent() || !rfid.PICC_ReadCardSerial()) {
    return;
  }

  String uid = getUidHex();
  
  // Debounce: ignore same card within 2 seconds
  if (uid == lastCardUid && millis() - lastTapTime < 2000) {
    rfid.PICC_HaltA();
    rfid.PCD_StopCrypto1();
    return;
  }

  // Determine event type (toggle for demo)
  String event = (lastTapEvent == "tap_in") ? "tap_out" : "tap_in";
  lastTapEvent = event;
  lastCardUid = uid;
  lastTapTime = millis();

  // Feedback
  beep(100);
  showTap(event, uid);

  // Send to Firebase
  sendTapEvent(uid, event);

  rfid.PICC_HaltA();
  rfid.PCD_StopCrypto1();
  delay(500);
}

String getUidHex() {
  String uid = "";
  for (byte i = 0; i < rfid.uid.size; i++) {
    if (rfid.uid.uidByte[i] < 0x10) uid += "0";
    uid += String(rfid.uid.uidByte[i], HEX);
  }
  uid.toUpperCase();
  return uid;
}

void sendTapEvent(String uid, String event) {
  if (!Firebase.ready()) return;
  
  JsonDocument doc;
  doc["uid"] = uid;
  doc["lat"] = gps.location.lat();
  doc["lng"] = gps.location.lng();
  doc["ts"] = millis();  // Use NTP in production
  doc["event"] = event;
  doc["stopId"] = getNearestStop();
  doc["busId"] = busId;

  String path = "/validators/" + validatorId + "/events";
  if (Firebase.RTDB.pushJSON(&fbdo, path.c_str(), &doc)) {
    Serial.println("Tap sent: " + event);
  } else {
    Serial.println("Firebase error: " + fbdo.errorReason());
  }
}

void sendLocation() {
  if (!Firebase.ready() || !gps.location.isValid()) return;
  
  JsonDocument doc;
  doc["lat"] = gps.location.lat();
  doc["lng"] = gps.location.lng();
  doc["ts"] = millis();
  doc["speed"] = gps.speed.kmph();
  
  Firebase.RTDB.setJSON(&fbdo, "/buses/" + busId + "/location", &doc);
  Firebase.RTDB.setString(&fbdo, "/buses/" + busId + "/validatorId", validatorId);
  Firebase.RTDB.setString(&fbdo, "/buses/" + busId + "/status", "active");
}

String getNearestStop() {
  // Simplified - in production use reverse geocoding or stop database
  static String stops[] = {"stop_ratnapark", "stop_kamalpokhari", "stop_baneshwor", "stop_koteshwor"};
  return stops[random(0, 4)];
}

void showMsg(String msg) {
  display.clearDisplay();
  display.setCursor(0, 0);
  display.println(msg);
  display.display();
}

void showTap(String event, String uid) {
  display.clearDisplay();
  display.setCursor(0, 0);
  display.setTextSize(2);
  display.println(event == "tap_in" ? "ENTRY" : "EXIT");
  display.setTextSize(1);
  display.println(uid.substring(0, 8));
  display.display();
}

void beep(int ms) {
  digitalWrite(BUZZER_PIN, HIGH);
  delay(ms);
  digitalWrite(BUZZER_PIN, LOW);
}