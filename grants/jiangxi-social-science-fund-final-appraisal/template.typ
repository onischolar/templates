#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
  show std.heading: set text(size:12pt)
 let n=not meta.is_blind
 let sg=zh-serif+latin-serif
 let m(k)=meta.at(k,default:"")
 let p(k)=if n {m(k)}else {""}
 let s(k)=slots.at(k,default:none)
 let z(k)=if n {s(k)}else {none}
 let ok(x)=x not in (none,"",[])
 let names=if n {meta.authors.map(a=>a.name)}else {()}
 let lead=if ok(p("lead")) {p("lead")}else {names.at(0,default:"")}
 let tx(q,x,f:sg,b:false)=text(font:f,size:q,weight:if b {"bold"}else {"regular"},top-edge:q,bottom-edge:0pt,x)
 let ctr(q,x,f:sg,b:false)=align(center,tx(q,x,f:f,b:b))
 let hd(x)=block(above:0pt,below:6pt,sticky:true,tx(16pt,x,f:zh-strong))
 let br()=pagebreak(weak:true)
 let c(x,n:1,h:19pt,a:center)=table.cell(colspan:n,align:a+horizon,grid(columns:(1fr,0pt),align:(a+horizon,left+horizon),if ok(x){tx(10.5pt,x)}else {[]},box(width:0pt,height:h)))
 let cs(x)=x.map(t=>c(t.first(),n:t.last()))
 let tb(cols,..args)=table(columns:cols,inset:(x:4pt,y:4pt),stroke:.55pt,..args)
 let sig(msg)=block(width:100%,breakable:false,above:6pt,below:0pt,align(right,[#msg#linebreak()#v(10pt)年　月　日]))
 let seal=[公　章　　　　　　　　　负责人（签章）]
 set document(title:meta.title,author:names)
 set page(paper:"a4",margin:(left:90.75pt,right:56.7pt,top:73.7pt,bottom:73.7pt),header:none,footer-descent:0pt,footer:context{
  if here().page()>1{align(center,tx(10.5pt,str(here().page()-1)))}
 })
 set text(size:12pt,font:sg,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 show footnote.entry:it=>pad(bottom:12pt,it)
 set par(leading:8pt,spacing:8pt)
 let placeform(t,v0,i)=grid(columns:(if i < 2 or i==5 {80pt}else {128pt},1fr),align:left+bottom,tx(16pt,t,f:zh-fangsong,b:true),
  if i < 2 {block(width:118pt,above:0pt,below:0pt,stroke:(bottom:.5pt),if ok(v0){tx(16pt,v0,f:zh-fangsong)}else {[]})}
  else if ok(v0){tx(16pt,v0,f:zh-fangsong)}else {[]})
 let frame(t,x,min:0pt,sign:none)=block(width:100%,breakable:true,above:0pt,below:0pt,stroke:.55pt,inset:(x:7pt,y:8pt),{
  if ok(t){block(sticky:true,above:0pt,below:7pt,tx(12pt,t))}
  if ok(x){x}
  context{
   let sz=if ok(x){measure(block(width:453pt,above:0pt,below:0pt,x)).height}else {0pt}
   if sz < min {v(min - sz)}
  }
  if sign!=none{sign}
 })
 let parse(k,width,atleast,private:false)={
  let val=if private {p(k)}else {m(k)}
  let rows=if ok(val){val.split("\n").filter(x=>x!="").map(line=>{
   let v0=line.split("｜")
   range(width).map(j=>if j==width - 1 {v0.slice(calc.min(j,v0.len())).join("｜")}else {v0.at(j,default:"")})
  })}else {()}
  rows+range(calc.max(0,atleast - rows.len())).map(i=>range(width).map(j=>""))
 }
 let yn(k)={
  let box0(t)=box(width:10pt,height:10pt,stroke:.5pt,baseline:10%,align(center+horizon,if p(k)==t{tx(8pt,[√])}))
  [是#box0("是")　否#box0("否")]
 }
 v(74pt);ctr(26pt,[江西省社会科学基金项目],f:zh-strong,b:true)
 v(61pt);ctr(26pt,[结项审批书],f:zh-serif,b:true)
 context{
  let extra=calc.max(0pt,measure(block(width:282pt,tx(16pt,meta.title,f:zh-fangsong))).height - 16pt)
  v(calc.max(92pt,139pt - .25*extra))
  pad(left:31pt,right:21pt,{
   let cc=(([项目编号],p("project_id")),([项目类型],m("kind")),([项目名称],meta.title),([项目负责人],lead),([所在单位],p("unit")),([填表日期],if ok(p("dated")){p("dated")}else {[＿＿年＿＿月＿＿日]}))
   for (i,item) in cc.enumerate(){placeform(..item,i);if i < 5 {v(calc.max(10pt,13pt - .13*extra))}}
  })
  v(calc.max(33pt,72pt - .35*extra));ctr(16pt,[江西省社会科学规划办公室],b:true)
  v(8pt);ctr(16pt,[2024 年 1 月修订],b:true)
 }
 br()
 v(11pt);ctr(18pt,[声　明],f:zh-strong,b:true);v(10pt)
 {
  set text(font:zh-fangsong,size:14pt,top-edge:14pt)
  set par(first-line-indent:(amount:28pt,all:true),leading:11pt,spacing:11pt)
  par([本研究成果不存在知识产权争议；江西省社会科学基金办公室享有宣传介绍、推广应用本成果的权力，但保留作者的署名权。特此声明。])
  par([成果是否涉及敏感问题或其他不宜公开出版的内容：#yn("restricted")])
  par([成果是否涉密：#yn("classified")])
  align(center,[项目负责人（签章）#linebreak()#v(10pt)　　　　年　月　日])
  v(21pt);ctr(18pt,[填表说明],f:zh-strong);v(8pt)
  par([一、按照有关规定认真如实地填写表内栏目，无内容填写的栏目可空白，所填栏目不够用时可加附页。])
  par([二、结项材料包括：1.《江西省社会科学基金项目鉴定结项审批书》（以下简称《结项审批书》）；2.最终成果简介；3.项目如有变更，须附省社科基金办公室批复的《江西省社会科学基金项目变更审批表》；4.按项目管理办法和立项通知书要求提交的研究成果、领导批示等复印件。])
  par([三、省社科基金年度项目结项以系列论文结项的，将成果上传“社会科学基金项目管理系统”即可，无须提供纸质材料；以著作形式结项的上传系统后仍须报送专著 1 本；以研究报告形式结项的只上传结项审批书（标明获得领导批示情况）和最终成果简介，且线下报送所有结项材料 2 套。])
  par([四、其他各类项目（年度项目除外）通过线下报送结项材料，纸质材料须按结项材料的顺序集中胶装成册报送 2 套，电子版结项材料以单位加项目负责人姓名命名，包含：《结项审批书》、最终成果简介，打包发送至 jxskghb\@163.com。])
  par([五、上传系统的材料和线下报送材料均须经责任单位、项目联合实施单位或省社联立项管理部门审核盖章。])
 }
 br()
 hd([一、数据表])
 let fmt=[A．专著　B．译著　C．系列论文　D．研究报告　E．其他]
 tb((1.42fr,1.64fr,1.27fr,1.63fr,1.21fr,1.36fr),..cs((
  ([项目名称],1),(meta.title,5),([原计划成果形式],1),([#fmt　#m("planned_form")],5),([现成果形式],1),([#fmt　#m("actual_form")],5),
  ([原计划完成时间],1),(m("due"),1),([实际完成时间],1),(m("completed"),1),([申请鉴定时间],1),(m("assessment_date"),1),
  ([结项种类],1),([A．正常　B．提前　C．延期　D．免于鉴定　#m("closure")],5),
  ([成果字数],1),([#m("words") 千字],1),([是否出版、发表],1),(m("published"),1),([未能出版、发表原因],1),(m("publication_reason"),1),
  ([获奖情况],1),(m("awards"),3),([转摘、引用情况],1),(m("citations"),1),([变更情况],1),(p("changes"),5))))
 tb((.50fr,1.16fr,1.35fr,.65fr,.85fr,.77fr,1.05fr,.95fr,1.03fr),
  c([项目负责人及课题组主要成员简况],n:9),table.cell(rowspan:5,align:center+horizon,[项#linebreak()目#linebreak()负#linebreak()责#linebreak()人]),
  ..cs((([姓　名],1),(lead,1),([性别],1),(p("gender"),1),([民族],1),(p("ethnicity"),1),([出生日期],1),(p("birth"),1),
   ([所在单位],1),(p("unit"),3),([行政职务],1),(p("job"),1),([专业职务],1),(p("professional"),1),
   ([研究专长],1),(p("specialty"),3),([学历],1),(p("education"),1),([学位],1),(p("degree"),1),
   ([通讯地址],1),(p("address"),5),([邮政编码],1),(p("postal"),1),
   ([电话（办）],2),(p("phone"),2),([手机],1),(p("mobile"),3))))
 let mm=if ok(p("members")) {parse("members",4,8,private:true)}else {
   let mn=names.slice(calc.min(1,names.len())).map(a=>(a,"","",""))
   mn+range(calc.max(0,8 - mn.len())).map(i=>("","","",""))
 }
 tb((.50fr,1.7fr,2.9fr,1.38fr,2.25fr),
   table.header(..([项目组],[姓　名],[单　位],[职称],[承担任务]).map(x=>c(x))),
   ..mm.enumerate().map(((i,r))=>(c(("课","题","组","主","要","成","员").at(i,default:""),h:12pt),..r.map(x=>c(x,h:12pt)))).flatten())
 br()
 v(37pt);hd([二、总结报告])
 frame([主要内容提示：1、预期研究计划的执行情况；2、成果内容及研究方法的突出特色、主要建树及创新；3、成果的学术价值和应用价值，获奖及转载、引用情况；4、不足和尚需深入研究的问题。],{
  slots.body
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {({render-bib((slots.at("bib_manual", default: none)));if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}})}
 },min:410pt,sign:sig([项目负责人（签章）：]))
 br()
 hd([三、主要成果])
 let out=parse("results",5,6)
 tb((.867fr,1.440fr,1.257fr,1.560fr,2.175fr,1.830fr),
  table.header(..([序号],[成果名称],[成果形式],[作者],[出版社及出版时间或发表刊物及刊物年期#tx(12pt,[（注明出版社、刊物等级）],f:zh-kai)],[获奖或被转载情况、批示采纳情况]).map(x=>c(x,h:49pt))),
  ..out.enumerate().map(((i,r))=>(c(str(i+1),h:23pt),..r.enumerate().map(((j,x))=>c(if j==2 and not n{[]}else{x},h:23pt)))).flatten())
 v(8pt)
 tx(12pt,[#tx(12pt,[注：],f:zh-strong)1. 成果须与本项目研究内容密切相关，包括论文、研究报告和专著等形式，其中论文形式的成果须正式发表并标注基金项目资助（在报纸发表的论文可不标注）。2. 获奖指成果获得省部级及以上奖项情况，被转载情况指成果被《新华文摘》《中国社会科学文摘》《高等学校文科学术文摘》及人大复印报刊资料等转载情况，批示情况指成果获得省部级及以上领导同志或地（市）级主要领导（书记或市长）批示情况，被有关部门采纳情况据实填写。3. 不得将内容相同或基本相同的成果列入多个基金项目成果结项材料。4. 以上内容须如实填写，一旦发现弄虚作假行为，视情况作出严肃处理。5. 本栏可加行、加页。],f:zh-kai)
 v(12pt)
 hd([四、项目最终成果简介])
 let ab=if ok(s("result-summary")){s("result-summary")}else {s("abstract")}
 frame([主要内容与要求提示：#linebreak()
  1．“最终成果简介”是结项的必需材料，供介绍、宣传、推广、转化使用。#linebreak()
  2．内容包括：该项目研究的目的和意义（略写）；成果的主要内容和重要观点或对策建议（详写）；成果的主要价值和影响（略写）。#linebreak()
  3．成果简介标题可自拟，内容要层次清楚、观点明晰、用语准确、文风朴实，具有整体性和系统性，不得简单排列篇章目录。字数在 3000 字左右。#linebreak()
  4．最终成果简介不是总结报告的翻版，不得照抄总结报告。],ab,min:63pt)
 br()
 hd([五、经费决算表])
 let yr=parse("years",5,0,private:true).at(0,default:("","","","",""))
 let fm=parse("annual_funds",5,0,private:true).at(0,default:("","","","",""))
 tb((1.125fr,1.155fr,1.020fr,1.195fr,1.007fr,1.134fr,1.276fr,1.402fr),
  c([]),c([序号]),c([经费开支科目],n:3),c([金额（元）],n:3),
  table.cell(rowspan:3,align:center+horizon,[直接#linebreak()费用]),c([1]),c([业务费],n:3),c(p("business"),n:3),c([2]),c([劳务费],n:3),c(p("labor"),n:3),c([3]),c([设备费],n:3),c(p("equipment"),n:3),
  c([间接费用]),c([#p("indirect")（元）],n:3),c([剩余经费],n:2),c([#p("leftover")（元）],n:2),
  c([合计]),c([#p("total")（元）],n:7),
  table.cell(rowspan:2,align:center+horizon,[年度经费决算]),c([年份],n:2),..yr.map(x=>c([#x 年])),c([金额（元）],n:2),..fm.map(x=>c(x)))
 v(8pt)
 grid(columns:(1fr,1fr),gutter:0pt,frame(ctr(13pt,[单位财务部门意见]),z("finance"),min:75pt,sign:sig([公　章　　负责人（签章）])),frame(ctr(13pt,[单位审计部门意见]),z("audit"),min:75pt,sign:sig([公　章　　负责人（签章）])))
 v(13pt)
 hd([六、所在单位审核意见])
 frame([主要内容提示：成果质量是否符合协议书（立项申请书）的要求，课题组的研究工作和自我管理是否符合省社会科学基金研究项目管理的有关规定；是否同意鉴定结论，对于经费决算是否同意财务、审计部门意见。],z("institution"),min:92pt,sign:sig(seal))
 br()
 let reviewer(t,k,l,cond)={
  hd(t)
  tb((1.25fr,1fr,.75fr,1.12fr),c(tx(12pt,[鉴定等级],f:zh-fangsong)),c(tx(12pt,p(l),f:zh-fangsong)),c(tx(12pt,[审核人签字],f:zh-fangsong)),c([]))
  frame(cond,z(k),min:63pt,sign:sig(seal))
 }
 let assessment=[主要内容提示：项目鉴定是否符合程序，经费使用是否合理，是否同意以上审核意见；是否同意验收结项及鉴定等级。]
 reviewer([七、地市社联审核意见（无需地市社联受理的可不填写）],"municipal","municipal_level",[主要内容提示：项目鉴定是否符合程序，经费使用是否合理，是否同意所在单位审核意见；是否同意验收结项及鉴定等级。])
 v(12pt);reviewer([八、项目联合实施单位或省社联立项管理部门审核意见],"joint","joint_level",assessment)
 v(12pt);reviewer([九、省社科规划办审核意见],"provincial","provincial_level",assessment)
}
