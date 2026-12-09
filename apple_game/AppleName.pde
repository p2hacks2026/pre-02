boolean isAppleNameMode = false;
boolean skipAppleNameModeKeyTyped = false;
String appleName = "";

boolean toggleAppleNameMode() {
  if (isAppleNameMode) {
    isAppleNameMode = false;
    return true;
  }

  if (screenState != GAME_SCREEN
    || isGameInputLocked
    || isAppleMoveMode
    || isAppleZoomMode) {
    return false;
  }

  isAppleNameMode = true;
  skipAppleNameModeKeyTyped = true;
  return true;
}

void handleAppleNameKeyPressed() {
  if (key == ESC || key == ENTER || key == RETURN) {
    if (key == ESC) {
      key = 0;
    }
    isAppleNameMode = false;
  } else if (key == BACKSPACE && appleName.length() > 0) {
    int lastCodePoint = appleName.offsetByCodePoints(appleName.length(), -1);
    appleName = appleName.substring(0, lastCodePoint);
  }
}

void handleAppleNameKeyTyped() {
  if (screenState != GAME_SCREEN || !isAppleNameMode) {
    return;
  }

  if (skipAppleNameModeKeyTyped) {
    skipAppleNameModeKeyTyped = false;
    if (Character.toUpperCase(key) == 'N') {
      return;
    }
  }

  if (key != CODED && !Character.isISOControl(key)) {
    appleName += key;
  }
}

void resetAppleNameMode() {
  isAppleNameMode = false;
  skipAppleNameModeKeyTyped = false;
}

void drawAppleNameInput() {
  float padding = 14;
  String label = "Name：";
  float boxHeight = 48;

  pushStyle();
  rectMode(CENTER);
  textFont(titleFont);
  textSize(22);
  float boxWidth = constrain(
    textWidth(label) + textWidth(appleName) + padding * 2 + 16,
    480,
    width - 40
  );
  float boxX = width / 2.0;
  float boxY = height - height * 0.875;
  textAlign(LEFT, CENTER);
  fill(255);
  stroke(75);
  strokeWeight(2);
  rect(boxX, boxY, boxWidth, boxHeight, 8);

  fill(35);
  noStroke();
  float textX = boxX - boxWidth / 2.0 + padding;
  float textY = boxY;
  text(label, textX, textY);
  float valueX = textX + textWidth(label) + 8;
  float valueWidth = boxX + boxWidth / 2.0 - padding - valueX;
  String visibleName = appleName;
  while (visibleName.length() > 0 && textWidth(visibleName) > valueWidth - 8) {
    int firstCodePointEnd = visibleName.offsetByCodePoints(0, 1);
    visibleName = visibleName.substring(firstCodePointEnd);
  }
  text(visibleName, valueX, textY);
  if ((millis() / 500) % 2 == 0) {
    float caretX = min(valueX + textWidth(visibleName) + 1, valueX + valueWidth - 2);
    stroke(35);
    strokeWeight(1);
    line(caretX, boxY - 12, caretX, boxY + 12);
  }
  popStyle();
}
