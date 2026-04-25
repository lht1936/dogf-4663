import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { Outfit } from '../model/Outfit';
import { Clothing } from '../model/Clothing';
import { Season, Occasion } from '../model/Enums';
import { DataManager } from '../data/DataManager';
import { RouterParams } from '../common/Router';

@Entry
@Component
struct OutfitDetailPage {
  @State outfit: Outfit | null = null;
  @State clothings: Clothing[] = [];
  @State isLoading: boolean = true;
  private outfitId: string = '';

  aboutToAppear(): void {
    const params = router.getParams();
    if (params) {
      this.outfitId = params[RouterParams.OUTFIT_ID] as string || '';
      if (this.outfitId) {
        this.loadData();
      }
    }
  }

  async loadData(): Promise<void> {
    this.isLoading = true;
    try {
      const outfitData = await DataManager.getInstance().getOutfitById(this.outfitId);
      const clothingData = await DataManager.getInstance().getAllClothings();
      this.outfit = outfitData || null;
      this.clothings = clothingData;
    } catch (err) {
      console.error('Load data failed: ' + JSON.stringify(err));
    } finally {
      this.isLoading = false;
    }
  }

  getOutfitClothings(): Clothing[] {
    if (!this.outfit) {
      return [];
    }
    return this.clothings.filter(c => this.outfit!.clothingIds.includes(c.id));
  }

  async toggleFavorite(): Promise<void> {
    if (!this.outfit) {
      return;
    }
    try {
      const updated = await DataManager.getInstance().toggleFavorite(this.outfit.id);
      if (updated) {
        this.outfit = updated;
        promptAction.showToast({ message: updated.isFavorite ? '已收藏' : '已取消收藏' });
      }
    } catch (err) {
      console.error('Toggle favorite failed: ' + JSON.stringify(err));
    }
  }

  editOutfit(): void {
    if (!this.outfit) {
      return;
    }
    router.pushUrl({
      url: 'pages/OutfitEditPage',
      params: {
        [RouterParams.OUTFIT_ID]: this.outfit.id,
        [RouterParams.IS_EDIT]: true
      }
    });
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

        Text('穿搭详情')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Image(this.outfit?.isFavorite ? $r('app.media.icon_heart_filled') : $r('app.media.icon_heart'))
          .width(24)
          .height(24)
          .fillColor(this.outfit?.isFavorite ? $r('app.color.favorite') : $r('app.color.text_secondary'))
          .onClick(() => {
            this.toggleFavorite();
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor($r('app.color.card_background'))

      if (this.isLoading) {
        LoadingProgress()
          .width(48)
          .height(48)
          .layoutWeight(1)
      } else if (!this.outfit) {
        Column() {
          Text('穿搭不存在')
            .fontSize(16)
            .fontColor($r('app.color.text_hint'))
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column() {
            this.HeaderSection()

            this.ClothingsSection()

            this.InfoSection()

            this.NotesSection()
          }
          .padding({ left: 16, right: 16, top: 16, bottom: 32 })
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
    .onPageShow(() => {
      if (this.outfitId) {
        this.loadData();
      }
    })
  }

  @Builder
  HeaderSection() {
    Column() {
      Text(this.outfit?.name || '')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')

      Row() {
        if (this.outfit?.seasons && this.outfit.seasons.length > 0) {
          ForEach(this.outfit.seasons, (season: string) => {
            Text(season)
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .backgroundColor($r('app.color.background'))
              .borderRadius(12)
              .margin({ right: 6 })
          })
        }

        if (this.outfit?.occasions && this.outfit.occasions.length > 0) {
          ForEach(this.outfit.occasions, (occasion: string) => {
            Text(occasion)
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .backgroundColor($r('app.color.background'))
              .borderRadius(12)
              .margin({ right: 6 })
          })
        }
      }
      .width('100%')
      .margin({ top: 12 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .margin({ bottom: 12 })
  }

  @Builder
  ClothingsSection() {
    Column() {
      Row() {
        Text('包含衣物')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))

        Text(`(${this.getOutfitClothings().length}件)`)
          .fontSize(14)
          .fontColor($r('app.color.primary'))
          .margin({ left: 4 })

        Blank()

        Text('编辑')
          .fontSize(14)
          .fontColor($r('app.color.primary'))
          .onClick(() => {
            this.editOutfit();
          })
      }
      .width('100%')
      .margin({ bottom: 12 })

      List() {
        ForEach(this.getOutfitClothings(), (clothing: Clothing) => {
          ListItem() {
            Row() {
              if (clothing.imageUri) {
                Image(clothing.imageUri)
                  .width(80)
                  .height(80)
                  .borderRadius(8)
                  .objectFit(ImageFit.Cover)
                  .backgroundColor($r('app.color.placeholder'))
              } else {
                Column() {
                  Text(clothing.category.substring(0, 1))
                    .fontSize(28)
                    .fontColor($r('app.color.text_hint'))
                }
                .width(80)
                .height(80)
                .borderRadius(8)
                .backgroundColor($r('app.color.placeholder'))
                .justifyContent(FlexAlign.Center)
              }

              Column() {
                Text(clothing.name)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })

                Row() {
                  Text(clothing.category)
                    .fontSize(12)
                    .fontColor($r('app.color.text_secondary'))
                    .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                    .backgroundColor($r('app.color.background'))
                    .borderRadius(10)

                  Text(clothing.color)
                    .fontSize(12)
                    .fontColor($r('app.color.text_secondary'))
                    .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                    .backgroundColor($r('app.color.background'))
                    .borderRadius(10)
                    .margin({ left: 6 })
                }
                .margin({ top: 8 })

                if (clothing.brand) {
                  Text('品牌：' + clothing.brand)
                    .fontSize(12)
                    .fontColor($r('app.color.text_secondary'))
                    .margin({ top: 8 })
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
              }
              .layoutWeight(1)
              .margin({ left: 12 })
            }
            .width('100%')
          }
        }, (clothing: Clothing) => clothing.id)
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
  InfoSection() {
    Column() {
      Text('穿搭信息')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ bottom: 12 })

      if (this.outfit?.seasons && this.outfit.seasons.length > 0) {
        Row() {
          Text('适用季节')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .width(80)

          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(this.outfit.seasons, (season: string) => {
              Text(season)
                .fontSize(14)
                .fontColor($r('app.color.primary'))
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .backgroundColor('rgba(99, 102, 241, 0.1)')
                .borderRadius(16)
                .margin({ right: 8, bottom: 4 })
            })
          }
          .layoutWeight(1)
        }
        .width('100%')
        .margin({ bottom: 12 })
      }

      if (this.outfit?.occasions && this.outfit.occasions.length > 0) {
        Row() {
          Text('适用场合')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .width(80)

          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(this.outfit.occasions, (occasion: string) => {
              Text(occasion)
                .fontSize(14)
                .fontColor($r('app.color.primary'))
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .backgroundColor('rgba(99, 102, 241, 0.1)')
                .borderRadius(16)
                .margin({ right: 8, bottom: 4 })
            })
          }
          .layoutWeight(1)
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .margin({ bottom: 12 })
  }

  @Builder
  NotesSection() {
    if (this.outfit?.notes) {
      Column() {
        Text('备注')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .margin({ bottom: 8 })

        Text(this.outfit.notes)
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')
          .lineHeight(22)
      }
      .width('100%')
      .padding(16)
      .backgroundColor($r('app.color.card_background'))
      .borderRadius(12)
    }
  }
}
