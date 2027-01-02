-- Finance dashboard. FinanceSync.lua provides the authoritative shared ledger.
-- Legacy local records remain accessible as an archive; no gold is moved.
local A = GildenSteuer
local F = {}
A.Finance = F
local LIMIT, MAX_ROWS = 99999999999, 10000
local function validAmount(n)
    return type(n)=="number" and n==math.floor(n) and n>0 and n<=LIMIT
end
local function clean(s)
    if type(s)~="string" then return "" end
    return (s:gsub("[%c|]", " "):match("^%s*(.-)%s*$"))
end
local function context()
    if F.Scope then return F:Scope() end
end
function F:ParseAmount(g,s,c)
    local function part(x)
        x=tostring(x or "")
        if x=="" then return 0 end
        if not x:match("^%d+$") or #x>10 then return nil end
        return tonumber(x)
    end
    g,s,c=part(g),part(s),part(c)
    if not g or not s or not c or s>99 or c>99 then return end
    local n=g*10000+s*100+c
    if validAmount(n) then return n end
end
-- Entries are append-only. A correction is an opposite entry linked to the
-- original ID, not a deletion. IDs are local to the current guild book.
function F:Summarize(book)
    local income,expense,errors=0,0,0
    local reversed,valid={},{}
    local entries=book and book.entries or {}
    local count,highest=0,0
    for k in pairs(entries) do
        if type(k)=="number" and k==math.floor(k) and k>=1 and k<=MAX_ROWS then
            count=count+1; highest=math.max(highest,k)
        else errors=errors+1 end
    end
    if count~=highest then errors=errors+1 end
    for i=1,highest do
        local e=entries[i]
        local ok=type(e)=="table" and e.id==i and validAmount(e.amount)
            and (e.kind=="income" or e.kind=="expense") and type(e.note)=="string"
            and type(e.author)=="string" and type(e.timestamp)=="number" and e.timestamp>=0
            and e.timestamp<=4102444800 and e.timestamp==math.floor(e.timestamp)
        if ok and e.reverses~=nil then
            local original=valid[e.reverses]
            ok=type(e.reverses)=="number" and original and not original.reverses
                and not reversed[e.reverses] and original.kind~=e.kind and original.amount==e.amount
            if ok then reversed[e.reverses]=i end
        end
        if ok then
            valid[i]=e
            -- Count effective entries only; reversals cancel the original category.
            if e.reverses then
                local original=valid[e.reverses]
                if original.kind=="income" then income=income-original.amount else expense=expense-original.amount end
            elseif e.kind=="income" then income=income+e.amount else expense=expense+e.amount end
        else errors=errors+1 end
    end
    return {income=income,expense=expense,net=income-expense,errors=errors,reversed=reversed,valid=valid,count=highest}
end
-- Known lifetime contributions are a separate informational figure, not cash
-- in the bank and not automatically booked. Count current roster only.
function F:KnownContributions()
    if not context() or type(A.numberMembers)~="number" or A.numberMembers<1 then return end
    local h,st=A:GetHistoryDB(),A:GetStatusDB()
    local total,count,seen=0,0,{}
    for i=1,A.numberMembers do
        local full=GetGuildRosterInfo(i)
        if (issecretvalue and issecretvalue(full)) or type(full)~="string" then return end
        local key=Ambiguate(full,"guild")
        if key and not seen[key] then
            seen[key]=true
            local status=st[key]
            if key==A.playerName or (type(status)=="table" and type(status.version)=="string" and status.version~="") then
                local n=h[key] and h[key].total
                if type(n)=="number" and n>=0 and n<9007199254740992 and n==math.floor(n) then total=total+n end
                count=count+1
            end
        end
    end
    return total,count
end
local function money(v)
    local sign=v<0 and "-" or ""
    v=math.abs(v)
    return sign..string.format("%s|TInterface\\MoneyFrame\\UI-GoldIcon:13:13|t %02d|TInterface\\MoneyFrame\\UI-SilverIcon:13:13|t %02d|TInterface\\MoneyFrame\\UI-CopperIcon:13:13|t",tostring(math.floor(v/10000)),math.floor(v%10000/100),v%100)
end
local function label(parent,text,x,y,w,h,template)
    local f=parent:CreateFontString(nil,"OVERLAY",template or "GameFontHighlightSmall")
    f:SetPoint("TOPLEFT",x,y); f:SetSize(w,h or 22); f:SetJustifyH("LEFT"); f:SetText(text or "")
    return f
