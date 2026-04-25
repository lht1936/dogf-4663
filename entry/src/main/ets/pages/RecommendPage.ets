import router from '@ohos.router';
import { Clothing } from '../model/Clothing';
import { Outfit } from '../model/Outfit';
import { Season, Occasion, WeatherType } from '../model/Enums';
import { temperatureToSeason, weatherToSeason } from '../model/Weather';
import { DataManager } from '../data/DataManager';
import { RouterPath, RouterParams } from '../common/Router';

@Entry
@Component
struct RecommendPage {
  @State selectedWeather: WeatherType = WeatherType.SUNNY;
  @State selectedTemperature: number = 25;
  @State selectedOccasion: Occasion = Occasion.DAILY;
  @State recommendedOutfits: Outfit[] = [];
  @State recommendedClothings: Clothing[] = [];
  @State allClothings: Clothing[] = [];
  @State allOutfits: Outfit[] = [];
  @State isLoading: boolean = false;
  @State showWeatherPicker: boolean = false;
  @State showOccasionPicker: boolean = false;
  private scroller: Scroller = new Scroller();

  aboutToAppear(): void {
    this.loadData();
  }

  async loadData(): Promise<void> {
    this.isLoading = true;
    try {
      this.allClothings = await DataManager.getInstance().getAllClothings();
      this.allOutfits = await DataManager.getInstance().getAllOutfits();
      this.generateRecommendations();
    } catch (err) {
      console.error('Load data failed: ' + JSON.stringify(err));
    } finally {
      this.isLoading = false;
    }
  }

  generateRecommendations(): void {
    const seasonFromTemp = temperatureToSeason(this.selectedTemperature);
    const seasonFromWeather = weatherToSeason(this.selectedWeather);
    const targetSeasons: Season[] = [seasonFromTemp, seasonFromWeather, Season.ALL_SEASON];

    this.recommendedOutfits = this.allOutfits.filter(outfit => {
      const matchesSeason = outfit.seasons.some(s => targetSeasons.includes(s));
      const matchesOccasion = outfit.occasions.includes(this.selectedOccasion);
      return matchesSeason && matchesOccasion;
    });

    this.recommendedClothings = this.allClothings.filter(clothing => {
      const matchesSeason = clothing.seasons.some(s => targetSeasons.includes(s));
      const matchesOccasion = clothing.occasions.includes(this.selectedOccasion);
      return matchesSeason && matchesOccasion;
    });
  }

  getWeatherIcon(weather: WeatherType): Resource {
    switch (weather) {
      case WeatherType.SUNNY:
        return $r('app.media.icon_sunny');
      case WeatherType.CLOUDY:
        return $r('app.media.icon_cloudy');
      case WeatherType.RAINY:
        return $r('app.media.icon_rainy');
      case WeatherType.SNOWY:
        return $r('app.media.icon_snowy');
      case WeatherType.WINDY:
        return $r('app.media.icon_windy');
      default:
        return $r('app.media.icon_sunny');
    }
  }

