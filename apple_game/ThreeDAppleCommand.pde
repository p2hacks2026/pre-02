PShape threeDAppleModel;
boolean isThreeDAppleMode = false;

final float THREE_D_APPLE_MODEL_SCALE = 100.0;
final float THREE_D_APPLE_MODEL_CENTER_X = 0.081691;
final float THREE_D_APPLE_MODEL_CENTER_Y = 29.2429545;
final float THREE_D_APPLE_MODEL_CENTER_Z = 0;
final int THREE_D_APPLE_ROTATION_DURATION_MS = 350;

float threeDAppleRotationX = 0;
float threeDAppleRotationY = 0;
float threeDAppleRotationZ = 0;
float threeDAppleRotationStartX = 0;
float threeDAppleRotationStartY = 0;
float threeDAppleRotationStartZ = 0;
float threeDAppleRotationTargetX = 0;
float threeDAppleRotationTargetY = 0;
float threeDAppleRotationTargetZ = 0;
int threeDAppleRotationStartedAt = 0;
boolean isThreeDAppleRotating = false;

void loadThreeDAppleAssets() {
  threeDAppleModel = loadShape("3D_apple/3D_apple.obj");
  if (threeDAppleModel == null) {
    throw new RuntimeException("3Dリンゴモデルを読み込めません: data/3D_apple/3D_apple.obj");
  }
}

void startThreeDAppleMode() {
  isThreeDAppleMode = true;
  isGameInputLocked = true;
  appleIsVisible = false;
}

void resetThreeDAppleMode() {
  isThreeDAppleMode = false;
  appleIsVisible = true;
  threeDAppleRotationX = 0;
  threeDAppleRotationY = 0;
  threeDAppleRotationZ = 0;
  threeDAppleRotationStartX = 0;
  threeDAppleRotationStartY = 0;
  threeDAppleRotationStartZ = 0;
  threeDAppleRotationTargetX = 0;
  threeDAppleRotationTargetY = 0;
  threeDAppleRotationTargetZ = 0;
  threeDAppleRotationStartedAt = 0;
  isThreeDAppleRotating = false;
}

void handleThreeDAppleMousePressed() {
  if (mouseButton != LEFT) {
    return;
  }

  updateThreeDAppleRotation();
  threeDAppleRotationStartX = threeDAppleRotationX;
  threeDAppleRotationStartY = threeDAppleRotationY;
  threeDAppleRotationStartZ = threeDAppleRotationZ;
  threeDAppleRotationTargetX = threeDAppleRotationX;
  threeDAppleRotationTargetY = threeDAppleRotationY;
  threeDAppleRotationTargetZ = threeDAppleRotationZ;

  int rotationAxis = (int) random(3);
  if (rotationAxis == 0) {
    threeDAppleRotationTargetX += HALF_PI;
  } else if (rotationAxis == 1) {
    threeDAppleRotationTargetY += HALF_PI;
  } else {
    threeDAppleRotationTargetZ += HALF_PI;
  }

  threeDAppleRotationStartedAt = millis();
  isThreeDAppleRotating = true;
}

void updateThreeDAppleRotation() {
  if (!isThreeDAppleRotating) {
    return;
  }

  float progress = constrain(
    (millis() - threeDAppleRotationStartedAt)
      / (float) THREE_D_APPLE_ROTATION_DURATION_MS,
    0,
    1
  );
  float easedProgress = progress * progress * (3 - 2 * progress);
  threeDAppleRotationX = lerp(
    threeDAppleRotationStartX,
    threeDAppleRotationTargetX,
    easedProgress
  );
  threeDAppleRotationY = lerp(
    threeDAppleRotationStartY,
    threeDAppleRotationTargetY,
    easedProgress
  );
  threeDAppleRotationZ = lerp(
    threeDAppleRotationStartZ,
    threeDAppleRotationTargetZ,
    easedProgress
  );

  if (progress >= 1) {
    isThreeDAppleRotating = false;
  }
}

void drawThreeDApple() {
  if (!isThreeDAppleMode || threeDAppleModel == null) {
    return;
  }

  updateThreeDAppleRotation();
  lights();
  pushMatrix();
  translate(width / 2.0, height / 2.0, 0);
  rotateX(threeDAppleRotationX);
  rotateY(threeDAppleRotationY);
  rotateZ(threeDAppleRotationZ);
  // Correct the model's inverted vertical orientation.
  rotateX(PI);
  scale(THREE_D_APPLE_MODEL_SCALE);
  translate(
    -THREE_D_APPLE_MODEL_CENTER_X,
    -THREE_D_APPLE_MODEL_CENTER_Y,
    -THREE_D_APPLE_MODEL_CENTER_Z
  );
  shape(threeDAppleModel);
  popMatrix();

  pushStyle();
  textAlign(CENTER, CENTER);
  textSize(24);
  fill(35);
  text("Ctrl+Rでリセット", width / 2.0, height * 0.875);
  popStyle();
}