package.path="./tests/?.lua;"..package.path
local M=require("mock_wow");M.install();local libs=M.installLDB()
local counts={}
local fail=true
DBM={AddVictorySound=function(_,k) if k:find("Horde") and fail then error("temporary failure") end counts[k]=(counts[k] or 0)+1 end}
local ns=M.loadAddon(".","WipeAndWin")
WipeAndWin_AddVictory();fail=false;WipeAndWin_AddVictory()
M.check(counts["Wipe & Win: Peon: Job's done!"]==1,"DBM retry does not duplicate previously registered entries")
fail=true
local media={}
libs["LibSharedMedia-3.0"]={Register=function(_,_,k,v) if fail and v==558132 then error("temporary failure") end media[v]=true;return true end}
M.fire("ADDON_LOADED","BigWigs")
M.check(not ns.added.lsm,"failed LSM registration not marked complete")
fail=false
M.fire("ADDON_LOADED","Other")
M.check(media[558132] and ns.added.lsm,"failed LSM registration retried without permanent claim")
M.done("WipeAndWin maintenance")
