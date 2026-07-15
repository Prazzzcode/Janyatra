import { createRoot } from 'react-dom/client';
import { BrowserRouter } from 'react-router-dom';
import App from './App';
import { authReady } from './services/firebase';
import './index.css';

const root = createRoot(document.getElementById('root')!);

function Fatal({ message }: { message: string }) {
  return (
    <div className="min-h-screen flex items-center justify-center p-8">
      <div className="max-w-md text-center">
        <h1 className="text-xl font-bold text-red-600">Cannot reach Firebase</h1>
        <p className="mt-2 text-sm text-gray-600">{message}</p>
      </div>
    </div>
  );
}

// Attaching database listeners before sign-in completes gets them rejected by
// the rules, so hold the first render until we have a token.
authReady
  .then(() => {
    root.render(
      <BrowserRouter>
        <App />
      </BrowserRouter>,
    );
  })
  .catch((error: unknown) => {
    const message =
      error instanceof Error ? error.message : 'Anonymous sign-in failed.';
    console.error('Anonymous sign-in failed; every read would be denied.', error);
    root.render(
      <Fatal
        message={`${message} Check the Firebase config in .env, then enable Anonymous sign-in under Authentication -> Sign-in method.`}
      />,
    );
  });
