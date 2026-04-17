import processing.serial.*;

Serial myPort;

boolean ledRed = false;
boolean ledYellow = false;
boolean ledGreen = false;

boolean lockState = false;  // LED keempat
int visitors = 0;

boolean hoverLock = false;
boolean hoverOpen = false;

String roomStatus = "Kosong";

void setup() {
  size(600, 400);
  println(Serial.list());
  myPort = new Serial(this, "COM6", 9600); 
  myPort.bufferUntil('\n');
  textSize(18);
}
void draw() {
  background(230);

  fill(0);
  textAlign(CENTER);
  textSize(24);
  text("Sistem Penghitung Pengunjung", width/2, 40);

  textSize(40);
  text(visitors, width/2, 110);

  textSize(22);
  if (lockState) roomStatus = "Terkunci (IR Mati)";
  else if (visitors == 0) roomStatus = "Kosong";
  else if (visitors < 8) roomStatus = "Sedikit";
  else if (visitors < 10) roomStatus = "Hampir Penuh";
  else roomStatus = "Penuh";

  fill(lockState ? color(200, 0, 120) :
       visitors < 8 ? color(0,150,0) :
       visitors < 10 ? color(255,165,0) :
       color(255,0,0));
  text("Status Ruangan: " + roomStatus, width/2, 160);

  
  drawLED(width/2 - 180, 250, ledGreen, color(0,255,0));   // Hijau
  drawLED(width/2 - 60, 250, ledYellow, color(255,255,0)); // Kuning
  drawLED(width/2 + 60, 250, ledRed, color(255,0,0));      // Merah - kapasitas penuh
  drawLED(width/2 + 180, 250, lockState, color(200,0,0));  // Merah - servo terkunci

  fill(0);
  textSize(14);
  text("M", width/2 - 180, 290);
  text("K", width/2 - 60, 290);
  text("H", width/2 + 60, 290);
  text("LOCK", width/2 + 180, 290);

  int btnW = 150, btnH = 50;
  int btnLockX = width/2 - btnW - 20;
  int btnOpenX = width/2 + 20;
  int btnY = 380;

  hoverLock = mouseX > btnLockX && mouseX < btnLockX + btnW &&
              mouseY > btnY && mouseY < btnY + btnH;

  hoverOpen = mouseX > btnOpenX && mouseX < btnOpenX + btnW &&
              mouseY > btnY && mouseY < btnY + btnH;

  fill(hoverLock ? color(150) : color(100));
  rect(btnLockX, btnY, btnW, btnH, 10);
  fill(255);
  textAlign(CENTER, CENTER);
  text("Servo (Kunci)", btnLockX + btnW/2, btnY + btnH/2);

  fill(hoverOpen ? color(0,200,0) : color(0,150,0));
  rect(btnOpenX, btnY, btnW, btnH, 10);
  fill(255);
  text("Servo (Buka)", btnOpenX + btnW/2, btnY + btnH/2);
}
void drawLED(float x, float y, boolean state, color c) {
  fill(state ? c : color(180));
  ellipse(x, y, 40, 40);
}
void mousePressed() {

  int btnW = 150, btnH = 50;
  int btnLockX = width/2 - btnW - 20;
  int btnOpenX = width/2 + 20;
  int btnY = 380;

  if (hoverLock) {
    myPort.write("S90:0\n");
    myPort.write("LOCK:1\n");
  }

  if (hoverOpen) {
    myPort.write("S0:90\n");
    myPort.write("LOCK:0\n");
  }
}


void serialEvent(Serial p) {

  String incoming = trim(p.readStringUntil('\n'));
  if (incoming == null || incoming.length() == 0) return;

  String[] parts = split(incoming, ',');
  if (parts.length >= 5) {
    ledGreen = parts[0].substring(3).equals("1");
    ledYellow = parts[1].substring(3).equals("1");
    ledRed = parts[2].substring(3).equals("1");
    visitors = int(parts[3].substring(4));
    lockState = parts[4].substring(5).equals("1");
  }
}
