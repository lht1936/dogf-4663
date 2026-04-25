import { WeatherType, Season } from './Enums';

export interface WeatherInfo {
  type: WeatherType;
  temperature: number;
  humidity: number;
  season: Season;
}

export function temperatureToSeason(temperature: number): Season {
  if (temperature >= 28) {
    return Season.SUMMER;
  } else if (temperature >= 15 && temperature < 28) {
    return Season.SPRING;
  } else if (temperature >= 5 && temperature < 15) {
    return Season.AUTUMN;
  } else {
    return Season.WINTER;
  }
}

export function weatherToSeason(weather: WeatherType): Season {
  switch (weather) {
    case WeatherType.SUNNY:
    case WeatherType.CLOUDY:
      return Season.SPRING;
    case WeatherType.RAINY:
      return Season.AUTUMN;
    case WeatherType.SNOWY:
      return Season.WINTER;
    case WeatherType.WINDY:
      return Season.AUTUMN;
    default:
      return Season.ALL_SEASON;
  }
}
