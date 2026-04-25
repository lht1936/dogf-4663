import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { Clothing, ClothingFilter } from '../model/Clothing';
import { ClothingCategory, ClothingColor, Season, Occasion } from '../model/Enums';
import { DataManager } from '../data/DataManager';
import { RouterPath, RouterParams } from '../common/Router';

@Entry
@Component
struct ClothingListPage {
  @State clothings: Clothing[] = [];
  @State filteredClothings: Clothing[] = [];
  @State searchKeyword: string = '';
  @State showFilterDialog: boolean = false;
  @State filterCategory: ClothingCategory | null = null;
  @State filterSeason: Season | null = null;
  @State filterOccasion: Occasion | null = null;
  @State isLoading: boolean = false;
  private scroller: Scroller = new Scroller();

  aboutToAppear(): void {
    this.loadClothings();
  }

  async loadClothings(): Promise<void> {
    this.isLoading = true;
    try {
      const data = await DataManager.getInstance().getAllClothings();
      this.clothings = data;
      this.applyFilter();
    } catch (err) {
      console.error('Load clothings failed: ' + JSON.stringify(err));
    } finally {
      this.isLoading = false;
    }
  }

  applyFilter(): void {
    let result = [...this.clothings];

    if (this.searchKeyword) {
      const keyword = this.searchKeyword.toLowerCase();
      result = result.filter(c => 
        c.name.toLowerCase().includes(keyword) || 
        c.brand.toLowerCase().includes(keyword)
      );
    }

    if (this.filterCategory) {
      result = result.filter(c => c.category === this.filterCategory);
    }

    if (this.filterSeason) {
      result = result.filter(c => 
        c.seasons.includes(this.filterSeason!) || c.seasons.includes(Season.ALL_SEASON)
      );
    }

    if (this.filterOccasion) {
      result = result.filter(c => c.occasions.includes(this.filterOccasion!));
    }

    this.filteredClothings = result;
  }

  async deleteClothing(clothing: Clothing): Promise<void> {
    try {
      await DataManager.getInstance().deleteClothing(clothing.id);
      await this.loadClothings();
      promptAction.showToast({ message: '删除成功' });
    } catch (err) {
      promptAction.showToast({ message: '删除失败' });
    }
  }

  build() {
    Column() {
      Row() {
        Text('我的衣橱')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        Blank()

        Row() {
          Image($r('app.media.icon_filter'))
            .width(24)
            .height(24)
            .fillColor($r('app.color.text_secondary'))
            .onClick(() => {
              this.showFilterDialog = true;
            })

          Image($r('app.media.icon_add'))
            .width(24)
            .height(24)
            .fillColor($r('app.color.primary'))
            .margin({ left: 16 })
            .onClick(() => {
              router.pushUrl({ url: RouterPath.CLOTHING_EDIT });
            })
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 8 })

      TextInput({ placeholder: '搜索衣物名称、品牌...', text: this.searchKeyword })
        .height(44)
        .backgroundColor($r('app.color.card_background'))
        .borderRadius(8)
        .padding({ left: 12, right: 12 })
        .margin({ left: 16, right: 16, bottom: 16 })
        .onChange((value: string) => {
          this.searchKeyword = value;
          this.applyFilter();
        })

      if (this.isLoading) {
        LoadingProgress()
          .width(48)
          .height(48)
          .layoutWeight(1)
      } else if (this.filteredClothings.length === 0) {
        Column() {
          Text('暂无衣物')
            .fontSize(16)
            .fontColor($r('app.color.text_hint'))
            .margin({ bottom: 8 })

          Text('点击右上角 + 添加衣物')
            .fontSize(14)
            .fontColor($r('app.color.text_hint'))
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Grid() {
          ForEach(this.filteredClothings, (clothing: Clothing) => {
            GridItem() {
              ClothingCard({
                clothing: clothing,
                onEdit: () => {
                  router.pushUrl({
                    url: RouterPath.CLOTHING_EDIT,
                    params: {
                      [RouterParams.CLOTHING_ID]: clothing.id,
                      [RouterParams.IS_EDIT]: true
                    }
                  });
                },
                onDelete: () => {
                  this.deleteClothing(clothing);
                }
              })
            }
          }, (clothing: Clothing) => clothing.id)
        }
        .columnsTemplate('1fr 1fr')
        .columnsGap(12)
        .rowsGap(12)
        .padding({ left: 16, right: 16, bottom: 16 })
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
    .bindSheet($$this.showFilterDialog, this.FilterBuilder(), {
      height: '60%',
      dragBar: true,
      backgroundColor: $r('app.color.card_background')
    })
    .onPageShow(() => {
      this.loadClothings();
    })
  }

  @Builder
  FilterBuilder() {
    Column() {
      Text('筛选条件')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 16, bottom: 24 })

      Text('类别')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .margin({ bottom: 8, left: 16 })

      this.CategoryOptions()

      Text('季节')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 16, bottom: 8, left: 16 })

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
            this.filterCategory = null;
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
  CategoryOptions() {
    Flex({ wrap: FlexWrap.Wrap }) {
      ForEach(Object.values(ClothingCategory), (category: string) => {
        this.FilterChip(
          category,
          this.filterCategory === category,
          () => {
            if (this.filterCategory === category) {
              this.filterCategory = null;
            } else {
              this.filterCategory = category as ClothingCategory;
            }
          }
        )
      })
    }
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
struct ClothingCard {
  @Link clothing: Clothing;
  onEdit: () => void;
  onDelete: () => void;
  @State showActionDialog: boolean = false;

  build() {
    Column() {
      if (this.clothing.imageUri) {
        Image(this.clothing.imageUri)
          .width('100%')
          .aspectRatio(1)
          .objectFit(ImageFit.Cover)
          .borderRadius({ topLeft: 12, topRight: 12 })
          .backgroundColor($r('app.color.placeholder'))
      } else {
        Column() {
          Text(this.clothing.category.substring(0, 1))
            .fontSize(32)
            .fontColor($r('app.color.text_hint'))
        }
        .width('100%')
        .aspectRatio(1)
        .justifyContent(FlexAlign.Center)
        .borderRadius({ topLeft: 12, topRight: 12 })
        .backgroundColor($r('app.color.placeholder'))
      }

      Column() {
        Text(this.clothing.name)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Row() {
          Text(this.clothing.color)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))

          if (this.clothing.brand) {
            Text('· ' + this.clothing.brand)
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
        }
        .width('100%')
        .margin({ top: 4 })
      }
      .padding({ left: 12, right: 12, top: 8, bottom: 12 })
      .width('100%')
    }
    .width('100%')
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .shadow({
      radius: 4,
      color: 'rgba(0, 0, 0, 0.05)',
      offsetX: 0,
      offsetY: 2
    })
    .onClick(() => {
      this.showActionDialog = true;
    })
    .bindSheet($$this.showActionDialog, this.ActionSheetBuilder(), {
      height: 200,
      dragBar: true,
      backgroundColor: $r('app.color.card_background')
    })
  }

  @Builder
  ActionSheetBuilder() {
    Column() {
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
