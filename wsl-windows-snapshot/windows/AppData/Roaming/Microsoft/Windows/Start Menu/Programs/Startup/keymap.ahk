#Requires AutoHotkey v2.0
#SingleInstance Force

; ---------------------------------------------------------------
; Fabian's keymap (migrated from PowerToys Keyboard Manager)
; ---------------------------------------------------------------

; ALWAYS RELOAD THE SCRIPT AFTER CHANGING AND SAVING THIS FILE

; Caps Lock -> Left Ctrl
CapsLock::LCtrl

; External (Vial) keyboard sends F13 for Caps Lock (it's the C button but in layer 1)
F13::CapsLock

; Win (Left) + Esc -> Lock screen (same as Win+L)
<#Escape::Run("rundll32.exe user32.dll,LockWorkStation")

; Copilot key (Win Left + Shift Left + F23) -> open Claude
; Uses the app's AUMID instead of the versioned WindowsApps path,
; so it keeps working after Claude auto-updates.
<#<+F23::Run("explorer.exe shell:AppsFolder\Claude_pzs8sxrjxfjjc!Claude")

; Alt+Space -> PowerToys Command Palette
!Space::Send("#!{Space}")

; Win+T -> Windows Terminal
#t::Run("wt.exe")