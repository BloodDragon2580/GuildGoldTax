-- Shared manual ledger: only the current guild master commits entries and grants ranks.
-- Transport uses the existing restricted GuildGoldTax channel, not a relay.
local A,F=GildenSteuer,GildenSteuer.Finance
local MAX, LIMIT, NOTE=10000,99999999999,70
local function public(v) return not (issecretvalue and issecretvalue(v)) end
local function integer(v,lo,hi) return public(v) and type(v)=="number" and v==math.floor(v) and v>=lo and v<=hi end
local function text(v,n) return public(v) and type(v)=="string" and #v>0 and #v<=n and not v:find("[%c|]") end
local function norm(v) return v:gsub("%s",""):lower() end
local function identity(v) return text(v,64) and v:find("-",1,true) and norm(v) or nil end
local function now() return GetTime() end
local checkBook
local checked=setmetatable({}, {__mode="k"})
function F:Scope()
    if not A.db or not A.isReady or not A.guildId or not IsInGuild() or not C_Club or not C_Club.GetGuildClubId then return end
    local ok,id=pcall(C_Club.GetGuildClubId)
    if not ok or not public(id) or (type(id)~="string" and type(id)~="number") then return end
    if type(id)=="number" then
        if not integer(id,1,9007199254740991) then return end
        id=string.format("%.0f",id)
    end
    if not id:match("^%d+$") or #id>24 or id=="0" then return end
    return id
end
-- Require a complete roster, unique full names, and a single rank-zero leader.
function F:Roster()
    local scope=self:Scope(); if not scope then return end
    local count=GetNumGuildMembers()
    if not integer(count,1,10000) then return end
    local members,ranks,leader={}, {},nil
    for i=1,count do
        local name,rank,index,_,_,_,_,_,online=GetGuildRosterInfo(i)
        local k=identity(name)
        if not k or members[k] or not text(rank,100) or not integer(index,0,9) then return end
        if ranks[index] and ranks[index]~=rank then return end
        ranks[index]=rank
        local m={key=k,name=name,rank=rank,index=index,online=public(online) and online==true}
        members[k]=m
        if index==0 then if leader then return end; leader=m end
    end
    local name,realm=UnitFullName("player")
    if not text(name,64) then return end
    if not public(realm) then return end
    if not realm or realm=="" then realm=GetNormalizedRealmName and GetNormalizedRealmName() or GetRealmName() end
    if not text(realm,64) then return end
    local me=members[identity(name.."-"..realm) or ""]
    local guild,rank,index=GetGuildInfo("player")
    if not leader or not me or not public(guild) or not public(rank) or not public(index) or guild~=A.guildName or rank~=me.rank or index~=me.index then return end
    return {scope=scope,members=members,ranks=ranks,leader=leader,me=me,master=me.key==leader.key}
end
-- Global storage allows a shared cache across characters/realms on one client.
function F:SharedBook(r,create)
    if not r or not A.db.global then return end
    local global=A.db.global
    if global.financeShared179==nil and create then global.financeShared179={} end
    if type(global.financeShared179)~="table" then return end
    local b=global.financeShared179[r.scope]
    if b==nil and create then
        b={owner=r.leader.key,entries={},grants={},rev=0,pending={},serial=0}
        global.financeShared179[r.scope]=b
    end
    if type(b)~="table" or type(b.entries)~="table" or type(b.grants)~="table" or type(b.pending)~="table" then return end
    if not checked[b] then
        checked[b]=true
        if checkBook and not checkBook(self,b) then b.conflict=true end
    end
    return b
end
function F:GetBook(create)
    local r=self:Roster(); return self:SharedBook(r,create and r and r.master)
end
function F:GetArchive()
    if not self:Scope() then return end
    local b=A:GetGuildDB().financeLedger
    if type(b)=="table" and type(b.entries)=="table" then return b end
end
local function bit(mask,i) return math.floor(mask/2^i)%2==1 end
local function maskFor(b,r)
    local mask=1
    for i=1,9 do if r.ranks[i] and b.grants[i]==r.ranks[i] then mask=mask+2^i end end
    return mask
