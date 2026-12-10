PImage[] bubbleFrames = new PImage[6];
PImage[] waterFrames = new PImage[6];
PImage[] shineFrames = new PImage[5];
int washStage = 0;
int washFrameIndex = 0;
int lastWashFrameTime = 0;
boolean isWashAnimationPlaying = false;
boolean isWashWaiting = false;
final int WASH_FRAME_DURATION_MS = 80;

void loadWashAssets() {
  for (int i = 0; i < bubbleFrames.length; i++) {
    bubbleFrames[i] = loadRequiredImage("wash_annimation/bubble" + (i + 1) + ".PNG");
    waterFrames[i] = loadRequiredImage("wash_annimation/water" + (i + 1) + ".PNG");
  }
  for (int i = 0; i < shineFrames.length; i++) {
    shineFrames[i] = loadRequiredImage("wash_annimation/shine" + (i + 1) + ".PNG");
  }
}

void startWashAnimation() {
  washStage = 0;
  washFrameIndex = 0;
  lastWashFrameTime = millis();
  isWashWaiting = false;
  isWashAnimationPlaying = true;
}

void drawWashAnimation() {
  drawApple();

  PImage[] frames = washStage == 0
    ? bubbleFrames
    : washStage == 1 ? waterFrames : shineFrames;
  image(frames[washFrameIndex], width / 2.0, height / 2.0, 640, 640);

  if (millis() - lastWashFrameTime < WASH_FRAME_DURATION_MS) {
    return;
  }
  lastWashFrameTime = millis();
  washFrameIndex++;
  if (washFrameIndex >= frames.length) {
    washStage++;
    washFrameIndex = 0;
    if (washStage >= 3) {
      isWashAnimationPlaying = false;
      isWashWaiting = true;
    }
  }
}

void handleWashAnimationMousePressed() {
  if (isWashWaiting && isMouseOverApple()) {
    startWashAnimation();
  }
}

void resetWashAnimation() {
  washStage = 0;
  washFrameIndex = 0;
  lastWashFrameTime = 0;
  isWashAnimationPlaying = false;
  isWashWaiting = false;
}
