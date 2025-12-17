--引入函数库
cpp=require("cpp")
--引入json解析库
JSON=(loadfile "lua/json.lua")()
--http请求：http://127.0.0.1:10010/Api2/getCaptureTargetTotal 就会执行到getCaptureTargetTotalaction
function getCaptureTargetTotalaction(url,context)
	sql = "select t1.faceNum,t2.humanNum,t3.vehicleNum,t4.cycleNum,t5.plateNum from (select count(*) as faceNum from Facecap) as t1,(select count(*) as humanNum from Human) as t2,(select count(*) as vehicleNum from vehicle) as t3,(select count(*) as cycleNum from Vehicle) as t3,(select count(*) as cycleNum from Cycle) as t4,(select count(*) as plateNum from CarNo) as t5;"
	res = cpp.sql_select(sql)
	jsonstr = {}
	jsonstr["status"] = 200
	jsonstr["data"] = JSON:decode(res)["data"][1]
	return JSON:encode(jsonstr)
end