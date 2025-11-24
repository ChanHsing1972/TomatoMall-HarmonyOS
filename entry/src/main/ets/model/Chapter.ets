export interface ChapterItem {
  chapterId: number;
  chapterNo: number;
  chapterTitle: string;
  chapterContent?: string;
  prevChapterNo?: number;
  nextChapterNo?: number;
}
