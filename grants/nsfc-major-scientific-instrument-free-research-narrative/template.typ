#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show std.heading: set text(size:14pt)
 let blue=rgb("#0070c0")
 set document(title:meta.title,author:())
 set page(paper:"a4",margin:(left:85.05pt,right:85.05pt,y:72pt),numbering:"1",footer-descent:30%)
 set text(font:zh-kai+latin-serif,size:14pt,lang:"zh",top-edge:14pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:28pt,all:true),leading:8pt,spacing:8pt,justify:true)
 let val(k)=slots.at(k,default:[])
 let has(x)=x!=none and x!=[] and x!=[ ] and x!=""
 let fixed(runs,major:false,sticky:false,endspace:0pt)=block(width:100%,sticky:sticky,above:if major {11pt}else{0pt},below:8pt+endspace,{
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:true)
    [#h(21pt)#(runs.map(((s,c,b))=>text(fill:if c=="blue" {blue}else{black},weight:if b{"bold"}else{"regular"},s)).join())]
 })
 show figure.where(kind:image): it=>context{
   let gap=text.size+par.leading
   if it.placement==none {block(above:gap,below:gap,it)}
   else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
 }
 fixed((
   ("二、正文","black",true),
   ("：参照以下提纲撰写，","black",true),
   ("要求内容翔实、清晰，层次分明，标题突出","black",false),
   ("。","black",false),
   ("请勿删除或改动下述提纲标题及括号中的文字。","blue",true),),major:false,sticky:false,endspace:0pt)
 fixed((("（一）立项依据","blue",true),),major:true,sticky:true,endspace:0pt)
 fixed((
   ("科研仪器或核心部件研制的重要性和必要性 ","blue",true),
   ("论述研制的科研仪器或核心部件拟解决的重要科学和技术问题，同类科研仪器或核心部件的国内外研究现状和发展趋势。","blue",false),),major:false,sticky:has(val("body")),endspace:0pt)
 if has(val("body")){block(width:100%,above:6pt,below:6pt,text(fill:black,val("body")))}
 v(16pt)
 fixed((("（二）研制方案和计划","blue",true),),major:true,sticky:true,endspace:0pt)
 fixed((
   ("1","blue",true),
   ("．研制内容与方案","blue",true),
   (" ","blue",true),
   ("科研仪器或核心部件的设计思想、总体结构等（请在此重点描述原理创新、技术创新或独到之处）；技术性能与主要技术指标（含主要技术指标的提出依据和科学意义）；技术路线及设计图；关键核心技术和解决方案；可购置或集成的部分以及配套部件解决方案。","blue",false),),major:false,sticky:has(val("design-overview")),endspace:0pt)
 if has(val("design-overview")){block(width:100%,above:6pt,below:6pt,text(fill:black,val("design-overview")))}
 v(16pt)
 fixed((
   ("2","blue",true),
   ("．拟解决的关键科学问题，拟取得的具有自主知识产权的关键技术","blue",true),
   (" ","blue",true),
   ("仪器研制过程中拟解决的关键科学或技术难题，拟取得的具有自主知识产权的关键技术；完成研制后，拟使用该仪器或核心部件解决的关键科学或技术问题。","blue",false),),major:false,sticky:has(val("research-questions")),endspace:0pt)
 if has(val("research-questions")){block(width:100%,above:6pt,below:6pt,text(fill:black,val("research-questions")))}
 v(16pt)
 fixed((
   ("3","blue",true),
   ("．研制方案可行性分析","blue",true),
   ("（含研制风险与不确定性分析、应对措施","blue",false),
   ("）","blue",true),
   ("。","blue",false),),major:false,sticky:has(val("feasibility")),endspace:0pt)
 if has(val("feasibility")){block(width:100%,above:6pt,below:6pt,text(fill:black,val("feasibility")))}
 v(16pt)
 fixed((("4","blue",true),("．预期成果。","blue",true),),major:false,sticky:has(val("outcomes")),endspace:0pt)
 if has(val("outcomes")){block(width:100%,above:6pt,below:6pt,text(fill:black,val("outcomes")))}
 v(16pt)
 fixed((("5","blue",true),(".","blue",true),("验收指标的可考核性。","blue",true),),major:false,sticky:has(val("assessment-indicators")),endspace:0pt)
 if has(val("assessment-indicators")){block(width:100%,above:6pt,below:6pt,text(fill:black,val("assessment-indicators")))}
 v(16pt)
 fixed((("6","blue",true),("．年度研制计划","blue",true),("（含项目中期检查的阶段性目标）。 ","blue",false),),major:false,sticky:has(val("annual-plan")),endspace:0pt)
 if has(val("annual-plan")){block(width:100%,above:6pt,below:6pt,text(fill:black,val("annual-plan")))}
 v(16pt)
 fixed((("（三）研制基础及条件保障","blue",true),),major:true,sticky:true,endspace:0pt)
 fixed((("1．研制基础 ","blue",true),("理论基础、技术基础；国内外可供利用的技术资源；人才队伍状况。","blue",false),),major:false,sticky:has(val("research-foundation")),endspace:0pt)
 if has(val("research-foundation")){block(width:100%,above:6pt,below:6pt,text(fill:black,val("research-foundation")))}
 v(16pt)
 fixed((("2．工作条件 ","blue",true),("实验场地、实验环境、公用配套设施、研究人员的时间保证等。","blue",false),),major:false,sticky:has(val("work-conditions")),endspace:0pt)
 if has(val("work-conditions")){block(width:100%,above:6pt,below:6pt,text(fill:black,val("work-conditions")))}
 v(16pt)
 fixed((
   ("3","blue",true),
   (".","blue",true),
   ("项目实施管理和保障措施","blue",true),
   ("（申请人组织实施能力，项目运行管理模式，知识产权管理措施，项目档案与固定资产管理措施，依托单位的配套措施与政策支持）。","blue",false),),major:false,sticky:has(val("implementation")),endspace:0pt)
 if has(val("implementation")){block(width:100%,above:6pt,below:6pt,text(fill:black,val("implementation")))}
 v(16pt)
 fixed((
   ("4.申请人","blue",true),
   ("和主要参与者仪器设备研制工作经验","blue",true),
   ("[","blue",false),
   ("其中，如果申请人或主要参与者曾经或正在主持仪器设备研制或开发类项目，须在此列明项目的","blue",false),
   ("资助机构、项目类别、批准号、项目名称、获资助金额、起止年月","blue",false),
   ("信息，并说明该项目的完成情况（已经结题的附结题报告摘要）以及该项目与本项目的关系","blue",false),
   ("][","blue",false),
   ("其中","blue",false),
   ("，","blue",false),
   ("如果","blue",false),
   ("申请人","blue",false),
   ("或主要参与者曾经","blue",false),
   ("主持部门推荐","blue",false),
   ("类国家重大科研仪器研制项目（含国家重大科研仪器设备研制专项项目）且已","blue",false),
   ("完成","blue",false),
   ("项目","blue",false),
   ("后评估","blue",false),
   ("的，须","blue",false),
   ("在此","blue",false),
   ("列明已完成后评估项目的后评估等级和后评估报告摘要","blue",false),
   ("]","blue",false),
   ("。","blue",false),),major:false,sticky:has(val("previous-experience")),endspace:0pt)
 if has(val("previous-experience")){block(width:100%,above:6pt,below:6pt,text(fill:black,val("previous-experience")))}
 v(16pt)
 fixed((("（四）其他需要说明的情况","blue",true),),major:true,sticky:true,endspace:0pt)
 fixed((
   ("1","blue",true),
   ("．正在承担科研项目情况","blue",true),
   ("（申请人和主要参与者正在承担的科研项目情况，要注明项目的","blue",false),
   ("资助机构、项目类别、批准号、项目名称、获资助金额、起止年月、与本项目的关系及负责的内容等；在“","blue",false),
   ("申请人","blue",false),
   ("和主要参与者仪器设备研制工作经验”中已说明的项目，无需重复录入","blue",false),
   ("）","blue",false),
   ("。","blue",false),),major:false,sticky:has(val("ongoing-projects")),endspace:11pt)
 if has(val("ongoing-projects")){block(width:100%,above:6pt,below:6pt,text(fill:black,val("ongoing-projects")))}
 v(16pt)
 fixed((
   ("2. ","blue",false),
   ("申请人同年申请不同类型的国家自然科学基金项目情况（列明同年申请的其他项目的项目类型、项目名称信息，并说明与本项目之间的区别与联系；已收到自然科学基金委不予受理或不予资助决定的，无需列出","blue",false),
   ("）","blue",false),
   ("。","blue",false),),major:false,sticky:has(val("other-applications")),endspace:11pt)
 if has(val("other-applications")){block(width:100%,above:6pt,below:6pt,text(fill:black,val("other-applications")))}
 v(16pt)
 fixed((
   ("3. ","blue",false),
   ("具有高级专业技术职务（职称）的申请人或者主要参与者存在同年申请或者参与申请国家自然科学基金项目的单位不一致的情况（列明所涉及人员的姓名，申请或参与申请的其他项目的项目类型、项目名称、单位名称、上述人员在该项目中是申请人还是参与者，并说明单位不一致原因）。","blue",false),),major:false,sticky:has(val("application-units")),endspace:11pt)
 if has(val("application-units")){block(width:100%,above:6pt,below:6pt,text(fill:black,val("application-units")))}
 v(16pt)
 fixed((
   ("4. ","blue",false),
   ("具有高级专业技术职务（职称）的申请人或者主要参与者存在与正在承担的国家自然科学基金项目的单位不一致的情况（列明所涉及人员的姓名，正在承担项目的批准号、项目类型、项目名称、单位名称、起止年月，并说明单位不一致原因）。","blue",false),),major:false,sticky:has(val("active-project-units")),endspace:11pt)
 if has(val("active-project-units")){block(width:100%,above:6pt,below:6pt,text(fill:black,val("active-project-units")))}
 v(16pt)
 fixed((("5. ","blue",false),("申请人和主要参与者同年以不同专业技术职务（职称）申请或参与申请科学基金项目的情况（应详细说明原因）。","blue",false),),major:false,sticky:has(val("dual-roles")),endspace:11pt)
 if has(val("dual-roles")){block(width:100%,above:6pt,below:6pt,text(fill:black,val("dual-roles")))}
 v(16pt)
 fixed((("6. ","blue",false),("其他。","blue",false),),major:false,sticky:has(val("other")),endspace:0pt)
 if has(val("other")){block(width:100%,above:6pt,below:6pt,text(fill:black,val("other")))}
 if (slots.at("bibliography", default: none) not in (none, [], [ ])) {render-bib(slots.bibliography)}
}