end
local function button(parent,text,x,y,w,callback)
    local b=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate")
    b:SetSize(w,26); b:SetPoint("TOPLEFT",x,y); b:SetText(text); b:SetScript("OnClick",callback)
    return b
end
local function edit(parent,x,y,w,max)
    local e=CreateFrame("EditBox",nil,parent,"InputBoxTemplate")
    e:SetSize(w,26); e:SetPoint("TOPLEFT",x,y); e:SetAutoFocus(false); e:SetMaxLetters(max)
    e:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    return e
end
local function backdrop(frame,r,g,b,a)
    local t=frame:CreateTexture(nil,"BACKGROUND"); t:SetAllPoints(); t:SetColorTexture(r,g,b,a)
end
function F:Create()
    if self.frame then return end
    local f=CreateFrame("Frame","GuildGoldTaxFinanceFrame",UIParent,"BackdropTemplate")
    self.frame=f; f:SetSize(760,500); f:SetPoint("CENTER"); f:SetClampedToScreen(true)
    local function fit()
        local w,h=UIParent:GetWidth(),UIParent:GetHeight()
        if w and h and w>40 and h>40 then f:SetScale(math.min(1,(w-32)/760,(h-32)/500)) end
    end
    fit()
    f:SetFrameStrata("DIALOG"); f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",f.StartMoving); f:SetScript("OnDragStop",f.StopMovingOrSizing)
    backdrop(f,.08,.09,.10,.98)
    f:SetBackdrop({edgeFile="Interface\\Buttons\\WHITE8x8",edgeSize=1}); f:SetBackdropBorderColor(0,0,0,1)
    local bar=f:CreateTexture(nil,"ARTWORK"); bar:SetPoint("TOPLEFT"); bar:SetPoint("TOPRIGHT"); bar:SetHeight(36); bar:SetColorTexture(.12,.14,.18,1)
    local title=label(f,GT_FIN_TITLE,12,-4,700,28,"GameFontNormalLarge"); title:SetJustifyH("CENTER"); title:SetTextColor(1,1,1)
    local close=CreateFrame("Button",nil,f,"UIPanelCloseButton"); close:SetPoint("TOPRIGHT",2,2)
    local side=CreateFrame("Frame",nil,f); side:SetPoint("TOPLEFT",10,-46); side:SetSize(144,444); backdrop(side,.12,.14,.18,1)
    self.nav={}
    for i,item in ipairs({{"overview",GT_FIN_OVERVIEW},{"ledger",GT_FIN_LEDGER},{"audit",GT_FIN_AUDIT},{"rights",GT_FIN_RIGHTS},{"archive",GT_FIN_ARCHIVE}}) do
        local page=item[1]
        self.nav[page]=button(side,item[2],4,-6-(i-1)*34,136,function() self:ShowPage(page) end)
    end
    self.guildLabel=label(f,"",166,-42,578,22,"GameFontNormal")
    self.notice=label(f,"",166,-453,578,39)
    self.pages={}
    for _,name in ipairs({"overview","ledger","audit","rights"}) do
        local p=CreateFrame("Frame",nil,f); p:SetPoint("TOPLEFT",166,-69); p:SetSize(582,375); p:Hide(); self.pages[name]=p
    end
    local p=self.pages.overview
    self.summary={}
    for i,item in ipairs({GT_FIN_INCOME,GT_FIN_EXPENSE,GT_FIN_NET,GT_FIN_KNOWN}) do
        local card=CreateFrame("Frame",nil,p); local x=((i-1)%2)*290; local y=-math.floor((i-1)/2)*93
        card:SetPoint("TOPLEFT",x,y); card:SetSize(282,85); backdrop(card,.16,.18,.22,1)
        label(card,item,10,-8,260,23,"GameFontNormal")
        self.summary[i]=label(card,"-",10,-35,260,36,"GameFontHighlightLarge")
    end
    label(p,GT_FIN_LOCAL_INFO,0,-193,565,92)
    button(p,GT_FIN_LEDGER,0,-298,180,function() self:ShowPage("ledger") end)
    button(p,GT_FIN_SYNC_NOW,190,-298,200,function() self:RequestSync(); self:Refresh() end)
    p=self.pages.ledger
    label(p,GT_FIN_NOTE,0,0,568,22,"GameFontNormal")
    self.note=edit(p,6,-23,558,70)
    if self.note.SetMaxBytes then self.note:SetMaxBytes(70) end
    label(p,GT_FIN_GOLD,0,-52,100,20); label(p,GT_FIN_SILVER,112,-52,94,20); label(p,GT_FIN_COPPER,215,-52,94,20)
    self.g=edit(p,6,-74,96,7); self.s=edit(p,118,-74,82,2); self.c=edit(p,221,-74,82,2)
    self.addIncome=button(p,GT_FIN_ADD_INCOME,319,-72,124,function() self:Submit("income") end)
    self.addExpense=button(p,GT_FIN_ADD_EXPENSE,447,-72,124,function() self:Submit("expense") end)
    self.ledgerRows={}
    for i=1,7 do
        local b=CreateFrame("Button",nil,p); b:SetPoint("TOPLEFT",0,-109-(i-1)*30); b:SetSize(575,29)
        backdrop(b,.16,.18,.22,i%2==0 and .7 or .35)
        b.text=label(b,"",4,0,567,29); b:SetScript("OnClick",function() if b.id then self.selected=b.id; self.armed=nil; self:Refresh() end end)
        self.ledgerRows[i]=b
    end
    self.prev=button(p,"<",0,-327,40,function() self.offset=math.max(0,self.offset-7); self.selected=nil; self.armed=nil; self:Refresh() end)
    self.pageText=label(p,"",48,-327,145,26)
    self.next=button(p,">",195,-327,40,function() self.offset=self.offset+7; self.selected=nil; self.armed=nil; self:Refresh() end)
    self.reverse=button(p,GT_FIN_REVERSE,242,-327,329,function()
        if not self.selected then return end
        if self.armed~=self.selected then self.armed=self.selected; self:Refresh(); return end
        local id,err=self:Reverse(self.selected,self.guild); self.armed=nil; self.selected=nil
        self:Refresh(err or (id and GT_FIN_SAVED))
    end)
    p=self.pages.audit
    self.auditStatus=label(p,"",0,0,568,70,"GameFontNormal")
    label(p,GT_FIN_AUDIT_INFO,0,-78,568,85)
    self.auditRows={}
    for i=1,5 do self.auditRows[i]=label(p,"",0,-170-(i-1)*32,568,32) end
    p=self.pages.rights
    label(p,GT_FIN_RIGHTS_INFO,0,0,565,65)
    self.rankChecks={}
    for i=1,9 do
        local index=i
        local cb=CreateFrame("CheckButton",nil,p,"UICheckButtonTemplate")
        cb:SetPoint("TOPLEFT",0,-65-(i-1)*32); cb:SetSize(28,28)
        cb.caption=label(p,"",33,-65-(i-1)*32,530,28)
        cb:SetScript("OnClick",function(c)
            if not self:SetGrant(index,not not c:GetChecked()) then self:Refresh(GT_FIN_READ_ONLY) else self:Refresh() end
        end)
        self.rankChecks[i]=cb
    end
    f:SetScript("OnShow",function() fit(); self:Refresh() end)
    f:SetScript("OnHide",function() self.armed=nil; self.selected=nil end)
    local timer=0
    f:SetScript("OnUpdate",function(_,dt)
        timer=timer+dt; if timer<2 then return end; timer=0
        if context()~=self.guild then f:Hide(); return end
        self:Refresh()
    end)
    if UISpecialFrames then table.insert(UISpecialFrames,"GuildGoldTaxFinanceFrame") end
