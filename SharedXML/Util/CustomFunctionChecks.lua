--
-- This script is used to prevent situations where an unshipped dll causes mass lua errors.
-- Mostly will only happen on dev servers.
--
if not GetInboxInvoiceQuantity then
    function GetInboxInvoiceQuantity(index)
        return 1
    end
end

--
-- DO NOT REMOVE
-- GlueXML needs this since they aren't reliable immediately after login
--
if not ClearJsonCache then
    function ClearJsonCache(category)
    end
end

if not GetJsonCacheData then
    function GetJsonCacheData(category, index)
    end
end

if not HasJsonCacheData then
    function HasJsonCacheData(category, index)
        return false
    end
end

if not C_RealmSelect then
    C_RealmSelect = {}
    local RealmInfo = {
        ["Thunderbluff - QA Development"] = { 0, 0, "Default", true, 3, 2, 0 },
        ["Fizzcrank - Hot Development"] = { 0, 0, "Default", true, 3, 9, 0 },
        ["Proudmoore - Development"] = { 0, 0, "Default", true, 3, 4, 0 },
        ["Uther - Development"] = { 0, 0, "Malganis", true, 3, 7, 0 },
        ["Archimonde - League 4"] = { 0, 0, "Archimonde", true, 1, 1, 93212 },
        ["Twisting Nether - Dev QA"] = { 0, 0, "Default", true, 3, 10, 0 },
        ["Freepick - Live QA"] = { 1, 0, "Area52", true, 3, 5, 0 },
        ["Daggerspine - PTR"] = { 1, 0, "Daggerspine", true, 2, 3, 13977865 },
        ["Area 52 - Free-Pick"] = { 1, 0, "Area52", true, 1, 3, 13977862 },
        ["Grizzly Hills - Wotlk Alpha"] = { 2, 0, "GrizzlyHills", true, 2, 1, 13977863 },
        ["Wildhammer - Season Live QA"] = { 0, 0, "Alar", true, 3, 8, 0 },
        ["Rexxar - CoA Alpha - Development"] = { 0, 11, "Rexxar", true, 2, 2, 13977864 },
        ["Thrall - Season 8"] = { 0, 4, "Thrall2", true, 1, 2, 13977866 },
        ["Akama - Deleaker Development"] = { 0, 0, "Default", true, 3, 11, 0 },
        ["Character Archive"] = { 0, 0, "Default", true, 3, 12, 0 },
        ["Moroes - Local Development"] = { 0, 0, "Default", true, 3, 1, 0 },
        ["WCR - QA"] = { 0, 0, "Malganis", true, 3, 1, 0 },
    }
    function C_RealmSelect.GetRealmInfo(realmName)
        if realmName == "League" then
            realmName = "Thrall - Season 8"
        end

        if RealmInfo[realmName] then
            return realmName, unpack(RealmInfo[realmName])
        end

        for name, info in pairs(RealmInfo) do
            if info[3] == realmName then
                return name, unpack(info)
            end
        end
    end
end

if not GetSecureAddons then
    function GetSecureAddons() return nil end
end

if not IsGMClient then IsGMClient = false end
if not IsAutoLogin then function IsAutoLogin() return false end end
if not IsWindowsClient then function IsWindowsClient() return true end end

if not EULAAccepted then function EULAAccepted() return true end end
if not TOSAccepted then function TOSAccepted() return true end end
if not ScanningAccepted then function ScanningAccepted() return true end end
if not ContestAccepted then function ContestAccepted() return true end end
if not TerminationWithoutNoticeAccepted then function TerminationWithoutNoticeAccepted() return true end end

if not AcceptTOS then function AcceptTOS() end end
if not AcceptEULA then function AcceptEULA() end end
if not AcceptScanning then function AcceptScanning() end end
if not AcceptContest then function AcceptContest() end end
if not AcceptTerminationWithoutNotice then function AcceptTerminationWithoutNotice() end end

if not ShowEULANotice then function ShowEULANotice() return false end end
if not ShowTOSNotice then function ShowTOSNotice() return false end end
if not ShowScanningNotice then function ShowScanningNotice() return false end end
if not ShowContestNotice then function ShowContestNotice() return false end end
if not ShowTerminationWithoutNoticeNotice then function ShowTerminationWithoutNoticeNotice() return false end end

if not ShowChangedOptionWarnings then function ShowChangedOptionWarnings() return false end end
if not GetChangedOptionWarnings then function GetChangedOptionWarnings() return "" end end
if not AcceptChangedOptionWarnings then function AcceptChangedOptionWarnings() end end

if not GetServerName then function GetServerName() return nil end end
if not IsTrialAccount then function IsTrialAccount() return false end end
if not IsSystemSupported then function IsSystemSupported() return true end end
if not IsScanDLLFinished then function IsScanDLLFinished() return true end end
if not IsConnectedToServer then function IsConnectedToServer() return false end end

if not SaveAccount then function SaveAccount() end end
if not GetLastAccount then function GetLastAccount() return "", "", nil end end
if not GetSavedAccountName then function GetSavedAccountName() return "" end end
if not SetSavedAccountList then function SetSavedAccountList() end end
if not GetSavedAccountList then function GetSavedAccountList() return "" end end

if not GetUsesToken then function GetUsesToken() return false end end
if not SetUsesToken then function SetUsesToken() end end

if not CancelLogin then function CancelLogin() GlueDialog:Hide() end end
if not DisconnectFromServer then function DisconnectFromServer() end end
if not ConnectToServer then function ConnectToServer() return 0 end end
if not SetPreferredInfo then function SetPreferredInfo() end end
if not SetRealmSplitState then function SetRealmSplitState() end end

if not GetNumGameAccounts then function GetNumGameAccounts() return 0 end end
if not GetGameAccountInfo then function GetGameAccountInfo() return nil end end
if not SetGameAccount then function SetGameAccount() end end
if not GetClientExpansionLevel then function GetClientExpansionLevel() return 2 end end

if not ScanDLLStart then function ScanDLLStart() end end
if not ScanDLLContinueAnyway then function ScanDLLContinueAnyway() end end

if not LaunchURL then function LaunchURL(url) end end

if not GetNumAddOns then function GetNumAddOns() return 0 end end
if not GetAddOnInfo then function GetAddOnInfo() return nil end end
if not EnableAddOn then function EnableAddOn() end end

if not RestartGx then function RestartGx() end end
if not GetClientVersion then function GetClientVersion() return "0", "0", "0", false end end
if not GetCVarDefault then function GetCVarDefault(cvar) return "0" end end

SHOW_CONTEST_AGREEMENT = false
SHOW_SCANNING_AGREEMENT = false
SHOW_TERMINATION_WITHOUT_NOTICE_AGREEMENT = false

if not strreplace then function strreplace(s, old, new) return (string.gsub(s, old, new)) end end
if not toboolean then function toboolean(v) return v == "1" or v == true end end
if not strjoin then function strjoin(sep, ...) return table.concat({...}, sep) end end
if not strupper then function strupper(s) return string.upper(s) end end