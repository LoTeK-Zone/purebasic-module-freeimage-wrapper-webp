# PureBasic FreeImage Wrapper
A small PureBasic module and demo for loading images through FreeImage and saving them as PNG or WebP.

<img src="https://img.shields.io/badge/version-v0.1.2-blue?style=flat-square&logo=github">
<img src="https://img.shields.io/badge/license-MIT-green?style=flat-square&logo=open-source-initiative">
<img src="https://img.shields.io/badge/status-active-brightgreen?style=flat-square">
<img src="https://img.shields.io/badge/offline-tool-blue?style=flat-square">
<img src="https://img.shields.io/badge/platform-Windows-0078D6?style=flat-square&logo=windows">
<img src="https://img.shields.io/badge/language-PureBasic-red?style=flat-square">

![Program Screenshot](./assets/img/Screenshot_Demo_UI.jpg)

## Overview

This project provides a small PureBasic wrapper around the external FreeImage library (https://freeimage.sourceforge.io/).  
It demonstrates how to dynamically load `FreeImage.dll`, open images through FreeImage, convert them into a normal PureBasic image, and save them again as PNG or WebP.

The main purpose of this project is to give PureBasic users a compact, working starting point for WebP support and external image-library integration without requiring a large framework.

This project was developed with the assistance of AI tools for research, coding support, and documentation.

## Features

- dynamic loading of `FreeImage.dll`
- load images through FreeImage into a normal PureBasic image
- save the currently loaded image as PNG
- save the currently loaded image as WebP
- adjustable WebP quality
- optional lossless WebP mode
- small built-in demo under `CompilerIf #PB_Compiler_IsMainFile`

## Technical Notes

### Supported

- external `FreeImage.dll`
- image loading through FreeImage
- conversion to a standard PureBasic image
- PNG export
- WebP export
- WebP quality values from `1` to `100`
- WebP lossless save mode

### Notes

- `FreeImage.dll` is not included in this repository.
- The demo expects the DLL in the working directory or next to the compiled executable.
- The current demo and wrapper were developed and tested on Windows.
- The module is intentionally small and focused on practical usage.

### Third-Party Dependency

This wrapper depends on the external **FreeImage** library.

Thanks to the FreeImage project and its contributors for providing the external image library that makes this wrapper possible.

For licensing and third-party details, see `THIRD_PARTY.md`.

This module uses `FreeImage.dll` for WebP-related image loading and saving.

## Installation

### Requirements

- PureBasic
- `FreeImage.dll`

FreeImage.dll:

- FreeImage: https://freeimage.sourceforge.io/
- Download: https://freeimage.sourceforge.io/download.html

### Setup

1. Download `FreeImage.dll` from the official FreeImage project (32 or 64 Bit Version).
2. Place `FreeImage.dll` next to the compiled executable or in the working directory used by the demo.
3. Compile and run the module file.

<details>
<summary>PureBasic IDE</summary>

Compile the `.pbi` / `.pb` file normally in the PureBasic IDE.

The demo is included at the bottom of the file under:

```purebasic
CompilerIf #PB_Compiler_IsMainFile
```

If you include the module in another project, only the module part is used.

</details>

## Usage

1. Start the demo.
2. Load an image through the **Load Image** button.
3. Preview the loaded image in the scroll area.
4. Save it as PNG or WebP.
5. For WebP, choose a quality value or enable lossless mode. 

Note: The lossless mode works independently of the quality settings.

## Repository Structure

<details>
<summary>Show repository structure</summary>

```text
purebasic-module-freeimage-wrapper-webp
├── assets
│     └── img
│           └── Screenshot_Demo_UI.jpg
├── src
│     ├── Mod_FreeImage_Wrapper_WebP.pbi
│     └── PLACE_FREEIMAGE_DLL_HERE.txt
├── AGENTS.md
├── CHANGELOG.md
├── LICENSE
├── README.md
└── THIRD_PARTY.md
```

</details>

## Safety Notice

- `FreeImage.dll` is an external dependency and must be provided by the user.
- Test with copies of your files if you are evaluating formats or compression settings.
- If you redistribute FreeImage with your own project, check and comply with the FreeImage license requirements.

## License

MIT License  
See `LICENSE`.