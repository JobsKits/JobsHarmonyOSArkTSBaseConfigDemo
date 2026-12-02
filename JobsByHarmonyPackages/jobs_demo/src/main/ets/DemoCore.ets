import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { util } from '@kit.ArkTS';

export interface CatalogEntry {
  id: string;
  title: string;
  subtitle?: string;
  swiftType?: string;
  icon?: string;
  source?: string;
  section?: string;
  children?: CatalogEntry[];
}

interface LocalizedCatalog {
  language: string;
  values: string[][];
}

export interface LanguageOption {
  id: string;
  flag: string;
  name: string;
}

export const languageOptions: LanguageOption[] = [
  { id: 'system', flag: '🌐', name: '跟随系统' },
  { id: 'zh-Hans', flag: '🇨🇳', name: '简体中文' },
  { id: 'zh-Hant', flag: '🇨🇳', name: '繁體中文' },
  { id: 'bo', flag: '🇨🇳', name: 'བོད་ཡིག' },
  { id: 'en', flag: '🇺🇸', name: 'English' },
  { id: 'ja', flag: '🇯🇵', name: '日本語' },
  { id: 'fr', flag: '🇫🇷', name: 'Français' },
  { id: 'es', flag: '🇪🇸', name: 'Español' },
  { id: 'de', flag: '🇩🇪', name: 'Deutsch' },
  { id: 'ru', flag: '🇷🇺', name: 'Русский' },
  { id: 'ko', flag: '🇰🇷', name: '한국어' },
  { id: 'tl', flag: '🇵🇭', name: 'Tagalog' }
];

export function effectiveLanguage(preference: string, systemTag: string): string {
  if (preference !== 'system') return preference;
  const tag = systemTag.replace(/_/g, '-').toLowerCase();
  const parts = tag.split('-');
  let base = parts[0] || 'zh';
  if (base === 'zh') return /hant|-(tw|hk|mo)(-|$)/.test(tag) ? 'zh-Hant' : 'zh-Hans';
  if (base === 'fil') base = 'tl';
  return languageOptions.some(option => option.id === base) ? base : 'en';
}

export class CatalogStore {
  readonly groups: CatalogEntry[];
  private entries: CatalogEntry[] = [];
  private byId: Map<string, CatalogEntry> = new Map();
  private text: Map<string, Map<string, string>> = new Map();

  constructor(context: common.UIAbilityContext) {
    const decoder = util.TextDecoder.create('utf-8');
    const loader = context.resourceManager;
    this.groups = JSON.parse(decoder.decodeToString(loader.getRawFileContentSync('catalog.json'))) as CatalogEntry[];
    this.index(this.groups, false);
    try {
      const locales = JSON.parse(decoder.decodeToString(loader.getRawFileContentSync('catalog-localizations.json'))) as LocalizedCatalog[];
      locales.forEach(locale => {
        const entries: Map<string, string> = new Map();
        locale.values.forEach(pair => entries.set(pair[0], pair[1]));
        this.text.set(locale.language, entries);
      });
    } catch {
      // The original catalog strings keep the shell navigable.
    }
  }

  private index(items: CatalogEntry[], searchable: boolean): void {
    items.forEach(entry => {
      this.byId.set(entry.id, entry);
      if (searchable) this.entries.push(entry);
      if (entry.children) this.index(entry.children, true);
    });
  }

  find(id: string): CatalogEntry | undefined {
    return this.byId.get(id);
  }

  translate(text: string, language: string): string {
    return this.text.get(language)?.get(text) ?? text;
  }

  search(query: string, language: string): CatalogEntry[] {
    const term = query.trim().toLowerCase();
    if (!term) return [];
    return this.entries.filter(entry => {
      const title = this.translate(entry.title, language);
      const subtitle = entry.subtitle || '';
      const translated = this.translate(subtitle, language);
      return [entry.id, title, translated, entry.title, subtitle].some(value => value.toLowerCase().includes(term));
    });
  }
}

export class DemoPreferences {
  private store: preferences.Preferences;

  constructor(context: common.UIAbilityContext) {
    this.store = preferences.getPreferencesSync(context, { name: 'jobs_harmonyos_demo' });
  }

  string(key: string, fallback: string = ''): string {
    try { return this.store.getSync(key, fallback) as string; } catch { return fallback; }
  }

  flag(key: string, fallback: boolean = true): boolean {
    try { return this.store.getSync(key, fallback) as boolean; } catch { return fallback; }
  }

  list(key: string): string[] {
    try { return JSON.parse(this.string(key, '[]')) as string[]; } catch { return []; }
  }

  save(key: string, value: preferences.ValueType): boolean {
    try {
      this.store.putSync(key, value);
      this.store.flush().catch(() => {});
      return true;
    } catch {
      return false;
    }
  }

