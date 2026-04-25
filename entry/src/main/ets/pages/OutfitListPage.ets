import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { Outfit } from '../model/Outfit';
import { Clothing } from '../model/Clothing';
import { Season, Occasion } from '../model/Enums';
import { DataManager } from '../data/DataManager';
import { RouterPath } from '../common/Router';

@Entry
@Component
struct OutfitListPage {
  @State outfits: Outfit[] = [];
  @State filteredOutfits: Outfit[] = [];
  @State clothings: Clothing[] = [];
  @State showOnlyFavorites: boolean = false;
  @State showFilterDialog: boolean = false;
  @State filterSeason: Season | null = null;
  @State filterOccasion: Occasion | null = null;
  @State isLoading: boolean = false;
  private scroller: Scroller = new Scroller();

  aboutToAppear(): void {
    this.loadData();
  }

  async loadData(): Promise<void> {
    this.isLoading = true;
    try {
      const outfitData = await DataManager.getInstance().getAllOutfits();
      const clothingData = await DataManager.getInstance().getAllClothings();
      this.outfits = outfitData;
      this.clothings = clothingData;
      this.applyFilter();
    } catch (err) {
      console.error('Load data failed: ' + JSON.stringify(err));
    } finally {
      this.isLoading = false;
    }
  }

  applyFilter(): void {
    let result = this.outfits;

    if (this.showOnlyFavorites) {
      result = result.filter(o => o.isFavorite);
    }

    if (this.filterSeason) {
      result = result.filter(o =>
        o.seasons.includes(this.filterSeason) || o.seasons.includes(Season.ALL_SEASON)
      );
    }

    if (this.filterOccasion) {
      result = result.filter(o => o.occasions.includes(this.filterOccasion));
    }

    this.filteredOutfits = result;
  }

  async toggleFavorite(outfit: Outfit): Promise<void> {
    try {
      const updated = await DataManager.getInstance().toggleFavorite(outfit.id);
      if (updated) {
        const index = this.outfits.findIndex(o => o.id === outfit.id);
        if (index > -1) {
          this.outfits[index] = updated;
          this.applyFilter();
        }
      }
    } catch (err) {
      console.error('Toggle favorite failed: ' + JSON.stringify(err));
    }
  }

  async deleteOutfit(outfit: Outfit): Promise<void> {
    try {
      await DataManager.getInstance().deleteOutfit(outfit.id);
      await this.loadData();
      promptAction.showToast({ message: '删除成功' });
    } catch (err) {
      promptAction.showToast({ message: '删除失败' });
    }
  }

  getClothingById(id: string): Clothing | undefined {
    return this.clothings.find(c => c.id === id);
  }

