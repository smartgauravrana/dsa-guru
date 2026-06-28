/** Route table — mirrors the Flutter go_router URLs exactly. The 4 tabs live
 * under the AppShell (bottom nav); secondary screens are full-screen. */
import { Route, Routes } from 'react-router-dom';

import { AppShell } from './components/AppShell';
import { Home } from './routes/Home';
import { Curriculum } from './routes/Curriculum';
import { Review } from './routes/Review';
import { Progress } from './routes/Progress';
import { Bank } from './routes/Bank';
import { Topic } from './routes/Topic';
import { Lesson } from './routes/Lesson';
import { Problem } from './routes/Problem';

export function App() {
  return (
    <Routes>
      <Route element={<AppShell />}>
        <Route path="/" element={<Home />} />
        <Route path="/learn" element={<Curriculum />} />
        <Route path="/review" element={<Review />} />
        <Route path="/progress" element={<Progress />} />
      </Route>
      <Route path="/bank" element={<Bank />} />
      <Route path="/topic/:id" element={<Topic />} />
      <Route path="/topic/:id/lesson/:lessonId" element={<Lesson />} />
      <Route path="/topic/:id/problem/:problemId" element={<Problem />} />
    </Routes>
  );
}
