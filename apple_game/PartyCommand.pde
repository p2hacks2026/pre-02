final int PARTY_APPLE_COLUMNS = 8;
final int PARTY_APPLE_ROWS = 8;
final int PARTY_APPLE_COUNT = PARTY_APPLE_COLUMNS * PARTY_APPLE_ROWS;
boolean isPartyMode = false;
float[] partyAppleAngles = new float[PARTY_APPLE_COUNT];
float[] partyAppleScales = new float[PARTY_APPLE_COUNT];

void startPartyMode() {
  isPartyMode = true;
  for (int i = 0; i < PARTY_APPLE_COUNT; i++) {
    partyAppleAngles[i] = random(-PI / 5, PI / 5);
    partyAppleScales[i] = random(1.8, 3.0);
  }
}

void drawPartyApples() {
  if (!isPartyMode) {
    return;
  }

  float cellWidth = width / (float) PARTY_APPLE_COLUMNS;
  float cellHeight = height / (float) PARTY_APPLE_ROWS;

  for (int i = 0; i < PARTY_APPLE_COUNT; i++) {
    int column = i % PARTY_APPLE_COLUMNS;
    int row = i / PARTY_APPLE_COLUMNS;
    float appleWidth = cellWidth * partyAppleScales[i];
    float appleHeight = appleWidth * appleImage.height / (float) appleImage.width;
    pushMatrix();
    translate((column + 0.5) * cellWidth, (row + 0.5) * cellHeight);
    rotate(partyAppleAngles[i]);
    image(appleImage, 0, 0, appleWidth, appleHeight);
    popMatrix();
  }
}

void resetPartyMode() {
  isPartyMode = false;
}
