import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { Outfit } from '../model/Outfit';
import { Clothing } from '../model/Clothing';
import { Season, Occasion } from '../model/Enums';
import { DataManager } from '../data/DataManager';
import { RouterParams } from '../common/Router';

@Entry
@Component
struct OutfitEditPage {
  @State name: string = '';
  @State selectedClothingIds: string[] = [];
  @State clothings: Clothing[] = [];
  @State seasons: Season[] = [];
  @State occasions: Occasion[] = [];
  @State notes: string = '';
  @State isEdit: boolean = false;
  @State outfitId: string = '';
  @State isSaving: boolean = false;
  @State showClothingPicker: boolean = false;
  private scroller: Scroller = new Scroller();

  aboutToAppear(): void {
    const params = router.getParams();
    if (params) {
      this.isEdit = params[RouterParams.IS_EDIT] === true;
      this.outfitId = params[RouterParams.OUTFIT_ID] as string || '';

      if (this.isEdit && this.outfitId) {
        this.loadOutfit();
      }
    }
    this.loadClothings();
  }

  async loadClothings(): Promise<void> {
    try {
      this.clothings = await DataManager.getInstance().getAllClothings();
    } catch (err) {
      console.error('Load clothings failed: ' + JSON.stringify(err));
    }
  }

  async loadOutfit(): Promise<void> {
    try {
      const outfit = await DataManager.getInstance().getOutfitById(this.outfitId);
      if (outfit) {
        this.name = outfit.name;
        this.selectedClothingIds = [...outfit.clothingIds];
        this.seasons = [...outfit.seasons];
        this.occasions = [...outfit.occasions];
        this.notes = outfit.notes;
      }
    } catch (err) {
      console.error('Load outfit failed: ' + JSON.stringify(err));
    }
  }

  getSelectedClothings(): Clothing[] {
    return this.clothings.filter(c => this.selectedClothingIds.includes(c.id));
  }

