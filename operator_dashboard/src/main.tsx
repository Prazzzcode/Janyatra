import { createRoot } from 'react-dom/client';
import { BrowserRouter } from 'react-router-dom';
import App from './App';
import { AuthGate } from './AuthGate';
import './index.css';

const root = createRoot(document.getElementById('root')!);

// The dashboard renders behind an operator sign-in. Database listeners inside
// <App> only attach once an operator token exists, so no read is ever attempted
// unauthenticated (and the rules would reject it if it were).
root.render(
  <BrowserRouter>
    <AuthGate>
      <App />
    </AuthGate>
  </BrowserRouter>,
);
