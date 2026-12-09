# Baker Kiryowa Photography — Mobile V4.3

A responsive, multi-page photography and videography portfolio built from the photographs and information in Baker Kiryowa's supplied nine-page PDF portfolio.

## Visual direction
- Forest charcoal, warm ivory, muted sage and subdued clay.
- No bright yellow, neon gradients, stock photography or AI-generated imagery.
- The homepage hero uses Baker's original outdoor camera portrait from the supplied PDF.
- The hero composition softly dissolves the portrait into the adjacent "Every frame holds a story" text panel.
- The hero image is delivered as a transparent WebP derivative to reduce mobile data use; the original JPG is retained alongside it.
- Raised tactile buttons and restrained depth effects are kept subtle and are disabled on touch-first devices where hover effects are not appropriate.

## Pages
- `index.html` — welcome / homepage
- `about.html` — Baker's profile and creative vision
- `portfolio.html` — original-photo gallery, filters and full-screen viewer
- `projects.html` — Source of the Nile Hotel and Insanity short-film project
- `services.html` — photography and video services
- `contact.html` — contact details and enquiry form

All page navigation uses links to separate HTML pages, not in-page scrolling controls.

## Mobile experience
- Compact sticky header and accessible menu for phones and tablets.
- Menu closes after a page choice, outside tap or Escape key.
- Portrait fades vertically into the hero text panel on phone-sized screens.
- Interactive category links become large, thumb-friendly touch cards.
- Gallery filters scroll horizontally; photo tiles use responsive aspect ratios.
- Contact fields use larger text and tap targets for touch screens.
- Below-the-fold photographs lazy-load; hero images load with priority.
- Reduced-motion preferences are respected.

## Run locally
Double-click `OPEN_WEBSITE.bat`, or open `index.html` in a browser. No server, Node.js, Python or paid API is required.

## PAP installation
1. Extract the complete ZIP folder.
2. Double-click `INSTALL_BAKER_KIRYOWA_V4.bat`, or run `INSTALL_BAKER_KIRYOWA_V4.ps1` from PowerShell.
3. The installer backs up an existing `%USERPROFILE%\PycharmProjects\Baker_Kiryowa_Portfolio_V4` folder, copies the project, and attempts to open PyCharm and the homepage.

The installer only copies local project files and opens the project; it does not install external software.

## Source imagery
The 18 JPG photographs in `assets/images` were extracted from the supplied PDF portfolio. The optimized hero WebP is a transparent blend derivative of the original hero photograph, not a generated or stock image.


## V4.4 Page-wide photo blending

The original PDF photographs now fade into the text panels and dark background across About, Portfolio, Projects, Services and Contact. Project detail photographs also dissolve into their accompanying copy. Mobile layouts stack the photograph above its text panel with a downward fade so the two read as one composition.

No generated or stock photography was added.
