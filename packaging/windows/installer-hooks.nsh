; Installer and uninstaller hooks for the released app (the development build
; is never packaged). The privileged service and the task manager replacement
; live in Program Files, outside $INSTDIR, so installing or removing AfuGorev does
; not replace or remove them by itself.

; Where installer-template.nsi finds installer-ui.nsh (this folder).
!define AFUGOREV_DIR "${__FILEDIR__}"

; Sets OUT to a catalog string in the installer's selected language.
!macro AFUGOREV_TEXT OUT KEY
  StrCpy ${OUT} "$(${KEY})"
!macroend

!macro NSIS_HOOK_POSTINSTALL
!if "${BUNDLEID}" == "dev.afugorev.taskmanager"
  ; Restart Manager (CheckIfAppIsRunning) closed only $INSTDIR's afugorev.exe. An
  ; AfuGorev the task manager replacement opened, left in the tray, is a copy in
  ; the service's folder: it would keep the single-instance lock, so every
  ; start after the upgrade would go to the old version until it exits. The
  ; new afugorev.exe ends it, which also lets the refresh below delete it.
  ExecWait '"$INSTDIR\${MAINBINARYNAME}.exe" --afugorev-close-copies'
  ExecWait '"$INSTDIR\${MAINBINARYNAME}.exe" --afugorev-admin-refresh'

  ; The installer already runs elevated: bring an installed privileged service
  ; to this version now, so an update needs no second administrator prompt.
  ; The new afugorev.exe brings an enabled task manager replacement along, which
  ; stays on; when anything fails, AfuGorev offers the update when it starts.
  ; A service whose program file is gone comes back with this update. One
  ; whose authorization record is gone is left as it is (exit 0x20000009):
  ; nothing says which account to authorize, and this installer may run as
  ; another one. AfuGorev reads the service's state itself when it starts, says
  ; that it is damaged and offers the repair. Never blocks the install.
  ClearErrors
  ReadRegStr $1 HKLM "SYSTEM\CurrentControlSet\Services\AfuGorevPrivileged" "ImagePath"
  ${IfNot} ${Errors}
    !insertmacro AFUGOREV_TEXT $2 AfuGorevServiceUpdating
    DetailPrint "$2"
    ExecWait '"$INSTDIR\${MAINBINARYNAME}.exe" --afugorev-service-refresh' $0
    ClearErrors
  ${EndIf}
!endif

  ; An update replaces afugorev.exe, and the refresh above afugorev.ico, under the
  ; same names. Explorer caches icons by path and index, so the shortcuts on
  ; the desktop and pinned to the taskbar, and the taskbar button, would keep
  ; the previous version's icon until Explorer restarts. The new afugorev.exe
  ; makes the shell drop that cache and the taskbar reread its pinned items:
  ; SHCNE_ASSOCCHANGED from this 32-bit installer itself has no effect.
  ExecWait '"$INSTDIR\${MAINBINARYNAME}.exe" --afugorev-refresh-icons'
!macroend

!macro NSIS_HOOK_PREUNINSTALL
!if "${BUNDLEID}" == "dev.afugorev.taskmanager"
  ; An installer that uninstalls before upgrading (the base template offers it;
  ; AfuGorev's upgrade in place) runs the old uninstaller in place (with _?=). A
  ; real uninstall, from Apps or from uninstall.exe, runs a copy from %TEMP%.
  ; Reinstalling keeps both.
  ${If} $EXEDIR != $INSTDIR
    ; Restart Manager (CheckIfAppIsRunning) closes only $INSTDIR's afugorev.exe.
    ; An AfuGorev the task manager replacement opened is a copy in the service's
    ; folder: left running, it keeps the single-instance lock and its settings,
    ; so the next install's first start goes to it (no onboarding though the
    ; data was deleted, the old settings written back). Ending it first also
    ; lets the restore below delete it.
    ExecWait '"$INSTDIR\${MAINBINARYNAME}.exe" --afugorev-close-copies'
    ClearErrors
    ExecWait '"$INSTDIR\${MAINBINARYNAME}.exe" --afugorev-admin-remove' $0
    ${If} ${Errors}
    ${OrIf} $0 != 0
      !insertmacro AFUGOREV_TEXT $2 AfuGorevDisableAdmin
      MessageBox MB_OK|MB_ICONSTOP "$2" /SD IDOK
      Abort
    ${EndIf}

    ; No service registered, though another program (a security product, say)
    ; may have deleted the registration and left its files: those go without a
    ; question. --afugorev-service-remove does only that then, and returns 0.
    ClearErrors
    ReadRegStr $1 HKLM "SYSTEM\CurrentControlSet\Services\AfuGorevPrivileged" "ImagePath"
    ${If} ${Errors}
      ExecWait '"$INSTDIR\${MAINBINARYNAME}.exe" --afugorev-service-remove'
    ${EndIf}

    !insertmacro AFUGOREV_TEXT $2 AfuGorevRemoveService
    ClearErrors
    ReadRegStr $1 HKLM "SYSTEM\CurrentControlSet\Services\AfuGorevPrivileged" "ImagePath"
    ${IfNot} ${Errors}
    ${AndIf} ${Cmd} `MessageBox MB_YESNO|MB_ICONQUESTION "$2" /SD IDYES IDYES`
      ClearErrors
      ExecWait '"$INSTDIR\${MAINBINARYNAME}.exe" --afugorev-service-remove' $0
      ${If} ${Errors}
      ${OrIf} $0 != 0
        !insertmacro AFUGOREV_TEXT $2 AfuGorevServiceRemoveFailed
        MessageBox MB_YESNO|MB_ICONEXCLAMATION "$2" /SD IDYES IDYES +2
        Abort
      ${EndIf}
    ${EndIf}

    ClearErrors
    ; Use this installation's maintenance code even if the protected runtime
    ; contains an older recovery helper or its permissions have been changed.
    ExecWait '"$INSTDIR\${MAINBINARYNAME}.exe" --afugorev-taskmgr-uninstall' $0
    ${If} ${Errors}
      !insertmacro AFUGOREV_TEXT $2 AfuGorevRecoveryFailed
      MessageBox MB_OK|MB_ICONSTOP "$2" /SD IDOK
      Abort
    ${ElseIf} $0 != 0
      !insertmacro AFUGOREV_TEXT $2 AfuGorevRestoreTaskManager
      MessageBox MB_OK|MB_ICONSTOP "$2" /SD IDOK
      Abort
    ${EndIf}

    ; Last, after the helpers above may have written failure reports: remove
    ; them, the PawnIO setup lock and staging leftovers from Program Files\AfuGorev
    ; Privileged\setup (and AfuGorev Sensor Setup, where 0.5 and earlier kept them),
    ; then the empty folders. Never blocks the uninstall. The PawnIO driver
    ; itself is shared and stays; the done page (un.AfuGorevPageDone) says so.
    ExecWait '"$INSTDIR\${MAINBINARYNAME}.exe" --afugorev-sensor-setup-remove'
    ClearErrors
  ${EndIf}
!endif
!macroend
