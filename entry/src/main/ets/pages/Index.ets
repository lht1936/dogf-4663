import router from '@ohos.router';
import { DataManager } from '../data/DataManager';
import { Clothing } from '../model/Clothing';
import { Outfit } from '../model/Outfit';
import { RouterPath } from '../common/Router';

@Entry
@Component
struct Index {
  @State currentIndex: number = 0;
  @State clothings: Clothing[] = [];
  @State outfits: Outfit[] = [];
  private tabsController: TabsController = new TabsController();

  aboutToAppear(): void {
    const context = getContext(this);
    DataManager.getInstance().init(context);
    this.loadData();
  }

  async loadData(): Promise<void> {
    try {
      this.clothings = await DataManager.getInstance().getAllClothings();
      this.outfits = await DataManager.getInstance().getAllOutfits();
    } catch (err) {
      console.error('Load data failed: ' + JSON.stringify(err));
    }
  }

  build() {
    Column() {
      Tabs({ barPosition: BarPosition.End, controller: this.tabsController }) {
        TabContent() {
          ClothingListContent({
            clothings: $clothings,
            onRefresh: () => this.loadData()
          })
        }
        .tabBar(this.tabBarBuilder('衣橱', 0))

        TabContent() {
          OutfitListContent({
            outfits: $outfits,
            clothings: $clothings,
            onRefresh: () => this.loadData()
          })
        }
        .tabBar(this.tabBarBuilder('穿搭', 1))

        TabContent() {
          RecommendContent({
            clothings: $clothings,
            outfits: $outfits
          })
        }
        .tabBar(this.tabBarBuilder('推荐', 2))
      }
      .onChange((index: number) => {
        this.currentIndex = index;
        if (index === 0 || index === 1) {
          this.loadData();
        }
      })
      .barHeight(64)
      .width('100%')
      .height('100%')
    }
  }

