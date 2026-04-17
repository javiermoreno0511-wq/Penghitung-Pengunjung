#include <Servo.h>
const int IR1_PIN = 2; 
const int IR2_PIN = 3; 
const int SERVO1_PIN = 9; 
const int SERVO2_PIN = 10; 
const int BUZZER_PIN = 8; 
const int LED_GREEN_PIN = 4; 
const int LED_RED_PIN = 5; 
const int LED_YELLOW_PIN = 6; 

Servo servo1;
Servo servo2;

int jumlahOrang = 0;
const int MAX_CAPACITY = 10;

bool ir1Prev = HIGH;
bool ir2Prev = HIGH;
void setup() {
  Serial.begin(9600);

  pinMode(IR1_PIN, INPUT);
  pinMode(IR2_PIN, INPUT);
  pinMode(BUZZER_PIN, OUTPUT);

  pinMode(LED_GREEN_PIN, OUTPUT);
  pinMode(LED_RED_PIN, OUTPUT);
  pinMode(LED_YELLOW_PIN, OUTPUT);
  pinMode(LOCK_LED_PIN, OUTPUT);

  servo1.attach(SERVO1_PIN);
  servo2.attach(SERVO2_PIN);

  servo1.write(0);
  servo2.write(0);
}

void loop() {

  int ir1 = digitalRead(IR1_PIN);
  int ir2 = digitalRead(IR2_PIN);

  bool beepPendek = false;

  if (!lockMode) {

    if (ir1 == LOW && ir1Prev == HIGH && ir2 == HIGH) {
      if (jumlahOrang < MAX_CAPACITY) {
        jumlahOrang++;
        beepPendek = true;
      }
    }

    if (ir2 == LOW && ir2Prev == HIGH && ir1 == HIGH) {
      if (jumlahOrang > 0) {
        jumlahOrang--;
        beepPendek = true;
      }
    }
  }

  ir1Prev = ir1;
  ir2Prev = ir2;

  bool ledGreen = jumlahOrang < 8;
  bool ledYellow = jumlahOrang >= 8 && jumlahOrang < 10;
  bool ledRedFull = jumlahOrang == 10;

  digitalWrite(LED_GREEN_PIN, ledGreen);
  digitalWrite(LED_YELLOW_PIN, ledYellow);
  digitalWrite(LED_RED_PIN, ledRedFull);

  digitalWrite(LOCK_LED_PIN, lockMode ? HIGH : LOW);

  if (beepPendek) {
    tone(BUZZER_PIN, 1500, 120);
  } 
  else if (jumlahOrang == MAX_CAPACITY) {
    tone(BUZZER_PIN, 800);
  } 
  else {
    noTone(BUZZER_PIN);
  }

  String msg = "LG:" + String(ledGreen) + ",";
  msg += "LY:" + String(ledYellow) + ",";
  msg += "LR:" + String(ledRedFull) + ",";
  msg += "JML:" + String(jumlahOrang) + ",";
  msg += "LOCK:" + String(lockMode);
  Serial.println(msg);

  if (Serial.available() > 0) {
    String input = Serial.readStringUntil('\n');
    input.trim();

    if (input.startsWith("S")) {
      int sep = input.indexOf(':');
      if (sep > 1) {
        int s1 = input.substring(1, sep).toInt();
        int s2 = input.substring(sep + 1).toInt();
        servo1.write(s1);
        servo2.write(s2);
      }
    }

    else if (input.startsWith("LOCK:")) {
      lockMode = input.substring(5).toInt() == 1;
      if (lockMode) noTone(BUZZER_PIN);
    }
  }

  delay(40);
}
