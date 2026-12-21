#ifndef ZIP7_INC_OPEN_EXTRACT_FOLDER_H
#define ZIP7_INC_OPEN_EXTRACT_FOLDER_H

#include <shellapi.h>
#include "../Common/ZipRegistry.h"
#include "../GUI/ExtractDialogRes.h"
#include "LangUtils.h"

inline bool UseChineseExtractPrompt()
{
  #ifdef Z7_LANG
  return g_LangID.IsPrefixedBy_Ascii_NoCase("zh");
  #else
  return false;
  #endif
}

inline void InitAskOpenFolder(HWND window)
{
  if (UseChineseExtractPrompt())
    SetDlgItemTextW(window, IDX_EXTRACT_ASK_OPEN, L"\u89e3\u538b\u540e\u8be2\u95ee\u662f\u5426\u6253\u5f00\u76ee\u6807\u6587\u4ef6\u5939");
  CheckDlgButton(window, IDX_EXTRACT_ASK_OPEN,
      ReadAskOpenFolder() ? BST_CHECKED : BST_UNCHECKED);
}

inline void AskOpenExtractFolder(HWND parent, const UString &path)
{
  if (path.IsEmpty() || !ReadAskOpenFolder())
    return;
  const DWORD attrs = GetFileAttributesW(path);
  if (attrs == INVALID_FILE_ATTRIBUTES || !(attrs & FILE_ATTRIBUTE_DIRECTORY))
    return;
  const bool zh = UseChineseExtractPrompt();
  UString question = zh ? L"\u89e3\u538b\u5b8c\u6210\u3002\u662f\u5426\u6253\u5f00\u76ee\u6807\u6587\u4ef6\u5939\uff1f" :
      L"Extraction complete. Open the destination folder?";
  question.Add_LF();
  question += path;
  if (MessageBoxW(parent, question, L"7-Zip", MB_YESNO | MB_ICONQUESTION | MB_DEFBUTTON2) == IDYES)
    if ((INT_PTR)ShellExecuteW(parent, L"open", path, NULL, NULL, SW_SHOWNORMAL) <= 32)
      MessageBoxW(parent, zh ? L"\u65e0\u6cd5\u6253\u5f00\u76ee\u6807\u6587\u4ef6\u5939\u3002" : L"Cannot open the destination folder.",
          L"7-Zip", MB_OK | MB_ICONERROR);
}

#endif
