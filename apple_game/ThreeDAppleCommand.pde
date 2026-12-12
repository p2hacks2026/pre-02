PShape threeDAppleModel;
boolean isThreeDAppleMode = false;

final float THREE_D_APPLE_MODEL_SCALE = 100.0;
final float THREE_D_APPLE_MODEL_CENTER_X = 0.081691;
final float THREE_D_APPLE_MODEL_CENTER_Y = 29.2429545;
final float THREE_D_APPLE_MODEL_CENTER_Z = 0;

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
}

void drawThreeDApple() {
  if (!isThreeDAppleMode || threeDAppleModel == null) {
    return;
  }

  lights();
  pushMatrix();
  translate(width / 2.0, height / 2.0, 0);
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