export enum LessonStep {
  PATH_EFFECT = 0,
  PATH_ITERATOR = 1,
  MATRIX = 2,
  REGION = 3,
  RECT_UTILS = 4,
  SAMPLING = 5,
  LATTICE = 6
}

export const LESSON_STEPS: LessonStep[] = [
  LessonStep.PATH_EFFECT,
  LessonStep.PATH_ITERATOR,
  LessonStep.MATRIX,
  LessonStep.REGION,
  LessonStep.RECT_UTILS,
  LessonStep.SAMPLING,
  LessonStep.LATTICE
];

export const LESSON_STEP_COUNT: number = LESSON_STEPS.length;

export interface LessonStepInfo {
  title: string;
  module: string;
}

const STEP_INFO: LessonStepInfo[] = [
  { title: 'Path Effect', module: 'PathEffect' },
  { title: 'Path Iterator', module: 'PathIterator' },
  { title: 'Matrix', module: 'Matrix' },
  { title: 'Region', module: 'Region' },
  { title: 'Rect Utils', module: 'RectUtils' },
  { title: 'Sampling', module: 'SamplingOptions' },
  { title: 'Lattice', module: 'Lattice' }
];

export function describeStep(step: LessonStep): LessonStepInfo {
  return STEP_INFO[step];
}

export function nextStep(step: LessonStep): LessonStep {
  return (step + 1) % LESSON_STEP_COUNT;
}

export function prevStep(step: LessonStep): LessonStep {
  return (step - 1 + LESSON_STEP_COUNT) % LESSON_STEP_COUNT;
}

export function stepUsesArcSlider(step: LessonStep): boolean {
  return step === LessonStep.PATH_EFFECT || step === LessonStep.MATRIX;
}
