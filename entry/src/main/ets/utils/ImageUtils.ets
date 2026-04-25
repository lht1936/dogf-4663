import picker from '@ohos.file.picker';
import common from '@ohos.app.ability.common';
import fs from '@ohos.file.fs';

export class ImageUtils {
  static async selectImage(context: Context): Promise<string> {
    try {
      const photoPicker = new picker.PhotoViewPicker();
      const result = await photoPicker.select({
        MIMEType: picker.PhotoViewMIMETypes.IMAGE_TYPE,
        maxSelectNumber: 1
      });

      if (result.photoUris && result.photoUris.length > 0) {
        return result.photoUris[0];
      }
      return '';
    } catch (err) {
      console.error('Select image failed: ' + JSON.stringify(err));
      return '';
    }
  }

  static async copyImageToSandbox(context: Context, sourceUri: string): Promise<string> {
    try {
      const timestamp = Date.now();
      const fileName = `clothing_${timestamp}.jpg`;
      const targetDir = context.filesDir + '/images';

      if (!fs.accessSync(targetDir)) {
        fs.mkdirSync(targetDir);
      }

      const targetPath = `${targetDir}/${fileName}`;

      const sourceFile = fs.openSync(sourceUri, fs.OpenMode.READ_ONLY);
      const targetFile = fs.openSync(targetPath, fs.OpenMode.CREATE | fs.OpenMode.READ_WRITE);

      const stat = fs.statSync(sourceUri);
      const buffer = new ArrayBuffer(stat.size);
      fs.readSync(sourceFile.fd, buffer);
      fs.writeSync(targetFile.fd, buffer);

      fs.closeSync(sourceFile);
      fs.closeSync(targetFile);

      return targetPath;
    } catch (err) {
      console.error('Copy image failed: ' + JSON.stringify(err));
      return '';
    }
  }

  static deleteImage(path: string): void {
    try {
      if (fs.accessSync(path)) {
        fs.unlinkSync(path);
      }
    } catch (err) {
      console.error('Delete image failed: ' + JSON.stringify(err));
    }
  }
}
