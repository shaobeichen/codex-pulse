"""Codex Pulse on Windows. Starts only on demand, stores no chat history."""
import ctypes
from ctypes import wintypes as wt
import os
from pathlib import Path
import queue
import subprocess
import sys
import threading
import time
import tkinter as tk
import webbrowser

from monitor import Monitor, ROOT, Session, check_once, t

HOME = "https://github.com/shaobeichen/codex-pulse"


def current_window():
    hwnd = user.GetForegroundWindow()
    if not hwnd:
        return None, None
    pid = wt.DWORD()
    user.GetWindowThreadProcessId(hwnd, ctypes.byref(pid))
    if pid.value == os.getpid():
        return "pulse", None
    proc = kernel.OpenProcess(0x1000, False, pid)
    if not proc:
        return None, None
    try:
        name = ctypes.create_unicode_buffer(2048)
        size = wt.DWORD(len(name))
        if not kernel.QueryFullProcessImageNameW(proc, 0, name, ctypes.byref(size)):
            return None, None
        if Path(name.value).name.lower() not in ("codex.exe", "chatgpt.exe"):
            return None, None
    finally:
        kernel.CloseHandle(proc)
    rect = wt.RECT()
    if user.GetWindowRect(hwnd, ctypes.byref(rect)) and rect.right-rect.left > 430 and rect.bottom-rect.top > 290:
        return hwnd, rect
    return None, None


def init_win32():
    global user, kernel
    user = ctypes.WinDLL("user32", use_last_error=True)
    kernel = ctypes.WinDLL("kernel32", use_last_error=True)
    user.GetForegroundWindow.restype = wt.HWND
    user.GetWindowThreadProcessId.argtypes = (wt.HWND, ctypes.POINTER(wt.DWORD))
    user.GetWindowRect.argtypes = (wt.HWND, ctypes.POINTER(wt.RECT))
    user.SetForegroundWindow.argtypes = (wt.HWND,)
    user.SetWindowPos.argtypes = (wt.HWND, wt.HWND, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_int, wt.UINT)
    kernel.OpenProcess.argtypes = (wt.DWORD, wt.BOOL, wt.DWORD)
    kernel.OpenProcess.restype = wt.HANDLE
    kernel.QueryFullProcessImageNameW.argtypes = (wt.HANDLE, wt.DWORD, wt.LPWSTR, ctypes.POINTER(wt.DWORD))
    kernel.CloseHandle.argtypes = (wt.HANDLE,)
    user.SetProcessDPIAware()


