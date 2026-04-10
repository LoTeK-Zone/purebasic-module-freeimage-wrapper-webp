# THIRD_PARTY.md

## Third-Party Dependency Notice

This repository contains original PureBasic wrapper and demo code for loading and saving images through the external **FreeImage** library.

**FreeImage itself is not included in this repository.**  
You must download `FreeImage.dll` separately from the official FreeImage project page and place it next to the executable or in the working directory used by the demo/program. FreeImage is presented by its project site as an open source image library project. :contentReference[oaicite:0]{index=0}

## FreeImage Project

- Project: FreeImage
- Official website: https://freeimage.sourceforge.io/
- Download: https://freeimage.sourceforge.io/download.html
- License information: https://freeimage.sourceforge.io/license.html
- FreeImage Public License text: FIPL plain-text version

FreeImage is offered under a **dual license**:
- GNU GPL v2 or GPL v3
- FreeImage Public License (FIPL)

The official FreeImage license page states that users may choose the license that best fits their use case, including FIPL for commercial use or GPL for open source use. :contentReference[oaicite:1]{index=1}

## Important Licensing Note

This repository does **not** redistribute FreeImage itself.  
However, if you download, bundle, or redistribute FreeImage with your own application, you must review and comply with the applicable FreeImage license terms.

According to the official FreeImage license page, when using FreeImage in an application, users are required to:
- distribute the chosen FreeImage license text with the application
- provide a suitable acknowledgement in the application's About box, user manual, or similar documentation :contentReference[oaicite:2]{index=2}

The official FreeImage license page provides the following acknowledgement example:

> This software uses the FreeImage open source image library. See http://freeimage.sourceforge.net for details.  
> FreeImage is used under the (GNU GPL or FIPL), version (license version).

This acknowledgement text is quoted from the official FreeImage license page. :contentReference[oaicite:3]{index=3}

## Recommended Acknowledgement for Projects Using This Wrapper

If you redistribute FreeImage together with your own application, a practical acknowledgement could be:

> This software uses the FreeImage open source image library.  
> See the official FreeImage project for details.  
> FreeImage is used under the license selected by the distributor of this application.

## Notes for Users of This Repository

- This repository contains only the wrapper/demo code written for PureBasic.
- FreeImage remains a separate third-party dependency with its own license terms.
- Before redistributing `FreeImage.dll`, check the official FreeImage license page and include the required license text and acknowledgement where applicable. :contentReference[oaicite:4]{index=4}
