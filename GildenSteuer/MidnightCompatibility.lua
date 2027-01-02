-- GuildGoldTax 17.9 - Midnight compatibility layer.
-- Loaded after the original core, settings and GUI. No SavedVariables reset.
local A = GildenSteuer
if not A or A._midnight171 then return end
A._midnight171 = true
local PREFIX = "GuildGoldTax"
local VERSION = (C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata("GildenSteuer", "Version")) or "17.9"
local INTERACTION = Enum and Enum.PlayerInteractionType or {}
local GUILD = INTERACTION.GuildBanker or 10
local BANK = INTERACTION.Banker or 8
local CHARACTER = INTERACTION.CharacterBanker or 67
local ACCOUNT = INTERACTION.AccountBanker or 68
local BT = Enum and Enum.BankType or {}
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
local function log(s) if A.db then A:Debug(VERSION .. ": " .. s) end end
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
local function rosterComplete()
    local count=num(A.numberMembers)
    if not count or count<1 then return false end
    for i=1,count do
        if not str(GetGuildRosterInfo(i)) then return false end
    end
    return true
end
local function fullIdentity(s)
    s=str(s)
    if not s or s=="" or not rosterComplete() then return nil end
    local target=norm(s)
    local fullInput=s:find("-",1,true)
    local found,count=nil,0
    for i=1,A.numberMembers do
        local name=str(GetGuildRosterInfo(i))
        if name and ((fullInput and norm(name)==target) or (not fullInput and norm(short(name))==target)) then
            found=name; count=count+1
        end
    end
    if count==1 then return found end
end
local function guildKey(s)
    local full=fullIdentity(s)
    if full then return str(Ambiguate(full,"guild")) or full end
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
    if not rosterComplete() then return nil end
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
local function ownFull()
    local name,realm=UnitFullName("player")
    name,realm=str(name),str(realm)
    if not name then return nil end
    if not realm or realm=="" then realm=GetNormalizedRealmName and GetNormalizedRealmName() or GetRealmName() end
    if not str(realm) or realm=="" then return nil end
    return fullIdentity(name.."-"..realm)
end
local function ownKey()
    local full=ownFull()
    local key=full and guildKey(full)
    if key and wireName(key)==full then return key end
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
           (data[1]=="T" and v[1]=="T" and data[4]==v[4]) or
           ((data[1]=="M" or data[1]=="R") and v[1]==data[1] and v[2]==data[2] and v[3]==data[3]) then table.remove(q,i) end
    end
    if first then table.insert(q,1,data) else table.insert(q,data) end
end
function A:NotifyStatus(playerName)
    if not available() then return end
    local before = self.playerName
    local key = alignOwn()
    if not playerName or playerName == before or playerName == key then playerName = key end
    -- Only the currently logged-in character may publish its own statistics.
    if not key or playerName~=key then return end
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
-- Offline alt relay is intentionally disabled: the receiver cannot authenticate
-- ownership of other characters. Existing cached statistics remain available.
local nextSend,nextOwn,nextRequest,nextMissing=0,0,0,0
local initialStep,initialAt=1,0
local lastRosterRequest=-30
local queueGuild
local function scopeQueue()
    if queueGuild~=A.guildId then
        queueGuild=A.guildId; A.outgoingQueue={}; A._gtRequests={}; A._gtLastReply=nil
        nextSend,nextOwn,nextRequest,nextMissing=0,0,0,0
        initialStep,initialAt=1,0
    end
end
local function pump()
    local now=clock()
    if IsInGuild() and A.db and (not A.guildId or not rosterComplete() or not A.isReady) and now-lastRosterRequest>=10 then
        lastRosterRequest=now
        if not A.guildId then pcall(A.UpdateGuildInfo,A) end
        if C_GuildInfo and C_GuildInfo.GuildRoster then pcall(C_GuildInfo.GuildRoster) end
        if A.guildId and rosterComplete() then pcall(A.Ready,A) end
    end
    if A.db and not A.playerName then pcall(A.UpdatePlayerName,A) end
    if not available() or not ownKey() then return end
    scopeQueue()
    if now>=nextOwn then A:NotifyStatus(); nextOwn=now+120 end
    if now>=nextRequest then requestAll(); nextRequest=now+300 end
    if A.MailPump and now>=nextMissing then A:MailPump(); nextMissing=now+30 end
    if restricted() then D.lastBlock=restrictionReason(); return end
    -- Repeat the first discovery after roster/API startup, without requiring relog.
    if initialStep<=3 and now>=initialAt then
        A:NotifyStatus(); requestAll()
        local delays={8,20,45}
        initialAt=now+delays[initialStep]; initialStep=initialStep+1
    end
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
    if not available() then self:PrintNotReady(); say("GuildGoldTax " .. VERSION .. ": /ggtax diagnose"); return end
    scopeQueue(); self:NotifyStatus(); requestAll(); if self.MailPump then self:MailPump() end; if self.Finance and self.Finance.RequestSync then self.Finance:RequestSync() end; nextOwn=clock()+120; nextMissing=clock()+30; nextRequest=clock()+300; pump()
    if restricted() then
        say(GT_SYNC_BLOCKED)
    else
        say(GT_SYNC_QUEUED..D.lastSend)
    end
end

