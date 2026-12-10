
const int depthPin = A0;

const int redPin = 9;
const int greenPin = 10;
const int bluePin = 11;

// Set the RGB LED colour for each depth zone.
// Common cathode RGB LED.
void setColour(int zone) {
  switch (zone) {

    case 0: // SURFACE: blue/cyan
      analogWrite(redPin, 0);
      analogWrite(greenPin, 100);
      analogWrite(bluePin, 255);
      break;

    case 1: // TWILIGHT: turquoise
      analogWrite(redPin, 0);
      analogWrite(greenPin, 200);
      analogWrite(bluePin, 150);
      break;

    case 2: // MIDNIGHT: purple
      analogWrite(redPin, 120);
      analogWrite(greenPin, 0);
      analogWrite(bluePin, 200);
      break;

    case 3: // ABYSS: dark red
      analogWrite(redPin, 180);
      analogWrite(greenPin, 10);
      analogWrite(bluePin, 0);
      break;
  }
}

void setup() {
  Serial.begin(9600);

  pinMode(redPin, OUTPUT);
  pinMode(greenPin, OUTPUT);
  pinMode(bluePin, OUTPUT);

  setColour(0);
}

void loop() {

  // Send potentiometer readings to SuperCollider.
  int depthValue = analogRead(depthPin);
  Serial.println(depthValue);

  // Receive depth zone commands from SuperCollider.
  while (Serial.available() > 0) {
    char command = Serial.read();

    if (command >= '0' && command <= '3') {
      setColour(command - '0');
    }
  }

  delay(50);
}
