-- GuildGoldTax 16.10 - Midnight compatibility layer.
-- Loaded after the original core, settings and GUI. No SavedVariables reset.
local A = GildenSteuer
if not A or A._midnight1610 then return end
A._midnight1610 = true
local PREFIX = "GuildGoldTax"
local INTERACTION = Enum and Enum.PlayerInteractionType or {}
local GUILD = INTERACTION.GuildBanker or 10
local BANK = INTERACTION.Banker or 8
local CHARACTER = INTERACTION.CharacterBanker or 67
local ACCOUNT = INTERACTION.AccountBanker or 68
local BT = Enum and Enum.BankType or {}
local DE = GetLocale() == "deDE"
local function tr(en, de) return DE and de or en end
local function public(v) return not (issecretvalue and issecretvalue(v)) end
local function num(v) return public(v) and type(v) == "number" and v == v and v or nil end
local function str(v) return public(v) and type(v) == "string" and v or nil end
local function copper(v)
    v = num(v)
    if v and v >= 0 and v < 9007199254740992 and v == math.floor(v) then return v end
end
local function signedCopper(v)
    v = num(v)
    if v and math.abs(v)<9007199254740992 and v==math.floor(v) then return v end
end
local function clock() return GetTime() end
local function wallet() return copper(GetMoney()) end
local function available() return A.db and A.isReady and A.guildId and A.playerName and IsInGuild() end
local function say(s) A:Print(s) end
local D = {mailActiveEvents=0, incomeEvents=0, opens=0, calls=0, moneyEvents=0, confirmed=0, unconfirmed=0,
    sent=0, received=0, applied=0, refused=0, lastSend="-", lastBank="-", lastDelta="-", lastPayment="-"}
local function log(s) if A.db then A:Debug("16.10: " .. s) end end
local function refresh()
    if A.GUI then
        A.GUI.updated = nil
        if A.GUI.IsShown and A.GUI:IsShown() and A.GUI.RefreshTable then
            local ok=pcall(A.GUI.RefreshTable,A.GUI); if not ok then log("GUI refresh failed") end
        end
        if A.GUI.UpdatePayedStatus then
            local ok=pcall(A.GUI.UpdatePayedStatus,A.GUI); if not ok then log("GUI status refresh failed") end
        end
    end
end

-- Keep the existing guild database identifier and the legacy roster-key format.
-- Resolve incoming full names through the same Ambiguate context as the GUI.
local function norm(s) return (s:gsub("%s", ""):lower()) end
local function short(s) return s:match("^[^-]+") or s end
local function guildKey(s)
    s = str(s)
    if not s or s == "" then return nil end
    local target = norm(s)
    local found, count = nil, 0
    for i=1, (num(A.numberMembers) or 0) do
        local name = str(GetGuildRosterInfo(i))
        if name then
            if norm(name) == target then return str(Ambiguate(name,"guild")) or name end
            if not s:find("-",1,true) and norm(short(name)) == target then
                found = str(Ambiguate(name,"guild")) or name; count = count + 1
            end
        end
    end
    if count == 1 then return found end
    return nil
end
-- The existing GUI expects every roster row to be present. During loading
-- Blizzard can return nil for an index; defer rather than indexing nil.
if A.GUI and A.GUI.RefreshTable then
    local oldRefresh=A.GUI.RefreshTable
    function A.GUI:RefreshTable()
        if not A.guildId or not num(A.numberMembers) then return end
        for i=1,A.numberMembers do
            if not str(GetGuildRosterInfo(i)) then self.updated=nil; return end
        end
        return oldRefresh(self)
    end
end
-- Send full roster identities on the wire, even if the local UI uses short names.
local function wireName(key)
    local found
    for i=1,(num(A.numberMembers) or 0) do
        local full=str(GetGuildRosterInfo(i))
        if full and (str(Ambiguate(full,"guild")) or full)==key then
            if found and found~=full then return nil end
            found=full
        end
    end
    return found
end
local function ownKey()
    local name, realm = UnitFullName("player")
    name, realm = str(name), str(realm)
    if not name then return A.playerName end
    if not realm or realm == "" then realm = GetNormalizedRealmName and GetNormalizedRealmName() or GetRealmName() end
    if not str(realm) or realm=="" then return A.playerName or name end
    local full = name .. "-" .. realm
    return guildKey(full) or A.playerName or name
