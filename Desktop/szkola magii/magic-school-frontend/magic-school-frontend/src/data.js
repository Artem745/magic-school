export const students = [
  { id: 1, firstName: 'Lena', lastName: 'Kowalska', year: 3, house: 'Gryffindor', email: 'lena.kowalska@szkola.pl', average: 4.65, status: 'AKTYWNY' },
  { id: 2, firstName: 'Jan', lastName: 'Nowak', year: 2, house: 'Slytherin', email: 'jan.nowak@szkola.pl', average: 3.75, status: 'AKTYWNY' },
  { id: 3, firstName: 'Maja', lastName: 'Wiśniewska', year: 4, house: 'Ravenclaw', email: 'maja.wisniewska@szkola.pl', average: 4.90, status: 'AKTYWNY' },
  { id: 4, firstName: 'Adam', lastName: 'Zieliński', year: 1, house: 'Hufflepuff', email: 'adam.zielinski@szkola.pl', average: 2.85, status: 'AKTYWNY' },
  { id: 5, firstName: 'Zofia', lastName: 'Wójcik', year: 5, house: 'Gryffindor', email: 'zofia.wojcik@szkola.pl', average: 4.25, status: 'AKTYWNY' }
];
export const subjects = [
  { id: 1, code: 'ZAK-01', name: 'Zaklęcia', teacher: 'Albus Dumbledore', year: 1 },
  { id: 2, code: 'ELI-02', name: 'Eliksiry', teacher: 'Severus Snape', year: 2 },
  { id: 3, code: 'OBR-03', name: 'Obrona przed czarną magią', teacher: 'Remus Lupin', year: 1 },
  { id: 4, code: 'TRA-04', name: 'Transmutacja', teacher: 'Minerva McGonagall', year: 2 },
  { id: 5, code: 'HIS-05', name: 'Historia magii', teacher: 'Cuthbert Binns', year: 1 }
];
export const initialGrades = [
  { id: 1, studentId: 1, student: 'Lena Kowalska', subject: 'Zaklęcia', value: 5, weight: 2, date: '2026-12-03', description: 'Zaklęcie ochronne' },
  { id: 2, studentId: 1, student: 'Lena Kowalska', subject: 'Eliksiry', value: 4.5, weight: 1, date: '2026-12-01', description: 'Praca praktyczna' },
  { id: 3, studentId: 1, student: 'Lena Kowalska', subject: 'Transmutacja', value: 5, weight: 2, date: '2026-11-28', description: 'Sprawdzian' },
  { id: 4, studentId: 2, student: 'Jan Nowak', subject: 'Zaklęcia', value: 3.5, weight: 1, date: '2026-12-02', description: 'Ćwiczenia' },
  { id: 5, studentId: 3, student: 'Maja Wiśniewska', subject: 'Eliksiry', value: 5, weight: 2, date: '2026-12-04', description: 'Praca praktyczna' },
  { id: 6, studentId: 4, student: 'Adam Zieliński', subject: 'Historia magii', value: 2, weight: 1, date: '2026-11-29', description: 'Kartkówka' }
];
export const houses = [
  { name: 'Gryffindor', motto: 'Odwaga i determinacja', color: '#a94b3d', count: 2 },
  { name: 'Slytherin', motto: 'Ambicja i spryt', color: '#477b67', count: 1 },
  { name: 'Ravenclaw', motto: 'Wiedza i mądrość', color: '#5579a8', count: 1 },
  { name: 'Hufflepuff', motto: 'Lojalność i pracowitość', color: '#b28b42', count: 1 }
];
export const spells = [
  { id: 1, name: 'Lumos', incantation: 'Lumos', level: 1, category: 'Podstawowe' },
  { id: 2, name: 'Wingardium Leviosa', incantation: 'Wingardium Leviosa', level: 3, category: 'Podstawowe' },
  { id: 3, name: 'Expecto Patronum', incantation: 'Expecto Patronum', level: 8, category: 'Zaawansowane' },
  { id: 4, name: 'Expelliarmus', incantation: 'Expelliarmus', level: 4, category: 'Obronne' }
];
