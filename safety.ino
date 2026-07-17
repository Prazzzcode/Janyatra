#include <Wire.h>
#include <Adafruit_GFX.h>
#include <Adafruit_SSD1306.h>
#include <DHT.h>
#include <Adafruit_MPU6050.h>
#include <Adafruit_Sensor.h>

#define SCREEN_WIDTH 128
#define SCREEN_HEIGHT 64

Adafruit_SSD1306 display(SCREEN_WIDTH, SCREEN_HEIGHT, &Wire, -1);

#define DHTPIN 2
#define DHTTYPE DHT22
DHT dht(DHTPIN, DHTTYPE);

Adafruit_MPU6050 mpu;

#define MQ7 A0

#define GREEN_LED 8
#define RED_LED 9
#define BUZZER 10

const int smokeThreshold = 350;
const float tempThreshold = 40.0;
const float tiltThreshold = 35.0;

void setup()
{
  Serial.begin(9600);

  pinMode(GREEN_LED, OUTPUT);
  pinMode(RED_LED, OUTPUT);
  pinMode(BUZZER, OUTPUT);

  digitalWrite(GREEN_LED, HIGH);

  dht.begin();

  if(!display.begin(SSD1306_SWITCHCAPVCC,0x3C))
  {
    while(1);
  }

  if(!mpu.begin())
  {
    while(1);
  }

  display.clearDisplay();
  display.display();
}

void smokeAlarm()
{
  for(int i=0;i<3;i++)
  {
    tone(BUZZER,1000);
    delay(300);
    noTone(BUZZER);
    delay(300);
  }
}

void tempAlarm()
{
  for(int i=0;i<5;i++)
  {
    digitalWrite(GREEN_LED,HIGH);
    digitalWrite(RED_LED,HIGH);

    tone(BUZZER,1500);

    delay(250);

    digitalWrite(GREEN_LED,LOW);
    digitalWrite(RED_LED,LOW);

    noTone(BUZZER);

    delay(250);
  }
}

void tiltWarning()
{
  for(int i=0;i<8;i++)
  {
    digitalWrite(GREEN_LED,!digitalRead(GREEN_LED));
    digitalWrite(RED_LED,!digitalRead(RED_LED));
    delay(200);
  }
}

void showMessage(String line1,String line2)
{
  display.clearDisplay();

  display.setTextSize(1);
  display.setTextColor(WHITE);

  display.setCursor(0,10);
  display.println(line1);

  display.setCursor(0,30);
  display.println(line2);

  display.display();
}

void loop()
{
  float temp = dht.readTemperature();

  int smoke = analogRead(MQ7);

  sensors_event_t a,g,tempMpu;
  mpu.getEvent(&a,&g,&tempMpu);

  float angleX = atan2(a.acceleration.y,a.acceleration.z)*180/PI;

  if(smoke > smokeThreshold)
  {
    showMessage("WARNING","Smoke Detected");
    smokeAlarm();
  }

  else if(abs(angleX) > tiltThreshold)
  {
    showMessage("WARNING","Bus Tilted");
    tiltWarning();
  }

  else if(temp > tempThreshold)
  {
    showMessage("WARNING","High Temperature");
    tempAlarm();
  }

  else
  {
    digitalWrite(GREEN_LED,HIGH);
    digitalWrite(RED_LED,LOW);
    noTone(BUZZER);

    display.clearDisplay();

    display.setCursor(0,0);
    display.setTextSize(1);
    display.println("BUS STATUS");

    display.println("");
    display.print("Temp: ");
    display.print(temp);
    display.println(" C");

    display.print("Smoke: ");
    display.println(smoke);

    display.println("");

    display.println("Everything Normal");

    display.display();
  }

  delay(500);
}