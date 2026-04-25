import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import picker from '@ohos.file.picker';
import { Clothing } from '../model/Clothing';
import { ClothingCategory, ClothingColor, Season, Occasion } from '../model/Enums';
import { DataManager } from '../data/DataManager';
import { ImageUtils } from '../utils/ImageUtils';
import { RouterParams } from '../common/Router';

class ClothingEditParams {
  clothingId: string = '';
  isEdit: boolean = false;
}

@Entry
@Component
struct ClothingEditPage {
  @State name: string = '';
  @State category: ClothingCategory = ClothingCategory.T_SHIRT;
  @State color: ClothingColor = ClothingColor.BLACK;
  @State seasons: Season[] = [];
  @State occasions: Occasion[] = [];
  @State brand: string = '';
  @State imageUri: string = '';
  @State purchaseDate: string = '';
  @State price: string = '';
  @State notes: string = '';
  @State isEdit: boolean = false;
  @State clothingId: string = '';
  @State isSaving: boolean = false;
  private scroller: Scroller = new Scroller();

  aboutToAppear(): void {
    const paramsObj = router.getParams() as ClothingEditParams;
    if (paramsObj) {
      this.isEdit = paramsObj.isEdit;
      this.clothingId = paramsObj.clothingId;

      if (this.isEdit && this.clothingId) {
        this.loadClothing();
      }
    }
  }

  async loadClothing(): Promise<void> {
    try {
      const clothing = await DataManager.getInstance().getClothingById(this.clothingId);
      if (clothing) {
        this.name = clothing.name;
        this.category = clothing.category;
        this.color = clothing.color;
        this.seasons = [...clothing.seasons];
        this.occasions = [...clothing.occasions];
        this.brand = clothing.brand;
        this.imageUri = clothing.imageUri;
        this.purchaseDate = clothing.purchaseDate;
        this.price = clothing.price > 0 ? clothing.price.toString() : '';
        this.notes = clothing.notes;
      }
    } catch (err) {
      console.error('Load clothing failed: ' + JSON.stringify(err));
    }
  }