  build() {
    Column() {
      Row() {
        Text('智能推荐')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 8 })

      Scroll(this.scroller) {
        Column() {
          this.WeatherSection()

          this.OccasionSection()

          if (this.isLoading) {
            LoadingProgress()
              .width(48)
              .height(48)
              .margin({ top: 48 })
          } else {
            this.OutfitRecommendSection()

            this.ClothingRecommendSection()
          }
        }
        .padding({ left: 16, right: 16, top: 8, bottom: 32 })
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
    .onPageShow(() => {
      this.loadData();
    })
  }

  @Builder
  WeatherSection() {
    Column() {
      Text('天气设置')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .margin({ bottom: 12 })

      Row() {
        Column() {
          Row() {
            Image(this.getWeatherIcon(this.selectedWeather))
              .width(32)
              .height(32)
              .fillColor($r('app.color.primary'))

            Text(this.selectedWeather)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .margin({ left: 8 })
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)

          Text('点击切换天气')
            .fontSize(12)
            .fontColor($r('app.color.text_hint'))
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .padding({ top: 16, bottom: 16 })
        .backgroundColor($r('app.color.background'))
        .borderRadius(8)
        .onClick(() => {
          this.showWeatherPicker = true;
        })

        Blank()
          .width(12)

        Column() {
          Text(`${this.selectedTemperature}°C`)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.primary'))

          Slider({ 
            value: this.selectedTemperature, 
            min: -10, 
            max: 45, 
            step: 1, 
            style: SliderStyle.OutSet 
          })
            .width('100%')
            .trackColor($r('app.color.placeholder'))
            .selectedColor($r('app.color.primary'))
            .blockColor($r('app.color.primary'))
            .onChange((value: number) => {
              this.selectedTemperature = Math.round(value);
              this.generateRecommendations();
            })
        }
        .layoutWeight(1)
        .padding({ top: 16, bottom: 16, left: 12, right: 12 })
        .backgroundColor($r('app.color.background'))
        .borderRadius(8)
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .margin({ bottom: 12 })
    .bindSheet($$this.showWeatherPicker, this.WeatherPickerBuilder(), {
      height: 320,
      dragBar: true,
      backgroundColor: $r('app.color.card_background')
    })
  }

  @Builder
  WeatherPickerBuilder() {
    Column() {
      Text('选择天气')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 16, bottom: 24 })

      Grid() {
        ForEach(Object.values(WeatherType), (weather: string) => {
          GridItem() {
            Column() {
              Image(this.getWeatherIcon(weather as WeatherType))
                .width(40)
                .height(40)
                .fillColor(this.selectedWeather === weather ? $r('app.color.primary') : $r('app.color.text_secondary'))

              Text(weather)
                .fontSize(14)
                .fontColor(this.selectedWeather === weather ? $r('app.color.primary') : $r('app.color.text_secondary'))
                .margin({ top: 8 })
            }
            .width('100%')
            .padding({ top: 16, bottom: 16 })
            .backgroundColor(this.selectedWeather === weather ? 'rgba(99, 102, 241, 0.1)' : $r('app.color.background'))
            .borderRadius(8)
            .border({ 
              width: this.selectedWeather === weather ? 2 : 0, 
              color: $r('app.color.primary') 
            })
            .onClick(() => {
              this.selectedWeather = weather as WeatherType;
              this.generateRecommendations();
              this.showWeatherPicker = false;
            })
          }
        })
      }
      .columnsTemplate('1fr 1fr 1fr')
      .columnsGap(12)
      .rowsGap(12)
      .padding({ left: 16, right: 16 })
      .width('100%')
    }
    .width('100%')
    .padding({ bottom: 32 })
  }

  @Builder
  OccasionSection() {
    Column() {
      Row() {
        Text('场合设置')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))

        Blank()

        Text(this.selectedOccasion)
          .fontSize(14)
          .fontColor($r('app.color.primary'))
          .onClick(() => {
            this.showOccasionPicker = true;
          })
      }
      .width('100%')
      .margin({ bottom: 12 })

      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach([Occasion.DAILY, Occasion.WORK, Occasion.CASUAL, Occasion.DATE, Occasion.SPORT], (occasion: string) => {
          Text(occasion)
            .fontSize(14)
            .fontColor(this.selectedOccasion === occasion ? Color.White : $r('app.color.text_secondary'))
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
            .margin({ right: 8, bottom: 8 })
            .backgroundColor(this.selectedOccasion === occasion ? $r('app.color.primary') : $r('app.color.background'))
            .borderRadius(20)
            .onClick(() => {
              this.selectedOccasion = occasion as Occasion;
              this.generateRecommendations();
            })
        })
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .margin({ bottom: 12 })
    .bindSheet($$this.showOccasionPicker, this.OccasionPickerBuilder(), {
      height: 380,
      dragBar: true,
      backgroundColor: $r('app.color.card_background')
    })
  }

  @Builder
  OccasionPickerBuilder() {
    Column() {
      Text('选择场合')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 16, bottom: 24 })

      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(Object.values(Occasion), (occasion: string) => {
          Text(occasion)
            .fontSize(14)
            .fontColor(this.selectedOccasion === occasion ? Color.White : $r('app.color.text_secondary'))
            .padding({ left: 16, right: 16, top: 10, bottom: 10 })
            .margin({ right: 12, bottom: 12 })
            .backgroundColor(this.selectedOccasion === occasion ? $r('app.color.primary') : $r('app.color.background'))
            .borderRadius(20)
            .onClick(() => {
              this.selectedOccasion = occasion as Occasion;
              this.generateRecommendations();
              this.showOccasionPicker = false;
            })
        })
      }
      .width('100%')
      .padding({ left: 16, right: 16 })
    }
    .width('100%')
    .padding({ bottom: 32 })
  }

  @Builder
  OutfitRecommendSection() {
    Column() {
      Row() {
        Text('推荐穿搭')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))

        Text(`(${this.recommendedOutfits.length}套)`)
          .fontSize(14)
          .fontColor($r('app.color.primary'))
          .margin({ left: 4 })

        Blank()

        if (this.recommendedOutfits.length > 0) {
          Text('查看全部')
            .fontSize(14)
            .fontColor($r('app.color.primary'))
            .onClick(() => {
              router.pushUrl({ url: RouterPath.OUTFIT_LIST });
            })
        }
      }
      .width('100%')
      .margin({ bottom: 12 })

      if (this.recommendedOutfits.length === 0) {
        Column() {
          Text('暂无适合的穿搭')
            .fontSize(14)
            .fontColor($r('app.color.text_hint'))

          Text('去创建穿搭吧')
            .fontSize(14)
            .fontColor($r('app.color.primary'))
            .margin({ top: 8 })
            .onClick(() => {
              router.pushUrl({ url: RouterPath.OUTFIT_EDIT });
            })
        }
        .width('100%')
        .height(120)
        .justifyContent(FlexAlign.Center)
        .backgroundColor($r('app.color.background'))
        .borderRadius(8)
      } else {
        List() {
          ForEach(this.recommendedOutfits.slice(0, 3), (outfit: Outfit) => {
            ListItem() {
              this.SimpleOutfitCard(outfit)
            }
          }, (outfit: Outfit) => outfit.id)
        }
        .width('100%')
        .height(Math.min(this.recommendedOutfits.length, 3) * 88)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
    .margin({ bottom: 12 })
  }

  @Builder
  SimpleOutfitCard(outfit: Outfit) {
    Row() {
      Column() {
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(outfit.clothingIds.slice(0, 4), (id: string, index: number) => {
            const clothing = this.allClothings.find(c => c.id === id);
            if (clothing?.imageUri) {
              Image(clothing.imageUri)
                .width(32)
                .height(32)
                .borderRadius(4)
                .objectFit(ImageFit.Cover)
                .backgroundColor($r('app.color.placeholder'))
                .margin({ right: index < 3 ? 4 : 0 })
            }
          })
        }
      }
      .width(80)
      .height(56)
      .justifyContent(FlexAlign.Center)
      .backgroundColor($r('app.color.background'))
      .borderRadius(8)

      Column() {
        Text(outfit.name)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Row() {
          if (outfit.seasons.length > 0) {
            Text(outfit.seasons[0])
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .padding({ left: 8, right: 8, top: 2, bottom: 2 })
              .backgroundColor($r('app.color.background'))
              .borderRadius(10)
          }

          if (outfit.occasions.length > 0) {
            Text(outfit.occasions[0])
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .padding({ left: 8, right: 8, top: 2, bottom: 2 })
              .backgroundColor($r('app.color.background'))
              .borderRadius(10)
              .margin({ left: 6 })
          }
        }
        .margin({ top: 6 })
      }
      .layoutWeight(1)
      .margin({ left: 12 })

      if (outfit.isFavorite) {
        Image($r('app.media.icon_heart_filled'))
          .width(20)
          .height(20)
          .fillColor($r('app.color.favorite'))
      }
    }
    .width('100%')
    .height(72)
    .onClick(() => {
      router.pushUrl({
        url: RouterPath.OUTFIT_DETAIL,
        params: {
          [RouterParams.OUTFIT_ID]: outfit.id
        }
      });
    })
  }

  @Builder
  ClothingRecommendSection() {
    Column() {
      Row() {
        Text('推荐衣物')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))

        Text(`(${this.recommendedClothings.length}件)`)
          .fontSize(14)
          .fontColor($r('app.color.primary'))
          .margin({ left: 4 })

        Blank()

        if (this.recommendedClothings.length > 0) {
          Text('查看全部')
            .fontSize(14)
            .fontColor($r('app.color.primary'))
            .onClick(() => {
              router.pushUrl({ url: RouterPath.CLOTHING_LIST });
            })
        }
      }
      .width('100%')
      .margin({ bottom: 12 })

      if (this.recommendedClothings.length === 0) {
        Column() {
          Text('暂无适合的衣物')
            .fontSize(14)
            .fontColor($r('app.color.text_hint'))

          Text('去添加衣物吧')
            .fontSize(14)
            .fontColor($r('app.color.primary'))
            .margin({ top: 8 })
            .onClick(() => {
              router.pushUrl({ url: RouterPath.CLOTHING_EDIT });
            })
        }
        .width('100%')
        .height(120)
        .justifyContent(FlexAlign.Center)
        .backgroundColor($r('app.color.background'))
        .borderRadius(8)
      } else {
        Grid() {
          ForEach(this.recommendedClothings.slice(0, 6), (clothing: Clothing) => {
            GridItem() {
              this.SimpleClothingCard(clothing)
            }
          }, (clothing: Clothing) => clothing.id)
        }
        .columnsTemplate('1fr 1fr 1fr')
        .columnsGap(12)
        .rowsGap(12)
        .width('100%')
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(12)
  }

  @Builder
  SimpleClothingCard(clothing: Clothing) {
    Column() {
      if (clothing.imageUri) {
        Image(clothing.imageUri)
          .width('100%')
          .aspectRatio(1)
          .borderRadius(8)
          .objectFit(ImageFit.Cover)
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
        .fontColor($r('app.color.text_primary'))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .margin({ top: 4 })

      Text(clothing.color)
        .fontSize(11)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
    }
    .width('100%')
    .onClick(() => {
      router.pushUrl({
        url: RouterPath.CLOTHING_EDIT,
        params: {
          [RouterParams.CLOTHING_ID]: clothing.id,
          [RouterParams.IS_EDIT]: true
        }
      });
    })
  }
}
