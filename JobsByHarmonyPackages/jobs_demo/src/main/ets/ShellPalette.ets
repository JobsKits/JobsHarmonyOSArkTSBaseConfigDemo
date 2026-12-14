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
