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

The original Sites URL remains online because the submitted iOS build references it: https://afterglow-covers.akaethan.chatgpt.site. It is a separate deployment, so publishing on Vercel does not update that copy. Keep the original support and privacy routes available while Apple reviews version 1.0. A future app release may update its embedded links to the Vercel URL.

## Synchronization — September 9, 2026

Both website addresses were verified against every file in website/dist: all 11 public files match the local source (HTML comparison excludes hosting-injected scripts). Support, privacy, terms, pricing, images, robots.txt, and sitemap.xml are synchronized.

Sites version 3 was published successfully from website commit b9ec8e1d8774e525aa3f445bb4930cec6d0db467. Its content tree matches the website directory backed up in GitHub and deployed by Vercel. Sites deployment ID: appgdep_6aa1911717f081919cde231bbfce90c0.

App Store Connect support and marketing URLs, the description's privacy link, and the App Privacy policy URL now point to Vercel. The iOS binary remains version 1.0 (1), with its existing working Sites links, and stays in Apple's review queue. Native source files still match the backed-up submitted release; no unuploaded binary change was introduced.

Future synchronization: push the complete app repository to GitHub for Vercel deployment. If public website content changes while the app still links to Sites, publish the same website source on Sites as well. These hosts have separate deployment mechanisms; current parity does not imply automatic cross-host updates.