end
function F:Submit(kind)
    local id,err=self:Add(kind,self:ParseAmount(self.g:GetText(),self.s:GetText(),self.c:GetText()),self.note:GetText(),self.guild)
    if id then
        for _,e in ipairs({self.note,self.g,self.s,self.c}) do e:SetText(""); e:ClearFocus() end
        self.offset=0; self.selected=nil; self.armed=nil
    end
    self:Refresh(err or (id and GT_FIN_SAVED))
end
local function rowText(e,s)
    local kind=e.kind=="income" and GT_FIN_INCOME or GT_FIN_EXPENSE
    local tag=e.reverses and (" [#"..e.reverses.."]") or (s.reversed[e.id] and (" ["..GT_FIN_REVERSED.."]") or "")
    return string.format("#%d  %s  %s  %s%s\n%s  -  %s",e.id,date("%d.%m.%y",e.timestamp),kind,money(e.amount),tag,clean(e.author),clean(e.note))
end
function F:Refresh(message)
    if not self.frame or not self.guild or context()~=self.guild then return end
    local archive=self.page=="archive"
    local book=archive and self:GetArchive() or (not archive and self:GetBook())
    local s=self:Summarize(book)
    local can,master,access=self:Access()
    if archive then can=false end
    self.guildLabel:SetText(clean(A.guildName or self.guild)..(archive and (" - "..GT_FIN_ARCHIVE) or ""))
    local total,count=self:KnownContributions()
    for i,v in ipairs({book and money(s.income) or "-",book and money(s.expense) or "-",book and money(s.net) or "-",total and money(total).." ("..count..")" or "-"}) do self.summary[i]:SetText(v) end
    self.offset=math.min(self.offset or 0,math.max(0,math.floor((s.count-1)/7)*7))
    for i,b in ipairs(self.ledgerRows) do
        local idx=s.count-self.offset-i+1
        local e=s.valid[idx]; b.id=e and e.id or nil
        b.text:SetText(e and rowText(e,s) or (idx>0 and GT_FIN_AUDIT_ERROR or ""))
        if b.id and b.id==self.selected then b.text:SetTextColor(1,.82,.25) else b.text:SetTextColor(.9,.9,.9) end
        if idx>0 then b:Show() else b:Hide() end
    end
    self.pageText:SetText(string.format("%d / %d",math.floor(self.offset/7)+1,math.max(1,math.ceil(s.count/7))))
    self.prev:SetEnabled(self.offset>0); self.next:SetEnabled(self.offset+7<s.count)
    local e=s.valid[self.selected or 0]
    self.reverse:SetEnabled(can and s.errors==0 and e~=nil and not e.reverses and not s.reversed[e.id])
    self.reverse:SetText(self.armed and GT_FIN_CONFIRM_REVERSE or GT_FIN_REVERSE)
    self.addIncome:SetEnabled(can and s.errors==0 and s.count<MAX_ROWS); self.addExpense:SetEnabled(can and s.errors==0 and s.count<MAX_ROWS)
    for _,field in ipairs({self.note,self.g,self.s,self.c}) do if can then field:Enable() else field:Disable() end end
    if self.page=="rights" then
        local ranks=self:RankOptions()
        for i,cb in ipairs(self.rankChecks) do
            local rank=ranks[i]
            cb:SetShown(master and rank~=nil); cb.caption:SetShown(master and rank~=nil)
            if master and rank then cb:SetChecked(rank.enabled); cb.caption:SetText(rank.name) end
        end
    end
    self.auditStatus:SetText(string.format(GT_FIN_AUDIT_STATUS,s.count,s.errors))
    local j=1
    for i=s.count,1,-1 do
        local a=s.valid[i]
        if a and a.reverses and j<=#self.auditRows then self.auditRows[j]:SetText(rowText(a,s)); j=j+1 end
    end
    for i=j,#self.auditRows do self.auditRows[i]:SetText("") end
    if message then self.lastNotice=message; self.noticeUntil=GetTime()+8 end
    local notice=self.noticeUntil and GetTime()<self.noticeUntil and self.lastNotice
    self.notice:SetText(archive and (GT_FIN_ARCHIVE_INFO.." "..GT_FIN_NET..": "..money(s.net)) or (notice or (s.errors>0 and GT_FIN_AUDIT_ERROR or access or "")))
end
function F:ShowPage(page)
    if not context() then A:Print(GT_FIN_NOT_READY); return end
    self:Create()
    if self.guild~=context() then
        self.guild=context(); self.offset=0
        for _,e in ipairs({self.note,self.g,self.s,self.c}) do e:SetText("") end
    end
    self.selected=nil; self.armed=nil; self.page=(self.pages[page] or page=="archive") and page or "overview"; self.offset=0; self.lastNotice=nil; self.noticeUntil=nil
    for k,p in pairs(self.pages) do p:SetShown(k==self.page or (k=="ledger" and self.page=="archive")) end
    for k,b in pairs(self.nav) do b:SetEnabled(k~=self.page) end
    self.frame:Show(); self:Refresh()
end
function A:OnFinanceCommand(page)
    page=type(page)=="string" and page:lower() or "overview"
    if page=="income" or page=="expense" then page="ledger" end
    F:ShowPage(page)
end
A.commands.finance="OnFinanceCommand"
A.commands.dashboard="OnFinanceCommand"
function A:OnLedgerCommand(page) F:ShowPage(page=="audit" and "audit" or "ledger") end
A.commands.ledger="OnLedgerCommand"