class Pulse:
    def __init__(self, root):
        self.root = root
        self.target = self.offset = self.anchor = None
        self.monitor = Monitor(Path(os.environ.get("CODEX_HOME") or Path.home()/".codex")/"sessions")
        self.busy = False
        self.out = queue.Queue()
        self.current = self.verdict = None
        self.checking = False
        self.clear_message = None
        root.title("Codex Pulse")
        root.configure(bg="white")
        root.resizable(False,False)
        root.protocol("WM_DELETE_WINDOW", root.destroy)
        brand = tk.Frame(root,bg="white")
        brand.pack(fill="x",padx=16,pady=(14,0))
        self.logo = tk.PhotoImage(file=str(ROOT/"plugins/codex-pulse/assets/pulse.png")).subsample(6)
        root.iconphoto(True,self.logo)
        tk.Label(brand,image=self.logo,bg="white").pack(side="left")
        tk.Label(brand,text="Codex Pulse",bg="white",fg="#162233",font=("Segoe UI",15,"bold")).pack(side="left",padx=6)
        invite = tk.Frame(root,bg="white")
        invite.pack(padx=14,pady=(2,5),anchor="w")
        tk.Label(invite,text=t("star")+"  ·",bg="white",fg="#536377",
                 font=("Microsoft YaHei UI",9)).pack(side="left")
        tk.Button(invite,text=t("starLink"),relief="flat",bg="white",activebackground="#eef5ff",
                  cursor="hand2",fg="#1154ac",font=("Microsoft YaHei UI",9,"underline"),
                  command=lambda:webbrowser.open(HOME)).pack(side="left")
        self.quality = tk.Frame(root)
        self.quality.pack(fill="x",padx=18,pady=(4,1))
        self.status = tk.Label(self.quality,font=("Microsoft YaHei UI",14,"bold"),anchor="w")
        self.status.pack(fill="x",padx=10,pady=(8,0))
        self.data = tk.Label(self.quality,font=("Microsoft YaHei UI",10),fg="#435166",anchor="w",wraplength=340)
        self.data.pack(fill="x",padx=10,pady=(1,8))
        self.match = tk.Frame(root,bg="#f3f6fa")
        self.match.pack(fill="x",padx=18,pady=8)
        self.model = tk.Label(self.match,bg="#f3f6fa",fg="#162233",font=("Segoe UI",10,"bold"),wraplength=175)
        self.model.pack(side="left",padx=8,pady=8)
        self.weight = tk.Label(self.match,bg="#f3f6fa",fg="#334562",font=("Segoe UI",10),wraplength=177)
        self.weight.pack(side="right",padx=8)
        self.actions = tk.Frame(root,bg="white")
        self.actions.pack(fill="x",padx=16,pady=(3,5))
        self.check = tk.Button(self.actions,text=t("oneCheck"),command=self.detect,relief="flat",
                               fg="white",bg="#166be2",font=("Microsoft YaHei UI",10,"bold"),pady=7)
        self.check.pack(fill="x",padx=2)
        self.feedback = tk.Label(root,bg="white",fg="#536377",font=("Microsoft YaHei UI",9))
        self.paused = False
        self.show_badge = tk.BooleanVar(value=True)
        self.expanded = False
        self.animation = None
        self.footer = tk.Frame(root,bg="white")
        self.footer.pack(fill="x",padx=14,pady=(0,8))
        self.more = tk.Button(self.footer,text=t("menu")+"   ▾",command=self.toggle_options,relief="flat",
                              bg="white",fg="#536377",anchor="w",cursor="hand2",padx=5,pady=6)
        self.more.pack(side="left")
        self.about = tk.Button(self.footer,text=t("aboutUs"),bg="white",fg="#1154ac",relief="flat",
                               cursor="hand2",command=lambda:webbrowser.open(HOME))
        self.about.pack(side="right")
        self.options = tk.Frame(root,bg="#f3f6fa",height=1)
        self.options.pack_propagate(False)
        self.pause = tk.Button(self.options,text=t("pause"),bg="#f3f6fa",relief="flat",anchor="w",
                               command=self.toggle_pause,cursor="hand2",fg="#162233",padx=8)
        self.pause.pack(fill="x")
        self.visibility = tk.Checkbutton(self.options,text=t("badge"),variable=self.show_badge,
                                        bg="#f3f6fa",fg="#162233",anchor="w",padx=6)
        self.visibility.pack(fill="x")
        self.badge = tk.Toplevel(root)
        self.badge.withdraw()
        self.badge.overrideredirect(True)
        self.badge.attributes("-topmost",True)
        self.dot = tk.Label(self.badge,text="∿",fg="white",font=("Segoe UI",14,"bold"),cursor="hand2")
        self.dot.pack(fill="both",expand=True)
        self.dot.bind("<Button-1>",self.press)
        self.dot.bind("<B1-Motion>", self.drag)
        self.dot.bind("<ButtonRelease-1>", self.release)
        self.dot.bind("<Enter>",lambda _:self.tip.deiconify())
        self.dot.bind("<Leave>",lambda _:self.tip.withdraw())
        self.tip = tk.Toplevel(root)
        self.tip.withdraw()
        self.tip.overrideredirect(True)
        self.tip.attributes("-topmost",True)
        self.hint = tk.Label(self.tip,bg="#24272c",fg="white",wraplength=310,padx=10,pady=7)
        self.hint.pack()
        self.show("",Session())
        self.refresh()
        self.poll()

    def toggle_pause(self):
        self.paused = not self.paused
        self.pause.config(text=t("resume" if self.paused else "pause"))
        self.show(*self.last_view)

    def toggle_options(self):
        if self.animation is not None:
            self.root.after_cancel(self.animation)
        self.expanded = not self.expanded
        self.more.config(text=t("menu")+("   ▴" if self.expanded else "   ▾"))
        start = int(self.options.cget("height"))
        end = self.pause.winfo_reqheight()+self.visibility.winfo_reqheight() if self.expanded else 1
        if self.expanded:
            self.options.pack(before=self.footer,fill="x",padx=18)
            work = wt.RECT()
            if user.SystemParametersInfoW(48,0,ctypes.byref(work),0):
                x,y = self.root.winfo_rootx(),self.root.winfo_rooty()
                if work.left <= x < work.right and work.top <= y < work.bottom:
                    bottom = y+self.root.winfo_reqheight()+end-start+12
                    if bottom > work.bottom:
                        user.SetWindowPos(int(str(self.root.wm_frame()),0),None,self.root.winfo_x(),
                                          max(work.top,self.root.winfo_y()+work.bottom-bottom),0,0,0x15)
        began = time.monotonic()
        def frame():
            u = min(1,(time.monotonic()-began)/.17)
            self.options.configure(height=round(start+(end-start)*u*u*(3-2*u)))
            if u < 1 and start != end:
                self.animation = self.root.after(16,frame)
            else:
                self.animation = None
                if not self.expanded:
                    self.options.pack_forget()
        frame()

    def press(self,e):
        self.anchor = (e.x_root,e.y_root)
        self.tip.withdraw()

    def drag(self,e):
        if self.target:
            r = self.target[1]
            self.offset = r.right-e.x_root, r.bottom-e.y_root

    def release(self,e):
        if self.anchor and abs(e.x_root-self.anchor[0])+abs(e.y_root-self.anchor[1]) < 5:
            self.root.deiconify()
            self.root.lift()
            self.root.focus_force()
        self.anchor = None

    def poll(self):
        hwnd, rect = current_window()
        if not self.show_badge.get():
            self.target = None
            self.badge.withdraw()
            self.tip.withdraw()
        elif rect:
            self.target = hwnd,rect
            dx,dy = self.offset or (255+max(15,(rect.right-rect.left-1100)//2),44)
            x = min(rect.right-34,max(rect.left+4,rect.right-dx-14))
            y = min(rect.bottom-34,max(rect.top+4,rect.bottom-dy-14))
            if not self.badge.winfo_ismapped():
                self.badge.geometry("28x28")
                self.badge.deiconify()
            for widget,px,py in [(self.badge,x,y),(self.tip,x-145,y-66)]:
                user.SetWindowPos(int(str(widget.wm_frame()),0),None,px,py,0,0,0x15)
        elif hwnd != "pulse":
            self.target = None
            self.badge.withdraw()
            self.tip.withdraw()
        while not self.out.empty():
            kind, data = self.out.get()
            if kind == "view":
                self.show(*data)
            elif kind == "check":
                scope, result, error = data
                self.checking = False
                self.check.config(text=t("oneCheck"))
                if self.current != scope:
                    self.message(t("switch"))
                elif error:
                    self.message(error)
                else:
                    self.verdict = (scope, time.monotonic(), result)
                self.update_match()
            elif kind == "ready":
                self.busy = False
        self.root.after(230,self.poll)

    def show(self, sid, s):
        self.last_view = (sid,s)
        color,title,reason = ("#676b76",t("paused"),"") if self.paused else s.status()
        mark = {"#087951":"✓","#676b76":"…","#be8600":"!","#cc3544":"!"}[color]
        self.dot.config(bg=color,text=mark)
        self.hint.config(text=title+(" · "+reason if reason else ""))
        tint = {"#087951":"#e8f7ef","#676b76":"#f3f6fa","#be8600":"#fff6dd","#cc3544":"#ffeff1"}[color]
        self.quality.config(bg=tint)
        self.data.config(bg=tint)
        self.status.config(bg=tint,fg=color,text=mark+"  "+title)
        self.data.config(text=reason)
        self.current = (s.thread, s.scope) if s.thread and s.model else None
        self.prior = s.identity()
        self.update_match()

    def update_match(self):
        model, weight = self.prior
        if self.verdict:
            scope, stamp, result = self.verdict
            if time.monotonic() - stamp >= 1800:
                self.verdict = None
            elif scope == self.current:
                key = result["label"]
                model = result["model"]
                weight = t(key) + f'  {result["weight"]:.1%}'
        self.pause.config(state="disabled" if self.checking else "normal")
        self.model.config(text=model)
        self.weight.config(text=weight)
        self.check.config(state="normal" if self.current and not self.checking and not self.paused else "disabled")

    def detect(self):
        if self.checking or self.paused or not self.current:
            return
        scope = self.current
        self.checking = True
        self.verdict = None
        self.update_match()
        self.check.config(state="disabled", text=t("running"))
        self.feedback.pack_forget()
        def worker():
            try:
                result = check_once(scope[1])
            except RuntimeError as exc:
                self.out.put(("check", (scope,None,str(exc))))
            except subprocess.TimeoutExpired:
                self.out.put(("check", (scope,None,t("timeout"))))
            except Exception:
                self.out.put(("check", (scope,None,t("failed"))))
            else:
                self.out.put(("check", (scope,result,"")))
        threading.Thread(target=worker,daemon=True).start()

    def message(self,text):
        self.feedback.config(text=text)
        self.feedback.pack(before=self.footer,padx=12,pady=(0,10))
        if self.clear_message:
            self.root.after_cancel(self.clear_message)
        self.clear_message = self.root.after(6000,self.feedback.pack_forget)

    def refresh(self):
        def worker():
            try:
                import copy
                self.out.put(("view",copy.deepcopy(self.monitor.poll())))
            finally:
                self.out.put(("ready",None))
        if not self.busy and not self.paused:
            self.busy = True
            threading.Thread(target=worker,daemon=True).start()
        self.root.after(2000,self.refresh)


def main():
    if sys.platform != "win32":
        raise SystemExit("Windows desktop required")
    init_win32()
    window = tk.Tk()
    if "--smoke" in sys.argv:
        def fail_callback(*args):
            import traceback
            traceback.print_exception(*args)
            window.destroy()
            raise SystemExit(1)
        window.report_callback_exception = fail_callback
    panel = Pulse(window)
    if "--smoke" in sys.argv:
        from unittest.mock import patch
        if getattr(sys, "frozen", False):
            from monitor import score, LANG
            expected = os.environ.get("PULSE_SMOKE_EXPECT_LANGUAGE")
            if expected:
                assert LANG == expected, (LANG, expected)
            samples = [dict(count=n,text=str([(37*j+i)%355+1 for j in range(n)]))
                       for i,n in enumerate((307,319,331))]
            assert score(dict(model="gpt-6.3-astra",samples=samples))["model"]
            assert score([[(37*j+i)%355+1 for j in range(n)]
                          for i,n in enumerate((307,319,331))])["ranking"]
        controls = [widget for widget in window.winfo_children() if isinstance(widget, (tk.Label,tk.Frame))]
        assert controls[0].winfo_children()[1].cget("text") == "Codex Pulse"
        assert panel.logo.width() == 32
        invite = controls[1].winfo_children()
        assert invite[1].cget("text") == t("starLink")
        with patch.object(webbrowser, "open") as navigate:
            invite[1].invoke()
            navigate.assert_called_once_with("https://github.com/shaobeichen/codex-pulse")
        with patch.object(webbrowser, "open") as navigate:
            panel.about.invoke()
            navigate.assert_called_once_with(HOME)
        assert controls.index(panel.actions) > controls.index(panel.match)
        assert len(panel.match.winfo_children()) == 2
        assert panel.actions.winfo_children() == [panel.check]
        assert panel.check.cget("text") == t("oneCheck")
        assert not panel.options.winfo_manager()
        panel.more.invoke()
        assert panel.options.winfo_manager() == "pack"
        panel.more.invoke()
        assert not panel.expanded
        def verify_closed():
            assert not panel.options.winfo_manager()
            window.destroy()
        window.after(900,verify_closed)
    window.mainloop()


if __name__ == "__main__":
    if "--smoke" in sys.argv and getattr(sys, "frozen", False):
        # Windowed PyInstaller otherwise waits for someone to close its error dialog in CI.
        try:
            main()
        except Exception:
            import traceback
            with (Path(os.environ["TEMP"]) / "pulse-smoke-error.log").open("w", encoding="utf8") as log:
                traceback.print_exc(file=log)
            raise SystemExit(1)
    else:
        main()
