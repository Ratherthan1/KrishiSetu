# KrishiSetu

KrishiSetu is a responsive, farmer-first marketplace prototype for Nepal's fruit and vegetable trade. It connects farmers and wholesalers directly while leaving room for useful logistics and service providers. The interface is a usable early-stage MVP; sample data is illustrative and this is not a live nationwide marketplace.

## Build and deploy

This is a static vanilla JavaScript app and has no build step. In Vercel, select **Other** as the framework, leave the build command blank, and set the output directory to `.`. Keep `index.html`, `app.js`, `style.css`, and `config.js` together. UI icons use inline SVG artwork from Lucide so the project does not need React or an icon package.

## Run locally

Serve the project folder with a static web server, then open its local address. For example:

```sh
python3 -m http.server 8000
```

Open `http://localhost:8000`. The one-file presentation version is [`outputs/krishisetu/KrishiSetu.html`](outputs/krishisetu/KrishiSetu.html); the source version in that folder uses separate CSS and JavaScript files. Run the app from a local server so browser modules and Supabase work correctly. Without Supabase credentials, demo profiles, offers, and orders are stored in this browser's local storage. Use Log out to switch between Farmer and Wholesaler and continue the same demo transaction.

## Connect Supabase

1. Create a Supabase project and open its SQL editor.
2. Run [`supabase/schema.sql`](supabase/schema.sql) to create the tables, signup profile trigger, and row-level security policies.
3. In Supabase Auth, enable email/password sign-in.
4. Put the project's **Project URL** and **publishable key** into `config.js`. The provided project is configured there now.
5. Reload the app and create a Farmer, Wholesaler, or Consumer account.

The app uses the public publishable key in the browser and relies on Row Level Security for data access. Never use a Supabase secret or `service_role` key in client code. The configured URL and publishable key are public-facing values, not database credentials.

## Main flows

- **Farmer:** edit a short farm profile, publish a fruit or vegetable listing, review offers, counter or accept, confirm collection and completion, and estimate net proceeds from entered costs.
- **Wholesaler:** complete a business profile, filter produce by type or district, send an offer, accept a farmer counteroffer, and track the order through receipt.
- **Consumer:** maintain a separate household profile and browse listings. Consumer checkout is not enabled in this MVP.
- **Group supply:** browse a potential compatible Jumla apple lot and create separate demo offers to each farmer. Every farmer must accept; it is not one guaranteed or pre-confirmed consignment. Group requests are demo-only until multi-farmer workflows are implemented in the connected backend.
- **Disputes:** record an issue on a demo or connected order. The form logs the concern; it does not contact a mediator or resolve the dispute.

The interface caches marketplace results for five minutes, keeps a local copy for demo continuity, renders skeletons while loading, and updates listings and offers optimistically before syncing them to Supabase. English and Nepali are available for key workspace navigation and actions.

## Demo data and limits

Seed listings include Jumla and Humla apples, oranges, mandarins, vegetables, and rice. Locations, quantities, seller names, harvest dates, and prices are illustrative samples, not confirmed supply or live market data. Asking prices are seller-entered; the app does not invent reference prices or transport quotes. Transport and delivery totals are estimates only. No payments, phone notifications, image upload service, or external delivery service are connected. There are no real ratings or identity-verification claims.

## GitHub hourly checkpoint

The repository includes a GitHub Actions workflow scheduled at minute 15 of every UTC hour (the top of the hour in Nepal time). It writes a timestamped checkpoint and creates a commit. GitHub may delay or drop scheduled runs during busy periods, so this is hourly scheduling rather than an exact-time guarantee. Check the Actions tab to review runs. GitHub mobile notifications depend on the account's app and notification settings; this workflow does not send a direct phone alert.

## Before a real pilot

Add Supabase project credentials, run the provided schema, test role-specific row access with separate accounts, and recruit pilot farmers and buyers in one agreed production area and wholesale market. Validate listing quality and volumes, agree collection responsibilities, create a human process for disputes, and confirm local transport and fee assumptions. Do not treat demo prices or profiles as verified market information.
