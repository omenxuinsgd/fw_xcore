--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()

I18n = { locales = {}, table = {} }

local currentLocale = 'zh-cn' -- the default language

function I18n.setLocale(newLocale)
	if(newLocale == nil) then
		currentLocale = 'zh-cn'
	else
		currentLocale = newLocale
	end
end

function I18n.t(id)
  local result = I18n.locales[currentLocale][id]
  return result
end

-- 生成token的函数
function I18n.generateToken(length)
    -- 默认token长度为32
    length = length or 32
    -- 可以包含的字符集
    local charset = {} 
    for i = 48,  57 do table.insert(charset, string.char(i)) end -- 0-9
    for i = 65,  90 do table.insert(charset, string.char(i)) end -- A-Z
    for i = 97, 122 do table.insert(charset, string.char(i)) end -- a-z
    -- 生成token
    local token = ''
    for i = 1, length do
        token = token .. charset[math.random(1, #charset)]
    end
    return token
end

function I18n.isLogin(token,username)
	local jsonstr = {}
	jsonstr["status"] = 203
	jsonstr["data"] = {}
	if(token==nil) then
		jsonstr["msg"] = I18n.t('TokenNotNull')
		return jsonstr
	end
	local sql = ''
	if(username == nil) then
		sql = string.format("select * from UserInfo where token=\'%s\';", token)
	else
		sql = string.format("select * from UserInfo where token=\'%s\' and username = \'%s\';", token, username)
	end
	
	local res = cpp.sql_select(sql)
	local data = JSON:decode(res)
	if(data["count"] > 0) then
		if(os.time() - tonumber(data["data"][1]["lastTime"]) > 86400 ) then
			jsonstr["msg"] = I18n.t('TokenUpdate')
		else
			jsonstr["status"] = 200
		end
	else
		jsonstr["msg"] = I18n.t('TokenNot')
	end
	return jsonstr
end

function I18n.response(code, msg, data, total)
	local jsonstr = {}
	jsonstr["status"] = code
	jsonstr["msg"] = msg
	jsonstr["data"] = {}
	if(data ~= nil) then
		if(total ~= nil) then
			jsonstr["data"]["list"] = data
			jsonstr["data"]["total"] = total
		else
			jsonstr["data"] = data
		end
	else
		return I18n.tableToString(jsonstr)
	end
	if(data ~= nil and data["meta"] ~= nil) then
		return I18n.tableToString(jsonstr)
	else
		return JSON:encode(jsonstr)
	end
end

I18n.locales["zh-cn"] = {
	AddSuc = "添加成功",
	EditSuc = "编辑成功",
	Channel = " 通道 ",
	OperaFail = "操作失败：",
	ChannelExists = " 通道已存在，不能再次添加",
	ChannelNotExists = " 不存在，请先添加",
	AddChannel = "通道请按顺序添加，请先添加 ",
	FailRules = "添加默认规则失败",
	Failed = "添加/编辑失败",
	DelSuc = "删除成功",
	DelFail = "删除失败",
	DelRules = "删除规则失败",
	DelChannel = "请按逆序删除通道，请先删除 ",
	ChnNotExists = "通道不存在",
	AddFail = "添加失败",
	CodeError = "密码错误",
	UpdatePersonFail = "更新人员部门失败",
	Suc = "成功",
	Fail = "失败",
	Unlock = "账号解锁成功",
	LoginOk = "登陆成功",
	AccountLock = "账号被锁定",
	LoginFail = "登陆失败",
	ResetOk = "重置成功",
	ResetFail = "重置失败",
	UnbindOk = "解绑成功",
	UnbindFail = "解绑失败",
	AddEdit = "添加/编辑成功",
	UpdateSuc = "更新成功",
	UpdateFail = "更新失败",
	ParamsError = "参数错误",
	AccountNot = "账号不存在",
	TokenNotNull = "Token参数不能为空",
	TokenUpdate = "Token已过期，请更新",
	TokenNot = "Token不存在",
	DataLoss = "数据丢失",
	Operation = "操作"
}
I18n.locales["en"] = {
	AddSuc = "Successfully added",
	EditSuc = "Successfully edited",
	Channel = " channel ",
	OperaFail = "Operation failure：",
	ChannelExists = " channel already exists and cannot be added again",
	ChannelNotExists = " not exists，please add",
	AddChannel = "Add channels in order, please add ",
	FailRules = "Failed to add the default rule. Procedure",
	Failed = "Failed to add/edit",
	DelSuc = "Delete Ok",
	DelFail = "Delete Fail",
	DelRules = "Fail to del AlgRules",
	DelChannel = "Delete channels in reverse order. Delete them first",
	ChnNotExists = "Channel does not exist",
	AddFail = "Add Failed",
	CodeError = "Password is error",
	UpdatePersonFail = "Update perons fail",
	Suc = "Successfully",
	Fail = "Failed",
	Unlock = "This account is unlock ok",
	LoginOk = "login ok",
	AccountLock = "account is lock",
	LoginFail = "login fail",
	ResetOk = "Reset OK",
	ResetFail = "Reset fail",
	UnbindOk = "Unbind Ok",
	UnbindFail = "Unbind Fail",
	AddEdit = "Add Or Edit Successfully",
	UpdateSuc = "Update Successfully",
	UpdateFail = "Update Failed",
	ParamsError = "Params Error",
	AccountNot = "Account Not Found",
	TokenNotNull = "Token parameter cannot be null ",
	TokenUpdate = "Token has expired, please renew ",
	TokenNot = "Token does not exist",
	DataLoss = "Data Loss",
	Operation = "Operation"
}
I18n.locales["ko"] = {
	AddSuc = "추가 성공",
	EditSuc = "편집이 완료되었습니다",
	Channel = " 채널 ",
	OperaFail = "작업 실패：",
	ChannelExists = " 채널이 이미 존재하므로 다시 추가할 수 없습니다",
	ChannelNotExists = " 존재하지 않으니 먼저 추가해주세요",
	AddChannel = "채널을 먼저 추가하고 순서대로 추가하십시오 ",
	FailRules = "기본 규칙을 추가하는 데 실패했습니다",
	Failed = "추가/편집에 실패했습니다",
	DelSuc = "성공적으로 삭제했습니다.",
	DelFail = "삭제 실패",
	DelRules = "규칙 삭제 실패",
	DelChannel = "채널을 역순으로 삭제하십시오. 먼저 삭제하십시오 ",
	ChnNotExists = "채널이 존재하지 않습니다.",
	AddFail = "추가 실패",
	CodeError = "암호가 잘못되었습니다",
	UpdatePersonFail = "인력 부문 쇄신에 실패했습니다",
	Suc = "성공",
	Fail = "실패",
	Unlock = "계정 잠금을 성공적으로 풀었습니다",
	LoginOk = "상륙에 성공하다",
	AcountLock = "계정이 잠기다",
	LoginFail = "로그인 실패",
	ResetOk = "성공적으로 초기화되었습니다.",
	ResetFail = "초기화 실패",
	UnbindOk = "풀림에 성공하다",
	UnbindFail = "풀기가 실패했습니다.",
	AddEdit = "추가/편집이 성공했습니다",
	UpdateSuc = "업데이트 성공",
	UpdateFail = "업데이트 실패",
	ParamsError = "인자 오류",
	AccountNot = "계정이 존재하지 않습니다.",
	TokenNotNull ="토큰 인수는 비어 있을 수 없다",
	TokenUpdate ="토큰이 만료되었습니다, 업데이트하십시오",
	TokenNot ="토큰이 없다.",
	DataLoss = "데이터 손실",
	Operation = "운영"
}

I18n.locales["zh-tw"] = {
	AddSuc = "添加成功",
	EditSuc = "編輯成功",
	Channel = " 通道 ",
	OperaFail = "操作失敗：",
	ChannelExists = " 通道已存在，不能再次添加",
	ChannelNotExists = " 不存在，請先添加",
	AddChannel = "通道請按順序添加，請先添加 ",
	FailRules = "添加默認規則失敗",
	Failed = "添加/編輯失敗",
	DelSuc = "删除成功",
	DelFail = "刪除失敗",
	DelRules = "刪除規則失敗",
	DelChannel = "請按逆序刪除通道，請先刪除 ",
	ChnNotExists = "通道不存在",
	AddFail = "添加失敗",
	CodeError = "密碼錯誤",
	UpdatePersonFail = "更新人員部門失敗",
	Suc = "成功",
	Fail = "失敗",
	Unlock = "賬號解鎖成功",
	LoginOk = "登陸成功",
	AcountLock = "賬號被鎖定",
	LoginFail = "登陸失敗",
	ResetOk = "重置成功",
	ResetFail = "重置失敗",
	UnbindOk = "解綁成功",
	UnbindFail = "解綁失敗",
	AddEdit = "添加/編輯成功",
	UpdateSuc = "更新成功",
	UpdateFail = "更新失敗",
	ParamsError = "參數錯誤",
	AccountNot = "賬號不存在",
	TokenNotNull = "Token參數不能爲空",
	TokenUpdate = "Token已過期，請更新",
	TokenNot = "Token不存在",
	DataLoss = "數據丟失",
	Operation = "操作"
}

I18n.table = {
	"AlarmType",
	"Alertcap",
	"AlgRules",
	"AudioFiles",
	"Car",
	"CarNo",
	"Chn",
	"ChnType",
	"Cycle",
	"Dept",
	"Facecap",
	"FaceRecord",
	"Ftp",
	"Gat",
	"Gateway",
	"Gb28181",
	"Human",
	"Logs",
	"Medical",
	"Modbus",
	"Netdevice",
	"Network",
	"OnlineUpgrade",
	"ParamsSet",
	"Park",
	"Persons",
	"Place",
	"PortraitLibrary",
	"Remote",
	"Sim",
	"System",
	"UserInfo",
	"Vehicle",
	"VehicleRecord",
	"Wifi"
}

function I18n.isExistTable(name)
	local bool = 0
	for i=1, #I18n.table do
		if(I18n.table[i] == name) then
			bool = 1
		end
	end
	return bool
end

function I18n.tableToString(t, indent, visited)
    indent = indent or 0
    visited = visited or {}
    
    if visited[t] then return '""' end
    visited[t] = true
    
    local str = "{\n"
    local spaces = string.rep("  ", indent + 1)
    local first = true  -- 添加标记判断是否是第一个元素
    
    for k, v in pairs(t) do
        if not first then
            str = str .. ",\n"  -- 如果不是第一个元素，先添加逗号和换行
        else
            first = false
        end
        
        local key = type(k) == "string" and ('"'..k..'"') or (""..k.."")
        
        if type(v) == "table" then
            str = str .. spaces .. key .. " : " .. I18n.tableToString(v, indent + 1, visited)
        else
            local value = type(v) == "string" and ('"'..v..'"') or tostring(v)
            str = str .. spaces .. key .. " : " .. value
        end
    end
    
    if not first then  -- 如果有元素，添加换行
        str = str .. "\n"
    end
    
    str = str .. string.rep("  ", indent) .. "}"
    return str
end

-- 辅助函数：检查表中是否包含某个值
function I18n.contains(tbl, val)
    for _, v in pairs(tbl) do
        if v == val then return true end
    end
    return false
end

-- 添加日志
function I18n.addLog(t, desc,ip)
	local time = os.date("%Y-%m-%d %H:%M:%S")
	local sqltxt = string.format("replace into Logs(id,type,desc,ip,time) values(null, \"%s\", \"%s\", \"%s\", \"%s\");",t,desc,ip,time)
	res=cpp.sql_noselect(sqltxt)
	return res
end

function I18n.formatTime(format)
	local result = ''
	if(format=='YYYY-MM-DD') then
		result = os.date("%Y-%m-%d")
	elseif(format == "HH:mm:ss") then
		result = os.date("%H:%M:%S")
	elseif(format == 'Y') then
		result = os.date("%Y")
	elseif(format == 'M') then
		result = os.date("%m")
	elseif(format == 'D') then
		result = os.date("%d")
	else
		result = os.date("%Y-%m-%d %H:%M:%S")
	end
	return result
end

return I18n