  @Builder
  tabBarBuilder(title: string, index: number) {
    Column() {
      Column() {
        Text(title.substring(0, 1))
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.currentIndex === index ? Color.White : $r('app.color.tab_unselected'))
      }
      .width(32)
      .height(32)
      .borderRadius(16)
      .justifyContent(FlexAlign.Center)
      .backgroundColor(this.currentIndex === index ? $r('app.color.tab_selected') : 'transparent')

      Text(title)
        .fontSize(12)
        .fontColor(this.currentIndex === index ? $r('app.color.tab_selected') : $r('app.color.tab_unselected'))
        .margin({ top: 4 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}

@Component
struct ClothingListContent {
  @Link clothings: Clothing[];
  onRefresh: () => void = () => {};

  build() {
    Column() {
      Row() {
        Text('我的衣橱')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        Blank()

        Row() {
          Text('管理')
            .fontSize(14)
            .fontColor($r('app.color.primary'))
            .onClick(() => {
              router.pushUrl({ url: RouterPath.CLOTHING_LIST });
            })

          Column() {
            Text('+')
              .fontSize(20)
              .fontColor(Color.White)
              .fontWeight(FontWeight.Bold)
          }
          .width(36)
          .height(36)
          .borderRadius(18)
          .backgroundColor($r('app.color.primary'))
          .justifyContent(FlexAlign.Center)
          .margin({ left: 12 })
          .onClick(() => {
            router.pushUrl({ url: RouterPath.CLOTHING_EDIT });
          })
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 8 })

      if (this.clothings.length === 0) {
        Column() {
          Text('暂无衣物')
            .fontSize(16)
            .fontColor($r('app.color.text_hint'))
            .margin({ bottom: 8 })

          Text('点击 + 添加第一件衣物')
            .fontSize(14)
            .fontColor($r('app.color.text_hint'))
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Grid() {
          ForEach(this.clothings.slice(0, 6), (clothing: Clothing) => {
            GridItem() {
              this.ClothingCard(clothing)
            }
          }, (clothing: Clothing) => clothing.id)
        }
        .columnsTemplate('1fr 1fr')
        .columnsGap(12)
        .rowsGap(12)
        .padding({ left: 16, right: 16, bottom: 16 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
    .onPageShow(() => {
      this.onRefresh();
    })
  }

  @Builder
  ClothingCard(clothing: Clothing) {
    Column() {
      if (clothing.imageUri) {
        Image(clothing.imageUri)
          .width('100%')
          .aspectRatio(1)
          .borderRadius({ topLeft: 12, topRight: 12 })
          .objectFit(ImageFit.Cover)
          .backgroundColor($r('app.color.placeholder'))
      } else {
        Column() {
          Text(clothing.category.substring(0, 1))
            .fontSize(32)
            .fontColor($r('app.color.text_hint'))
        }
        .width('100%')
        .aspectRatio(1)
        .borderRadius({ topLeft: 12, topRight: 12 })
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
          .width('100%')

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
  }
}

@Component
struct OutfitListContent {
  @Link outfits: Outfit[];
  @Link clothings: Clothing[];
  onRefresh: () => void = () => {};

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
          Text('管理')
            .fontSize(14)
            .fontColor($r('app.color.primary'))
            .onClick(() => {
              router.pushUrl({ url: RouterPath.OUTFIT_LIST });
            })

          Column() {
            Text('+')
              .fontSize(20)
              .fontColor(Color.White)
              .fontWeight(FontWeight.Bold)
          }
          .width(36)
          .height(36)
          .borderRadius(18)
          .backgroundColor($r('app.color.primary'))
          .justifyContent(FlexAlign.Center)
          .margin({ left: 12 })
          .onClick(() => {
            router.pushUrl({ url: RouterPath.OUTFIT_EDIT });
          })
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 8 })

      if (this.outfits.length === 0) {
        Column() {
          Text('暂无穿搭')
            .fontSize(16)
            .fontColor($r('app.color.text_hint'))
            .margin({ bottom: 8 })

          Text('点击 + 创建第一套穿搭')
            .fontSize(14)
            .fontColor($r('app.color.text_hint'))
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List() {
          ForEach(this.outfits.slice(0, 4), (outfit: Outfit) => {
            ListItem() {
              this.OutfitCard(outfit)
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
    .onPageShow(() => {
      this.onRefresh();
    })
  }

  @Builder
  OutfitCard(outfit: Outfit) {
    Column() {
      Row() {
        Text(outfit.name)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)

        if (outfit.isFavorite) {
          Text('❤')
            .fontSize(16)
            .fontColor($r('app.color.favorite'))
        }
      }
      .width('100%')
      .margin({ bottom: 12 })

      Row() {
        ForEach(outfit.clothingIds.slice(0, 4), (id: string, index: number) => {
          const clothing = this.getClothingById(id);
          if (clothing?.imageUri) {
            Image(clothing.imageUri)
              .width(0)
              .layoutWeight(1)
              .aspectRatio(1)
              .borderRadius(8)
              .objectFit(ImageFit.Cover)
              .backgroundColor($r('app.color.placeholder'))
              .margin({ left: index > 0 ? 8 : 0 })
          } else {
            Column() {
              Text(clothing?.category.substring(0, 1) || '?')
                .fontSize(20)
                .fontColor($r('app.color.text_hint'))
            }
            .width(0)
            .layoutWeight(1)
            .aspectRatio(1)
            .borderRadius(8)
            .backgroundColor($r('app.color.placeholder'))
            .justifyContent(FlexAlign.Center)
            .margin({ left: index > 0 ? 8 : 0 })
          }
        })
      }
      .width('100%')

      if (outfit.seasons.length > 0 || outfit.occasions.length > 0) {
        Row() {
          ForEach(outfit.seasons.slice(0, 2), (season: string) => {
            Text(season)
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .backgroundColor($r('app.color.background'))
              .borderRadius(12)
              .margin({ right: 6 })
          })

          ForEach(outfit.occasions.slice(0, 2), (occasion: string) => {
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
      router.pushUrl({
        url: RouterPath.OUTFIT_DETAIL,
        params: {
          outfitId: outfit.id
        }
      });
    })
  }
}

@Component
struct RecommendContent {
  @Link clothings: Clothing[];
  @Link outfits: Outfit[];

  build() {
    Column() {
      Row() {
        Text('智能推荐')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        Blank()

        Text('设置')
          .fontSize(14)
          .fontColor($r('app.color.primary'))
          .onClick(() => {
            router.pushUrl({ url: RouterPath.RECOMMEND });
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 8 })

      Column() {
        Row() {
          Text('☀️')
            .fontSize(32)

          Column() {
            Text('25°C')
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.primary'))

            Text('晴天 · 日常')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 4 })
          }
          .margin({ left: 12 })

          Blank()

          Column() {
            Text('点击设置')
              .fontSize(12)
              .fontColor($r('app.color.primary'))
          }
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .border({ width: 1, color: $r('app.color.primary') })
          .borderRadius(16)
          .onClick(() => {
            router.pushUrl({ url: RouterPath.RECOMMEND });
          })
        }
        .width('100%')
      }
      .width('100%')
      .padding(16)
      .backgroundColor($r('app.color.card_background'))
      .borderRadius(12)
      .margin({ left: 16, right: 16, bottom: 12 })

      Text('根据当前天气和场合推荐')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 8 })

      Column() {
        Text('去完整推荐页面')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .margin({ bottom: 8 })

        Text('设置天气和场合，获取更精准的推荐')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        router.pushUrl({ url: RouterPath.RECOMMEND });
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }
}