  saveList(key: string, values: string[]): void {
    this.save(key, JSON.stringify(values));
  }

  touchList(key: string, value: string, limit: number = 25): string[] {
    const values = [value, ...this.list(key).filter(item => item !== value)].slice(0, limit);
    this.saveList(key, values);
    return values;
  }

  records(id: string): StoredRecord[] {
    try { return JSON.parse(this.string('rows.' + id, '[]')) as StoredRecord[]; } catch { return []; }
  }

  saveRecords(id: string, records: StoredRecord[]): boolean {
    return this.save('rows.' + id, JSON.stringify(records));
  }
}

export interface StoredRecord {
  id: string;
  name: string;
  age: number;
}

export interface Palette {
  background: string;
  surface: string;
  raised: string;
  text: string;
  muted: string;
  border: string;
  accent: string;
  accentText: string;
  danger: string;
  overlay: string;
}

const light: Palette = {
  background: '#FFFFFF', surface: '#F2F2F7', raised: '#FFFFFF',
  text: '#151518', muted: '#5D6068', border: '#D5D6DB', accent: '#0069D9',
  accentText: '#FFFFFF', danger: '#B82432', overlay: '#70000000'
};

const dark: Palette = {
  background: '#101114', surface: '#191B20', raised: '#24262D',
  text: '#F5F5F7', muted: '#B0B4BF', border: '#3C4049', accent: '#67ADFF',
  accentText: '#101114', danger: '#FF7C86', overlay: '#95000000'
};

export function paletteFor(theme: string, systemDark: boolean): Palette {
  return theme === 'dark' || (theme === 'system' && systemDark) ? dark : light;
}

export function nextTheme(theme: string): string {
  if (theme === 'system') return 'light';
  if (theme === 'light') return 'dark';
  return 'system';
}

export function remainingSeconds(deadline: number, now: number): number {
  return Math.max(0, Math.ceil((deadline - now) / 1000));
}

const timerIds: string[] = [
  'TimerDemoVC', 'JobsCountdownDemoVC', 'JobsCountdownLayerDemoVC', 'ClockDemoVC',
  'JobsSysProgressDemoVC', 'JobsProgressDemoVC', 'FTDashboadDemoVC'
];
const taskIds: string[] = ['JobsTimerMgrDemoVC', 'JobsWorkerDemoVC', 'JobsMultiTimerTableDemoVC'];
const storageIds: string[] = ['JobsCoreDataDemoVC', 'FMDBDemoVC', 'JobsRealmDemoVC', 'WCDBDemoVC', 'ObjectBoxDemoVC'];
const inputIds: string[] = ['UITextFieldDemoVC', 'UITextViewDemoVC', 'KeyboardDemoVC', 'JobsSwiftSearcherDemoVC'];
const buttonIds: string[] = [
  'JobsButtonDemoVC', 'UIButtonDemoVC', 'UIButtonBackgroundColorDemoVC', 'JobsControlEventsDemoVC',
  'AnimatedButtonNumberDemoVC', 'JobsSwiftNumberStepperDemoVC', 'ToastDemoVC', 'UIAlertDemoVC',
  'JobsContextMenuDemoVC', 'FSPopoverDemoVC'
];
const textIds: string[] = ['JobsLabelRotationDemoVC', 'JobsBulletTextDemoVC', 'JobsInteractiveLabelDemoVC', 'RichTextDemoVC'];
const utilityIds: string[] = ['JobsRandomNumberDemoVC', 'JobsClipboardCueDemoVC', 'SafeCodableDemoVC'];
const networkIds: string[] = [
  'JobsNetworkingDemoVC', 'JobsWebSocketDemoVC', 'JobsNetworkingListDemoVC.requestAPI',
  'JobsNetworkingListDemoVC.concurrentRequests', 'JobsNetworkingListDemoVC.generalRequest',
  'YTKNetworkDemoVC.GET', 'YTKNetworkDemoVC.POST', 'YTKNetworkDemoVC.PUT',
  'YTKNetworkDemoVC.DELETE', 'YTKNetworkDemoVC.HEAD', 'YTKNetworkDemoVC.OPTIONS'
];

export function implementedKind(id: string): string {
  if (id === 'JobsMicroApplicationDemoVC') return 'microapp';
  if (networkIds.includes(id)) return 'network';
  if (taskIds.includes(id)) return 'tasks';
  if (timerIds.includes(id)) return 'timer';
  if (storageIds.includes(id)) return 'storage';
  if (inputIds.includes(id)) return 'input';
  if (buttonIds.includes(id)) return 'button';
  if (textIds.includes(id)) return 'text';
  if (utilityIds.includes(id)) return 'utility';
  if (id === 'MessageListDemoVC') return 'messages';
  if (id === 'JobsPostDraftDemoVC') return 'draft';
  return '';
}
