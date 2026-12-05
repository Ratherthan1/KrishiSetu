# KrishiSetu

A responsive, browser-based hackathon MVP for a Chitwan agricultural marketplace. It demonstrates farmer listings, wholesaler discovery, offers and counteroffers, order milestones, pickup / delivery estimates, potential collective selling, dispute reporting, and an estimated farmer-net calculator.

## Run the demo

Open `index.html` in a modern browser. No build step, account, server, or payment connection is required. The app stores demo changes in that browser's local storage. Use the Farmer / Wholesaler switch on the Overview, Find produce, or Offers & orders screens to explore each role. The profile button in the left rail also switches the demo role.

## Walkthrough

1. Select Farmer and publish a tomato listing, or use the seeded Sita Gurung listing.
2. Select Wholesaler, open Find produce, and make an offer on tomatoes.
3. Switch back to Farmer, open Offers & orders, and accept, reject, or counter.
4. Switch to Wholesaler and confirm the accepted offer, scheduling a pickup.
5. Progress the order through collection, receipt, and completion using the order timeline actions. Either side can report an issue before completion.
6. Open Earnings estimate on an order to enter transaction costs and a traditional-sale comparison.

## Demo scope and data

The interface is a pilot demo. Sample listings span Chitwan, Jumla, Humla, Sindhuli, and Dhankuta to demonstrate both vegetables and fruit; they do not indicate active service areas or confirmed supply. Seed listings, quantities, sellers, availability dates, and asking prices are illustrative and are not live market data. No indicative reference price is shown because no sourced market data was supplied. “Profile confirmed” is a demo profile label, not independent identity verification. Group lots are possible matches only; stock is not reserved and farmer participation is not confirmed. Transport cost is optional user-entered information, not a route estimate or quote. There are no real accounts, payments, messaging, image uploads, or backend synchronization. Local storage is device and browser specific.

## Before a real pilot

Agree on a pilot operating area and market partners; verify market price sources and timestamps; establish identity, listing and quantity checks; add secure account access and a shared database; define transport, packaging, cancellation and dispute processes with participants; test low-connectivity and Nepali-first onboarding with farmers; and review privacy, safeguarding, and applicable local requirements before collecting personal information or handling transactions. Service providers such as transporters and aggregators can participate when buyers and farmers choose them.


## Standalone file

`KrishiSetu.html` is a single-file version of the demo with HTML, styles, and JavaScript bundled together. Open it directly in a modern browser or use it as a starting point when moving the UI into a framework. The bundled file keeps its demo state in that browser’s local storage.
