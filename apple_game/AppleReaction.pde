PImage[] fallPitFrames = new PImage[19];
int fallPitFrameIndex = 0;
int lastFallPitFrameTime = 0;
boolean isFallPitAnimationPlaying = false;
final int FALL_PIT_FRAME_DURATION_MS = 80;

void loadAppleReactionAssets() {
  for (int i = 0; i < fallPitFrames.length; i++) {
    String framePath = "fall_pit_animation/pit" + (i + 1) + ".PNG";
    fallPitFrames[i] = loadRequiredImage(framePath);
  }
}

void handleAppleReactionKey(char pressedKey) {
  char reactionKey = Character.toUpperCase(pressedKey);
  if (reactionKey != 'A' && reactionKey != 'B' && reactionKey != 'E' && reactionKey != 'D') {
    return;
  }
  if (!beginGameAction()) {
    return;
  }

  if (reactionKey == 'A') {
    appleIsAngry = true;
  } else if (reactionKey == 'B') {
    appleIsBlue = true;
  } else if (reactionKey == 'E') {
    appleHasEyes = true;
    appleEyeRotation = atan2(mouseY - height / 2.0, mouseX - width / 2.0);
  } else if (reactionKey == 'D') {
    fallPitFrameIndex = 0;
    lastFallPitFrameTime = millis();
    isFallPitAnimationPlaying = true;
  }
}

void updateAppleReaction() {
  if (appleHasEyes && !isGameInputLocked) {
    appleEyeRotation = atan2(mouseY - height / 2.0, mouseX - width / 2.0);
  }
}

void drawFallPitAnimation() {
  image(fallPitFrames[fallPitFrameIndex], 395, 302, 531, 531);

  if (millis() - lastFallPitFrameTime >= FALL_PIT_FRAME_DURATION_MS) {
    lastFallPitFrameTime = millis();
    fallPitFrameIndex++;
    if (fallPitFrameIndex >= fallPitFrames.length) {
      resetAppleReactionState();
    }
  }
}
