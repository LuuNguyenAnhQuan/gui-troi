package main

import (
	"os/exec"
	"syscall"
)

// tach: chay han ngoai cua so nay, de dong cua so khong giet kho giua chung
func an(c *exec.Cmd, tach bool) {
	f := uint32(0x08000000) // CREATE_NO_WINDOW
	if tach {
		f |= syscall.CREATE_NEW_PROCESS_GROUP
	}
	c.SysProcAttr = &syscall.SysProcAttr{HideWindow: true, CreationFlags: f}
}
