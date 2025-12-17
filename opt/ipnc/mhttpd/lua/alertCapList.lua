--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
ConstantParse = (loadfile "lua/constant.lua")()
modelSql = (loadfile "lua/moduleSql.lua")()
--http请求：http://127.0.0.1:10010/Api2/system 就会执行到systemaction
function alertCapListaction(url,context)
		ConstantParse.getTableModel()
   json_table = JSON:decode(context)
	 if(json_table == nil) then
		json_table = {}
	 end
	 if (json_table.page == nil or json_table.page == "" or json_table.page <= 0) then
		json_table["page"] = 1
	 end
	 if (json_table.pagesize == nil or json_table.pagesize == "" or json_table.pagesize <= 0) then
	 	json_table["pagesize"] = 10
	 end
   page = (json_table.page-1)*json_table.pagesize
	 tab = {}
	 condition = {
		 orderBy = json_table.order or "time",
		 way = json_table.way or "desc", 
		 limit = page, 
		 offset = json_table.pagesize, 
		 lang = json_table.lang or "zh-cn"
	 }
	 if json_table ~= nil and json_table.chn ~= nil and json_table.chn ~= "" then
		tab["channelNum"] = json_table.chn
	 end
	 if json_table ~= nil and json_table.type and json_table.type ~= "" then
		tab["subType"] = json_table.type
	 end
	 if json_table ~= nil and json_table.startTime and json_table.startTime ~= "" then
		tab["startTime"] = json_table.startTime
		tab["endTime"] = json_table.endTime
	end
	if json_table.target and json_table.target ~= "" then
		tab["target"] = json_table.target
	end
	 sqltxt = buildQuery(tab, condition ,'select')
	 sqltxt1 = buildQuery(tab, condition, 'count')
	 jsonstr={}
	 local total = cpp.sql_select(sqltxt1)
   local info = cpp.sql_select(sqltxt)
	 local d = JSON:decode(total)['data'][1]["total"]
   jsonstr['total'] = tonumber(d)
	 jsonstr['list'] = JSON:decode(info)['data'] or {}
	 jsonstr['message'] = "请求成功"
	 -- jsonstr['sql'] = sqltxt
	 -- jsonstr['t_sql'] = sqltxt1
	 return JSON:encode(jsonstr)
end

-- 定义通用函数来构建 SQL 查询和计数查询
function buildQuery(tab, condition, mode)
  local query = ""
  local fields = ""
  local order = ""
  -- print(condition.orderBy, condition.way, condition.limit, condition.offset, condition.lang,'======')
	-- print(JSON:encode(tab), '---------------')
	if mode == 'count' then
		fields = " count(*) as total, ifnull(strftime('%s', time, 'utc'),'1970-01-01 00:00:00') as ctime "
	else
		fields = " *, ifnull(strftime('%s', time, 'utc'),'1970-01-01 00:00:00') as ctime "
		order = "order by " ..condition.orderBy .. " "..condition.way .. " LIMIT " .. condition.limit .. "," .. condition.offset
	end
	query = "SELECT"..fields.."FROM Alertcap "
  local whereClause = "WHERE "
	if string.len(JSON:encode(tab)) == 2 then
		return query .. order
	end
	for k,v in pairs(tab) do
		local spell = ''
		if type(v) == 'string' then
			spell = k ..' = "' .. v .. '" AND '
		else
			spell = k ..' = ' .. v .. ' AND '
		end
		if k == 'subType' then
			local subStr = ConstantParse.getModelName(v, condition.lang)
			spell = string.sub(subStr, 7, string.len(subStr)) .. ' AND '
		end
		if k == "startTime" then
			spell = " ctime >= '"..v.."' AND "
		end
		if k == "endTime" then
			spell = " ctime <= '"..v.."' AND "
		end
		whereClause = whereClause .. spell
	end
	if string.sub(whereClause, -5) == ' AND ' then
		whereClause = string.sub(whereClause,0, -5)
	end
	whereClause = whereClause .. order
  return query .. whereClause
end