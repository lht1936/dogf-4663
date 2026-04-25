import preferences from '@ohos.data.preferences';
import { Clothing, ClothingFilter } from '../model/Clothing';
import { Outfit, OutfitFilter } from '../model/Outfit';
import { Season, Occasion } from '../model/Enums';

const STORE_NAME = 'wardrobe_store';
const CLOTHINGS_KEY = 'clothings';
const OUTFITS_KEY = 'outfits';

export interface ClothingInput {
  name: string;
  category: string;
  color: string;
  seasons: string[];
  occasions: string[];
  brand: string;
  imageUri: string;
  purchaseDate: string;
  price: number;
  notes: string;
}

export interface OutfitInput {
  name: string;
  clothingIds: string[];
  seasons: string[];
  occasions: string[];
  isFavorite: boolean;
  notes: string;
}

export class DataManager {
  private static instance: DataManager;
  private preferences: preferences.Preferences | null = null;
  private context: Context | null = null;

  private constructor() {}

  static getInstance(): DataManager {
    if (!DataManager.instance) {
      DataManager.instance = new DataManager();
    }
    return DataManager.instance;
  }

  async init(context: Context): Promise<void> {
    this.context = context;
    this.preferences = await preferences.getPreferences(context, STORE_NAME);
  }

  private generateId(): string {
    return Date.now().toString() + Math.random().toString(36).substr(2, 9);
  }

  async getAllClothings(): Promise<Clothing[]> {
    if (!this.preferences) {
      return [];
    }
    const data = await this.preferences.get(CLOTHINGS_KEY, '[]') as string;
    return JSON.parse(data) as Clothing[];
  }

  async getClothingById(id: string): Promise<Clothing | undefined> {
    const clothings = await this.getAllClothings();
    return clothings.find(c => c.id === id);
  }

  async getClothingsByFilter(filter: ClothingFilter): Promise<Clothing[]> {
    let clothings = await this.getAllClothings();

    if (filter.category) {
      clothings = clothings.filter(c => c.category === filter.category);
    }
    if (filter.color) {
      clothings = clothings.filter(c => c.color === filter.color);
    }
    if (filter.season) {
      clothings = clothings.filter(c =>
        c.seasons.includes(filter.season) || c.seasons.includes(Season.ALL_SEASON)
      );
    }
    if (filter.occasion) {
      clothings = clothings.filter(c => c.occasions.includes(filter.occasion));
    }
    if (filter.brand) {
      clothings = clothings.filter(c => c.brand.toLowerCase().includes(filter.brand.toLowerCase()));
    }
    if (filter.keyword) {
      const keyword = filter.keyword.toLowerCase();
      clothings = clothings.filter(c =>
        c.name.toLowerCase().includes(keyword) ||
        c.brand.toLowerCase().includes(keyword) ||
        c.notes.toLowerCase().includes(keyword)
      );
    }

    return clothings;
  }

  async addClothing(input: ClothingInput): Promise<Clothing> {
    const now = Date.now();
    const newClothing: Clothing = {
      name: input.name,
      category: input.category as Clothing['category'],
      color: input.color as Clothing['color'],
      seasons: input.seasons as Clothing['seasons'],
      occasions: input.occasions as Clothing['occasions'],
      brand: input.brand,
      imageUri: input.imageUri,
      purchaseDate: input.purchaseDate,
      price: input.price,
      notes: input.notes,
      id: this.generateId(),
      createTime: now,
      updateTime: now
    };

    const clothings = await this.getAllClothings();
    clothings.unshift(newClothing);
    await this.saveClothings(clothings);

    return newClothing;
  }

  async updateClothing(clothing: Clothing): Promise<Clothing> {
    const clothings = await this.getAllClothings();
    const index = clothings.findIndex(c => c.id === clothing.id);

    if (index === -1) {
      throw new Error('Clothing not found');
    }

    clothing.updateTime = Date.now();
    clothings[index] = clothing;
    await this.saveClothings(clothings);

    return clothing;
  }

  async deleteClothing(id: string): Promise<void> {
    const clothings = await this.getAllClothings();
    const filtered = clothings.filter(c => c.id !== id);
    await this.saveClothings(filtered);
  }

  private async saveClothings(clothings: Clothing[]): Promise<void> {
    if (!this.preferences) {
      return;
    }
    await this.preferences.put(CLOTHINGS_KEY, JSON.stringify(clothings));
    await this.preferences.flush();
  }

  async getAllOutfits(): Promise<Outfit[]> {
    if (!this.preferences) {
      return [];
    }
    const data = await this.preferences.get(OUTFITS_KEY, '[]') as string;
    return JSON.parse(data) as Outfit[];
  }

  async getOutfitById(id: string): Promise<Outfit | undefined> {
    const outfits = await this.getAllOutfits();
    return outfits.find(o => o.id === id);
  }

  async getOutfitsByFilter(filter: OutfitFilter): Promise<Outfit[]> {
    let outfits = await this.getAllOutfits();

    if (filter.season) {
      outfits = outfits.filter(o =>
        o.seasons.includes(filter.season) || o.seasons.includes(Season.ALL_SEASON)
      );
    }
    if (filter.occasion) {
      outfits = outfits.filter(o => o.occasions.includes(filter.occasion));
    }
    if (filter.isFavorite !== undefined) {
      outfits = outfits.filter(o => o.isFavorite === filter.isFavorite);
    }
    if (filter.keyword) {
      const keyword = filter.keyword.toLowerCase();
      outfits = outfits.filter(o =>
        o.name.toLowerCase().includes(keyword) ||
        o.notes.toLowerCase().includes(keyword)
      );
    }

    return outfits;
  }

  async addOutfit(input: OutfitInput): Promise<Outfit> {
    const now = Date.now();
    const newOutfit: Outfit = {
      name: input.name,
      clothingIds: input.clothingIds,
      seasons: input.seasons as Outfit['seasons'],
      occasions: input.occasions as Outfit['occasions'],
      isFavorite: input.isFavorite,
      notes: input.notes,
      id: this.generateId(),
      createTime: now,
      updateTime: now
    };

    const outfits = await this.getAllOutfits();
    outfits.unshift(newOutfit);
    await this.saveOutfits(outfits);

    return newOutfit;
  }

  async updateOutfit(outfit: Outfit): Promise<Outfit> {
    const outfits = await this.getAllOutfits();
    const index = outfits.findIndex(o => o.id === outfit.id);

    if (index === -1) {
      throw new Error('Outfit not found');
    }

    outfit.updateTime = Date.now();
    outfits[index] = outfit;
    await this.saveOutfits(outfits);

    return outfit;
  }

  async deleteOutfit(id: string): Promise<void> {
    const outfits = await this.getAllOutfits();
    const filtered = outfits.filter(o => o.id !== id);
    await this.saveOutfits(filtered);
  }

  async toggleFavorite(outfitId: string): Promise<Outfit | undefined> {
    const outfit = await this.getOutfitById(outfitId);
    if (!outfit) {
      return undefined;
    }
    outfit.isFavorite = !outfit.isFavorite;
    return this.updateOutfit(outfit);
  }

  private async saveOutfits(outfits: Outfit[]): Promise<void> {
    if (!this.preferences) {
      return;
    }
    await this.preferences.put(OUTFITS_KEY, JSON.stringify(outfits));
    await this.preferences.flush();
  }
}
