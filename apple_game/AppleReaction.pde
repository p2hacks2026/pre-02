PImage[] fallPitFrames = new PImage[19];
int fallPitFrameIndex = 0;
int lastFallPitFrameTime = 0;
boolean isFallPitAnimationPlaying = false;
final int FALL_PIT_FRAME_DURATION_MS = 80;

PImage[] vanishFrames = new PImage[7];
int vanishFrameIndex = 0;
int lastVanishFrameTime = 0;
boolean isVanishAnimationPlaying = false;
final int VANISH_FRAME_DURATION_MS = 80;

void loadAppleReactionAssets() {
  for (int i = 0; i < fallPitFrames.length; i++) {
    String framePath = "fall_pit_animation/pit" + (i + 1) + ".PNG";
    fallPitFrames[i] = loadRequiredImage(framePath);
  }

  for (int i = 0; i < vanishFrames.length; i++) {
    String framePath = "vanish/vanish" + (i + 1) + ".PNG";
    vanishFrames[i] = loadRequiredImage(framePath);
  }
}

void handleAppleReactionKey(char pressedKey) {
  char reactionKey = Character.toUpperCase(pressedKey);
  if (reactionKey != 'A' && reactionKey != 'B' && reactionKey != 'E' && reactionKey != 'D' && reactionKey != 'V') {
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
  } else if (reactionKey == 'V') {
    appleIsVisible = true;
    vanishFrameIndex = 0;
    lastVanishFrameTime = millis();
    isVanishAnimationPlaying = true;
  }
}

void updateAppleReaction() {
  if (appleHasEyes) {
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

void drawVanishAnimation() {
  if (appleIsVisible) {
    drawApple();
  }
  image(
    vanishFrames[vanishFrameIndex],
    width / 2.0,
    height / 2.0,
    GAME_APPLE_WIDTH * 1.2,
    GAME_APPLE_WIDTH * 1.2
  );

  if (millis() - lastVanishFrameTime >= VANISH_FRAME_DURATION_MS) {
    lastVanishFrameTime = millis();
    if (vanishFrameIndex == vanishFrames.length - 2) {
      appleIsVisible = false;
    }

    vanishFrameIndex++;
    if (vanishFrameIndex >= vanishFrames.length) {
      vanishFrameIndex = 0;
      isVanishAnimationPlaying = false;
    }
  }
}
