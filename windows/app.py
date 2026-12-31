"""Codex Pulse on Windows. Starts only on demand, stores no chat history."""
import ctypes
from ctypes import wintypes as wt
import os
from pathlib import Path
import queue
import subprocess
import sys
import threading
import tkinter as tk
from tkinter import ttk
import webbrowser

from monitor import Monitor, PROMPTS, ROOT, Session, numbers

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
        self.n = PROMPTS["counts"][0]
        root.title("Codex Pulse")
        root.configure(bg="white")
        root.resizable(False,False)
        root.protocol("WM_DELETE_WINDOW", root.destroy)
        def label(text="", size=10, bold=False, color="#222b39"):
            w = tk.Label(root, text=text, fg=color, bg="white", anchor="w", justify="left",
                         wraplength=368, font=("Microsoft YaHei UI",size,"bold" if bold else "normal"))
            w.pack(fill="x", padx=18, pady=4)
            return w
        invite = tk.Frame(root,bg="white")
        invite.pack(padx=14,pady=(12,5))
        tk.Label(invite,text="顺手留颗 Star，作者能高兴一整天  ·",bg="white",fg="#536377",
                 font=("Microsoft YaHei UI",9)).pack(side="left")
        tk.Button(invite,text="行，给你一颗 Star",relief="flat",bg="white",activebackground="#eef5ff",
                  cursor="hand2",fg="#1154ac",font=("Microsoft YaHei UI",9,"underline"),
                  command=lambda:webbrowser.open("https://github.com/shaobeichen/codex-pulse")).pack(side="left")
        label("Codex Pulse", 15, True)
        self.status = label("等待 Codex 会话", 12, True)
        self.data = label()
        self.title = label("当前会话 · 数字指纹",10,True)
        self.results = []
        for i in range(3):
            line = tk.Frame(root, bg="white")
            line.pack(fill="x",padx=18,pady=2)
            text = tk.Label(line,anchor="w",width=26,bg="white",font=("Segoe UI",10))
            text.pack(side="left")
            bar = ttk.Progressbar(line,length=95,maximum=1)
            bar.pack(side="left", padx=4)
            value = tk.Label(line,width=7,anchor="e",bg="white")
            value.pack(side="right")
            self.results.append((text,bar,value))
        self.notes = label("",9,False,"#536377")
        label("快捷会话   ·   只填入，不发送", 10, True)
        row = tk.Frame(root,bg="white")
        row.pack(fill="x",padx=18,pady=4)
        for name,cmd in [("鹈鹕生图",lambda:self.insert(0)), ("数字指纹",lambda:self.insert(self.n))]:
            tk.Button(row,text=name,command=cmd,relief="flat",bg="#e5f0ff",fg="#1154ac",
                      font=("Microsoft YaHei UI",10,"bold"),pady=7).pack(side="left",expand=True,fill="x",padx=2)
        self.feedback = label("请先打开 Codex 输入框。填入时会复制提示词。",9,False,"#536377")
        footer = tk.Frame(root,bg="white")
        footer.pack(fill="x",padx=18,pady=12)
        ttk.Button(footer,text="Dubias ↗",command=lambda:webbrowser.open("https://lm.ikale.io/")).pack(side="left")
        ttk.Button(footer,text="最小化",command=root.iconify).pack(side="right")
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
        if rect:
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
            elif kind == "fallback":
                self.fallback(data)
            elif kind == "message":
                self.feedback.config(text=data)
            elif kind == "ready":
                self.busy = False
        self.root.after(230,self.poll)

    def show(self, sid, s):
        color, title = s.status()
        self.dot.config(bg=color,text="!" if color in ("#cc3544","#b85c00") else "∿")
        self.hint.config(text=title)
        self.status.config(fg=color,text=title)
        self.data.config(text=f"#{sid or '—'}    {s.model or '—'}   ·   {s.effort or '—'}\n"
                         f"上下文 {str(s.load)+'%' if s.load else '—'}    压缩 {s.compactions} 次    命令失败 {s.errors}/{s.commands}\n"
                         f"最近 {len(s.history)} 轮，{sum(s.history)} 轮提醒   ·   最近写入的主会话")
        b = s.batch
        self.n = b.next_size()
        total = len(b.samples)
        self.title.config(text=f"当前会话 · 数字指纹   {total}/3")
        for i,(text,bar,val) in enumerate(self.results):
            name, prob = b.ranking[i] if i < len(b.ranking) else ("—",0)
            text.config(text=f"{i+1}    {name}")
            bar["value"] = prob if total == 3 else 0
            val.config(text=f"{prob:.1%}" if total == 3 else "—")
        self.notes.config(text=b.warning or ("ModelTrace 库内相对权重，不能证明真实身份。" if total == 3
                              else f"再发 {3-total} 次数字题查看库内权重。评分需 Node.js 22。"))

    def refresh(self):
        def worker():
            try:
                import copy
                self.out.put(("view",copy.deepcopy(self.monitor.poll())))
            finally:
                self.out.put(("ready",None))
        if not self.busy:
            self.busy = True
            threading.Thread(target=worker,daemon=True).start()
        self.root.after(2000,self.refresh)

    def fallback(self,n):
        self.root.clipboard_clear()
        self.root.clipboard_append(numbers(n) if n else PROMPTS["pelican"])
        self.feedback.config(text="未能确认输入框，提示词已复制，请按 Ctrl+V。")
        self.root.deiconify()

    def insert(self,n):
        if not self.target:
            self.fallback(n)
            return
        hwnd = self.target[0]
        self.root.iconify()
        user.SetForegroundWindow(hwnd)
        def run():
            ps = Path(os.environ["SystemRoot"])/"System32/WindowsPowerShell/v1.0/powershell.exe"
            try:
                subprocess.run([str(ps),"-NoProfile","-STA","-NonInteractive","-File",str(ROOT/"windows/insert.ps1"),
                                "-Handle",str(hwnd),"-Size",str(n)],check=True,timeout=10,creationflags=subprocess.CREATE_NO_WINDOW)
                self.out.put(("message","已请求填入，请确认内容后自行发送。"))
            except (OSError, subprocess.SubprocessError):
                self.out.put(("fallback",n))
        threading.Thread(target=run,daemon=True).start()


if __name__ == "__main__":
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
        controls = [widget for widget in window.winfo_children() if isinstance(widget, (tk.Label,tk.Frame))]
        invite = controls[0].winfo_children()
        assert invite[1].cget("text") == "行，给你一颗 Star"
        with patch.object(webbrowser, "open") as navigate:
            invite[1].invoke()
            navigate.assert_called_once_with("https://github.com/shaobeichen/codex-pulse")
        labels = [widget.cget("text") for widget in controls if isinstance(widget,tk.Label)]
        assert next(i for i,s in enumerate(labels) if s.startswith("快捷会话")) > labels.index(panel.notes.cget("text"))
        window.after(900,window.destroy)
    window.mainloop()
