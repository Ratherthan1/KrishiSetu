# KrishiSetu

KrishiSetu is a responsive, farmer-first marketplace prototype for Nepal's fruit and vegetable trade. It connects farmers and wholesalers directly while leaving room for useful logistics and service providers. The interface is a usable early-stage MVP; sample data is illustrative and this is not a live nationwide marketplace.

## Build and deploy

This is a static vanilla JavaScript app and has no build step. In Vercel, select **Other** as the framework, leave the build command blank, and set the output directory to `.`. Keep `index.html`, `app.js`, `style.css`, and `config.js` together. UI icons use inline SVG artwork from Lucide so the project does not need React or an icon package.

## Run locally

Serve the project folder with a static web server, then open its local address. For example:

```sh
python3 -m http.server 8000
```

Open `http://localhost:8000`. The one-file presentation version is [`outputs/krishisetu/KrishiSetu.html`](outputs/krishisetu/KrishiSetu.html); the source version in that folder uses separate CSS and JavaScript files. Run it from a local server so Supabase authentication works. Account creation and sign-in require the configured Supabase project. Choose **Explore sample marketplace** on the sign-in page, or **Browse produce** on the landing page, to try both roles without an account.

## Connect Supabase

1. Create a Supabase project and open its SQL editor.
2. Run [`supabase/schema.sql`](supabase/schema.sql) to create the tables, signup profile trigger, and row-level security policies.
3. In Supabase Auth, enable email/password sign-in.
4. Put the project's **Project URL** and **publishable key** into `config.js`. The provided project is configured there now.
5. Reload the app and create a Farmer or Wholesaler account.

Listing photos are resized in the browser and stored in the listing row for this MVP. A production pilot should move these files to Supabase Storage. The app uses the public publishable key in the browser and relies on Row Level Security for data access. Never use a Supabase secret or `service_role` key in client code. The configured URL and publishable key are public-facing values, not database credentials.

## Main flows

- **First sign-in:** accounts without a name, farm/business, municipality, district, or phone are taken directly to profile setup. A profile photo can be selected from the device and is resized in the browser; adding a photo is optional.
- **Farmer:** edit a short farm profile, publish a fruit or vegetable listing with an optional resized photo and expiry, review offers, counter or accept, confirm collection and completion, and estimate net proceeds from entered costs.
- **Wholesaler:** complete a business profile, filter produce by type or district, send an offer, accept a farmer counteroffer, and track the order through receipt.
- **Order tracking:** filter orders by action, progress, completion, or issue; review the order timeline; and expand an OpenStreetMap view on each order. Maps show approximate municipality areas when a sample coordinate is available. They do not show a vehicle, exact pickup point, calculated route, or live ETA.
- **Disputes:** record an issue on an order. The form logs the concern; it does not contact a mediator or resolve the dispute.

The interface caches marketplace results for five minutes and renders skeletons while loading. Listings and offers update optimistically, then roll back with an error if Supabase rejects the write. Signed-in users refresh their own orders on focus, when the tab becomes visible, and every 12 seconds while active, so incoming offers appear in the farmer workspace. Sample preview starts with one illustrative order; sample offers stay in this browser and never reach a real farmer. Offers against real farmer listings are stored in Supabase and readable by both order participants under row-level security. Run `supabase/schema.sql` on an existing project to add listing photos, buyer and seller name snapshots, buyer and seller location snapshots, a self-profile recovery policy, and current order safeguards. Photo listings require the current `photo_url` column; a failed schema write is shown and the optimistic listing is rolled back instead of silently dropping the photo. Profile photos are stored as resized image data in the profile row for this MVP; a production pilot should use Supabase Storage. English and Nepali are available for key workspace navigation and actions.

## Sample data and limits

Seed listings include Jumla and Humla apples, oranges, mandarins, vegetables, and rice. Locations, quantities, seller names, harvest dates, and prices are illustrative samples, not confirmed supply or live market data. Asking prices are seller-entered; the app does not invent reference prices or transport quotes. Transport and delivery totals are estimates only. No payments, phone notifications, image upload service, or external delivery service are connected. Maps use Leaflet with OpenStreetMap's standard tile service; no Google account, API key, or separate OSM key is required. The map loads when a user opens it and keeps the map attribution visible. OpenStreetMap tiles require an internet connection and are a best-effort service; follow the [OpenStreetMap tile usage policy](https://operations.osmfoundation.org/policies/tiles/) before increasing traffic or using another tile provider. No geocoding service is called. There are no real ratings or identity-verification claims.

## GitHub hourly checkpoint

The repository includes a GitHub Actions workflow scheduled at minute 15 of every UTC hour (the top of the hour in Nepal time). It writes a timestamped checkpoint and creates a commit. GitHub may delay or drop scheduled runs during busy periods, so this is hourly scheduling rather than an exact-time guarantee. Check the Actions tab to review runs. GitHub mobile notifications depend on the account's app and notification settings; this workflow does not send a direct phone alert.

## Before a real pilot

Add Supabase project credentials, run the provided schema, test role-specific row access with separate accounts, and recruit pilot farmers and buyers in one agreed production area and wholesale market. Validate listing quality and volumes, agree collection responsibilities, create a human process for disputes, and confirm local transport and fee assumptions. Do not treat sample prices or profiles as verified market information.
