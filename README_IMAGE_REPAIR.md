# Baker Kiryowa Photography — Image Repair Pack

This pack restores the original photographs and makes local image paths explicit.

## Included
- Six independent HTML pages
- Original photographs extracted from Baker's supplied PDF
- Transparent hero blend image
- Image fallback handling for common nested-folder mistakes
- `CHECK_IMAGES.html` visual image diagnostic
- `CHECK_BAKER_IMAGES.ps1` path checker
- `INSTALL_BAKER_KIRYOWA_V4_IMAGE_REPAIR.ps1` verified installer

## Install
1. Download this ZIP into your Windows Downloads folder.
2. Extract the ZIP.
3. Double-click `INSTALL_BAKER_KIRYOWA_V4_IMAGE_REPAIR.bat`, or run the PowerShell installer.
4. The installer verifies at least 18 photographs and every referenced local image before replacing the installed project.
5. It backs up the existing `PycharmProjects\Baker_Kiryowa_Portfolio_V4` folder first.
6. It opens `CHECK_IMAGES.html` and `index.html`.

## If images still appear as text or links
Open `CHECK_IMAGES.html`. It shows each image and whether the browser can load it. If an image is missing, run `CHECK_BAKER_IMAGES.ps1` from this project folder and share the displayed error.

All image references are local relative paths (`./assets/images/...`). The photographs are not external links.