  async selectImage(): Promise<void> {
    try {
      const photoPicker = new picker.PhotoViewPicker();
      const result = await photoPicker.select({
        MIMEType: picker.PhotoViewMIMETypes.IMAGE_TYPE,
        maxSelectNumber: 1
      });

      if (result.photoUris && result.photoUris.length > 0) {
        this.imageUri = result.photoUris[0];
      }
    } catch (err) {
      console.error('Select image failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '选择图片失败' });
    }
  }

  async saveClothing(): Promise<void> {
    if (!this.name.trim()) {
      promptAction.showToast({ message: '请输入衣物名称' });
      return;
    }

    this.isSaving = true;
    try {
      let finalImageUri = this.imageUri;
      if (this.imageUri && !this.imageUri.startsWith('/')) {
        const context = getContext(this);
        finalImageUri = await ImageUtils.copyImageToSandbox(context, this.imageUri);
      }

      if (this.isEdit && this.clothingId) {
        const existingClothing = await DataManager.getInstance().getClothingById(this.clothingId);
        if (existingClothing) {
          const updatedClothing: Clothing = {
            id: existingClothing.id,
            name: this.name.trim(),
            category: this.category,
            color: this.color,
            seasons: this.seasons,
            occasions: this.occasions,
            brand: this.brand.trim(),
            imageUri: finalImageUri,
            purchaseDate: this.purchaseDate,
            price: this.price ? parseFloat(this.price) : 0,
            notes: this.notes.trim(),
            createTime: existingClothing.createTime,
            updateTime: Date.now()
          };
          await DataManager.getInstance().updateClothing(updatedClothing);
        }
      } else {
        const clothingInput = {
          name: this.name.trim(),
          category: this.category,
          color: this.color,
          seasons: this.seasons,
          occasions: this.occasions,
          brand: this.brand.trim(),
          imageUri: finalImageUri,
          purchaseDate: this.purchaseDate,
          price: this.price ? parseFloat(this.price) : 0,
          notes: this.notes.trim()
        };
        await DataManager.getInstance().addClothing(clothingInput);
      }

      promptAction.showToast({ message: this.isEdit ? '保存成功' : '添加成功' });
      router.back();
    } catch (err) {
      console.error('Save clothing failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '保存失败' });
    } finally {
      this.isSaving = false;
    }
  }

  toggleSeason(season: Season): void {
    const index = this.seasons.indexOf(season);
    if (index > -1) {
      this.seasons.splice(index, 1);
    } else {
      this.seasons.push(season);
    }
  }

  toggleOccasion(occasion: Occasion): void {
    const index = this.occasions.indexOf(occasion);
    if (index > -1) {
      this.occasions.splice(index, 1);
    } else {
      this.occasions.push(occasion);
    }
  }

  build() {
    Column() {
      Row() {
        Image($r('app.media.icon_back'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.text_primary'))
          .onClick(() => {
            router.back();
          })

        Text(this.isEdit ? '编辑衣物' : '添加衣物')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('保存')
          .fontSize(16)
          .fontColor(this.isSaving ? $r('app.color.text_hint') : $r('app.color.primary'))
          .fontWeight(FontWeight.Medium)
          .onClick(() => {
            if (!this.isSaving) {
              this.saveClothing();
            }
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor($r('app.color.card_background'))

      Scroll(this.scroller) {
        Column() {
          this.ImageSection()

          this.InputSection()

          this.SelectSection('类别', this.category, () => {})

          this.SelectSection('颜色', this.color, () => {})

          this.MultiSelectSection('季节', Object.values(Season), this.seasons,
            (item: string) => this.toggleSeason(item as Season))

          this.MultiSelectSection('场合', Object.values(Occasion), this.occasions,
            (item: string) => this.toggleOccasion(item as Occasion))

          this.TextAreaSection()
        }
        .padding({ left: 16, right: 16, top: 16, bottom: 32 })
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }

  @Builder
  ImageSection() {
    Column() {
      Text('图片')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 8 })

      Row() {
        if (this.imageUri) {
          Stack() {
            Image(this.imageUri)
              .width(100)
              .height(100)
              .borderRadius(8)
              .objectFit(ImageFit.Cover)
              .backgroundColor($r('app.color.placeholder'))

            Column() {
              Image($r('app.media.icon_close'))
                .width(16)
                .height(16)
                .fillColor(Color.White)
            }
            .width(24)
            .height(24)
            .borderRadius(12)
            .backgroundColor('rgba(0, 0, 0, 0.5)')
            .justifyContent(FlexAlign.Center)
            .position({ x: 76, y: 0 })
            .onClick(() => {
              this.imageUri = '';
            })
          }
          .width(100)
          .height(100)
        } else {
          Column() {
            Image($r('app.media.icon_add_photo'))
              .width(32)
              .height(32)
              .fillColor($r('app.color.text_hint'))

            Text('添加图片')
              .fontSize(12)
              .fontColor($r('app.color.text_hint'))
              .margin({ top: 4 })
          }
          .width(100)
          .height(100)
          .borderRadius(8)
          .border({ width: 1, color: $r('app.color.placeholder'), style: BorderStyle.Dashed })
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.selectImage();
          })
        }
      }
      .width('100%')
    }
    .width('100%')
    .padding({ top: 16, bottom: 16 })
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .padding({ left: 16, right: 16 })
    .margin({ bottom: 12 })
  }

  @Builder
  InputSection() {
    Column() {
      this.TextInputRow('名称', '请输入衣物名称', this.name, (value: string) => {
        this.name = value;
      })

      Divider()
        .color($r('app.color.divider'))
        .margin({ left: 16, right: 16 })

      this.TextInputRow('品牌', '请输入品牌（选填）', this.brand, (value: string) => {
        this.brand = value;
      })

      Divider()
        .color($r('app.color.divider'))
        .margin({ left: 16, right: 16 })

      this.TextInputRow('价格', '请输入价格（选填）', this.price, (value: string) => {
        this.price = value;
      })

      Divider()
        .color($r('app.color.divider'))
        .margin({ left: 16, right: 16 })

      this.TextInputRow('购买日期', '请选择日期（选填）', this.purchaseDate, (value: string) => {
        this.purchaseDate = value;
      })
    }
    .width('100%')
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .margin({ bottom: 12 })
  }

  @Builder
  TextInputRow(label: string, placeholder: string, value: string, onChange: (value: string) => void) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .width(80)

      TextInput({ placeholder: placeholder, text: value })
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .placeholderColor($r('app.color.text_hint'))
        .layoutWeight(1)
        .textAlign(TextAlign.End)
        .onChange(onChange)
    }
    .width('100%')
    .height(52)
    .padding({ left: 16, right: 16 })
  }

  @Builder
  SelectSection(label: string, selectedValue: string, onSelect: () => void) {
    Column() {
      Text(label)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 8 })

      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(this.getOptionsForLabel(label), (option: string) => {
          this.SelectChip(option, selectedValue === option, () => {
            if (label === '类别') {
              this.category = option as ClothingCategory;
            } else if (label === '颜色') {
              this.color = option as ClothingColor;
            }
          })
        })
      }
      .width('100%')
    }
    .width('100%')
    .padding({ top: 16, bottom: 16, left: 16, right: 16 })
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .margin({ bottom: 12 })
  }

  @Builder
  MultiSelectSection(label: string, options: string[], selected: string[], onToggle: (item: string) => void) {
    Column() {
      Text(label)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 8 })

      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(options, (option: string) => {
          this.SelectChip(option, selected.includes(option), () => onToggle(option))
        })
      }
      .width('100%')
    }
    .width('100%')
    .padding({ top: 16, bottom: 16, left: 16, right: 16 })
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .margin({ bottom: 12 })
  }

  @Builder
  SelectChip(label: string, isSelected: boolean, onClick: () => void) {
    Text(label)
      .fontSize(14)
      .fontColor(isSelected ? Color.White : $r('app.color.text_secondary'))
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .margin({ right: 8, bottom: 8 })
      .backgroundColor(isSelected ? $r('app.color.primary') : $r('app.color.background'))
      .borderRadius(20)
      .onClick(onClick)
  }

  @Builder
  TextAreaSection() {
    Column() {
      Text('备注')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 8 })

      TextArea({ placeholder: '请输入备注信息（选填）', text: this.notes })
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .placeholderColor($r('app.color.text_hint'))
        .width('100%')
        .height(120)
        .backgroundColor($r('app.color.background'))
        .borderRadius(8)
        .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        .onChange((value: string) => {
          this.notes = value;
        })
    }
    .width('100%')
    .padding({ top: 16, bottom: 16, left: 16, right: 16 })
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
  }

  private getOptionsForLabel(label: string): string[] {
    if (label === '类别') {
      return Object.values(ClothingCategory);
    } else if (label === '颜色') {
      return Object.values(ClothingColor);
    }
    return [];
  }
}