end
local function alignOwn()
    local key = ownKey()
    -- If names collide, do not automatically assign ambiguous old short-name history.
    if key then A.playerName = key end
    return key
end

-- The S / T payload format is unchanged, with a unique GuildGoldTax prefix. Local history is
-- authoritative; never require our own server echo to display our contribution.
local function push(data, first)
    local q = A.outgoingQueue
    if not q then return end
    for i=#q,1,-1 do
        local v=q[i]
        if (data[1]=="S" and v[1]=="S" and data[2]==v[2]) or
           (data[1]=="T" and v[1]=="T" and data[4]==v[4]) then table.remove(q,i) end
    end
    if first then table.insert(q,1,data) else table.insert(q,data) end
end
function A:NotifyStatus(playerName)
    if not available() then return end
    local before = self.playerName
    local key = alignOwn()
    if not playerName or playerName == before or playerName == key then playerName = key end
    if not playerName then return end
    local s = self:GetStatus(playerName)
    if not s or not s.version or not num(s.timestamp) or not num(s.rate) or not num(s.tax) then return end
    if playerName == key then
        local g=self:GetGuildDB()
        g.localCharacters=g.localCharacters or {}
        g.localCharacters[key]=true
        local own = self:GetPlayerStatusDB(key,true)
        own.version, own.timestamp, own.rate, own.tax, own.updated = s.version,s.timestamp,s.rate,s.tax,time()
    end
    local identity=wireName(playerName)
    if not identity then return end
    local data = {"T",s.version,tostring(s.timestamp),identity,tostring(s.rate),tostring(math.floor(s.tax))}
    local month, year = tonumber(date("%m")), tonumber(date("%Y"))
    for i=1,3 do
        local k = self:HistoryKey(year,month)
        data[#data+1]=k; data[#data+1]=tostring(copper(s.history[k]) or 0)
        month=month-1; if month==0 then month=12; year=year-1 end
    end
    data[#data+1]=tostring(copper(s.total) or 0)
    push(data,playerName==key)
end
-- The realm capability flag is not a reliable live channel permission test.
-- Observe it separately; obey actual chat lockdown and native send results.
local function flag(name)
    local fn=C_ChatInfo and C_ChatInfo[name]
    if not fn then return "unavailable" end
    local ok,r=pcall(fn)
    if not ok or not public(r) or type(r)~="boolean" then return "unknown" end
    return r
end
local function restricted()
    if InCombatLockdown() then return true end
    local state=flag("InChatMessagingLockdown")
    return state==true or state=="unknown"
end
local function restrictionReason()
    if InCombatLockdown() then return "combat" end
    if restricted() then return "chat lockdown" end
    return "none"
end
function A:SendData(data)
    if not available() or restricted() then D.lastSend=not available() and "not ready" or restrictionReason(); return false end
    if not C_ChatInfo or not C_ChatInfo.SendAddonMessage then D.lastSend="API missing"; return false end
    local payload=table.concat(data,"\t")
    if #payload>255 then D.lastSend="payload too large"; D.refused=D.refused+1; return nil end
    D.attempted=(D.attempted or 0)+1
    local ok,result=pcall(C_ChatInfo.SendAddonMessage,PREFIX,payload,"GUILD")
    D.lastSend=ok and public(result) and tostring(result) or "API error/restricted"
    if ok and public(result) and (result==0 or result==true) then
        D.sent=D.sent+1; log("send accepted: "..data[1]); return true
    end
    D.refused=D.refused+1; log("send refused: "..D.lastSend)
    -- Re-register if the game reports InvalidPrefix. Retry through the queue only.
    if ok and public(result) and Enum and Enum.SendAddonMessageResult and result==Enum.SendAddonMessageResult.InvalidPrefix and C_ChatInfo.RegisterAddonMessagePrefix then
        pcall(C_ChatInfo.RegisterAddonMessagePrefix,PREFIX)
    end
    return false
end
local function requestAll() push({"S"},false) end
-- Only relay characters actually observed on this installation, not arbitrary
-- remote caches. Old alts are enrolled when they next log in; no data reset.
local function publishAlts()
    local g=A:GetGuildDB()
    for key in pairs(g.localCharacters or {}) do
        if key~=A.playerName and guildKey(key)==key then
            local st=A:GetPlayerStatusDB(key)
            if st and st.timestamp and st.version then A:NotifyStatus(key) end
        end
    end
end
local nextSend,nextOwn,nextRequest,nextMissing=0,0,0,0
local queueGuild
local function scopeQueue()
    if queueGuild~=A.guildId then
        queueGuild=A.guildId; A.outgoingQueue={}; A._gtRequests={}; A._gtLastReply=nil
        nextSend,nextOwn,nextRequest,nextMissing=0,0,0,0
    end
end
local function pump()
    if not available() then return end
    scopeQueue()
    local now=clock()
    if now>=nextOwn then A:NotifyStatus(); nextOwn=now+120 end
    if now>=nextRequest then requestAll(); nextRequest=now+300 end
    if now>=nextMissing then publishAlts(); nextMissing=now+120 end
    if restricted() then D.lastBlock=restrictionReason(); return end
    D.lastBlock="none"
    if now<nextSend then return end
    local data=A.outgoingQueue[1]
    if not data then return end
    local result=A:SendData(data)
    if result==true or result==nil then table.remove(A.outgoingQueue,1); nextSend=now+2
    else
        data.attempts=(data.attempts or 0)+1
        if data.attempts>=5 then table.remove(A.outgoingQueue,1) end
        nextSend=now+math.min(30,2^data.attempts)
    end
end
function A.QueueIteration()
    -- The original PLAYER_ENTERING_WORLD can schedule this repeatedly.
    if A._gtQueueStarted then return end
    A._gtQueueStarted=true
    C_Timer.NewTicker(2,pump)
    pump()
end
function A:OnSyncCommand()
    if not available() then self:PrintNotReady(); say("GuildGoldTax 16.10: /ggtax diagnose"); return end
    scopeQueue(); self:NotifyStatus(); requestAll(); publishAlts(); nextOwn=clock()+120; nextMissing=clock()+120; nextRequest=clock()+300; pump()
    if restricted() then
        say(tr("Sync queued; waiting for chat/combat restrictions to end.","Synchronisierung wartet auf das Ende der Chat-/Kampfsperre."))
    else
        say(tr("Guild synchronization queued. API result: ","Gildensynchronisierung eingereiht. API-Ergebnis: ")..D.lastSend)
    end
end

-- The old receiver required a cached timestamp even to answer for itself.
-- Answer own requests directly; accept valid legacy cached relays as well.
function A:OnCommReceived(prefix,message,channel,sender)
    if not public(prefix) or not public(channel) or prefix~=PREFIX or channel~="GUILD" then return end
    message,sender=str(message),str(sender)
    if not message or not sender or not available() then return end
    D.received=D.received+1
    local from=guildKey(sender)
    local own=alignOwn()
    if not from or from==own then return end
    local data={}
    for v in message:gmatch("[^\t]+") do data[#data+1]=v end
    if data[1]=="S" then
        if #data>3 then return end
        local key=own
        if data[2] then key=guildKey(data[2]) end
        if not key then return end
        local ts=tonumber(data[3] or "")
        if key==own then
            if not self._gtLastReply or clock()-self._gtLastReply>=2 then
                self._gtLastReply=clock(); self:NotifyStatus(); if not data[2] then publishAlts() end
            end
        else
            local s=self:GetPlayerStatusDB(key)
            local localChars=self:GetGuildDB().localCharacters
            if localChars and localChars[key] and s and s.timestamp and (not ts or s.timestamp>ts) then self:NotifyStatus(key) end
        end
        return
    end
    if data[1]~="T" or #data~=13 then return end
    local key=guildKey(data[4])
    -- Legacy clients may send a short name even when it is ambiguous.
    if not key and not data[4]:find("-",1,true) and norm(short(sender))==norm(data[4]) then key=from end
    if not key or key==own then return end
    local timestamp,rate,tax=tonumber(data[3]),tonumber(data[5]),signedCopper(tonumber(data[6]))
    local total=copper(tonumber(data[13]))
    if not copper(timestamp) or timestamp>time()+300 or not num(rate) or rate<0 or rate>1 or not tax or not total then return end
    local values={}
    for i=7,11,2 do
        local k,v=data[i],copper(tonumber(data[i+1]))
        if not k:match("^%d%d%d%d%-%d%d$") or not v or values[k]~=nil then return end
        values[k]=v
    end
    local st=self:GetPlayerStatusDB(key,true)
    if st.timestamp and (st.timestamp>timestamp or (st.timestamp==timestamp and from~=key)) then return end
    st.version,st.timestamp,st.rate,st.tax,st.updated=data[2],timestamp,rate,tax,time()
    local h=self:GetPlayerHistoryDB(key,true)
    local oldTotal=copper(h.total)
    for k,v in pairs(values) do h[k]=v end
    h.total=total
    D.applied=D.applied+1
    if from==key and oldTotal and total>oldTotal and self.db.profile.logging then
        local diff=total-oldTotal
        say(tr(key.." contributed ",key.." hat beigetragen: ")..self:FormatMoney(diff))
    end
    refresh()
end

-- Guild-bank payment confirmation. Do not infer donations from arbitrary
-- spending, bank log contents, or an API call alone. Match an explicit
-- deposit request to the exact character-wallet decrease.
local guildOpen,personalOpen=false,false
local pending,lastNegative,lastHook,scheduled
local originalMoney=A.PLAYER_MONEY
local originalGuildInfo=A.UpdateGuildInfo
function A:UpdateGuildInfo()
    local name=IsInGuild() and str(GetGuildInfo("player")) or nil
    if not IsInGuild() or (name and self.guildName and name~=self.guildName) then
        self.guildId=nil; self.isReady=false; self.numberMembers=nil; self.numberMembersOnline=nil
        self.outgoingQueue={}; self._gtRequests={}
        if IsInGuild() and C_GuildInfo and C_GuildInfo.GuildRoster then C_GuildInfo.GuildRoster() end
    end
    return originalGuildInfo(self)
end
local function clearPending(reason)
    if pending then D.unconfirmed=D.unconfirmed+1; D.lastPayment=reason; log(reason) end
    pending=nil; A.isPayingTax=false
end
local function moneyText(amount)
    local g=math.floor(amount/10000); local s=math.floor(amount/100)%100; local c=amount%100
    return ("%dg %02ds %02dc"):format(g,s,c)
end
local function announce(amount)
    local message=tr("[GuildGoldTax] Contributed "..moneyText(amount).." to the guild bank.",
        "[GuildGoldTax] "..moneyText(amount).." in die Gildenbank eingezahlt.")
    if A.db.profile.logging then say(message) end
    if A.db.profile.gt168Announce and not restricted() then
        local send=C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
        if send then
            local ok,result=pcall(send,message,"GUILD")
            D.announceResult=ok and public(result) and tostring(result) or "error/restricted"
            if not ok then log("Guild chat announcement refused") end
        end
    end
end
local function confirm(p)
    if pending~=p then return end
    pending=nil; A.isPayingTax=false; lastNegative=nil
    if not available() or A.guildId~=p.guildId or A.playerName~=p.player then
        D.unconfirmed=D.unconfirmed+1; D.lastPayment="guild/player changed"; return
    end
    -- Preserve the original direct-payment/prepayment semantics, including
    -- existing negative tax balances (credit against future income).
    A.db.char[A.guildId].tax=A:GetTax()-p.amount
    A:WritePaymentToHistory(p.amount)
    D.confirmed=D.confirmed+1; D.lastPayment="confirmed "..p.amount.." copper"
    A:NotifyStatus(); refresh(); announce(p.amount)
end
local function checkPending(current)
    local p=pending
    if not p or not current then return false end
    if clock()>p.expires then clearPending("no matching wallet decrease"); return false end
    if p.before-current==p.amount then confirm(p); return true end
    -- Any other decrease is not safe to attribute to this deposit.
    if current~=p.before then clearPending("wallet change did not match deposit") end
    return false
end
local function beginDeposit(amount,source,before)
    if not available() or not guildOpen or personalOpen or not copper(amount) or amount==0 then return end
    if pending then return end
    before=before or wallet()
    if not before or before<amount then return end
    alignOwn()
    pending={amount=amount,before=before,expires=clock()+6,guildId=A.guildId,player=A.playerName,source=source}
    A.isPayingTax=true
    D.lastPayment="pending "..source.." "..amount.." copper"
    return pending
end
local function observedDeposit(amount)
    D.calls=D.calls+1
    if not available() or not guildOpen or personalOpen or not copper(amount) or amount==0 then return end
    if pending and pending.amount==amount then return end -- own API request or nested hook
    if not A.db.profile.direct then return end
    local now,current=clock(),wallet()
    if not current then return end
    local recent=lastNegative and now-lastNegative.at<=0.4 and lastNegative.amount==amount and lastNegative.after==current
    if lastHook and now-lastHook.at<0.15 and lastHook.amount==amount and not recent then return end
    lastHook={at=now,amount=amount}
    local before=recent and lastNegative.before or current
    if not recent and copper(A.playerMoney) and A.playerMoney-current==amount then before=A.playerMoney end
    local p=beginDeposit(amount,"manual",before)
    if p then
        checkPending(current)
        if current~=A.playerMoney then A:UpdatePlayerMoney(current) end
    end
end
function A:PLAYER_MONEY(...)
    D.moneyEvents=D.moneyEvents+1
    local current=wallet()
    if not current then D.lastDelta="unavailable/secret"; return end
    local before=copper(self.playerMoney)
    if not before then self:UpdatePlayerMoney(current); return end
    local delta=current-before; D.lastDelta=tostring(delta)
    if pending then
        local consumed=checkPending(current)
        if consumed then self:UpdatePlayerMoney(current); return end
    end
    if delta<0 then
        if guildOpen and not personalOpen then lastNegative={amount=-delta,at=clock(),before=before,after=current} end
        self:UpdatePlayerMoney(current)
        return
    end
    if delta>0 then lastNegative=nil end
    -- Preserve income / mail / trade calculation from the existing addon.
    local taxBefore = self:GetTax()
    if delta>0 then
        D.incomeEvents=D.incomeEvents+1
        if self.db.profile.ignoreMailIncome and self:IsMailInteractionActive() then D.mailActiveEvents=D.mailActiveEvents+1 end
    end
    originalMoney(self,...)
    if delta>0 and available() and self:GetTax()~=taxBefore then refresh() end
end
function A:PayTax()
    if not available() or not guildOpen or personalOpen then self:Print(GT_CHAT_OPEN_BANK); return end
    if pending or scheduled then return end
    local tax=math.floor(math.max(0,self:GetTax()))
    if tax<1 then self:PrintNothingToPay(); return end
    local token={}
    scheduled=token
    local guildId=self.guildId
    C_Timer.After(0.5,function()
        if scheduled~=token then return end
        scheduled=nil
        if not available() or not guildOpen or personalOpen or self.guildId~=guildId or pending then return end
        local amount=math.floor(math.max(0,self:GetTax()))
        local current=wallet()
        if amount<1 or not current or amount>current then D.lastPayment="insufficient/unavailable gold"; return end
        self:UpdatePlayerMoney(current)
        local p=beginDeposit(amount,"tax",current)
        if not p then return end
        self:PrintPayingTax(amount)
        local ok,err
        if type(DepositGuildBankMoney)=="function" then
            ok,err=pcall(DepositGuildBankMoney,amount)
        elseif C_Bank and C_Bank.DepositMoney and BT.Guild then
            if C_Bank.CanDepositMoney then
                local checked, allowed = pcall(C_Bank.CanDepositMoney, BT.Guild)
                if not checked or not public(allowed) or allowed~=true then clearPending("guild deposit not allowed"); return end
            end
            ok,err=pcall(C_Bank.DepositMoney,BT.Guild,amount)
        else ok=false end
        if not ok then clearPending("deposit API refused/error"); return end
        checkPending(wallet())
    end)
end
if type(hooksecurefunc)=="function" then
    if type(DepositGuildBankMoney)=="function" then
        D.legacyHook=pcall(hooksecurefunc,"DepositGuildBankMoney",observedDeposit)
    end
    if C_Bank and C_Bank.DepositMoney and BT.Guild then
        D.modernHook=pcall(hooksecurefunc,C_Bank,"DepositMoney",function(bankType,amount)
            if public(bankType) and bankType==BT.Guild then observedDeposit(amount) end
        end)
    end
end

-- Replace only the original addon's private bank listener. Never replace or
-- hook Blizzard's frame scripts. Both event families can fire for one opening.
function A:RunWarbandAutoDeposit()
    if self._wadProcessing or not personalOpen then return end
    local s=self:GetWarbandAutoDepositSettings()
    if not s or not s.enabled or not C_Bank or not C_Bank.CanDepositMoney or not C_Bank.DepositMoney or not BT.Account then return end
    self._wadProcessing=true
    C_Timer.After(0.6,function()
        if personalOpen and not guildOpen then
            local current=wallet(); local keep=math.max(0,tonumber(s.goldToKeep) or 0)
            local amount=current and math.floor(current-keep)
            if amount and amount>0 then
                local ok,allowed=pcall(C_Bank.CanDepositMoney,BT.Account)
                if ok and public(allowed) and allowed then
                    local sent=pcall(C_Bank.DepositMoney,BT.Account,amount)
                    if sent then
                        log("Warband deposit requested: "..amount)
                        C_Timer.After(0.8,function()
                            local after=wallet()
                            if after and current-after==amount then
                                local text=A:FormatMoney(amount)
                                say(GT_CHAT_WAD_DEPOSITED and string.format(GT_CHAT_WAD_DEPOSITED,text) or ("Deposited "..text.." to Warband Bank."))
                            end
                        end)
                    end
                end
            end
        end
        self._wadProcessing=false
    end)
end
local function openGuild()
    if guildOpen then return end
    clearPending("new bank session")
    personalOpen=false; guildOpen=true; A.isBankOpened=true; A.lastBankInteraction=clock(); lastNegative=nil
    D.opens=D.opens+1; D.lastBank="guild open"
    local current=wallet(); if current then A:UpdatePlayerMoney(current) end
    if available() then
        if A.db.profile.autopay and A:GetTax()>=1 then A:PayTax() else A:PrintTax() end
    else A:PrintNotReady() end
end
local function closeGuild()
    if not guildOpen then return end
    guildOpen=false; scheduled=nil; A.isBankOpened=personalOpen; A.lastBankInteraction=clock(); lastNegative=nil
    D.lastBank="guild closed"
end
local function openPersonal(kind)
    if personalOpen then return end
    closeGuild(); clearPending("personal/warband bank opened")
    personalOpen=true; A.isBankOpened=true; A.lastBankInteraction=clock()
    D.lastBank="personal/account "..tostring(kind)
    if available() then A:RunWarbandAutoDeposit() end
end
local function closePersonal()
    if not personalOpen then return end
    personalOpen=false; A.isBankOpened=guildOpen; A.lastBankInteraction=clock()
end
local frame=A.bankFrameListener or CreateFrame("Frame")
frame:UnregisterAllEvents()
for _,event in ipairs({"PLAYER_INTERACTION_MANAGER_FRAME_SHOW","PLAYER_INTERACTION_MANAGER_FRAME_HIDE",
    "GUILDBANKFRAME_OPENED","GUILDBANKFRAME_CLOSED","PLAYER_LEAVING_WORLD"}) do
    pcall(frame.RegisterEvent,frame,event)
end
frame:SetScript("OnEvent",function(_,event,kind)
    if event=="GUILDBANKFRAME_OPENED" then openGuild()
    elseif event=="GUILDBANKFRAME_CLOSED" then closeGuild()
    elseif event=="PLAYER_LEAVING_WORLD" then
        closeGuild(); closePersonal(); clearPending("leaving world"); scheduled=nil
    elseif public(kind) then
        if event=="PLAYER_INTERACTION_MANAGER_FRAME_SHOW" then
            if kind==GUILD then openGuild() elseif kind==BANK or kind==CHARACTER or kind==ACCOUNT then openPersonal(kind) end
        elseif event=="PLAYER_INTERACTION_MANAGER_FRAME_HIDE" then
            if kind==GUILD then closeGuild() elseif kind==BANK or kind==CHARACTER or kind==ACCOUNT then closePersonal() end
        end
    end
end)
C_Timer.NewTicker(0.25,function()
    if pending then
        local current=wallet()
        if checkPending(current) and current then A:UpdatePlayerMoney(current) end
        if pending and clock()>pending.expires then clearPending("deposit confirmation timed out") end
    end
end)

-- Diagnostics and opt-in guild chat. No account or character identifiers in output.
function A:OnDiagnosticCommand()
    local ver,build=GetBuildInfo()
    say("GuildGoldTax 16.10 | WoW "..tostring(ver).." ("..tostring(build)..")")
    say("Ready="..tostring(not not available()).." | bank="..D.lastBank.." | opens="..D.opens.." | calls="..D.calls.." | moneyEvents="..D.moneyEvents)
    say("Hooks: legacy="..tostring(D.legacyHook).." modern="..tostring(D.modernHook).." | lastDelta="..D.lastDelta.." | payment="..D.lastPayment)
    say("Confirmed="..D.confirmed.." | unconfirmed="..D.unconfirmed.." | sent="..D.sent.." | received="..D.received.." | applied="..D.applied.." | refused="..D.refused.." | sendResult="..D.lastSend)
    say("RealmFlag="..tostring(flag("AreOutgoingAddonChatMessagesRestricted")).." | ChatLockdown="..tostring(flag("InChatMessagingLockdown")).." | combat="..tostring(InCombatLockdown()))
    say("Attempts="..tostring(D.attempted or 0).." | block="..restrictionReason().." | queue="..#(self.outgoingQueue or {}))
    say("direct="..tostring(self.db.profile.direct).." | autopay="..tostring(self.db.profile.autopay).." | announce="..tostring(not not self.db.profile.gt168Announce).." | logging="..tostring(self.db.profile.logging))
    say("Announcement API="..tostring(D.announceResult or "not attempted"))
    say("Prefix="..PREFIX.." | mailActive="..tostring(self:IsMailInteractionActive()).." | ignoreMail="..tostring(self.db.profile.ignoreMailIncome).." | incomeEvents="..D.incomeEvents.." | mailActiveEvents="..D.mailActiveEvents)
    local registered = "unknown"
    if C_ChatInfo and C_ChatInfo.IsAddonMessagePrefixRegistered then
        local ok, value = pcall(C_ChatInfo.IsAddonMessagePrefixRegistered, PREFIX)
        if ok and public(value) then registered=tostring(value) end
    end
    say("Prefix registered="..registered.." | Commands: /ggtax sync | /ggtax diagnose | /ggtax debug")
end
function A:OnDebug168Command()
    self.db.profile.debug=not self.db.profile.debug
    say("Debug: "..(self.db.profile.debug and "ON" or "OFF"))
end
A.commands.diagnose="OnDiagnosticCommand"
A.commands.debug="OnDebug168Command"
if GildenSteuerSettings and GildenSteuerSettings.AceConfig then
    GildenSteuerSettings.AceConfig.args.gt168Announce={type="toggle",order=203,width="full",descStyle="inline",
        name=tr("Announce contributions in guild chat","Beiträge im Gildenchat ankündigen"),
        desc=tr("Optional public message after a confirmed guild contribution. Off by default.","Optionale öffentliche Nachricht nach einem bestätigten Gildenbeitrag. Standardmäßig aus."),
        get=function() return not not A.db.profile.gt168Announce end,
        set=function(_,value) A.db.profile.gt168Announce=value end}
end

-- Distinct commands/prefix: other guild-tax addons also use /gt.
-- The core registers the new prefix before this compatibility layer loads.
local loadedFrame=CreateFrame("Frame")
loadedFrame:RegisterEvent("PLAYER_LOGIN")
loadedFrame:SetScript("OnEvent",function(frame)
    frame:UnregisterAllEvents()
    say(tr("16.10 loaded. Commands: /ggtax or /guildgoldtax. Diagnostic: /ggtax diagnose.",
        "16.10 geladen. Befehle: /ggtax oder /guildgoldtax. Diagnose: /ggtax diagnose."))
end)
