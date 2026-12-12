export type AppTab = 'course' | 'book' | 'practice' | 'export';

export type AppearanceMode = 'system' | 'light' | 'dark';

export type AppThemeID =
  | 'coverClassic'
  | 'emeraldMosque'
  | 'sepiaManuscript'
  | 'sapphireGold'
  | 'terracottaRose';

export interface ThemePalette {
  id: AppThemeID;
  name: string;
  subtitle: string;
  accent: string;
  secondary: string;
  tertiary: string;
  lightBG: string;
  lightCard: string;
  darkBG: string;
  darkCard: string;
}

export type ArabicFontChoice = 'amiri' | 'naskh' | 'system';
export type RussianFontChoice = 'sans' | 'serif' | 'mono';
export type ReaderPaperTheme = 'matchApp' | 'parchment' | 'sepia' | 'pureLight' | 'oledDark';

export interface Stage {
  id: number;
  title: string;
  arabicTitle: string;
  subtitle: string;
  accentHex: string;
  lessonIDs: number[];
}

export interface LessonRule {
  id: string;
  title: string;
  body: string;
  arabicExample?: string;
  note?: string;
}

export interface MorphTable {
  id: string;
  title: string;
  headers: string[];
  rows: string[][];
}

export type QuestionKind = 'multipleChoice' | 'trueFalse';

export interface QuizQuestion {
  id: string;
  lessonID: number;
  kind?: QuestionKind;
  prompt: string;
  arabicCue?: string;
  options: string[];
  correctIndex: number;
  explanation: string;
}

export interface Lesson {
  id: number;
  stageID: number;
  title: string;
  shortTitle: string;
  arabicKeyword: string;
  matnArabic: string;
  matnTranslation: string;
  summary: string;
  rules: LessonRule[];
  tables: MorphTable[];
  questions: QuizQuestion[];
}

export interface Flashcard {
  id: string;
  category: string;
  frontArabic: string;
  frontHint: string;
  backRussian: string;
  example: string;
}

export interface ConjugationRow {
  id: number;
  person: string;
  arabicForm: string;
  template: string;
  note: string;
}

export interface ConjugationVerb {
  id: string;
  title: string;
  arabicTitle: string;
  category: string;
  tenseLabel: string;
  rows: ConjugationRow[];
}

export type QuizSessionKind =
  | { type: 'lesson'; lessonID: number }
  | { type: 'stageExam'; stageID: number }
  | { type: 'finalExam' }
  | { type: 'blitz' }
  | { type: 'mistakes' };

export interface QuizSessionConfig {
  id: string;
  kind: QuizSessionKind;
  title: string;
  subtitle: string;
  passThreshold: number;
  questions: QuizQuestion[];
}

export interface PersistedUserState {
  themeID: AppThemeID;
  appearanceMode: AppearanceMode;
  unlockAllLessons: boolean;
  arabicFont: ArabicFontChoice;
  russianFont: RussianFontChoice;
  arabicFontSize: number;
  russianFontSize: number;
  lineSpacing: number;
  showHarakat: boolean;
  readerPaperTheme: ReaderPaperTheme;
  completedLessons: Record<number, number>; // lessonID -> stars (1..3)
  passedStageExams: number[];
  finalExamPassed: boolean;
  xp: number;
  streakDays: number;
  lastStudyDayKey: string;
  bookmarkedLessonIDs: number[];
  mistakeQuestionIDs: string[];
  lastReadLessonID: number;
}