  build() {
    Column() {
      Row() {
        Text('我的穿搭')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        Blank()

        Row() {
          Row() {
            Image($r('app.media.icon_heart'))
              .width(20)
              .height(20)
              .fillColor(this.showOnlyFavorites ? $r('app.color.favorite') : $r('app.color.text_secondary'))
            Text('收藏')
              .fontSize(14)
              .fontColor(this.showOnlyFavorites ? $r('app.color.favorite') : $r('app.color.text_secondary'))
              .margin({ left: 4 })
          }
          .height(36)
          .padding({ left: 12, right: 12 })
          .backgroundColor(this.showOnlyFavorites ? 'rgba(244, 63, 94, 0.1)' : $r('app.color.background'))
          .borderRadius(18)
          .onClick(() => {
            this.showOnlyFavorites = !this.showOnlyFavorites;
            this.applyFilter();
          })

          Image($r('app.media.icon_filter'))
            .width(24)
            .height(24)
            .fillColor($r('app.color.text_secondary'))
            .margin({ left: 12 })
            .onClick(() => {
              this.showFilterDialog = true;
            })

          Image($r('app.media.icon_add'))
            .width(24)
            .height(24)
            .fillColor($r('app.color.primary'))
            .margin({ left: 12 })
            .onClick(() => {
              router.pushUrl({ url: RouterPath.OUTFIT_EDIT });
            })
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 8 })

      if (this.isLoading) {
        LoadingProgress()
          .width(48)
          .height(48)
          .layoutWeight(1)
      } else if (this.filteredOutfits.length === 0) {
        Column() {
          Text(this.showOnlyFavorites ? '暂无收藏的穿搭' : '暂无穿搭')
            .fontSize(16)
            .fontColor($r('app.color.text_hint'))
            .margin({ bottom: 8 })

          Text('点击右上角 + 创建穿搭')
            .fontSize(14)
            .fontColor($r('app.color.text_hint'))
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List({ scroller: this.scroller }) {
          ForEach(this.filteredOutfits, (outfit: Outfit) => {
            ListItem() {
              OutfitCard({
                outfit: outfit,
                clothings: this.clothings,
                onToggleFavorite: () => this.toggleFavorite(outfit),
                onEdit: () => {
                  const params: Record<string, Object> = {
                    outfitId: outfit.id,
                    isEdit: true
                  };
                  router.pushUrl({ url: RouterPath.OUTFIT_EDIT, params: params });
                },
                onDelete: () => this.deleteOutfit(outfit),
                onView: () => {
                  const params: Record<string, Object> = {
                    outfitId: outfit.id
                  };
                  router.pushUrl({ url: RouterPath.OUTFIT_DETAIL, params: params });
                }
              })
            }
          }, (outfit: Outfit) => outfit.id)
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16, bottom: 16 })
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
    .bindSheet($$this.showFilterDialog, this.FilterBuilder(), {
      height: '50%',
      dragBar: true,
      backgroundColor: $r('app.color.card_background')
    })
    .onPageShow(() => {
      this.loadData();
    })
  }

  @Builder
  FilterBuilder() {
    Column() {
      Text('筛选条件')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 16, bottom: 24 })

      Text('季节')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .margin({ bottom: 8, left: 16 })

      this.SeasonOptions()

      Text('场合')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 16, bottom: 8, left: 16 })

      this.OccasionOptions()

      Row() {
        Button('重置')
          .width('45%')
          .height(44)
          .backgroundColor($r('app.color.placeholder'))
          .fontColor($r('app.color.text_primary'))
          .onClick(() => {
            this.filterSeason = null;
            this.filterOccasion = null;
            this.applyFilter();
            this.showFilterDialog = false;
          })

        Button('确定')
          .width('45%')
          .height(44)
          .backgroundColor($r('app.color.primary'))
          .onClick(() => {
            this.applyFilter();
            this.showFilterDialog = false;
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceEvenly)
      .margin({ top: 24, bottom: 32 })
    }
    .width('100%')
    .padding({ left: 16, right: 16 })
  }

  @Builder
  SeasonOptions() {
    Flex({ wrap: FlexWrap.Wrap }) {
      ForEach(Object.values(Season), (season: string) => {
        this.FilterChip(
          season,
          this.filterSeason === season,
          () => {
            if (this.filterSeason === season) {
              this.filterSeason = null;
            } else {
              this.filterSeason = season as Season;
            }
          }
        )
      })
    }
    .padding({ left: 16, right: 16 })
  }

  @Builder
  OccasionOptions() {
    Flex({ wrap: FlexWrap.Wrap }) {
      ForEach(Object.values(Occasion), (occasion: string) => {
        this.FilterChip(
          occasion,
          this.filterOccasion === occasion,
          () => {
            if (this.filterOccasion === occasion) {
              this.filterOccasion = null;
            } else {
              this.filterOccasion = occasion as Occasion;
            }
          }
        )
      })
    }
    .padding({ left: 16, right: 16 })
  }

