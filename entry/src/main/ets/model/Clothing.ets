import { ClothingCategory, ClothingColor, Season, Occasion } from './Enums';

export interface Clothing {
  id: string;
  name: string;
  category: ClothingCategory;
  color: ClothingColor;
  seasons: Season[];
  occasions: Occasion[];
  brand: string;
  imageUri: string;
  purchaseDate: string;
  price: number;
  notes: string;
  createTime: number;
  updateTime: number;
}

export interface ClothingFilter {
  category?: ClothingCategory;
  color?: ClothingColor;
  season?: Season;
  occasion?: Occasion;
  brand?: string;
  keyword?: string;
}
