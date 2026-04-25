import { Season, Occasion } from './Enums';

export interface Outfit {
  id: string;
  name: string;
  clothingIds: string[];
  seasons: Season[];
  occasions: Occasion[];
  isFavorite: boolean;
  notes: string;
  createTime: number;
  updateTime: number;
}

export interface OutfitFilter {
  season?: Season;
  occasion?: Occasion;
  isFavorite?: boolean;
  keyword?: string;
}
