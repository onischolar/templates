#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={

  let manual=slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
  show std.heading: set text(size:12pt)
 let named=not meta.is_blind
 let m(k)=meta.at(k,default:"")
 let p(k)=if named {m(k)}else {""}
 let s(k)=slots.at(k,default:none)
 let have(x)=x not in (none,"",[])
 let people=if named {meta.authors.map(a=>a.name)}else {()}
 let host=if have(p("host")) {p("host")}else{people.at(0,default:"")}
 let tx(x,q,f:zh-serif,b:false)=text(font:f,size:q,weight:if b{"bold"}else{"regular"},top-edge:q,bottom-edge:0pt,x)
 let heading(x)=block(sticky:true,above:0pt,below:10pt,tx(x,15pt,f:zh-strong,b:true))
 let centerline(x,q,f:zh-serif,b:false)=align(center,tx(x,q,f:f,b:b))
 let br()=pagebreak(weak:true)
 let cell(x,n:1,r:1,h:29pt,a:center,bottom:1.3pt)=table.cell(colspan:n,rowspan:r,align:a+horizon,inset:(x:4pt,top:1.3pt,bottom:bottom),
   grid(columns:(1fr,0pt),align:(a+horizon,left+horizon),if have(x){x}else{[]},box(width:0pt,height:h)))
 let tb(cols,..xs)=table(columns:cols,stroke:.5pt,inset:(x:4pt,y:1.3pt),..xs)
 let values(x,n)={
   let a=x.split("｜")
   range(n).map(i=>if i==n - 1 {a.slice(calc.min(i,a.len())).join("｜")}else{a.at(i,default:"")})
 }
 let data(x,n,minimum)={
  let dat=x.split("\n").filter(l=>l!="").map(l=>values(l,n))
  dat + range(calc.max(0,minimum - dat.len())).map(_=>range(n).map(_=>""))
 }
 let fontfield(x)=tx(x,16pt,f:zh-strong)
 let field(k,x)=grid(columns:(106pt,1fr),align:(left+bottom,left+bottom),
  fontfield(k),block(width:100%,stroke:(bottom:.55pt),inset:(bottom:3pt),fontfield(x)))
 let select(k,current,options)=grid(columns:(106pt,1fr),align:left+horizon,fontfield(k),
  block(width:100%,stroke:(bottom:.55pt),inset:(bottom:2pt),align(center,for o in options {
   box(baseline:1pt,width:10pt,height:10pt,stroke:.55pt,inset:0pt,
       if current==o {align(center+horizon,tx([✓],8pt))}else{[]})
   h(2pt);tx(o,12pt,f:zh-strong);h(5pt)
  })))
 let write-area(x,ht,prompt:none)=block(width:100%,breakable:true,above:0pt,below:0pt,stroke:.55pt,inset:8pt,{
   if prompt != none {
    block(sticky:true,above:0pt,below:7pt,tx(prompt,10.5pt))
   }
   if have(x) {x}
   context {
    let h0=if have(x){measure(block(width:399pt,above:0pt,below:0pt,x)).height}else{0pt}
    if h0 < ht {v(ht - h0)}
   }
 })
 let signing(k,label,ht)=block(width:100%,breakable:false,above:0pt,below:0pt,{
   heading(k)
   block(width:100%,height:ht,stroke:.55pt,inset:8pt,
     align(right+bottom,block(inset:(right:65pt,bottom:7pt),width:160pt,{
       centerline(label,12pt); v(12pt); centerline([年　　月　　日],12pt)
     })))
 })
 set document(title:meta.title,author:people)
 set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(leading:3.6pt,spacing:3.6pt)
 set page(paper:"a4",margin:(x:90pt,y:72pt),
   header:block(width:100%,above:0pt,below:0pt,stroke:(bottom:.5pt),inset:(bottom:2pt),align(right,tx([项目编号：#p("project_number")],9pt))),
   background:align(center+horizon,rotate(-45deg,text(font:zh-sans,size:36pt,fill:luma(79%),[吉林省高等教育教学改革研究课题]))),
   header-ascent:0pt,
   footer:context align(center,tx(str(here().page()),9pt)),
   footer-descent:25pt)
 v(64pt)
 centerline([吉林省高等教育教学改革研究课题],22pt,f:zh-strong)
 v(17pt);centerline([结题验收书],22pt,f:zh-strong)
 v(19pt);centerline([（省属高校重点课题使用）],16pt)
 context{
  let r=calc.max(0pt,measure(block(width:280pt,fontfield(meta.title))).height - 16pt)
  v(calc.max(40pt,77pt - .75*r))
  pad(x:17pt,{
   field([课题名称],meta.title);v(21pt)
   field([指南编号],m("guide"));v(20pt)
   select([课题申报类别],m("category_kind"),("普通课题","专项课题","委托课题"));v(20pt)
   select([课题申报级别],m("level"),("重点课题","一般课题"));v(20pt)
   select([课题研究层次],m("scope"),("宏观层面课题","中观层面课题","微观层面课题"));v(20pt)
   field([课题主持人],host);v(20pt)
   field([推荐单位],p("university"));v(20pt)
   field([填表日期],p("date"))
  })
  v(calc.max(18pt,39pt - .35*r))
  centerline([吉林省教育厅],16pt,f:zh-strong)
  v(13pt)
  centerline(if have(m("edition_date")){m("edition_date")}else{[　　　　年　　月]},16pt,f:zh-strong)
 }
 br()
 heading([一、课题成员简况])
 tb((50pt,88pt,62pt,70pt,1fr),
   cell([课题名称],n:2),cell(meta.title,n:3),
   cell([课题研究起止年月],n:2),cell(m("research_period"),n:3),
   cell([课题实践起止年月],n:2),cell(m("practice_period"),n:3),
   cell([课题#parbreak()主持#parbreak()人],r:4),cell([姓　名]),cell(host),cell([身份证号]),cell(p("personal_id")),
   cell([职　称]),cell(p("professional_title")),cell([最高学位]),cell(p("degree")),
   cell([学科专业]),cell(p("subject")),cell([研究专长]),cell(p("specialty")),
   cell([所在部门]),cell(p("department")),cell([联系电话]),cell(p("phone")))
 let ms=if have(p("members")){data(p("members"),5,5)}else{
  let a=people.slice(calc.min(people.len(),1)).map(n=>(n,"","","",""))
  a+range(calc.max(0,5 - a.len())).map(_=>("","","","",""))
 }
 tb((50pt,52pt,45pt,57pt,108pt,1fr),
   table.header(cell([课题组#parbreak()主要成员],h:25pt,bottom:5.5pt),..([姓　名],[年　龄],[职　称],[工作单位及部门],[课题分工]).map(it=>cell(it))),
   ..ms.map(r=>(cell([],h:25pt,bottom:5.5pt),..r.map(x=>cell(x,h:25pt,bottom:5.5pt)))).flatten())
 v(15pt)
 heading([二、课题研究工作报告（1000—1500 字）])
 write-area({
  if have(s("body")){s("body")}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {manual-and-structured-bib(slots,mode:"hanging",entries:slots.bib_entries)}
 },285pt,prompt:[内容和结构提示要点：1.研究成果概述；2.研究过程和活动；3.计划执行情况；4.主要变更情况。])
 br()
 heading([三、实践及推广应用情况（500—1000 字）])
 write-area(s("application"),330pt)
 v(21pt)
 heading([四、成果特色（500 字以内）])
 write-area(s("features"),213pt)
 br()
 heading([五、验收材料目录])
 tb((49pt,138pt,68pt,1fr),
  table.header(..([序号],[材料名称],[类别],[备注（发表时间及刊物名称）]).map(it=>cell(it,h:41pt))),
  ..data(p("materials"),3,5).enumerate().map(((i,row))=>(cell(str(i+1)),..row.map(it=>cell(it)))).flatten())
 v(12pt)
 let funding = {
 heading([六、项目经费支出情况])
 tb((83pt,62pt,1fr,78pt,63pt),
  table.header(..([经费来源],[总额#parbreak()（元）],[支出项目名称],[使用金额#parbreak()（元）],[余额#parbreak()（元）]).map(it=>cell(it,h:37pt))),
  ..(([省拨经费],"fund_provincial"),([配套经费],"fund_matching"),([总　计],"fund_total")).map(((x,k))=>(cell(x),..values(p(k),4).map(it=>cell(it)))).flatten())
 }
 context block(breakable:measure(block(width:415pt,funding)).height > 600pt,above:0pt,below:0pt,funding)
 br()
 signing([七、学校主管部门审批意见],[（盖　章）],291pt)
 br()
 signing([八、专家组验收意见],[组长签字：],212pt)
 v(31pt)
 signing([九、省教育厅审批意见（省属高校重点课题）],[（盖　章）],207pt)
}