  toggleClothingSelection(clothingId: string): void {
    const index = this.selectedClothingIds.indexOf(clothingId);
    if (index > -1) {
      this.selectedClothingIds.splice(index, 1);
    } else {
      this.selectedClothingIds.push(clothingId);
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

  async saveOutfit(): Promise<void> {
    if (!this.name.trim()) {
      promptAction.showToast({ message: '请输入穿搭名称' });
      return;
    }
    if (this.selectedClothingIds.length === 0) {
      promptAction.showToast({ message: '请至少选择一件衣物' });
      return;
    }

    this.isSaving = true;
    try {
      const outfitData = {
        name: this.name.trim(),
        clothingIds: [...this.selectedClothingIds],
        seasons: [...this.seasons],
        occasions: [...this.occasions],
        isFavorite: false,
        notes: this.notes.trim()
      };

      if (this.isEdit && this.outfitId) {
        const existingOutfit = await DataManager.getInstance().getOutfitById(this.outfitId);
        if (existingOutfit) {
          const updatedOutfit: Outfit = {
            ...existingOutfit,
            ...outfitData
          };
          await DataManager.getInstance().updateOutfit(updatedOutfit);
        }
      } else {
        await DataManager.getInstance().addOutfit(outfitData);
      }

      promptAction.showToast({ message: this.isEdit ? '保存成功' : '创建成功' });
      router.back();
    } catch (err) {
      console.error('Save outfit failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '保存失败' });
    } finally {
      this.isSaving = false;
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

        Text(this.isEdit ? '编辑穿搭' : '创建穿搭')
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
              this.saveOutfit();
            }
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor($r('app.color.card_background'))

      Scroll(this.scroller) {
        Column() {
          this.NameSection()

          this.SelectedClothingsSection()

          this.ClothingPickerSection()

          this.MultiSelectSection('季节', Object.values(Season), this.seasons, 
            (item: string) => this.toggleSeason(item as Season))

          this.MultiSelectSection('场合', Object.values(Occasion), this.occasions, 
            (item: string) => this.toggleOccasion(item as Occasion))

          this.NotesSection()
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
  NameSection() {
    Column() {
      Text('穿搭名称')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 8 })

      TextInput({ placeholder: '请输入穿搭名称', text: this.name })
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .placeholderColor($r('app.color.text_hint'))
        .width('100%')
        .height(48)
        .backgroundColor($r('app.color.background'))
        .borderRadius(8)
        .padding({ left: 12, right: 12 })
        .onChange((value: string) => {
          this.name = value;
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .margin({ bottom: 12 })
  }

  @Builder
  SelectedClothingsSection() {
    Column() {
      Row() {
        Text('已选衣物')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))

        Text(`(${this.selectedClothingIds.length}件)`)
          .fontSize(14)
          .fontColor($r('app.color.primary'))
      }
      .width('100%')
      .margin({ bottom: 12 })

      if (this.selectedClothingIds.length === 0) {
        Column() {
          Text('点击下方添加衣物')
            .fontSize(14)
            .fontColor($r('app.color.text_hint'))
        }
        .width('100%')
        .height(100)
        .justifyContent(FlexAlign.Center)
      } else {
        List() {
          ForEach(this.getSelectedClothings(), (clothing: Clothing) => {
            ListItem() {
              Row() {
                if (clothing.imageUri) {
                  Image(clothing.imageUri)
                    .width(60)
                    .height(60)
                    .borderRadius(8)
                    .objectFit(ImageFit.Cover)
                    .backgroundColor($r('app.color.placeholder'))
                } else {
                  Column() {
                    Text(clothing.category.substring(0, 1))
                      .fontSize(20)
                      .fontColor($r('app.color.text_hint'))
                  }
                  .width(60)
                  .height(60)
                  .borderRadius(8)
                  .backgroundColor($r('app.color.placeholder'))
                  .justifyContent(FlexAlign.Center)
                }

                Column() {
                  Text(clothing.name)
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor($r('app.color.text_primary'))
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })

                  Row() {
                    Text(clothing.color)
                      .fontSize(12)
                      .fontColor($r('app.color.text_secondary'))

                    if (clothing.brand) {
                      Text('· ' + clothing.brand)
                        .fontSize(12)
                        .fontColor($r('app.color.text_secondary'))
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                    }
                  }
                  .width('100%')
                  .margin({ top: 4 })
                }
                .layoutWeight(1)
                .margin({ left: 12 })

                Image($r('app.media.icon_remove'))
                  .width(20)
                  .height(20)
                  .fillColor($r('app.color.text_hint'))
                  .onClick(() => {
                    this.toggleClothingSelection(clothing.id);
                  })
              }
              .width('100%')
            }
          }, (clothing: Clothing) => clothing.id)
        }
        .width('100%')
        .height(Math.min(this.selectedClothingIds.length * 76, 300))
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .margin({ bottom: 12 })
  }

  @Builder
  ClothingPickerSection() {
    Column() {
      Row() {
        Text('选择衣物')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))

        Blank()

        Text('从衣橱选择')
          .fontSize(14)
          .fontColor($r('app.color.primary'))
          .onClick(() => {
            this.showClothingPicker = true;
          })
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .margin({ bottom: 12 })
    .bindSheet($$this.showClothingPicker, this.ClothingPickerBuilder(), {
      height: '80%',
      dragBar: true,
      backgroundColor: $r('app.color.card_background')
    })
  }

  @Builder
  ClothingPickerBuilder() {
    Column() {
      Row() {
        Text('选择衣物')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)

        Blank()

        Text('完成')
          .fontSize(16)
          .fontColor($r('app.color.primary'))
          .fontWeight(FontWeight.Medium)
          .onClick(() => {
            this.showClothingPicker = false;
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })

      if (this.clothings.length === 0) {
        Column() {
          Text('暂无衣物')
            .fontSize(16)
            .fontColor($r('app.color.text_hint'))
            .margin({ bottom: 8 })

          Text('请先在衣橱中添加衣物')
            .fontSize(14)
            .fontColor($r('app.color.text_hint'))
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Grid() {
          ForEach(this.clothings, (clothing: Clothing) => {
            GridItem() {
              this.ClothingPickerItem(clothing)
            }
          }, (clothing: Clothing) => clothing.id)
        }
        .columnsTemplate('1fr 1fr 1fr')
        .columnsGap(8)
        .rowsGap(8)
        .padding({ left: 16, right: 16, bottom: 16 })
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  ClothingPickerItem(clothing: Clothing) {
    Stack() {
      Column() {
        if (clothing.imageUri) {
          Image(clothing.imageUri)
            .width('100%')
            .aspectRatio(1)
            .objectFit(ImageFit.Cover)
            .borderRadius(8)
            .backgroundColor($r('app.color.placeholder'))
        } else {
          Column() {
            Text(clothing.category.substring(0, 1))
              .fontSize(24)
              .fontColor($r('app.color.text_hint'))
          }
          .width('100%')
          .aspectRatio(1)
          .borderRadius(8)
          .backgroundColor($r('app.color.placeholder'))
          .justifyContent(FlexAlign.Center)
        }

        Text(clothing.name)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ top: 4 })
      }
      .width('100%')
      .opacity(this.selectedClothingIds.includes(clothing.id) ? 0.5 : 1)

      if (this.selectedClothingIds.includes(clothing.id)) {
        Column() {
          Image($r('app.media.icon_check'))
            .width(20)
            .height(20)
            .fillColor(Color.White)
        }
        .width(28)
        .height(28)
        .borderRadius(14)
        .backgroundColor($r('app.color.primary'))
        .justifyContent(FlexAlign.Center)
        .position({ x: 4, y: 4 })
      }
    }
    .width('100%')
    .onClick(() => {
      this.toggleClothingSelection(clothing.id);
    })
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
    .padding(16)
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
  NotesSection() {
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
        .height(100)
        .backgroundColor($r('app.color.background'))
        .borderRadius(8)
        .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        .onChange((value: string) => {
          this.notes = value;
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
  }
}
