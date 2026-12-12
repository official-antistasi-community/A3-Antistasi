/*
    Waits a few frames, so that broadcast variables hold their last written value. Scheduled code only.

    On the dedicated server a variable written with setVariable [name, value, true] is applied a second time two
    frames later (measured on objects and on missionNamespace, publicVariable does not do it). When a newer value
    was written in between, the variable falls back to the older value for a frame or two:
        frame 1  sidesX setVariable [_site, Occupants, true]
        frame 2  sidesX setVariable [_site, teamPlayer, true]
        frame 3  the first write is applied again, the site reads as Occupants
        frame 4  the second write is applied again, the site reads as teamPlayer
    Call this after a step that writes the same broadcast variable in more than one frame (two side changes of one
    site, a purchase after the test set the money) and before the test reads it or restores it without a broadcast.

    Arguments:
        0: NUMBER - frames to wait, optional (default 5)

    Maintainer: Shoter
*/
params [["_frames", 5]];

private _target = diag_frameNo + _frames;
waitUntil { diag_frameNo >= _target };
