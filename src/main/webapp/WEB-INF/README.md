# MY BANK — React frontend

This is a Vite + React project containing the supplied MY BANK React application.

## Run locally

1. Install Node.js 18 or later.
2. Extract the ZIP.
3. Open a terminal in this folder.
4. Run:

   ```bash
   npm install
   npm run dev
   ```

5. Open the local URL printed by Vite (usually http://localhost:5173).

## Production build

```bash
npm run build
npm run preview
```

## Demo login

- Customer ID: `101`
- Password: `Password123!`

A second seeded customer is also available:
- Customer ID: `102`
- Password: `Password123!`

## Important scope note

The supplied application source is preserved verbatim in `src/App.jsx`. This is a frontend-only demo: its customers, accounts, balances, transfers, and transactions are held in React state and are reset when the page is reloaded. It is not connected to a Java controller or database. Connect the existing UI handlers to your backend API before using real banking data or transactions.