-- Accept statistics exclusively from the character identified by Blizzard's
-- CHAT_MSG_ADDON sender. Never authorize a relay based on a claimed alt name.
function A:OnCommReceived(prefix,message,channel,sender)
    if not public(prefix) or not public(channel) or prefix~=PREFIX or channel~="GUILD" then return end
    message,sender=str(message),str(sender)
    if not message or #message>255 or not sender or not available() then return end
    D.received=D.received+1
    local fromFull=fullIdentity(sender)
    local from=fromFull and guildKey(fromFull)
    local own=alignOwn()
    if not own or not from or wireName(from)~=fromFull or from==own then return end
    local data={}
    for v in (message.."\t"):gmatch("(.-)\t") do
        if v=="" then return end
        data[#data+1]=v
        if #data>13 then return end
    end
    if data[1]=="F" then
        if self.Finance and self.Finance.Receive then self.Finance:Receive(data,fromFull) end
        return
    end
    if data[1]=="M" or data[1]=="R" then
        if self.MailReceive then self:MailReceive(data,fromFull) end
        return
    end
    if data[1]=="S" then
        if #data>3 then return end
        if data[2] and fullIdentity(data[2])~=ownFull() then return end
        if not self._gtLastReply or clock()-self._gtLastReply>=2 then
            self._gtLastReply=clock(); self:NotifyStatus()
        end
        return
    end
    if data[1]~="T" or #data~=13 then return end
    local claimedFull=fullIdentity(data[4])
    if not claimedFull or claimedFull~=fromFull then
        D.ownerRejected=(D.ownerRejected or 0)+1
        log("Rejected status not owned by sender")
        return
    end
    local key=from
    local timestamp,rate,tax=tonumber(data[3]),tonumber(data[5]),signedCopper(tonumber(data[6]))
    local total=copper(tonumber(data[13]))
    if not copper(timestamp) or timestamp>time()+300 or not num(rate) or rate<0 or rate>1 or not tax or not total then return end
    if #data[2]>32 then return end
    local values, sum={},0
    for i=7,11,2 do
        local k,v=data[i],copper(tonumber(data[i+1]))
        local m=tonumber(k:match("^%d%d%d%d%-(%d%d)$"))
        if not m or m<1 or m>12 or not v or values[k]~=nil or v>total then return end
        values[k]=v; sum=sum+v
    end
    if sum>total then return end
    local st=self:GetPlayerStatusDB(key,true)
    -- A previously cached (possibly relayed) record must not block the first
    -- authenticated owner update after upgrading, even with a newer timestamp.
    if st.gt171Owner==fromFull and num(st.timestamp) and st.timestamp>timestamp then return end
    st.gt171Owner=fromFull
    st.version,st.timestamp,st.rate,st.tax,st.updated=data[2],timestamp,rate,tax,time()
    local h=self:GetPlayerHistoryDB(key,true)
    local oldTotal=copper(h.total)
    for k,v in pairs(values) do h[k]=v end
    h.total=total
    D.applied=D.applied+1
    if from==key and oldTotal and total>oldTotal and self.db.profile.logging then
        local diff=total-oldTotal
        say(string.format(GT_CONTRIBUTION_RECEIVED, key, self:FormatMoney(diff)))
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
local function sendGuildAnnouncement(message)
    if not A.db.profile.gt168Announce or restricted() then return end
    local send=C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
    if send then
        local ok,result=pcall(send,message,"GUILD")
        D.announceResult=ok and public(result) and tostring(result) or "error/restricted"
        if not ok then log("Guild chat announcement refused") end
    end
end
local function announce(amount,viaMail)
    local message=viaMail and string.format(GT_ANNOUNCE_MAIL, moneyText(amount)) or
        string.format(GT_ANNOUNCE_BANK, moneyText(amount))
    if A.db.profile.logging then say(message) end
    if not viaMail or (A.db.profile.mailAnnouncementMode or "payer")=="payer" then
        sendGuildAnnouncement(message)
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
    if not available() or not guildOpen or personalOpen or not copper(amount) or amount==0 or not ownKey() then return end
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
    if delta~=0 and self.ConsumeMailIncome and self:ConsumeMailIncome(current) then self:UpdatePlayerMoney(current); return end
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
    if not ownKey() then self:PrintNotReady(); return end
    if pending or scheduled then return end
    local tax=math.floor(math.max(0,self.GetPayableTax and self:GetPayableTax() or self:GetTax()))
    if tax<1 then
        if self:GetTax()>0 then say(GT_MAIL_RESERVED_BANK) else self:PrintNothingToPay() end
        return
    end
    local token={}
    scheduled=token
    local guildId=self.guildId
    C_Timer.After(0.5,function()
        if scheduled~=token then return end
        scheduled=nil
        if not available() or not guildOpen or personalOpen or self.guildId~=guildId or pending or not ownKey() then return end
        local amount=math.floor(math.max(0,self.GetPayableTax and self:GetPayableTax() or self:GetTax()))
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

-- Optional postal payments. The payer manually sends ordinary WoW mail, using
-- a unique invoice reference. Only the configured banker can acknowledge it,
-- after explicitly collecting a matching money-only letter. No auto-send,
-- no protected mail field manipulation, no unverified credit or remote ledger edits.
local mailTake, nativeSnapshot, explicitTake
local function mailDB()
    if not available() then return end
    local c=A.db.char[A.guildId]
    if not c then return end
    if type(c.gt171Mail)~="table" then c.gt171Mail={} end
    local m=c.gt171Mail
    if type(m.receipts)~="table" then m.receipts={} end
    if type(m.requests)~="table" then m.requests={} end
    return m
end
local function configuredBank(m)
    if not m or not m.enabled or not str(m.bank) or not m.bank:find("-",1,true) then return end
    return fullIdentity(m.bank)
end
local function isBanker(m)
    local bank=configuredBank(m)
    return bank and bank==ownFull()
end
local function refOK(id)
    return str(id) and #id<=48 and id:match("^GGT%-%d+%-%d+%-%d+$")~=nil
end
local function receiptKey(payer,id) return norm(payer)..":"..id end
-- SavedVariables are shared between characters of the same WoW account.
-- Keep receipts scoped to the exact guild and configured banker so a bank alt
-- can confirm a payment even when the payer cannot be online simultaneously.
local function sharedMail(bank)
    if not bank or not A.db or not A.db.global or not A.guildId then return end
    local g=A.db.global
    g.gt175Mail=g.gt175Mail or {}
    g.gt175Mail[A.guildId]=g.gt175Mail[A.guildId] or {}
    local guild=g.gt175Mail[A.guildId]; local key=norm(bank)
    guild[key]=guild[key] or {requests={},receipts={}}
    return guild[key]
end
local function amountText(v) return A:FormatMoney(v).." ("..moneyText(v)..")" end
local function queueReceipt(r)
    scopeQueue()
    push({"R",r.payer,r.id,tostring(r.amount)},true)
end
function A:GetPayableTax()
    local m=mailDB()
    local reserved=m and m.invoice and copper(m.invoice.amount) or 0
    return math.max(0,self:GetTax()-reserved)
end
function A:MailPump()
    local m=mailDB()
    local i=m and m.invoice
    if not m then return end
    if isBanker(m) then
        local shared=sharedMail(ownFull())
        if shared then
            -- Include receipts already recorded by 17.4 for matching requests.
            for k,r in pairs(shared.requests) do
                if m.receipts[k] then shared.receipts[k]=m.receipts[k] end
            end
        end
    end
    local payer,bank=ownFull(),i and fullIdentity(i.bank)
    if i and refOK(i.id) and copper(i.amount) and i.amount>0 and bank and payer then
        local shared=sharedMail(bank)
        local k=receiptKey(payer,i.id)
        if shared then
            shared.requests[k]={payer=payer,id=i.id,amount=i.amount,seen=time()}
            local r=shared.receipts[k]
            if r and r.payer==payer and r.id==i.id and r.amount==i.amount then
                self:MailReceive({"R",payer,i.id,tostring(i.amount)},bank)
                if not m.invoice then return end
            end
        end
        -- Re-request until acknowledged, including after logout/reload.
        scopeQueue()
        push({"M",i.bank,i.id,tostring(i.amount)},true)
    end
end
function A:MailReceive(data,fromFull)
    if #data~=4 or not refOK(data[3]) then return end
    local target=fullIdentity(data[2])
    if not target or target~=ownFull() then return end
    local amount=copper(tonumber(data[4]))
    if not amount or amount==0 then return end
    local m=mailDB(); if not m then return end
    if data[1]=="M" then
        -- A request can only retrieve an existing receipt for its own sender.
        -- No message can create or modify a bank receipt.
        local r=m.receipts[receiptKey(fromFull,data[3])]
        if r and r.payer==fromFull and r.id==data[3] and r.amount==amount then
            queueReceipt(r)
        elseif not r and isBanker(m) then
            -- Requests are claims, never evidence of receipt. Only show them to
            -- the banker for explicit reconciliation of already collected mail.
            local k=receiptKey(fromFull,data[3])
            local previous=m.requests[k]
            if not previous or previous.amount==amount then
                local n=0
                for key,v in pairs(m.requests) do
                    if type(v)~="table" or not copper(v.seen) or time()-v.seen>30*86400 then m.requests[key]=nil else n=n+1 end
                end
                if m.requests[k] or n<100 then m.requests[k]={payer=fromFull,id=data[3],amount=amount,seen=time()} end
            end
        end
        return
    end
    local i=m.invoice
    if not i or i.id~=data[3] or i.amount~=amount or fullIdentity(i.bank)~=fromFull then
        D.mailRejected=(D.mailRejected or 0)+1
        return
    end
    -- Consume the matching invoice once. The banker's reply is evidence from
    -- the locally configured trusted character, not a Blizzard-signed receipt.
    -- Only release the reservation after the local history is written.
    if not alignOwn() then return end
    self:WritePaymentToHistory(amount)
    self.db.char[self.guildId].tax=self:GetTax()-amount
    m.invoice=nil
    local shared=sharedMail(fromFull)
    if shared then shared.requests[receiptKey(ownFull(),i.id)]=nil end
    D.mailPaid=(D.mailPaid or 0)+1
    self:NotifyStatus(); refresh(); announce(amount,true)
    say(GT_MAIL_CONFIRMED..fromFull..": "..amountText(amount))
end
local function showInvoice(i)
    say(GT_MAIL_INVOICE_INTRO)
    say(GT_MAIL_RECIPIENT..i.bank)
    say(GT_MAIL_SUBJECT..i.id)
    say(GT_MAIL_ATTACH..amountText(i.amount))
    say(GT_MAIL_SEND_ONCE)
end
function A:OnMailCommand()
    local m=mailDB(); if not m then self:PrintNotReady(); return end
    if m.invoice then showInvoice(m.invoice); self:MailPump(); return end
    local bank=configuredBank(m)
    if not ownKey() then self:PrintNotReady(); return end
    if not bank then say(GT_MAIL_CONFIG_REQUIRED); return end
    if bank==ownFull() then say(GT_MAIL_IS_BANKER); return end
    if not self:IsMailInteractionActive() or restricted() then say(GT_MAIL_OPEN_FIRST); return end
    if pending or scheduled then say(GT_MAIL_BANK_BUSY); return end
    local amount=math.floor(math.max(0,self:GetTax()))
    local current=wallet()
    if amount<1 then self:PrintNothingToPay(); return end
    local postage=1
    if type(GetSendMailPrice)=="function" then
        local ok,price=pcall(GetSendMailPrice)
        if ok and copper(price) then postage=math.max(1,price) end
    end
    if not current or amount+postage>current then say(GT_MAIL_INSUFFICIENT); return end
    m.sequence=(copper(m.sequence) or 0)+1
    local id=("GGT-%d-%d-%d"):format(time(),math.random(100000,999999),m.sequence)
    m.invoice={id=id,bank=bank,amount=amount,created=time()}
    showInvoice(m.invoice)
    self:MailPump()
end
function A:OnMailCancelCommand(confirmWord)
    local m=mailDB(); if not m or not m.invoice then say(GT_MAIL_NO_INVOICE); return end
    if confirmWord~="CONFIRM" then
        say(GT_MAIL_CANCEL_WARNING); return
    end
    local shared=sharedMail(fullIdentity(m.invoice.bank)); local payer=ownFull()
    if shared and payer then shared.requests[receiptKey(payer,m.invoice.id)]=nil end
    m.invoice=nil
    say(GT_MAIL_CANCELLED)
end
local function inboxEntry(index)
    if type(GetInboxHeaderInfo)~="function" then return end
    local ok,_,_,sender,subject,money,cod,_,hasItem,_,returned,_,_,isGM=pcall(GetInboxHeaderInfo,index)
    if not ok or not str(sender) or not refOK(subject) or not public(hasItem) or not public(returned) or not public(isGM) then return end
    if hasItem and hasItem~=0 or returned or isGM or copper(cod)~=0 then return end
    local amount=copper(money)
    local payer=fullIdentity(sender)
    if not amount or amount<1 or not payer or payer==ownFull() then return end
    return {payer=payer,id=subject,amount=amount}
end
local function inboxCount()
    if type(GetInboxNumItems)~="function" then return 0 end
    local ok,n=pcall(GetInboxNumItems)
    return ok and copper(n) or 0
end
local function bankAccess()
    local m=mailDB()
    if not m or not isBanker(m) then say(GT_MAIL_CONFIG_BANKER); return end
    if not A:IsMailInteractionActive() or restricted() then say(GT_MAIL_OPEN_BANKER); return end
    return m
end
function A:OnMailInboxCommand()
    local m=bankAccess(); if not m then return end
    local n=0
    for index=1,inboxCount() do
        local r=inboxEntry(index)
        if r then
            n=n+1
            local done=m.receipts[receiptKey(r.payer,r.id)]
            local action=done and GT_MAIL_ALREADY_CREDITED or
                (" | |cffff8000|Haddon:GildenSteuer:mailcollect:"..index..":"..r.id.."|h["..GT_MAIL_COLLECT_CONFIRM.."]|h|r")
            say(index..": "..r.payer.." | "..r.id.." | "..amountText(r.amount)..action)
        end
    end
    if n==0 then say(GT_MAIL_NO_ELIGIBLE)
    else say(GT_MAIL_COLLECT_INSTRUCTIONS) end
    say(GT_MAIL_COLLECT_METHOD)
end
function A:OnMailCollectCommand(indexArg,idArg)
    local m=bankAccess(); if not m then return end
    if mailTake or pending or scheduled then say(GT_MAIL_BUSY); return end
    local index=copper(tonumber(indexArg or ""))
    if not index or index<1 or index>inboxCount() or not refOK(idArg) then say(GT_MAIL_COLLECT_USAGE); return end
    local r=inboxEntry(index)
    if not r or r.id~=idArg then say(GT_MAIL_CHANGED); return end
    local k=receiptKey(r.payer,r.id)
    if m.receipts[k] then say(GT_MAIL_DUPLICATE_CREDIT); return end
    for other=1,inboxCount() do
        if other~=index then
            local x=inboxEntry(other)
            if x and receiptKey(x.payer,x.id)==k then say(GT_MAIL_DUPLICATE_REFERENCE); return end
        end
    end
    local before=wallet()
    if not before or type(TakeInboxMoney)~="function" then say(GT_MAIL_API_UNAVAILABLE); return end
    self:UpdatePlayerMoney(before)
    mailTake={receipt=r,key=k,before=before,expires=clock()+30,guild=self.guildId,bank=ownFull()}
    -- Explicit banker action; never auto-collect or auto-send mail.
    explicitTake=true
    local ok=pcall(TakeInboxMoney,index)
    explicitTake=nil
    if not ok and mailTake then mailTake=nil; say(GT_MAIL_COLLECTION_REFUSED); return end
    local current=wallet()
    if current and self:ConsumeMailIncome(current) then self:UpdatePlayerMoney(current) end
end
-- Require BOTH the matching wallet increase and the actual letter's gold to
-- disappear. MAIL_INBOX_UPDATE and PLAYER_MONEY can arrive in either order.
local function letterHasMoney(p)
    if not A:IsMailInteractionActive() or type(GetInboxNumItems)~="function" or type(GetInboxHeaderInfo)~="function" then return nil end
    local ok,count=pcall(GetInboxNumItems)
    if not ok or not copper(count) then return nil end
    for index=1,count do
        local good,_,_,sender,subject,money=pcall(GetInboxHeaderInfo,index)
        if not good or not public(subject) then return nil end
        if subject==p.receipt.id then
            if not str(sender) or not copper(money) then return nil end
            local identity=fullIdentity(sender)
            if not identity then return nil end
            if identity==p.receipt.payer and money>0 then return true end
        end
    end
    return false
end
local function saveReceipt(m,r,manual)
    local k=receiptKey(r.payer,r.id)
    if m.receipts[k] then return false end
    r.received=time(); r.manual=manual or nil
    m.receipts[k]=r; m.requests[k]=nil
    local shared=sharedMail(ownFull())
    if shared then shared.receipts[k]=r; shared.requests[k]=nil end
    D.mailCollected=(D.mailCollected or 0)+1
    queueReceipt(r)
    say((manual and GT_MAIL_RECOVERY_DONE or GT_MAIL_COLLECTED)..r.payer.." | "..amountText(r.amount))
    -- Only a newly recorded receipt can announce; repeated requests never do.
    if A.db.profile.mailAnnouncementMode=="banker" then
        sendGuildAnnouncement(string.format(GT_MAIL_BANKER_ANNOUNCE, r.payer, moneyText(r.amount)))
    end
    return true
end
local function finishMailTake(p)
    if mailTake~=p then return false end
    if letterHasMoney(p)==false then p.removed=true end
    if not p.gained or not p.removed then return false end
    local m=mailDB()
    if not m or m.receipts[p.key] then mailTake=nil; return false end
    mailTake=nil
    return saveReceipt(m,p.receipt,false)
end
local function checkMailTake(p)
    if clock()>p.expires or A.guildId~=p.guild or ownFull()~=p.bank then
        mailTake=nil
        say(GT_MAIL_UNCONFIRMED)
        return false
    end
    return true
end
function A:ConsumeMailIncome(current)
    local p=mailTake
    if not p or not current or not checkMailTake(p) then return false end
    if p.gained then finishMailTake(p); return false end
    if current==p.before then return false end
    if current-p.before~=p.receipt.amount then
        mailTake=nil
        say(GT_MAIL_WALLET_MISMATCH); return false
    end
    -- Preserve the observed exact gain until the inbox update arrives; do not
    -- suppress any further gold income during the confirmation window.
    p.gained=true
    finishMailTake(p)
    return true
end
C_Timer.NewTicker(0.25,function()
    local p=mailTake
    if p and checkMailTake(p) then
        if p.gained then finishMailTake(p)
        else
            if letterHasMoney(p)==false then p.removed=true end
            local current=wallet()
            if current and A:ConsumeMailIncome(current) then A:UpdatePlayerMoney(current) end
        end
    end
end)
-- Observe a normal Blizzard money-collection call as well. A post-hook
-- can run after inbox/money events, so use a recent pre-call snapshot.
-- Bulk or ambiguous changes are deliberately left for manual reconciliation.
local function captureNative()
    local m=mailDB()
    if not m or not isBanker(m) or not A:IsMailInteractionActive() or mailTake then return end
    local current=wallet(); if not current then return end
    local rows={}
    for index=1,inboxCount() do
        local r=inboxEntry(index)
        if r and not m.receipts[receiptKey(r.payer,r.id)] then rows[index]=r end
    end
    nativeSnapshot={rows=rows,before=current,at=clock(),guild=A.guildId,bank=ownFull()}
end
local function nativeCollected(index)
    if explicitTake or mailTake then return end
    local snap=nativeSnapshot; nativeSnapshot=nil
    local m=mailDB()
    if not snap or not m or not isBanker(m) or snap.guild~=A.guildId or snap.bank~=ownFull() or clock()-snap.at>1.5 or not A:IsMailInteractionActive() then return end
    local r=snap.rows[num(index) or 0]
    if not r or m.receipts[receiptKey(r.payer,r.id)] then return end
    for other,x in pairs(snap.rows) do
        if other~=index and receiptKey(x.payer,x.id)==receiptKey(r.payer,r.id) then return end
    end
    local p={receipt=r,key=receiptKey(r.payer,r.id),before=snap.before,expires=clock()+30,guild=snap.guild,bank=snap.bank}
    local current=wallet()
    if not current or (current~=p.before and current-p.before~=r.amount) then return end
    mailTake=p
    D.mailNative=(D.mailNative or 0)+1
    if current-p.before==r.amount then
        -- PLAYER_MONEY may already have run before the secure post-hook.
        -- Do not adjust past tax heuristically; the banker should exclude mail income.
        if A:ConsumeMailIncome(current) then A:UpdatePlayerMoney(current) end
    end
end
if type(hooksecurefunc)=="function" and type(TakeInboxMoney)=="function" then
    D.mailNativeHook=pcall(hooksecurefunc,"TakeInboxMoney",nativeCollected)
end
C_Timer.NewTicker(.25,function()
    if not mailTake then captureNative() end
end)
local priorHyperlink=A.HandleAddonHyperlink
function A:HandleAddonHyperlink(link)
    if str(link) then
        local index,id=link:match("^addon:GildenSteuer:mailcollect:(%d+):(.+)$")
        if index and refOK(id) then self:OnMailCollectCommand(index,id); return end
    end
    if priorHyperlink then return priorHyperlink(self,link) end
end
-- Mailbox companion: independent UI; never invokes SendMail or replaces Blizzard handlers.
local mailPanel, selectedReceipt, selectedPage, cancelRef
local recoveryPage, recoverySelected, recoveryConfirm
local function visibleFrame(f)
    if not f or not f.IsVisible then return false end
    local ok,v=pcall(f.IsVisible,f)
    return ok and public(v) and v==true
end
local function draftCopper()
    if not SendMailMoney then return end
    local fn=MoneyInputFrame_GetCopper
    if type(fn)=="function" then return copper(fn(SendMailMoney)) end
    if type(SendMailMoney.GetCopper)=="function" then return copper(SendMailMoney:GetCopper()) end
    local g,s,c=SendMailMoneyGold,SendMailMoneySilver,SendMailMoneyCopper
    if g and s and c then
        local function read(f) local v=str(f:GetText()); if v=="" then return 0 end; return v and copper(tonumber(v)) end
        local a,b,d=read(g),read(s),read(c)
        if a and b and d then return copper(a*10000+b*100+d) end
    end
end
local function draftEmpty()
    if not SendMailNameEditBox or not SendMailSubjectEditBox or not SendMailBodyEditBox then return false end
    if str(SendMailNameEditBox:GetText())~="" or str(SendMailSubjectEditBox:GetText())~="" or str(SendMailBodyEditBox:GetText())~="" then return false end
    if draftCopper()~=0 or type(GetSendMailItem)~="function" then return false end
    for n=1,(ATTACHMENTS_MAX_SEND or 12) do
        local item=GetSendMailItem(n)
        if not public(item) or item~=nil then return false end
    end
    return true
end
local function openNativeSendTab()
    if not visibleFrame(MailFrame) or restricted() then return false end
    if not visibleFrame(SendMailFrame) then
        if type(MailFrameTab_OnClick)~="function" then return false end
        MailFrameTab_OnClick(nil,2)
    end
    return visibleFrame(SendMailFrame)
end
local function prepareNativeDraft(i)
    -- Explicit click only, and only into a completely empty draft. A pending
    -- invoice is never automatically re-filled, even after a failed send.
    if not visibleFrame(MailFrame) or restricted() or not i then return false end
    if not openNativeSendTab() or not draftEmpty() then return false end
    local sendMoney=SendMailSendMoneyButton
    if sendMoney and sendMoney.GetChecked then
        local checked=sendMoney:GetChecked()
        if not public(checked) or (checked~=true and checked~=1) then return false end
    elseif SendMailCODButton and SendMailCODButton.GetChecked then
        -- Newer UI variants may expose only the COD control under this name.
        local checked=SendMailCODButton:GetChecked()
        if not public(checked) or (checked~=false and checked~=nil and checked~=0) then return false end
    else return false end
    -- Only normal input controls are populated. Never call protected setters,
    -- the send button handler, or SendMail. Blizzard retains final confirmation.
    SendMailNameEditBox:SetText(i.bank)
    SendMailSubjectEditBox:SetText(i.id)
    if type(MoneyInputFrame_SetCopper)=="function" then
        MoneyInputFrame_SetCopper(SendMailMoney,i.amount)
    elseif SendMailMoney and type(SendMailMoney.SetCopper)=="function" then
        SendMailMoney:SetCopper(i.amount)
    elseif SendMailMoneyGold and SendMailMoneySilver and SendMailMoneyCopper then
        SendMailMoneyGold:SetText(tostring(math.floor(i.amount/10000)))
        SendMailMoneySilver:SetText(tostring(math.floor(i.amount/100)%100))
        SendMailMoneyCopper:SetText(tostring(i.amount%100))
    end
    return str(SendMailNameEditBox:GetText())==i.bank and str(SendMailSubjectEditBox:GetText())==i.id and draftCopper()==i.amount
end
local function panelStatus(text)
    if mailPanel then mailPanel.note:SetText(text) end
end
local function eligibleReceipts(m)
    local list={}
    for index=1,inboxCount() do
        local r=inboxEntry(index)
        if r and not m.receipts[receiptKey(r.payer,r.id)] then r.index=index; list[#list+1]=r end
    end
    return list
end
local function recoveryRows(m)
    local rows={}
    local shared=sharedMail(ownFull())
    if shared then
        for k,r in pairs(shared.requests) do
            if m.receipts[k] then shared.receipts[k]=m.receipts[k]
            elseif not m.requests[k] and type(r)=="table" and copper(r.seen) and time()-r.seen<=30*86400 then m.requests[k]=r end
        end
    end
    for k,r in pairs(m.requests) do
        if type(r)=="table" and not m.receipts[k] and refOK(r.id) and copper(r.amount) and r.amount>0 and fullIdentity(r.payer)==r.payer and copper(r.seen) and time()-r.seen<=30*86400 then
            -- Do not manually credit a letter still in the inbox.
            local present=letterHasMoney({receipt=r})
            if present==false then rows[#rows+1]=r end
        end
    end
    table.sort(rows,function(a,b) return receiptKey(a.payer,a.id)<receiptKey(b.payer,b.id) end)
    return rows
end
local function refreshMailPanel()
    local p=mailPanel
    if not p then return end
    local m=mailDB()
    if not visibleFrame(MailFrame) or not m or (not m.enabled and not m.invoice) then p:Hide(); return end
    p:Show()
    local i=m.invoice
    local banker=not i and isBanker(m)
    local mode=i and i.id or (banker and "banker" or "payer")
    if p.mode~=mode then
        if p.mode and p.mode~="payer" then p.note:SetText("") end
        p.mode=mode
    end
    local bank=configuredBank(m)
    local blocked=restricted() or not A:IsMailInteractionActive()
    p.main:SetShown(not banker); p.cancel:SetShown(not banker and i~=nil)
    p.openSend:SetShown(not banker and i~=nil); p.openSend:SetEnabled(not blocked)
    p.next:SetShown(not not banker); p.collect:SetShown(not not banker)
    p.recoveryInfo:SetShown(not not banker); p.recoveryNext:SetShown(not not banker); p.recoveryAccept:SetShown(not not banker)
    p:SetHeight(banker and 490 or 390)
    p.note:SetShown(not banker)
    p.recipient:SetShown(i~=nil); p.subject:SetShown(i~=nil)
    p.recLabel:SetShown(i~=nil); p.subLabel:SetShown(i~=nil)
    if banker then
        local rows=eligibleReceipts(m)
        local pos=math.min(math.max(selectedPage or 1,1),math.max(1,#rows))
        selectedPage=pos
        local r=rows[pos]
        -- Keep a displayed snapshot. The click handler checks it again.
        selectedReceipt=r
        p.info:SetText(r and (GT_MAIL_LETTER..pos.." / "..#rows.."\n"..r.payer.."\n"..moneyText(r.amount).."\n"..r.id) or (inboxCount()==0 and GT_MAIL_EMPTY_INBOX or GT_MAIL_NO_ELIGIBLE_PANEL))
        p.next:SetEnabled(#rows>1 and not blocked)
        p.collect:SetEnabled(r~=nil and not blocked and not mailTake and not pending and not scheduled)
        p.cancel:Hide()
        local recovery=recoveryRows(m)
        recoveryPage=math.min(math.max(recoveryPage or 1,1),math.max(1,#recovery))
        recoverySelected=recovery[recoveryPage]
        local rr=recoverySelected
        local rk=rr and receiptKey(rr.payer,rr.id)..":"..rr.amount
        if recoveryConfirm~=rk then recoveryConfirm=nil end
        p.recoveryInfo:SetText(rr and (GT_MAIL_RECOVERY_TITLE.." "..recoveryPage.." / "..#recovery.."\n"..rr.payer.." | "..moneyText(rr.amount).."\n"..rr.id.."\n"..GT_MAIL_RECOVERY_WARNING) or GT_MAIL_RECOVERY_EMPTY)
        p.recoveryNext:SetEnabled(#recovery>1 and not blocked)
        p.recoveryAccept:SetText(recoveryConfirm and GT_MAIL_RECOVERY_CONFIRM or GT_MAIL_RECOVERY_BUTTON)
        p.recoveryAccept:SetEnabled(rr~=nil and not blocked and not mailTake and not pending and not scheduled)
    else
        selectedReceipt=nil
        if i then
            p.info:SetText(GT_MAIL_RESERVED..moneyText(i.amount).."\n"..GT_MAIL_SEND_UNVERIFIED)
            p.recipient.gtCopy=i.bank; p.subject.gtCopy=i.id
            if p.recipient:GetText()~=i.bank then p.recipient:SetText(i.bank) end
            if p.subject:GetText()~=i.id then p.subject:SetText(i.id) end
            p.main:SetText(GT_MAIL_REQUEST_CONFIRM)
            p.main:SetEnabled(not blocked)
            if cancelRef~=i.id then p.cancel:SetText(GT_MAIL_CANCEL_BUTTON) end
            p.cancel:SetEnabled(not blocked)
        else
            cancelRef=nil
            p.info:SetText(GT_MAIL_OUTSTANDING..moneyText(math.max(0,math.floor(A:GetTax()))).."\n"..GT_MAIL_BANKER..(bank or GT_MAIL_NOT_CONFIGURED))
            p.main:SetText(GT_MAIL_PAY_BUTTON)
            p.main:SetEnabled(bank~=nil and not blocked and A:GetTax()>=1 and not pending and not scheduled)
        end
    end
end
local function buildMailPanel()
    if mailPanel or not MailFrame or InCombatLockdown() then return end
    local p=CreateFrame("Frame","GuildGoldTaxMailboxPanel",MailFrame,"BackdropTemplate")
    p:SetSize(304,390); p:SetPoint("TOPLEFT",MailFrame,"TOPRIGHT",8,0)
    p:SetFrameStrata("DIALOG"); p:SetClampedToScreen(true)
    p:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=14,insets={left=3,right=3,top=3,bottom=3}})
    p:SetBackdropColor(.045,.065,.09,.97); p:SetBackdropBorderColor(.85,.55,.18,1)
    local function label(y,template)
        local t=p:CreateFontString(nil,"OVERLAY",template or "GameFontHighlightSmall")
        t:SetPoint("TOPLEFT",14,y); t:SetWidth(276); t:SetJustifyH("LEFT"); t:SetWordWrap(true); return t
    end
    local title=label(-13,"GameFontNormalLarge"); title:SetText("GuildGoldTax")
    p.info=label(-39); p.recLabel=label(-113); p.recLabel:SetText(GT_MAIL_COPY_RECIPIENT)
    p.subLabel=label(-156); p.subLabel:SetText(GT_MAIL_COPY_SUBJECT)
    local function copyField(y)
        local e=CreateFrame("EditBox",nil,p,"InputBoxTemplate")
        e:SetSize(266,20); e:SetPoint("TOPLEFT",19,y); e:SetAutoFocus(false)
        e:SetMaxLetters(128)
        e:SetScript("OnTextChanged",function(self,userInput)
            if userInput and self.gtCopy and self:GetText()~=self.gtCopy then self:SetText(self.gtCopy); self:HighlightText() end
        end)
        e:SetScript("OnEditFocusGained",function(self) self:HighlightText() end)
        e:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
        e:SetScript("OnEnterPressed",function(self) self:ClearFocus() end)
        return e
    end
    p.recipient=copyField(-131); p.subject=copyField(-174)
    p.note=label(-303); p.note:SetTextColor(.95,.78,.42)
    local function button(y,text,callback)
        local b=CreateFrame("Button",nil,p,"UIPanelButtonTemplate")
        b:SetSize(276,24); b:SetPoint("TOPLEFT",14,y); b:SetText(text); b:SetScript("OnClick",callback); return b
    end
    p.openSend=button(-201,GT_MAIL_OPEN_SEND_FORM,function()
        local m=mailDB()
        if not m or not m.invoice or restricted() then return end
        local ok,opened=pcall(openNativeSendTab)
        panelStatus(ok and opened and GT_MAIL_SEND_UNVERIFIED or GT_MAIL_FILL_MANUALLY)
    end)
    p.main=button(-233,"",function()
        local m=mailDB(); if not m or restricted() or not visibleFrame(MailFrame) then return end
        if m.invoice then
            A:MailPump(); panelStatus(m.invoice and GT_MAIL_CONFIRM_REQUESTED or GT_MAIL_RECOVERY_PAYMENT_DONE)
        else
            A:OnMailCommand()
            if m.invoice then
                local ok,filled=pcall(prepareNativeDraft,m.invoice)
                D.mailDraft=ok and filled and "filled" or "manual"
                panelStatus(ok and filled and GT_MAIL_CHECK_SEND or GT_MAIL_FILL_MANUALLY)
            end
        end
        refreshMailPanel()
    end)
    p.cancel=button(-265,"",function()
        local m=mailDB(); local i=m and m.invoice
        if not i or restricted() or not visibleFrame(MailFrame) then return end
        if cancelRef~=i.id then
            cancelRef=i.id; p.cancel:SetText(GT_MAIL_CANCEL_CONFIRM)
            panelStatus(GT_MAIL_CANCEL_PANEL_WARNING)
        else
            A:OnMailCancelCommand("CONFIRM"); cancelRef=nil
            p.mode="payer"
            panelStatus(GT_MAIL_CANCEL_PANEL_DONE)
        end
        refreshMailPanel()
    end)
    p.next=button(-173,GT_MAIL_NEXT,function()
        local m=mailDB(); if not m or not isBanker(m) or restricted() then return end
        local n=#eligibleReceipts(m); if n>0 then selectedPage=(selectedPage or 1)%n+1 end
        refreshMailPanel()
    end)
    p.collect=button(-199,GT_MAIL_COLLECT_CONFIRM,function()
        local r=selectedReceipt; local m=mailDB()
        if not r or not m or not isBanker(m) or restricted() or not visibleFrame(MailFrame) then return end
        local current=inboxEntry(r.index)
        if not current or current.payer~=r.payer or current.id~=r.id or current.amount~=r.amount then
            panelStatus(GT_MAIL_INBOX_CHANGED); refreshMailPanel(); return
        end
        A:OnMailCollectCommand(tostring(r.index),r.id)
        panelStatus(GT_MAIL_WAIT_NEXT)
        refreshMailPanel()
    end)
    p.recoveryInfo=label(-250)
    p.recoveryNext=button(-402,GT_MAIL_NEXT,function()
        local m=mailDB(); if not m or not isBanker(m) then return end
        local n=#recoveryRows(m); if n>0 then recoveryPage=(recoveryPage or 1)%n+1 end
        recoveryConfirm=nil; refreshMailPanel()
    end)
    p.recoveryAccept=button(-434,GT_MAIL_RECOVERY_BUTTON,function()
        local m=mailDB(); local r=recoverySelected
        if not m or not r or not isBanker(m) or restricted() or not A:IsMailInteractionActive() or mailTake or pending or scheduled then return end
        local k=receiptKey(r.payer,r.id); local actual=m.requests[k]
        if actual~=r or m.receipts[k] or fullIdentity(r.payer)~=r.payer or letterHasMoney({receipt=r})~=false then recoveryConfirm=nil; refreshMailPanel(); return end
        local token=k..":"..r.amount
        if recoveryConfirm~=token then recoveryConfirm=token; refreshMailPanel(); return end
        recoveryConfirm=nil; D.mailRecovered=(D.mailRecovered or 0)+1
        saveReceipt(m,{payer=r.payer,id=r.id,amount=r.amount},true)
        refreshMailPanel()
    end)
    -- No hooks on Blizzard's protected send or collection buttons.
    p:Hide(); mailPanel=p
end
local function updateMailbox()
    if not visibleFrame(MailFrame) then
        if mailPanel then mailPanel:Hide() end
        selectedPage,selectedReceipt,cancelRef=nil,nil,nil
        recoveryPage,recoverySelected,recoveryConfirm=nil,nil,nil
        nativeSnapshot=nil
        return
    end
    if InCombatLockdown() then if mailPanel then mailPanel:Hide() end; return end
    local m=mailDB()
    if not m or (not m.enabled and not m.invoice) then if mailPanel then mailPanel:Hide() end; return end
    buildMailPanel(); refreshMailPanel()
end
-- MailFrame may be load-on-demand. Events and a lightweight visible-only
-- refresh handle late frame creation and guild roster readiness without relog.
local mailboxEvents=CreateFrame("Frame")
for _,event in ipairs({"MAIL_SHOW","MAIL_CLOSED","MAIL_INBOX_UPDATE","MAIL_SEND_SUCCESS","MAIL_FAILED","PLAYER_REGEN_ENABLED"}) do mailboxEvents:RegisterEvent(event) end
mailboxEvents:SetScript("OnEvent",function(_,event)
    if event=="MAIL_INBOX_UPDATE" and mailTake and checkMailTake(mailTake) then finishMailTake(mailTake) end
    if event=="MAIL_SEND_SUCCESS" then D.mailSendEvents=(D.mailSendEvents or 0)+1
    elseif event=="MAIL_FAILED" then D.mailFailEvents=(D.mailFailEvents or 0)+1 end
    if event=="MAIL_CLOSED" then
        if mailPanel then mailPanel:Hide(); mailPanel.note:SetText("") end
        selectedPage,selectedReceipt,cancelRef=nil,nil,nil
        recoveryPage,recoverySelected,recoveryConfirm=nil,nil,nil
        nativeSnapshot=nil
    else
        if event=="MAIL_SHOW" then A:MailPump() end
        C_Timer.After(0,updateMailbox)
    end
end)
C_Timer.NewTicker(.5,function()
    if visibleFrame(MailFrame) or (mailPanel and mailPanel:IsShown()) then updateMailbox() end
end)

function A:MailDiagnostics()
    local m=mailDB()
    say("Mail draft="..tostring(D.mailDraft or "unknown").." | sendEvents(all mail)="..tostring(D.mailSendEvents or 0).." | failEvents(all mail)="..tostring(D.mailFailEvents or 0).." | inboxLoaded="..tostring(inboxCount()).." | banker="..tostring(not not (m and isBanker(m))))
    say("Mail nativeHook="..tostring(D.mailNativeHook).." | native="..tostring(D.mailNative or 0).." | recovered="..tostring(D.mailRecovered or 0).." | requests="..tostring(m and (function() local n=0; for _ in pairs(m.requests) do n=n+1 end; return n end)() or 0))
    say("Mail enabled="..tostring(m and not not m.enabled or false).." | invoice="..tostring(m and m.invoice~=nil or false).." | collected="..tostring(D.mailCollected or 0).." | paid="..tostring(D.mailPaid or 0).." | rejected="..tostring(D.mailRejected or 0))
end
A.commands.mail="OnMailCommand"
A.commands.mailcancel="OnMailCancelCommand"
A.commands.mailinbox="OnMailInboxCommand"
A.commands.mailcollect="OnMailCollectCommand"
if GildenSteuerSettings and GildenSteuerSettings.AceConfig then
    local args=GildenSteuerSettings.AceConfig.args
    args.gt171MailHeader={type="header",order=160,name=GT_MAIL_SETTINGS_TITLE}
    args.gt171MailEnabled={type="toggle",order=161,width="full",name=GT_MAIL_SETTINGS_ENABLED,
        desc=GT_MAIL_SETTINGS_ENABLED_DESC,
        get=function() local m=mailDB(); return m and not not m.enabled or false end,
        set=function(_,v) local m=mailDB(); if m then m.enabled=v end end,
        disabled=function() return not available() end}
    args.gt171MailBank={type="input",order=162,width="full",name=GT_MAIL_SETTINGS_BANKER,
        desc=GT_MAIL_SETTINGS_BANKER_DESC,
        get=function() local m=mailDB(); return m and m.bank or "" end,
        set=function(_,v) local m=mailDB(); if m then m.bank=v end end,
        validate=function(_,v) if v=="" or (#v<=100 and v:match("^[^%-\t\r\n]+%-.+$")) then return true end; return GT_MAIL_SETTINGS_BANKER_VALIDATION end,
        disabled=function() return not available() end}
    args.gt171MailHelp={type="description",order=163,width="full",name=GT_MAIL_SETTINGS_HELP}
    args.gt171MailStart={type="execute",order=164,width="full",name=GT_MAIL_SETTINGS_PREPARE,func=function() A:OnMailCommand() end,disabled=function() return not available() end}
    args.gt171MailInbox={type="execute",order=165,width="full",name=GT_MAIL_SETTINGS_INBOX,func=function() A:OnMailInboxCommand() end,disabled=function() return not available() end}
end

-- Diagnostics and opt-in guild chat. No account or character identifiers in output.
function A:OnDiagnosticCommand()
    local ver,build=GetBuildInfo()
    say("GuildGoldTax " .. VERSION .. " | WoW "..tostring(ver).." ("..tostring(build)..")")
    say("Ready="..tostring(not not available()).." | bank="..D.lastBank.." | opens="..D.opens.." | calls="..D.calls.." | moneyEvents="..D.moneyEvents)
    say("Hooks: legacy="..tostring(D.legacyHook).." modern="..tostring(D.modernHook).." | lastDelta="..D.lastDelta.." | payment="..D.lastPayment)
    say("Confirmed="..D.confirmed.." | unconfirmed="..D.unconfirmed.." | sent="..D.sent.." | received="..D.received.." | applied="..D.applied.." | refused="..D.refused.." | sendResult="..D.lastSend)
    say("RealmFlag="..tostring(flag("AreOutgoingAddonChatMessagesRestricted")).." | ChatLockdown="..tostring(flag("InChatMessagingLockdown")).." | combat="..tostring(InCombatLockdown()))
    say("Attempts="..tostring(D.attempted or 0).." | block="..restrictionReason().." | queue="..#(self.outgoingQueue or {}))
    say("direct="..tostring(self.db.profile.direct).." | autopay="..tostring(self.db.profile.autopay).." | announce="..tostring(not not self.db.profile.gt168Announce).." | logging="..tostring(self.db.profile.logging))
    say("Announcement API="..tostring(D.announceResult or "not attempted"))
    say("Owner rejected="..tostring(D.ownerRejected or 0).." | Offline relay=disabled")
    if self.MailDiagnostics then self:MailDiagnostics() end
    if self.Finance and self.Finance.Diagnostics then self.Finance:Diagnostics() end
    say("Prefix="..PREFIX.." | mailActive="..tostring(self:IsMailInteractionActive()).." | ignoreMail="..tostring(self.db.profile.ignoreMailIncome).." | incomeEvents="..D.incomeEvents.." | mailActiveEvents="..D.mailActiveEvents)
    local registered = "unknown"
    if C_ChatInfo and C_ChatInfo.IsAddonMessagePrefixRegistered then
        local ok, value = pcall(C_ChatInfo.IsAddonMessagePrefixRegistered, PREFIX)
        if ok and public(value) then registered=tostring(value) end
    end
    say("Prefix registered="..registered.." | Commands: /ggtax sync | /ggtax diagnose | /ggtax debug | /ggtax mail")
end
function A:OnDebug168Command()
    self.db.profile.debug=not self.db.profile.debug
    say("Debug: "..(self.db.profile.debug and "ON" or "OFF"))
end
A.commands.diagnose="OnDiagnosticCommand"
A.commands.debug="OnDebug168Command"
if GildenSteuerSettings and GildenSteuerSettings.AceConfig then
    GildenSteuerSettings.AceConfig.args.gt168Announce={type="toggle",order=203,width="full",descStyle="inline",
        name=GT_ANNOUNCE_SETTING,
        desc=GT_ANNOUNCE_DESC,
        get=function() return not not A.db.profile.gt168Announce end,
        set=function(_,value) A.db.profile.gt168Announce=value end}
    GildenSteuerSettings.AceConfig.args.mailAnnouncementMode={type="select",order=204,width="full",descStyle="inline",
        name=GT_MAIL_ANNOUNCE_MODE, desc=GT_MAIL_ANNOUNCE_MODE_DESC,
        values={payer=GT_MAIL_ANNOUNCE_PAYER,banker=GT_MAIL_ANNOUNCE_BANKER,off=GT_MAIL_ANNOUNCE_OFF},
        sorting={"payer","banker","off"},
        get=function() return A.db.profile.mailAnnouncementMode or "payer" end,
        set=function(_,value) if value=="payer" or value=="banker" or value=="off" then A.db.profile.mailAnnouncementMode=value end end}
end

-- Distinct commands/prefix: other guild-tax addons also use /gt.
-- The core registers the new prefix before this compatibility layer loads.
local loadedFrame=CreateFrame("Frame")
loadedFrame:RegisterEvent("PLAYER_LOGIN")
loadedFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
loadedFrame:SetScript("OnEvent",function(frame,event)
    if event=="PLAYER_ENTERING_WORLD" then
        C_Timer.After(1,function() A.QueueIteration() end)
        return
    end
    frame:UnregisterEvent("PLAYER_LOGIN")
    say(string.format(GT_LOADED, VERSION))
end)