end
local function tip(b) local e=b.entries[#b.entries]; return e and e.hash or 0 end
-- A non-cryptographic checksum detects missing/divergent cache entries; trust
-- derives from the authenticated guild sender, not this checksum.
local function hash(prev,e)
    local s=table.concat({e.id,e.kind,e.amount,e.note,e.author,e.timestamp,e.reverses or 0,e.token},"\t")
    for i=1,#s do prev=(prev*131+s:byte(i))%2147483647 end
    return prev
end
local function same(a,b) return a and b and a.id==b.id and a.kind==b.kind and a.amount==b.amount and a.note==b.note and a.author==b.author and a.timestamp==b.timestamp and a.reverses==b.reverses and a.token==b.token and a.hash==b.hash end
local function tokenOK(t) return text(t,32) and t:match("^[%d%-]+$")~=nil end
checkBook=function(F,b)
    if not identity(b.owner) or not integer(b.rev,0,2147483646) or F:Summarize(b).errors>0 then return false end
    local prev,seen=0,{}
    for i,e in ipairs(b.entries) do
        if not identity(e.author) or not text(e.note,NOTE) or not tokenOK(e.token) or not integer(e.hash,0,2147483646) then return false end
        local key=identity(e.author)..":"..e.token
        if seen[key] or e.hash~=hash(prev,e) then return false end
        seen[key]=true; prev=e.hash
    end
    return true
end
local function grant(b,m) return m.index==0 or b.grants[m.index]==m.rank end
local queue,queuedScope={},nil
local lastQ,lastHello,lastSend,lastProposal=0,0,0,0
local qSeen={}
local live=nil
local function scope(r)
    local k=r.scope..":"..r.leader.key..":"..r.me.key
    if queuedScope~=k then queuedScope=k; queue={}; qSeen={}; live=nil; lastQ=0; lastHello=0; lastProposal=0 end
end
local function enqueue(d)
    local key=table.concat(d,"\t")
    if #key>255 then return false end
    for _,v in ipairs(queue) do if v.key==key then return true end end
    if d[2]=="C" then for i=#queue,1,-1 do if queue[i].data[2]=="C" then table.remove(queue,i) end end end
    if #queue>=64 then return false end
    queue[#queue+1]={key=key,data=d}; return true
end
local function clearProposal(b,r,token)
    b.pending[r.me.key]=nil
    for i=#queue,1,-1 do local d=queue[i].data; if d[2]=="P" and d[4]==token then table.remove(queue,i) end end
end
local function config(b,r)
    enqueue({"F","C",r.scope,tostring(b.rev),tostring(maskFor(b,r)),tostring(#b.entries),tostring(tip(b))})
end
local function wire(b,r,e)
    if not e then return end
    enqueue({"F","E",r.scope,tostring(e.id),e.kind,tostring(e.amount),tostring(e.timestamp),e.author,tostring(e.reverses or 0),e.token,tostring(e.hash),e.note})
end
local function status(b,r,token,who,reason)
    enqueue({"F","X",r.scope,who,token,reason})
end
function F:Access()
    local r=self:Roster(); if not r then return false,false,GT_FIN_WAIT_ROSTER end
    scope(r)
    local b=self:SharedBook(r,r.master)
    if b and (b.owner~=r.leader.key or b.conflict) then return false,false,GT_FIN_CONFLICT end
    if r.master then return b~=nil,true,b and GT_FIN_MASTER or GT_FIN_LIMIT end
    if b and b.pending[r.me.key] then return false,false,GT_FIN_PENDING end
    if not b or not live or now()-live.at>75 or not r.leader.online then return false,false,GT_FIN_WAIT_MASTER end
    if #b.entries~=live.count or tip(b)~=live.tip then return false,false,GT_FIN_SYNCING end
    if bit(live.mask,r.me.index) then return true,false,GT_FIN_CAN_WRITE end
    return false,false,GT_FIN_READ_ONLY
end
function F:RankOptions()
    local r=self:Roster(); local result={}
    if not r then return result end
    local b=self:SharedBook(r,r.master)
    for i=1,9 do
        local name=r.ranks[i]
        if r.master and GuildControlGetRankName then
            local ok,n=pcall(GuildControlGetRankName,i+1)
            if ok and text(n,100) and (not name or name==n) then name=n end
        end
        if name then result[i]={name=name,enabled=b and b.grants[i]==name or false} end
    end
    return result
end
function F:SetGrant(i,enabled)
    local r=self:Roster(); if not r or not r.master or not integer(i,1,9) then return false end
    scope(r)
    local b=self:SharedBook(r,true); if not b or b.owner~=r.leader.key or b.conflict then return false end
    local ranks=self:RankOptions(); if not ranks[i] then return false end
    b.grants[i]=enabled and ranks[i].name or nil
    b.rev=(tonumber(b.rev) or 0)+1
    config(b,r); return true
end
local function findToken(b,author,token)
    for i=#b.entries,1,-1 do local e=b.entries[i]; if identity(e.author)==identity(author) and e.token==token then return e end end
end
local function validateEntry(F,b,e)
    if not integer(e.id,1,MAX) or e.id~=#b.entries+1 or not integer(e.amount,1,LIMIT) or (e.kind~="income" and e.kind~="expense") or not text(e.note,NOTE) or not identity(e.author) or not tokenOK(e.token) or not integer(e.timestamp,0,4102444800) or not integer(e.hash,0,2147483646) then return false end
    if e.hash~=hash(tip(b),e) or findToken(b,e.author,e.token) then return false end
    if e.reverses then
        if not integer(e.reverses,1,e.id-1) then return false end
        local orig=b.entries[e.reverses]
        if not orig or orig.reverses or orig.amount~=e.amount or orig.kind==e.kind then return false end
        for i=e.reverses+1,#b.entries do if b.entries[i].reverses==e.reverses then return false end end
    end
    return true
end
local function commit(F,b,r,m,kind,amount,note,reverse,token)
    if not r.master or b.owner~=r.leader.key or b.conflict then return nil,"denied" end
    local old=findToken(b,m.name,token)
    if old then wire(b,r,old); config(b,r); return old.id end
    if not grant(b,m) then return nil,"denied" end
    if not tokenOK(token) then return nil,"invalid" end
    local s=F:Summarize(b)
    if s.errors>0 or s.count>=MAX then return nil,"invalid" end
    if reverse then
        local e=s.valid[reverse]
        if not e or e.reverses or s.reversed[reverse] then return nil,"invalid" end
        kind=e.kind=="income" and "expense" or "income"; amount=e.amount
        -- Stable reversal note across client languages; the row also links the original ID.
        note=string.format("#%d",reverse)
    end
    local e={id=s.count+1,kind=kind,amount=amount,note=note,author=m.name,timestamp=time(),reverses=reverse,token=token}
    if not text(note,NOTE) or not integer(amount,1,LIMIT) or (kind~="income" and kind~="expense") then return nil,"invalid" end
    e.hash=hash(tip(b),e)
    if not validateEntry(F,b,e) then return nil,"invalid" end
    b.entries[e.id]=e; wire(b,r,e); config(b,r)
    return e.id
end
local function nextToken(b)
    b.serial=(tonumber(b.serial) or 0)+1
    return string.format("%d-%d-%d",time(),b.serial,math.random(100000,999999))
end
function F:Add(kind,amount,note,expectedGuild,reverse)
    local r=self:Roster(); if not r or r.scope~=expectedGuild then return nil,GT_FIN_NOT_READY end
    local can,master,msg=self:Access(); if not can then return nil,msg end
    local b=self:SharedBook(r,true)
    if not b then return nil,GT_FIN_NOT_READY end
    if not reverse then
        if not text(note,NOTE) or not note:match("%S") then return nil,GT_FIN_NOTE_LIMIT end
        if not integer(amount,1,LIMIT) or (kind~="income" and kind~="expense") then return nil,GT_FIN_INVALID end
    elseif not integer(reverse,1,#b.entries) then return nil,GT_FIN_INVALID end
    local token=nextToken(b)
    if master then
        local id=commit(self,b,r,r.me,kind,amount,note,reverse,token)
        return id,id and GT_FIN_SAVED or GT_FIN_INVALID
    end
    local p={token=token,kind=reverse and "reverse" or kind,amount=reverse or amount,note=reverse and "-" or note}
    b.pending[r.me.key]=p; lastProposal=0
    return true,GT_FIN_PENDING
end
function F:Reverse(id,expectedGuild) return self:Add(nil,nil,nil,expectedGuild,id) end
function F:Receive(d,from)
    local r=self:Roster(); if not r or d[3]~=r.scope then return end
    scope(r)
    local member=r.members[identity(from) or ""]; if not member or member.key==r.me.key then return end
    local op=d[2]
    if r.master then
        local b=self:SharedBook(r,true); if not b or b.owner~=r.leader.key or b.conflict then return end
        if op=="Q" and #d==4 then
            local n=tonumber(d[4]); if not integer(n,1,MAX+1) then return end
            if qSeen[member.key] and now()-qSeen[member.key]<3 then return end
            qSeen[member.key]=now(); config(b,r); wire(b,r,b.entries[n])
        elseif op=="P" and #d==7 and tokenOK(d[4]) then
            local v=tonumber(d[6]); local rev=d[5]=="reverse" and v or nil
            if rev and not integer(rev,1,MAX) then return end
            local id,reason=commit(self,b,r,member,d[5],v,d[7],rev,d[4])
            if not id then status(b,r,d[4],member.key,reason) end
        end
        return
    end
    -- Only the actual leader's Blizzard-supplied identity can publish the book.
    if member.key~=r.leader.key then return end
    local b=self:SharedBook(r,true); if not b or b.owner~=r.leader.key or b.conflict then return end
    if op=="C" and #d==7 then
        local rev,mask,count,h=tonumber(d[4]),tonumber(d[5]),tonumber(d[6]),tonumber(d[7])
        if not integer(rev,0,2147483646) or not integer(mask,1,1023) or not bit(mask,0) or not integer(count,0,MAX) or not integer(h,0,2147483646) then return end
        if rev<(b.rev or 0) or count<#b.entries or (count==#b.entries and h~=tip(b)) then b.conflict=true; return end
        b.rev=rev; live={mask=mask,count=count,tip=h,at=now()}
    elseif op=="E" and #d==12 then
        local n,amount,stamp,rev,h=tonumber(d[4]),tonumber(d[6]),tonumber(d[7]),tonumber(d[9]),tonumber(d[11])
        if not integer(n,1,MAX) or not integer(rev,0,MAX) then return end
        local e={id=n,kind=d[5],amount=amount,timestamp=stamp,author=d[8],reverses=rev~=0 and rev or nil,token=d[10],hash=h,note=d[12]}
        if n<=#b.entries then
            if not same(b.entries[n],e) then b.conflict=true; return end
            local p=b.pending[r.me.key]
            if p and identity(e.author)==r.me.key and p.token==e.token then clearProposal(b,r,p.token); A:Print(GT_FIN_SAVED) end
            return
        end
        if n~=#b.entries+1 then return end -- request the gap again
        if not validateEntry(self,b,e) then b.conflict=true; return end
        b.entries[n]=e
        local p=b.pending[r.me.key]
        if p and identity(e.author)==r.me.key and p.token==e.token then clearProposal(b,r,p.token); A:Print(GT_FIN_SAVED) end
        if live and n>live.count then live=nil end
    elseif op=="X" and #d==6 and d[4]==r.me.key then
        local p=b.pending[r.me.key]
        if p and p.token==d[5] and (d[6]=="denied" or d[6]=="invalid") then clearProposal(b,r,p.token); A:Print(GT_FIN_REJECTED) end
    end
end
function F:Tick()
    local r=self:Roster(); if not r then return end
    scope(r)
    local b=self:SharedBook(r,r.master)
    if b and (b.owner~=r.leader.key or b.conflict) then return end
    local t=now()
    if r.master then
        if b and (lastHello==0 or t-lastHello>=30) then config(b,r); lastHello=t end
    else
        local missing=live and b and #b.entries<live.count
        local need=not live or not b or t-live.at>75 or missing
        if r.leader.online and need and (lastQ==0 or t-lastQ>=(missing and 5 or 20)) then
            enqueue({"F","Q",r.scope,tostring(b and #b.entries+1 or 1)}); lastQ=t
        end
        local p=b and b.pending[r.me.key]
        if p and findToken(b,r.me.name,p.token) then clearProposal(b,r,p.token); p=nil; A:Print(GT_FIN_SAVED) end
        if p and r.leader.online and (lastProposal==0 or t-lastProposal>=15) then
            enqueue({"F","P",r.scope,p.token,p.kind,tostring(p.amount),p.note}); lastProposal=t
        end
    end
    if #queue==0 or t-lastSend<3 then return end
    -- Reuse the same native transport and its combat/chat-lockdown checks.
    local ok=A:SendData(queue[1].data); lastSend=t
    if ok==true or ok==nil then table.remove(queue,1) end
end
function F:RequestSync()
    local r=self:Roster(); if not r then return end
    scope(r)
    lastQ=0; lastHello=0
    if not r.master then
        local b=self:SharedBook(r,false)
        enqueue({"F","Q",r.scope,tostring(b and #b.entries+1 or 1)})
        lastQ=now()
    end
    self:Tick()
end
function F:Diagnostics()
    local r=self:Roster()
    local b=r and self:SharedBook(r,false)
    local can,master=self:Access()
    A:Print("Finance roster="..tostring(r~=nil).." | master="..tostring(master).." | canWrite="..tostring(can).." | leaderOnline="..tostring(r and r.leader.online or false).." | entries="..tostring(b and #b.entries or 0).." | conflict="..tostring(b and (b.conflict or b.owner~=r.leader.key) or false).." | pending="..tostring(b and b.pending[r.me.key]~=nil or false).." | queue="..#queue)
end
if GildenSteuerSettings and GildenSteuerSettings.AceConfig then
    local args=GildenSteuerSettings.AceConfig.args
    args.financeHeader179={type="header",name=GT_FIN_TITLE,order=500}
    args.financeRights179={type="execute",name=GT_FIN_RIGHTS,desc=GT_FIN_RIGHTS_INFO,width="full",order=501,
        func=function() F:ShowPage("rights") end}
end
C_Timer.NewTicker(3,function() F:Tick() end)
