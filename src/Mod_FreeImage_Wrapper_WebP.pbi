; ==================================================================================================
; File: Mod_FreeImage_Wrapper_WebP.pbi
; Description: PureBasic wrapper for FreeImage to load and save images in WebP and other formats.
; Author: Stephan Kühn (LoTeK)
; Mail: info@lotek-zone.com
; Web: https://lotek-zone.com/
; GitHub: https://github.com/LoTeK-Zone
; Repository: https://github.com/LoTeK-Zone/purebasic-module-freeimage-wrapper-webp
; Version: v0.1.3
; Last Updated: 2026-04-11
; License: MIT
; ==================================================================================================

EnableExplicit

UsePNGImageEncoder()
UsePNGImageDecoder()
UseJPEGImageDecoder()
UseJPEG2000ImageDecoder()
UseTIFFImageDecoder()
UseTGAImageDecoder()

DeclareModule Mod_FreeImage
   Declare.b Init(sDLLPath$ = ".\FreeImage.dll")
   Declare Shutdown()
   Declare.b IsReady()

   Declare.b LoadImageWebP(sFile$)
   Declare.b IsImageLoaded()
   Declare.i GetPBImage()
   Declare.i GetImageWidth()
   Declare.i GetImageHeight()
   Declare.s GetSourceFile()

   Declare.b SaveLoadedImageAsPNG(sFile$)
   Declare.b SaveLoadedImageAsWEBP(sFile$, qQuality.i = 90, bLossless.b = #False)

   Declare.s GetLastError()
   Declare.s GetVersion()
EndDeclareModule

Module Mod_FreeImage
   #FIF_UNKNOWN = -1
   #FIF_WEBP    = 35

   #FI_RGBA_RED_MASK   = $00FF0000
   #FI_RGBA_GREEN_MASK = $0000FF00
   #FI_RGBA_BLUE_MASK  = $000000FF

   #WEBP_LOSSLESS = $0100

   Structure imageState
      bLoaded.b
      qPBImage.i
      qFIBitmapOriginal.i
      qFIBitmap32.i
      qWidth.i
      qHeight.i
      sSourceFile$
   EndStructure

   Structure freeImageAPI
      qLibrary.i
      qInitialized.i
      qFunctionInitialise.i
      qFunctionDeInitialise.i
      qFunctionGetVersion.i
      qFunctionSetOutputMessage.i
      qFunctionGetFileTypeU.i
      qFunctionGetFIFFromFilenameU.i
      qFunctionFIFSupportsReading.i
      qFunctionLoadU.i
      qFunctionUnload.i
      qFunctionConvertTo32Bits.i
      qFunctionGetWidth.i
      qFunctionGetHeight.i
      qFunctionGetPitch.i
      qFunctionConvertToRawBits.i
      qFunctionSaveU.i
   EndStructure

   Prototype FreeImage_InitialiseProto(qLoadLocalPluginsOnly.i)
   Prototype FreeImage_DeInitialiseProto()
   Prototype.i FreeImage_GetVersionProto()
   Prototype FreeImage_SetOutputMessageProto(*Callback)
   Prototype.i FreeImage_GetFileTypeUProto(*Filename, qSize.i)
   Prototype.i FreeImage_GetFIFFromFilenameUProto(*Filename)
   Prototype.i FreeImage_FIFSupportsReadingProto(qFIF.i)
   Prototype.i FreeImage_LoadUProto(qFIF.i, *Filename, qFlags.i)
   Prototype FreeImage_UnloadProto(qDIB.i)
   Prototype.i FreeImage_ConvertTo32BitsProto(qDIB.i)
   Prototype.i FreeImage_GetWidthProto(qDIB.i)
   Prototype.i FreeImage_GetHeightProto(qDIB.i)
   Prototype.i FreeImage_GetPitchProto(qDIB.i)
   Prototype FreeImage_ConvertToRawBitsProto(*Bits, qDIB.i, qPitch.i, qBPP.i, qRedMask.i, qGreenMask.i, qBlueMask.i, qTopDown.i)
   Prototype.i FreeImage_SaveUProto(qFIF.i, qDIB.i, *Filename, qFlags.i)

   Declare.b LoadFreeImageAPI(sDLLPath$)
   Declare UnloadFreeImageAPI()
   Declare FreeCurrentImage()
   Declare.b CopyRaw32ToPBImage(*RawBuffer, qPitch.i, qWidth.i, qHeight.i)
   Declare FreeImageErrorHandler(qFIF.i, *Message)

   Define Image.imageState
   Define API.freeImageAPI
   Define sLastError$
   Define sVersion$

   Procedure FreeImageErrorHandler(qFIF.i, *Message)
      Shared sLastError$
      Protected sMessage$

      If *Message
         sMessage$   = PeekS(*Message, -1, #PB_Ascii)
         sLastError$ = "FreeImage: " + sMessage$
         ; Debug sLastError$
      EndIf
   EndProcedure

   Procedure.b LoadFreeImageAPI(sDLLPath$)
      Shared API
      Shared sVersion$
      Shared sLastError$

      Protected FreeImage_Initialise.FreeImage_InitialiseProto
      Protected FreeImage_GetVersion.FreeImage_GetVersionProto
      Protected FreeImage_SetOutputMessage.FreeImage_SetOutputMessageProto

      API\qLibrary = OpenLibrary(#PB_Any, sDLLPath$)
      If API\qLibrary = 0
         sLastError$ = "Could not open FreeImage DLL: " + sDLLPath$
         ProcedureReturn #False
      EndIf

      API\qFunctionInitialise          = GetFunction(API\qLibrary, "FreeImage_Initialise")
      API\qFunctionDeInitialise        = GetFunction(API\qLibrary, "FreeImage_DeInitialise")
      API\qFunctionGetVersion          = GetFunction(API\qLibrary, "FreeImage_GetVersion")
      API\qFunctionSetOutputMessage    = GetFunction(API\qLibrary, "FreeImage_SetOutputMessage")
      API\qFunctionGetFileTypeU        = GetFunction(API\qLibrary, "FreeImage_GetFileTypeU")
      API\qFunctionGetFIFFromFilenameU = GetFunction(API\qLibrary, "FreeImage_GetFIFFromFilenameU")
      API\qFunctionFIFSupportsReading  = GetFunction(API\qLibrary, "FreeImage_FIFSupportsReading")
      API\qFunctionLoadU               = GetFunction(API\qLibrary, "FreeImage_LoadU")
      API\qFunctionUnload              = GetFunction(API\qLibrary, "FreeImage_Unload")
      API\qFunctionConvertTo32Bits     = GetFunction(API\qLibrary, "FreeImage_ConvertTo32Bits")
      API\qFunctionGetWidth            = GetFunction(API\qLibrary, "FreeImage_GetWidth")
      API\qFunctionGetHeight           = GetFunction(API\qLibrary, "FreeImage_GetHeight")
      API\qFunctionGetPitch            = GetFunction(API\qLibrary, "FreeImage_GetPitch")
      API\qFunctionConvertToRawBits    = GetFunction(API\qLibrary, "FreeImage_ConvertToRawBits")
      API\qFunctionSaveU               = GetFunction(API\qLibrary, "FreeImage_SaveU")


      If API\qFunctionInitialise = 0 Or API\qFunctionDeInitialise = 0 Or API\qFunctionGetVersion = 0 Or API\qFunctionSetOutputMessage = 0 Or API\qFunctionGetFileTypeU = 0 Or API\qFunctionGetFIFFromFilenameU = 0 Or API\qFunctionFIFSupportsReading = 0 Or API\qFunctionLoadU = 0 Or API\qFunctionUnload = 0 Or API\qFunctionConvertTo32Bits = 0 Or API\qFunctionGetWidth = 0 Or API\qFunctionGetHeight = 0 Or API\qFunctionGetPitch = 0 Or API\qFunctionConvertToRawBits = 0 Or API\qFunctionSaveU = 0

         CloseLibrary(API\qLibrary)
         API\qLibrary = 0
         sLastError$  = "One or more required FreeImage functions were not found."
         ProcedureReturn #False
      EndIf


      FreeImage_Initialise       = API\qFunctionInitialise
      FreeImage_SetOutputMessage = API\qFunctionSetOutputMessage
      FreeImage_GetVersion       = API\qFunctionGetVersion

      FreeImage_Initialise(0)
      FreeImage_SetOutputMessage(@FreeImageErrorHandler())
      API\qInitialized = #True

      sVersion$ = PeekS(FreeImage_GetVersion(), -1, #PB_Ascii)
      ; Debug "FreeImage version: " + sVersion$

      ProcedureReturn #True
   EndProcedure

   Procedure UnloadFreeImageAPI()
      Shared API

      Protected FreeImage_DeInitialise.FreeImage_DeInitialiseProto

      If API\qLibrary
         If API\qInitialized
            FreeImage_DeInitialise = API\qFunctionDeInitialise
            FreeImage_DeInitialise()
         EndIf

         CloseLibrary(API\qLibrary)
         API\qLibrary     = 0
         API\qInitialized = #False
      EndIf
   EndProcedure

   Procedure FreeCurrentImage()
      Shared API, Image

      Protected FreeImage_Unload.FreeImage_UnloadProto

      If Image\qPBImage
         FreeImage(Image\qPBImage)
         Image\qPBImage = 0
      EndIf

      If API\qFunctionUnload
         FreeImage_Unload = API\qFunctionUnload

         If Image\qFIBitmap32
            FreeImage_Unload(Image\qFIBitmap32)
            Image\qFIBitmap32 = 0
         EndIf

         If Image\qFIBitmapOriginal
            FreeImage_Unload(Image\qFIBitmapOriginal)
            Image\qFIBitmapOriginal = 0
         EndIf
      EndIf

      Image\bLoaded      = #False
      Image\qWidth       = 0
      Image\qHeight      = 0
      Image\sSourceFile$ = ""
   EndProcedure

   Procedure.b CopyRaw32ToPBImage(*RawBuffer, qPitch.i, qWidth.i, qHeight.i)
      Shared Image

      Protected qY.i
      Protected qDestPitch.i
      Protected qBytesPerLine.i
      Protected *DestLine
      Protected *SrcLine

      If *RawBuffer = 0
         ProcedureReturn #False
      EndIf

      Image\qPBImage = CreateImage(#PB_Any, qWidth, qHeight, 32)
      If Image\qPBImage = 0
         ProcedureReturn #False
      EndIf

      If StartDrawing(ImageOutput(Image\qPBImage)) = 0
         FreeImage(Image\qPBImage)
         Image\qPBImage = 0
         ProcedureReturn #False
      EndIf

      qDestPitch    = DrawingBufferPitch()
      qBytesPerLine = qPitch

      If qDestPitch < qBytesPerLine
         qBytesPerLine = qDestPitch
      EndIf

      *SrcLine  = *RawBuffer
      *DestLine = DrawingBuffer()

      For qY = 0 To qHeight - 1
         CopyMemory(*SrcLine, *DestLine, qBytesPerLine)
         *SrcLine + qPitch
         *DestLine + qDestPitch
      Next

      StopDrawing()

      ProcedureReturn #True
   EndProcedure

   Procedure.b IsWebPFile(sFile$)
      ProcedureReturn Bool(LCase(GetExtensionPart(sFile$)) = "webp")
   EndProcedure

   Procedure.b Init(sDLLPath$ = ".\FreeImage.dll")
      Shared API
      Shared sLastError$
      Shared sVersion$

      sLastError$ = ""
      sVersion$   = ""

      If API\qInitialized
         ProcedureReturn #True
      EndIf

      ProcedureReturn LoadFreeImageAPI(sDLLPath$)
   EndProcedure

   Procedure Shutdown()
      Shared API
      Shared sVersion$
      Shared sLastError$

      FreeCurrentImage()
      UnloadFreeImageAPI()

      sVersion$   = ""
      sLastError$ = ""
   EndProcedure

   Procedure.b IsReady()
      Shared API
      ProcedureReturn API\qInitialized
   EndProcedure

   Procedure.b LoadImageWebP(sFile$)
   Shared API, Image
   Shared sLastError$

   Protected FreeImage_GetFileTypeU.FreeImage_GetFileTypeUProto
   Protected FreeImage_GetFIFFromFilenameU.FreeImage_GetFIFFromFilenameUProto
   Protected FreeImage_FIFSupportsReading.FreeImage_FIFSupportsReadingProto
   Protected FreeImage_LoadU.FreeImage_LoadUProto
   Protected FreeImage_ConvertTo32Bits.FreeImage_ConvertTo32BitsProto
   Protected FreeImage_GetWidth.FreeImage_GetWidthProto
   Protected FreeImage_GetHeight.FreeImage_GetHeightProto
   Protected FreeImage_GetPitch.FreeImage_GetPitchProto
   Protected FreeImage_ConvertToRawBits.FreeImage_ConvertToRawBitsProto

   Protected qFIF.i
   Protected qPitch.i
   Protected qRawSize.i
   Protected *RawBuffer
   Protected qImage.i

   sLastError$ = ""

   If sFile$ = ""
      sLastError$ = "No file specified."
      ProcedureReturn #False
   EndIf

   If API\qInitialized = #False
      sLastError$ = "Module is not initialized."
      ProcedureReturn #False
   EndIf

   FreeCurrentImage()

   ; Load normal formats directly with PureBasic
   If IsWebPFile(sFile$) = #False
      qImage = LoadImage(#PB_Any, sFile$)
      If qImage = 0
         sLastError$ = "PureBasic LoadImage failed."
         ProcedureReturn #False
      EndIf

      Image\qPBImage          = qImage
      Image\qWidth            = ImageWidth(qImage)
      Image\qHeight           = ImageHeight(qImage)
      Image\bLoaded           = #True
      Image\sSourceFile$      = sFile$
      Image\qFIBitmap32       = 0
      Image\qFIBitmapOriginal = 0

      ProcedureReturn #True
   EndIf

   ; Load only WebP specifically through FreeImage
   FreeImage_GetFileTypeU        = API\qFunctionGetFileTypeU
   FreeImage_GetFIFFromFilenameU = API\qFunctionGetFIFFromFilenameU
   FreeImage_FIFSupportsReading  = API\qFunctionFIFSupportsReading
   FreeImage_LoadU               = API\qFunctionLoadU
   FreeImage_ConvertTo32Bits     = API\qFunctionConvertTo32Bits
   FreeImage_GetWidth            = API\qFunctionGetWidth
   FreeImage_GetHeight           = API\qFunctionGetHeight
   FreeImage_GetPitch            = API\qFunctionGetPitch
   FreeImage_ConvertToRawBits    = API\qFunctionConvertToRawBits

   qFIF = FreeImage_GetFileTypeU(@sFile$, 0)
   If qFIF = #FIF_UNKNOWN
      qFIF = FreeImage_GetFIFFromFilenameU(@sFile$)
   EndIf

   If qFIF = #FIF_UNKNOWN
      sLastError$ = "Unknown or unsupported image format."
      ProcedureReturn #False
   EndIf

   If FreeImage_FIFSupportsReading(qFIF) = 0
      sLastError$ = "Format is known but cannot be read by this FreeImage build."
      ProcedureReturn #False
   EndIf

   Image\qFIBitmapOriginal = FreeImage_LoadU(qFIF, @sFile$, 0)
   If Image\qFIBitmapOriginal = 0
      If sLastError$ = ""
         sLastError$ = "FreeImage_LoadU failed."
      EndIf
      ProcedureReturn #False
   EndIf

   Image\qFIBitmap32 = FreeImage_ConvertTo32Bits(Image\qFIBitmapOriginal)
   If Image\qFIBitmap32 = 0
      sLastError$ = "FreeImage_ConvertTo32Bits failed."
      FreeCurrentImage()
      ProcedureReturn #False
   EndIf

   Image\qWidth  = FreeImage_GetWidth(Image\qFIBitmap32)
   Image\qHeight = FreeImage_GetHeight(Image\qFIBitmap32)
   qPitch        = FreeImage_GetPitch(Image\qFIBitmap32)

   If Image\qWidth <= 0 Or Image\qHeight <= 0 Or qPitch <= 0
      sLastError$ = "Invalid image dimensions."
      FreeCurrentImage()
      ProcedureReturn #False
   EndIf

   qRawSize   = qPitch * Image\qHeight
   *RawBuffer = AllocateMemory(qRawSize)
   If *RawBuffer = 0
      sLastError$ = "Could not allocate raw buffer."
      FreeCurrentImage()
      ProcedureReturn #False
   EndIf

   FreeImage_ConvertToRawBits(*RawBuffer, Image\qFIBitmap32, qPitch, 32, #FI_RGBA_RED_MASK, #FI_RGBA_GREEN_MASK, #FI_RGBA_BLUE_MASK, #False)

   If CopyRaw32ToPBImage(*RawBuffer, qPitch, Image\qWidth, Image\qHeight) = #False
      FreeMemory(*RawBuffer)
      sLastError$ = "Could not create PureBasic image from raw buffer."
      FreeCurrentImage()
      ProcedureReturn #False
   EndIf

   FreeMemory(*RawBuffer)

   Image\bLoaded      = #True
   Image\sSourceFile$ = sFile$

   ProcedureReturn #True
EndProcedure

   Procedure.b IsImageLoaded()
      Shared Image
      ProcedureReturn Image\bLoaded
   EndProcedure

   Procedure.i GetPBImage()
      Shared Image
      ProcedureReturn Image\qPBImage
   EndProcedure

   Procedure.i GetImageWidth()
      Shared Image
      ProcedureReturn Image\qWidth
   EndProcedure

   Procedure.i GetImageHeight()
      Shared Image
      ProcedureReturn Image\qHeight
   EndProcedure

   Procedure.s GetSourceFile()
      Shared Image
      ProcedureReturn Image\sSourceFile$
   EndProcedure

   Procedure.b SaveLoadedImageAsPNG(sFile$)
      Shared Image
      Shared sLastError$

      sLastError$ = ""

      If Image\bLoaded = #False Or Image\qPBImage = 0
         sLastError$ = "No image loaded."
         ProcedureReturn #False
      EndIf

      If SaveImage(Image\qPBImage, sFile$, #PB_ImagePlugin_PNG) = 0
         sLastError$ = "SaveImage PNG failed."
         ProcedureReturn #False
      EndIf

      ProcedureReturn #True
   EndProcedure

   Procedure.b SaveLoadedImageAsWEBP(sFile$, qQuality.i = 90, bLossless.b = #False)
      Shared API, Image
      Shared sLastError$

      Protected FreeImage_SaveU.FreeImage_SaveUProto
      Protected qResult.i
      Protected qFlags.i

      sLastError$ = ""

      If Image\bLoaded = #False Or Image\qFIBitmap32 = 0
         sLastError$ = "No image loaded."
         ProcedureReturn #False
      EndIf

      If bLossless
         qFlags = #WEBP_LOSSLESS
      Else
         If qQuality < 1
            qQuality = 1
         EndIf

         If qQuality > 100
            qQuality = 100
         EndIf

         qFlags = qQuality
      EndIf

      ; Debug "MOD SAVE WEBP"
      ; Debug " qQuality = " + Str(qQuality)
      ; Debug " bLossless = " + Str(bLossless)
      ; Debug " qFlags = " + Str(qFlags)
      ; Debug " qBitmap32 = " + Str(Image\qFIBitmap32)
      ; Debug " sFile = " + sFile$

      FreeImage_SaveU = API\qFunctionSaveU
      qResult         = FreeImage_SaveU(#FIF_WEBP, Image\qFIBitmap32, @sFile$, qFlags)

      ; Debug " qResult = " + Str(qResult)

      If qResult = 0
         sLastError$ = "FreeImage_SaveU WEBP failed."
         ProcedureReturn #False
      EndIf

      ProcedureReturn #True
   EndProcedure

   Procedure.s GetLastError()
      Shared sLastError$
      ProcedureReturn sLastError$
   EndProcedure

   Procedure.s GetVersion()
      Shared sVersion$
      ProcedureReturn sVersion$
   EndProcedure
EndModule

CompilerIf #PB_Compiler_IsMainFile
   Enumeration
      #WindowMain
   EndEnumeration

   Enumeration
      #GadgetButtonLoad
      #GadgetButtonSavePNG
      #GadgetButtonSaveWEBP
      #GadgetStringQuality
      #GadgetCheckLossless
      #GadgetScrollArea
      #GadgetImagePreview
      #GadgetTextStatus
   EndEnumeration

   #Padding      = 10
   #TopBarHeight = 72

   Structure gui
      qWindow.i
      qButtonLoad.i
      qButtonSavePNG.i
      qButtonSaveWEBP.i
      qStringQuality.i
      qCheckLossless.i
      qScrollArea.i
      qImagePreview.i
      qTextStatus.i
   EndStructure

   Define GUI.gui

   Procedure CreateGUI()
      Shared GUI
      Protected sWindowTitle$ = "Mod FreeImage Wrapper WebP Demo"
      GUI\qWindow         = OpenWindow(#WindowMain, 0, 0, 1200, 900, sWindowTitle$, #PB_Window_SystemMenu | #PB_Window_ScreenCentered | #PB_Window_SizeGadget | #PB_Window_MaximizeGadget | #PB_Window_MinimizeGadget)
      GUI\qButtonLoad     = ButtonGadget(#GadgetButtonLoad, #Padding, #Padding, 140, 28, "Load Image")
      GUI\qButtonSavePNG  = ButtonGadget(#GadgetButtonSavePNG, 160, #Padding, 140, 28, "Save PNG")
      GUI\qButtonSaveWEBP = ButtonGadget(#GadgetButtonSaveWEBP, 310, #Padding, 140, 28, "Save WEBP")
      TextGadget(#PB_Any, 470, #Padding + 6, 50, 20, "Quality")
      GUI\qStringQuality = StringGadget(#GadgetStringQuality, 525, #Padding, 60, 28, "90", #PB_String_Numeric)
      GUI\qCheckLossless = CheckBoxGadget(#GadgetCheckLossless, 600, #Padding + 4, 130, 24, "Lossless WebP")
      GUI\qTextStatus    = TextGadget(#GadgetTextStatus, #Padding, 42, 900, 22, "")

      GUI\qScrollArea   = ScrollAreaGadget(#GadgetScrollArea, #Padding, #TopBarHeight, WindowWidth(#WindowMain) - (#Padding * 2), WindowHeight(#WindowMain) - #TopBarHeight - #Padding, 100, 100, 10, #PB_ScrollArea_Flat)
      GUI\qImagePreview = ImageGadget(#GadgetImagePreview, 0, 0, 100, 100, 0, #PB_Image_Border)
      CloseGadgetList()

      DisableGadget(#GadgetButtonSavePNG, #True)
      DisableGadget(#GadgetButtonSaveWEBP, #True)
   EndProcedure

   Procedure ResizeGUI()
      ResizeGadget(#GadgetScrollArea, #Padding, #TopBarHeight, WindowWidth(#WindowMain) - (#Padding * 2), WindowHeight(#WindowMain) - #TopBarHeight - #Padding)
   EndProcedure

   Procedure UpdateStatus(sText$)
      SetGadgetText(#GadgetTextStatus, sText$)
   EndProcedure

   Procedure UpdatePreview()
      Shared GUI
      Protected sWindowTitle$ = "Mod FreeImage Wrapper WebP Demo"

      If Mod_FreeImage::IsImageLoaded() And Mod_FreeImage::GetPBImage()
         ResizeGadget(#GadgetImagePreview, 0, 0, Mod_FreeImage::GetImageWidth(), Mod_FreeImage::GetImageHeight())
         SetGadgetState(#GadgetImagePreview, ImageID(Mod_FreeImage::GetPBImage()))
         SetGadgetAttribute(#GadgetScrollArea, #PB_ScrollArea_InnerWidth, Mod_FreeImage::GetImageWidth())
         SetGadgetAttribute(#GadgetScrollArea, #PB_ScrollArea_InnerHeight, Mod_FreeImage::GetImageHeight())
         SetWindowTitle(#WindowMain, sWindowTitle$ + " - " + GetFilePart(Mod_FreeImage::GetSourceFile()) + " - " + Str(Mod_FreeImage::GetImageWidth()) + "x" + Str(Mod_FreeImage::GetImageHeight()))
         DisableGadget(#GadgetButtonSavePNG, #False)
         DisableGadget(#GadgetButtonSaveWEBP, #False)
      Else
         ResizeGadget(#GadgetImagePreview, 0, 0, 100, 100)
         SetGadgetState(#GadgetImagePreview, 0)
         SetGadgetAttribute(#GadgetScrollArea, #PB_ScrollArea_InnerWidth, 100)
         SetGadgetAttribute(#GadgetScrollArea, #PB_ScrollArea_InnerHeight, 100)
         SetWindowTitle(#WindowMain, sWindowTitle$)
         DisableGadget(#GadgetButtonSavePNG, #True)
         DisableGadget(#GadgetButtonSaveWEBP, #True)
      EndIf
   EndProcedure

   Procedure LoadDemoImage()
      Protected sFile$

      sFile$ = OpenFileRequester("Load Image", "", "All Images|*.webp;*.png;*.jpg;*.jpeg;*.bmp;*.tif;*.tiff;*.tga|All Files|*.*", 0)
      If sFile$ = ""
         ProcedureReturn
      EndIf

      If Mod_FreeImage::LoadImageWebP(sFile$) = #False
         UpdateStatus("Load failed: " + Mod_FreeImage::GetLastError())
         ProcedureReturn
      EndIf

      UpdatePreview()
      UpdateStatus("Loaded: " + GetFilePart(sFile$) + " - " + Str(Mod_FreeImage::GetImageWidth()) + "x" + Str(Mod_FreeImage::GetImageHeight()))
   EndProcedure

   Procedure SaveDemoPNG()
      Protected sFile$

      If Mod_FreeImage::IsImageLoaded() = #False
         ProcedureReturn
      EndIf

      sFile$ = SaveFileRequester("Save PNG", GetPathPart(Mod_FreeImage::GetSourceFile()) + GetFilePart(Mod_FreeImage::GetSourceFile(), #PB_FileSystem_NoExtension) + ".png", "PNG Image|*.png", 0)
      If sFile$ = ""
         ProcedureReturn
      EndIf

      If LCase(GetExtensionPart(sFile$)) <> "png"
         sFile$ + ".png"
      EndIf

      If Mod_FreeImage::SaveLoadedImageAsPNG(sFile$) = #False
         UpdateStatus("Save PNG failed: " + Mod_FreeImage::GetLastError())
         ProcedureReturn
      EndIf

      UpdateStatus("PNG saved: " + sFile$)
   EndProcedure

   Procedure SaveDemoWEBP()
      Protected sFile$
      Protected qQuality.i
      Protected bLossless.b

      If Mod_FreeImage::IsImageLoaded() = #False
         ProcedureReturn
      EndIf

      qQuality  = Val(GetGadgetText(#GadgetStringQuality))
      bLossless = GetGadgetState(#GadgetCheckLossless)

      If qQuality < 1
         qQuality = 1
      EndIf

      If qQuality > 100
         qQuality = 100
      EndIf

      sFile$ = SaveFileRequester("Save WEBP", GetPathPart(Mod_FreeImage::GetSourceFile()) + GetFilePart(Mod_FreeImage::GetSourceFile(), #PB_FileSystem_NoExtension) + ".webp", "WEBP Image|*.webp", 0)
      If sFile$ = ""
         ProcedureReturn
      EndIf

      If LCase(GetExtensionPart(sFile$)) <> "webp"
         sFile$ + ".webp"
      EndIf

      If Mod_FreeImage::SaveLoadedImageAsWEBP(sFile$, qQuality, bLossless) = #False
         UpdateStatus("Save WEBP failed: " + Mod_FreeImage::GetLastError())
         ProcedureReturn
      EndIf

      If bLossless
         UpdateStatus("WEBP saved lossless: " + sFile$)
      Else
         UpdateStatus("WEBP saved: " + sFile$ + " - Quality " + Str(qQuality))
      EndIf
   EndProcedure

   If Mod_FreeImage::Init(".\FreeImage.dll") = #False
      MessageRequester("Error", Mod_FreeImage::GetLastError())
      End
   EndIf

   CreateGUI()
   UpdatePreview()
   UpdateStatus("Ready - FreeImage " + Mod_FreeImage::GetVersion())

   Repeat
      Select WaitWindowEvent()
         Case #PB_Event_CloseWindow
            Break

         Case #PB_Event_SizeWindow
            ResizeGUI()

         Case #PB_Event_Gadget
            Select EventGadget()
               Case #GadgetButtonLoad
                  If EventType() = #PB_EventType_LeftClick
                     LoadDemoImage()
                  EndIf

               Case #GadgetButtonSavePNG
                  If EventType() = #PB_EventType_LeftClick
                     SaveDemoPNG()
                  EndIf

               Case #GadgetButtonSaveWEBP
                  If EventType() = #PB_EventType_LeftClick
                     SaveDemoWEBP()
                  EndIf
            EndSelect
      EndSelect
   ForEver

   Mod_FreeImage::Shutdown()
CompilerEndIf
