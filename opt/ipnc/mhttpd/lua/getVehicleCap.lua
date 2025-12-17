--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/test 就会执行到testaction
function getVehicleCapaction(url,context)
   json_table = JSON:decode(context)
   page = (json_table.page-1)*json_table.pagesize
   if(json_table.way == nil) then
   		json_table.way = 'desc'
   end
   if(json_table.order == nil) then
   		json_table.order = 'time'
   end
   -- 查询时间和通道
    if(json_table.startTime~=0 and json_table.chn~=1000) then
    	sql = "select *,strftime(\'%s\',time,'utc') as ctime from Vehicle"
    	sql1 = string.format(" where channelNum =%d and ctime>=\"%s\" and ctime <=\"%s\" order by %s %s limit %d,%d;",json_table.chn,json_table.startTime,json_table.endTime,json_table.order,json_table.way,page,json_table.pagesize)
    	sqltxt = sql..sql1
   	t = "select count(*) as total from (select *, strftime('%s',time,'utc') as ctime from Vehicle"
   	t1 = string.format(" where channelNum =%d and ctime>=\"%s\" and ctime <=\"%s\");",json_table.chn,json_table.startTime,json_table.endTime)
   	sqltxt1 = t..t1
   	--查询通道
    elseif(json_table.startTime==0 and json_table.chn~=1000) then
   	sqltxt = string.format("select * from Vehicle where channelNum =%d order by %s %s limit %d,%d;",json_table.chn,json_table.order,json_table.way,page,json_table.pagesize)
   	sqltxt1 = string.format("select count(*) as total from Vehicle  where channelNum =%d;",json_table.chn)
   --查询时间
    elseif(json_table.startTime~=0 and json_table.chn==1000) then
   	s = "select *,strftime(\'%s\',time,'utc') as ctime from Vehicle"
   	s1 = string.format(" where ctime>=\"%s\" and ctime <=\"%s\" order by %s %s limit %d,%d;",json_table.startTime,json_table.endTime,json_table.order,json_table.way,page,json_table.pagesize)
   	sqltxt = s..s1
   	t = "select count(*) as total from (select *, strftime('%s',time,'utc') as ctime from Vehicle"
   	t1 = string.format(" where ctime>=\"%s\" and ctime <=\"%s\");",json_table.startTime,json_table.endTime)
   	sqltxt1 = t..t1
    else
     --查询所有
     sqltxt = string.format("select * from Vehicle order by %s %s limit %d,%d;",json_table.order,json_table.way,page,json_table.pagesize)
   	sqltxt1 = string.format("select count(*) as total from Vehicle;")
    end
   jsonstr={}
   local total = cpp.sql_select(sqltxt1)
   local info = cpp.sql_select(sqltxt)
   local d = JSON:decode(total)['data'][1]["total"]
   jsonstr['total'] = tonumber(d)
   jsonstr['list'] = JSON:decode(info)['data']
   return JSON:encode(jsonstr)
   -- return sqltxt
end