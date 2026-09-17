# Website deployment

Production website: https://afterglow-tan-rho.vercel.app
Vercel dashboard: https://vercel.com/ethan-5989/afterglow
Project ID: prj_BgdZlPnO1R2BEhApfbC8cW1IUYA5
Team: Ethan (ethan-5989)
Git repository: https://github.com/ethanace12/afterglow
Production branch: main
Root directory: website
Output directory: dist
Framework: Other (static HTML and CSS; no build or install step)

The project is connected to GitHub. Push website changes to main for a production deployment. The checked-in website/vercel.json records the static deployment settings. No environment variables or secrets are required by the site.

The homepage, support, privacy, terms, stylesheet, and sample image returned HTTP 200 publicly after the first production deployment on September 9, 2026. Unknown pages returned HTTP 404.

The original Sites URL remains online because the submitted iOS build references it: https://afterglow-covers.akaethan.chatgpt.site. It is a separate deployment, so publishing on Vercel does not update that copy. Keep the original support and privacy routes available: the live 1.1.0 app and earlier 1.0 app reference this host. A future app release may update its embedded links to the Vercel URL.

## Current website — September 17, 2026, 5:35 PM EDT

App Store Connect now reports **1.1.0 READY_FOR_SALE**. The homepage and support page announce Monthly Editions as available and direct customers to download or update on the App Store. The page description also includes Monthly Editions. Pricing remains $2.99/month or $14.99/year in the US. The sample edition screenshot remains accurately labeled as a sample.

Website content is backed up in GitHub commit `053483b`. Vercel production deployment succeeded: https://vercel.com/ethan-5989/afterglow/5dCBmhvDTqZJiMJ3E9Cy3xNbnmD7.

The same website source was saved as Sites version 5 from commit `8e43ef2c053d9cd311ff4e6ed8ea77ccc1857412`, preserving the public audience. Deployment ID: `appgdep_6aac5db1b6f48191bf014ea9d1ef196d`.

Local page, image and fragment links were validated. All 12 files on both Vercel and Sites match the checked-in source, excluding the identified Cloudflare script added to Sites HTML. Home, support, privacy and terms returned HTTP 200 on both hosts. Sites version 5 deployment succeeded. Earlier waiting-for-review records below are historical.

## Historical synchronization — September 17, 2026, morning

The complete app source, screenshots, release records and website are backed up in the private GitHub repository. Website content commit: `afc67e322ebb35c17b0ae68541ad21b222425724`. Vercel reported a successful production deployment for that commit: https://vercel.com/ethan-5989/afterglow/4GAiCTJLaUFJeTuGtK3TTVrEDr2W.

The homepage now links to the live App Store listing, retains US Plus pricing of $2.99/month and $14.99/year, and previews Monthly Editions with an actual simulator screenshot. Both homepage and support page explicitly state that version 1.1.0 is awaiting Apple review. App Store Connect was checked on September 17: 1.0 is READY_FOR_SALE; 1.1.0 (build 3) is WAITING_FOR_REVIEW.

Sites version 4 was deployed successfully using website source commit `70c74a14af638d15f790357c1d792de2c359ac90`. Deployment ID: `appgdep_6aabfa7e862881919aa7c9b43bd38024`. The existing public audience was preserved.

Validation:

- All 12 files in `website/dist` matched both production hosts byte for byte, excluding the identified Cloudflare-injected script on Sites HTML responses.
- Home, support, privacy and terms returned HTTP 200 on both hosts; an unknown route returned HTTP 404.
- Desktop (1280 px) and mobile (390 px) layouts were visually checked. A mobile heading spacing issue was corrected; no horizontal overflow was observed.
- App Store destination resolves to Afterglow’s listing. Monthly Editions help link opens the correct support section; live images and styles load.
- No warning or error console messages were observed during the live homepage checks.
- Native app source was unchanged by this website sync. Apple’s approval remains pending; Monthly Editions is not advertised as already released.

Vercel deploys from GitHub main automatically. The Sites mirror has a separate source repository and publishing step, so future website edits must still be deployed to both hosts while the app uses Sites links. Credentials and generated build files remain excluded from Git.

## Historical synchronization — September 9, 2026

Both website addresses were verified against every file in website/dist: all 11 public files match the local source (HTML comparison excludes hosting-injected scripts). Support, privacy, terms, pricing, images, robots.txt, and sitemap.xml are synchronized.

Sites version 3 was published successfully from website commit b9ec8e1d8774e525aa3f445bb4930cec6d0db467. Its content tree matches the website directory backed up in GitHub and deployed by Vercel. Sites deployment ID: appgdep_6aa1911717f081919cde231bbfce90c0.

App Store Connect support and marketing URLs, the description's privacy link, and the App Privacy policy URL now point to Vercel. The iOS binary remains version 1.0 (1), with its existing working Sites links, and stays in Apple's review queue. Native source files still match the backed-up submitted release; no unuploaded binary change was introduced.

Future synchronization: push the complete app repository to GitHub for Vercel deployment. If public website content changes while the app still links to Sites, publish the same website source on Sites as well. These hosts have separate deployment mechanisms; current parity does not imply automatic cross-host updates.
