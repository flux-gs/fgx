/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 */
/* ---- syncstep(2): SYS_SYNCSTEP (134) --------------------------------------
 * No arguments.  1 when a block was written, 0 when there was nothing to
 * write.  FGX's own: update(8) calls it between sleeps.
 */
int syncstep()
{
    return (int)__syscall(134, 0, 0, 0);
}
