--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
ConstantParse = (loadfile "lua/constant.lua")()
--http请求：http://127.0.0.1:10010/Api2/system 就会执行到systemaction
function alertcapaction(url,context)
		ConstantParse.getTableModel()
   json_table = JSON:decode(context)
   page = (json_table.page-1)*json_table.pagesize
   -- 查询时间通道报警类型数据
   if(json_table.startTime~=0 and json_table.chn~=1000 and json_table.type~="all") then
   	sql = "select *,strftime('%s',time,'utc') as ctime from Alertcap"
   	sql1 = string.format(" where channelNum =%d and subType=\"%s\" and ctime>=\"%s\" and ctime <=\"%s\" order by %s %s limit %d,%d;",json_table.chn,json_table.type,json_table.startTime,json_table.endTime,json_table.order,json_table.way,page,json_table.pagesize)
   	sqltxt = sql..sql1
		t = "select count(*) as total from (select *, strftime('%s',time,'utc') as ctime from Alertcap"
		t1 = string.format(" where channelNum =%d and subType=\"%s\" and ctime>=\"%s\" and ctime <=\"%s\");",json_table.chn,json_table.type,json_table.startTime,json_table.endTime)
		sqltxt1 = t..t1
		--查询通道数据
   elseif(json_table.startTime==0 and json_table.chn~=1000 and json_table.type=="all") then
   		sqltxt = string.format("select * from Alertcap where channelNum =%d order by %s %s limit %d,%d;",json_table.chn,json_table.order,json_table.way,page,json_table.pagesize)
			sqltxt1 = string.format("select count(*) as total from Alertcap where channelNum =%d;",json_table.chn)
			--查询时间数据
   elseif(json_table.startTime~=0 and json_table.chn==1000 and json_table.type=="all") then
   		s = "select *,strftime(\'%s\',time,'utc') as ctime from Alertcap"
   		s1 = string.format(" where ctime>=\"%s\" and ctime <=\"%s\" order by %s %s limit %d,%d;",json_table.startTime,json_table.endTime,json_table.order,json_table.way,page,json_table.pagesize)
   		sqltxt = s..s1
			t = "select count(*) as total from (select *, strftime('%s',time,'utc') as ctime from Alertcap"
			t1 = string.format(" where ctime>=\"%s\" and ctime <= \"%s\");",json_table.startTime,json_table.endTime)
			sqltxt1 = t..t1
			-- 查询报警类型数据
	 elseif(json_table.type~="all" and json_table.startTime==0 and json_table.chn==1000) then
		local where = ConstantParse.getModelName(json_table.type,json_table.lang)
		sqltxt = string.format("select * from Alertcap %s order by %s %s limit %d,%d;",where, json_table.order,json_table.way,page, json_table.pagesize)
		sqltxt1 = string.format("select count(*) as total from Alertcap %s;",where)
		--查询通道和时间数据
   elseif(json_table.startTime~=0 and json_table.chn ~= 1000 and json_table.type=="all") then
		s = "select *,strftime(\'%s\',time,'utc') as ctime from Alertcap"
		s1 = string.format(" where channelNum = %d and ctime>=\"%s\" and ctime <=\"%s\" order by %s %s limit %d,%d;",json_table.chn,json_table.startTime,json_table.endTime,json_table.order,json_table.way,page,json_table.pagesize)
		sqltxt = s..s1
		t = "select count(*) as total from (select *, strftime('%s',time,'utc') as ctime from Alertcap"
		t1 = string.format(" where channelNum = %d and ctime>=\"%s\" and ctime <=\"%s\");",json_table.chn,json_table.startTime,json_table.endTime)
		sqltxt1 = t..t1
		-- 根据时间和报警类型查询
	elseif(json_table.startTime~=0 and json_table.chn == 1000 and json_table.type~="all") then
		local where = ConstantParse.getModelName(json_table.type,json_table.lang)
		s = "select *,strftime(\'%s\',time,'utc') as ctime from Alertcap"
		s1 = string.format("%s and ctime>=\"%s\" and ctime <=\"%s\" order by %s %s limit %d,%d;",where,json_table.startTime,json_table.endTime,json_table.order,json_table.way,page,json_table.pagesize)
		sqltxt = s..s1
		t = "select count(*) as total from (select *, strftime('%s',time,'utc') as ctime from Alertcap "
		t1 = string.format("%s and ctime>=\"%s\" and ctime <=\"%s\");",where,json_table.startTime,json_table.endTime)
		sqltxt1 = t..t1
		-- 查询通道和报警类型
	 elseif(json_table.startTime==0 and json_table.chn~=1000 and json_table.type~="all") then
		local where = ConstantParse.getModelName(json_table.type,json_table.lang)
		sqltxt = string.format("select * from Alertcap %s and channelNum=%d order by %s %s limit %d,%d;",where,json_table.chn,json_table.order,json_table.way, page, json_table.pagesize)
		sqltxt1 = string.format("select count(*) as total from Alertcap %s and channelNum=%d;",json_table.type,json_table.chn)
	 else
    --查询所有
    sqltxt = string.format("select * from Alertcap order by %s %s limit %d,%d;",json_table.order,json_table.way,page,json_table.pagesize)
		sqltxt1 = string.format("select count(*) as total from Alertcap;")
   end
	 jsonstr={}
	 local total = cpp.sql_select(sqltxt1)
   local info = cpp.sql_select(sqltxt)
	 local d = JSON:decode(total)['data'][1]["total"]
   jsonstr['total'] = tonumber(d)
	 jsonstr['list'] = JSON:decode(info)['data']
	 -- jsonstr['sql'] = sqltxt
	 return JSON:encode(jsonstr)
end