  @Builder
  FilterChip(label: string, isSelected: boolean, onClick: () => void) {
    Text(label)
      .fontSize(14)
      .fontColor(isSelected ? Color.White : $r('app.color.text_secondary'))
      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
      .margin({ right: 8, bottom: 8 })
      .backgroundColor(isSelected ? $r('app.color.primary') : $r('app.color.background'))
      .borderRadius(16)
      .onClick(onClick)
  }
}

@Component
struct OutfitCard {
  outfit: Outfit;
  clothings: Clothing[];
  onToggleFavorite: () => void = () => {};
  onEdit: () => void = () => {};
  onDelete: () => void = () => {};
  onView: () => void = () => {};
  @State showActionDialog: boolean = false;

  getClothingImages(): string[] {
    const images: string[] = [];
    for (let i = 0; i < this.outfit.clothingIds.length; i++) {
      const id = this.outfit.clothingIds[i];
      const clothing = this.clothings.find(c => c.id === id);
      if (clothing && clothing.imageUri) {
        images.push(clothing.imageUri);
      }
      if (images.length >= 4) {
        break;
      }
    }
    return images;
  }

  build() {
    Column() {
      Row() {
        Text(this.outfit.name)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)

        Row() {
          Image(this.outfit.isFavorite ? $r('app.media.icon_heart_filled') : $r('app.media.icon_heart'))
            .width(20)
            .height(20)
            .fillColor(this.outfit.isFavorite ? $r('app.color.favorite') : $r('app.color.text_hint'))
            .onClick(() => {
              this.onToggleFavorite();
            })

          Image($r('app.media.icon_more'))
            .width(20)
            .height(20)
            .fillColor($r('app.color.text_secondary'))
            .margin({ left: 12 })
            .onClick(() => {
              this.showActionDialog = true;
            })
        }
      }
      .width('100%')
      .margin({ bottom: 12 })

      Row() {
        ForEach(this.getClothingImages(), (uri: string, index: number) => {
          Image(uri)
            .width(0)
            .layoutWeight(1)
            .aspectRatio(1)
            .borderRadius(8)
            .objectFit(ImageFit.Cover)
            .backgroundColor($r('app.color.placeholder'))
            .margin({ left: index > 0 ? 8 : 0 })
        })
      }
      .width('100%')

      if (this.outfit.seasons.length > 0 || this.outfit.occasions.length > 0) {
        Row() {
          ForEach(this.outfit.seasons.slice(0, 2), (season: string) => {
            Text(season)
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .backgroundColor($r('app.color.background'))
              .borderRadius(12)
              .margin({ right: 6 })
          })

          ForEach(this.outfit.occasions.slice(0, 2), (occasion: string) => {
            Text(occasion)
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .backgroundColor($r('app.color.background'))
              .borderRadius(12)
              .margin({ right: 6 })
          })
        }
        .width('100%')
        .margin({ top: 12 })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .margin({ bottom: 12 })
    .onClick(() => {
      this.onView();
    })
    .bindSheet($$this.showActionDialog, this.ActionSheetBuilder(), {
      height: 260,
      dragBar: true,
      backgroundColor: $r('app.color.card_background')
    })
  }

  @Builder
  ActionSheetBuilder() {
    Column() {
      Row() {
        Text('查看详情')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
      }
      .width('100%')
      .height(56)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        this.showActionDialog = false;
        this.onView();
      })

      Divider()
        .color($r('app.color.divider'))
        .margin({ left: 16, right: 16 })

      Row() {
        Text('编辑')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
      }
      .width('100%')
      .height(56)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        this.showActionDialog = false;
        this.onEdit();
      })

      Divider()
        .color($r('app.color.divider'))
        .margin({ left: 16, right: 16 })

      Row() {
        Text('删除')
          .fontSize(16)
          .fontColor($r('app.color.error'))
      }
      .width('100%')
      .height(56)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        this.showActionDialog = false;
        this.onDelete();
      })
    }
    .width('100%')
    .padding({ top: 8, bottom: 32 })
  }
}
