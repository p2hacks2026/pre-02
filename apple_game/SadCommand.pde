PImage sadAppleImage;

PImage loadSadAppleImage() {
  PImage sourceImage = loadRequiredImage("apple_face/sad.PNG");
  sourceImage.loadPixels();

  int minX = sourceImage.width;
  int minY = sourceImage.height;
  int maxX = -1;
  int maxY = -1;
  for (int y = 0; y < sourceImage.height; y++) {
    for (int x = 0; x < sourceImage.width; x++) {
      int alpha = (sourceImage.pixels[y * sourceImage.width + x] >>> 24) & 0xFF;
      if (alpha == 0) {
        continue;
      }
      minX = min(minX, x);
      minY = min(minY, y);
      maxX = max(maxX, x);
      maxY = max(maxY, y);
    }
  }

  if (maxX < minX || maxY < minY) {
    throw new IllegalStateException("sad画像に表示可能な画素がありません");
  }
  return sourceImage.get(minX, minY, maxX - minX + 1, maxY - minY + 1);
}
