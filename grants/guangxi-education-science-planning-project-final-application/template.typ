#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
  show std.heading: set text(size:12pt)
 let named=not meta.is_blind
 let sg=zh-serif+latin-serif
 let m(k)=meta.at(k,default:"")
 let pk(k)=if named {m(k)}else {""}
 let s(k)=slots.at(k,default:none)
 let pp(k)=if named {s(k)}else {none}
 let has(x)=x not in (none,"",[])
 let authors=if named {meta.authors.map(a=>a.name)}else {()}
 let lead=if has(pk("lead")) {pk("lead")}else {authors.at(0,default:"")}
 let txt(n,x,f:sg,b:false)=text(size:n,font:f,weight:if b {"bold"}else {"regular"},top-edge:n,bottom-edge:0pt,x)
 let ct(n,x,f:sg,b:false)=align(center,txt(n,x,f:f,b:b))
 let foot=context {if here().page()>1 {ct(11pt,[—#(here().page())—])}}
 let mar=(x:70.9pt,y:56.7pt)
 let br()=pagebreak(weak:true)
 let hd(x)=block(above:0pt,below:8pt,sticky:true,txt(16pt,x,b:true))
 let pass()=v(15pt)
 let bdr=.55pt
 let cell(x,n:1,hgt:17pt,a:center)=table.cell(colspan:n,align:a+horizon,
  grid(columns:(1fr,0pt),align:(a+horizon,left+horizon),if has(x){txt(10.5pt,x)}else {[]},box(width:0pt,height:hgt)))
 let cells(a)=a.map(x=>cell(x.first(),n:x.last(),hgt:17pt))
 let tablebase(cs,..rows)=table(columns:cs,inset:(x:4pt,y:4pt),stroke:bdr,..rows)
 let frame(note,x,min:0pt)=block(width:100%,above:0pt,below:0pt,stroke:bdr,breakable:true,inset:(x:5pt,y:7pt),{
  if has(note) {
   block(sticky:true,above:0pt,below:7pt,{set text(size:14pt,top-edge:14pt);set par(leading:10.5pt,spacing:10.5pt);note});line(length:100%,stroke:bdr);v(6pt)
  }
  context {
   let height=if has(x){measure(block(width:443pt,above:0pt,below:0pt,x)).height}else {0pt}
   if has(x) { x }
   if height < min {v(min - height)}
  }
 })
 let matrix(k,width,minimum,private:false)={
  let x=if private {pk(k)}else {m(k)}
  let data=if has(x){x.split("\n").filter(l=>l!="").map(l=>{
   let parts=l.split("｜")
   range(width).map(i=>if i==width - 1 {parts.slice(calc.min(i,parts.len())).join("｜")}else {parts.at(i,default:"")})
  })}else {()}
  data+range(calc.max(0,minimum - data.len())).map(i=>range(width).map(j=>""))
 }
 let line(label,x,w:177pt,rule:false)=grid(columns:(w,1fr),align:left+bottom,txt(14pt,label),
  block(width:100%,above:0pt,below:0pt,stroke:if rule {(bottom:.55pt)}else {none},inset:(bottom:1pt),txt(14pt,x)))
 set document(title:meta.title,author:authors)
 set page(paper:"a4",margin:mar,header:none,footer:foot,footer-descent:4pt)
 set text(font:sg,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(leading:10pt,spacing:10pt)
 v(87pt)
 ct(36pt,[广西教育科学规划课题],f:sg,b:true);v(13pt)
 ct(36pt,[结题申请书],f:sg,b:true)
 context{
  let extra=calc.max(0pt,measure(block(width:229pt,txt(14pt,meta.title))).height - 14pt)
  v(calc.max(31pt,49pt - extra))
  pad(x:16pt,{
   let cc=(([课　题　编　号：],pk("project_id")),([课　题　名　称：],meta.title),([课 题 负 责 人：],lead),([负责人所在单位（加盖公章）：],pk("unit")),([课题研究起止时间：],if has(pk("period")){pk("period")}else {[＿＿年＿＿月 至 ＿＿年＿＿月]}),([填　表　日　期：],pk("date")))
   for (i,z) in cc.enumerate(){line(..z,w:if i==3{220pt}else{177pt},rule:i==3);if i < 5{v(43pt)}}
  })
  v(52pt);ct(16pt,[广西教育科学规划领导小组办公室制],b:true)
 }
 br()
 hd([一、结题申请表（请仔细正确地填好）])
 let check(k)={let box0=box(width:9pt,height:9pt,stroke:.55pt,baseline:14%,align(center+horizon,if m("appraisal")==k{txt(7pt,[√])}));box0}
 let kind=[（请于框内打√）　#check("会议鉴定")会议鉴定（如现场答辩）　#check("通讯鉴定")通讯鉴定（如集中受理）]
 tablebase((1.22fr,1.60fr,1.03fr,1.42fr,.81fr,1.72fr),..cells((
  ([课题编号],1),(pk("project_id"),1),([课题负责人],1),(lead,1),([手机号],1),(pk("phone"),1),
  ([课题名称],1),(meta.title,5),([所在单位],1),(pk("unit"),3),([电子信箱],1),(pk("email"),1),
  ([身份证号],1),({let id=pk("identity");let chars=id.clusters();grid(columns:range(18).map(i=>1fr),stroke:(right:.55pt),..range(18).map(i=>align(center,if i==17 {chars.slice(calc.min(i,chars.len())).join()}else {chars.at(i,default:"")})))},5),
  ([通讯地址],1),(pk("address"),3),([邮政编码],1),(pk("postal"),1),
  ([鉴定形式],1),(kind,5),
  ([课题变更情况],1),([如存在课题负责人、所在单位及课题名称等变更，请填写；如无，则填无。#linebreak()#pk("changes")],5))))
 let count=if m("staff_scope")=="中小学和教育行政部门" {15}else {10}
 let members0=if has(pk("members")) {matrix("members",7,count,private:true)}else {
  let ns=authors.slice(calc.min(authors.len(),1)).map(x=>(x,"","","","","",""))
  ns+range(calc.max(0,count - ns.len())).map(i=>("","","","","","",""))
 }
 let members=members0.slice(0,calc.min(count,members0.len()))
 tablebase((1.04fr,.63fr,.70fr,.39fr,1.18fr,.56fr,.40fr,.52fr,1.30fr,1.04fr),
   table.header(cell([课题组名单],n:1),cell([填写结题时最终名单，应与课题管理系统一致。中小学和教育行政部门限15人，其他单位限10人，不含课题负责人。],n:9),
   ..([ ],[序号],[姓名],[性别],[工作单位],[专业职称],[行政职务],[研究分工],[身份证号],[本人亲笔签名]).map(x=>cell(x))),
   ..members.enumerate().map(((i,r))=>(cell([],hgt:12pt),cell([成员 #(i + 1)],hgt:12pt),..r.map(x=>cell(x,hgt:12pt)),cell([],hgt:12pt))).flatten())
 let declaration=[本课题申请鉴定的研究成果不存在知识产权争议；广西教育科学规划领导小组办公室在保护作者知识产权的基础上拥有宣传介绍、推广应用本课题研究成果的权力。特此声明。]
 tablebase((53pt,1fr),
  cell([负责人声明]),cell({par(declaration);v(13pt);align(right,[课题负责人（须亲笔签名并按手印）：])},a:left),
  cell([课题管理单位审核意见]),cell({
    par([课题负责人所在单位为市属及以下单位的，此处须盖所在市级教育科学规划办或教育科学研究所公章；课题负责人所在单位为其他单位的，此处盖所在单位公章。])
    if has(pp("review-opinion")) {pp("review-opinion")}
    block(width:100%,breakable:false,above:15pt,below:0pt,align(right,[单位（部门）负责人签字：#linebreak()单位（部门）公章：#linebreak()日期：]))
  },a:left))
 br()
 hd([二、工作报告（不超过 2000 字）])
 frame([内容提示：研究的主要过程和活动；研究计划执行情况；研究变更情况（课题负责人、课题名称、研究内容、成果形式、管理单位、完成时间等）；成果的出版、发表情况，转载、采用、引用情况；成果的代表作等。],s("work-report"),min:557pt)
 br()
 v(50pt)
 hd([三、研究总报告（不少于 10000 字，可自行加页）])
 frame([内容提示：课题研究的指导思想、理论基础、研究目标；课题研究的主要内容和研究方法；取得的主要成果和学术价值（主要结论、创新观点、突破性进展）；研究成果推广的范围和取得的社会效益；主要研究成果目录（成果名称、形式、字数、出版单位或发表刊物名称）；研究中存在的问题；今后的研究设想。],{
  if has(s("abstract")) {s("abstract")}
  slots.body
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {({render-bib(slots.at("bib_manual", default: none));if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}})}
 },min:437pt)
 br()
 v(83pt)
 hd([四、研究总报告查重报告粘贴处])
 frame([内容提示：由课题组自行选用任意官方数据库查重工具对本课题研究总报告进行查重，可将查重报告（简明报告）图片在保障清晰度的前提下缩放粘贴于此处，也可直接用查重报告（简明报告）复印件替换本页。],s("similarity-report"),min:490pt)
 page(paper:"a4",flipped:true,margin:mar,footer:foot,footer-descent:4pt,{
  hd([五、重要的阶段研究成果])
  let rows=matrix("results",7,10)
  tablebase((.534fr,3.606fr,1.386fr,1.260fr,.882fr,1.386fr,2.407fr,2.759fr),
    table.header(..([序号],[成果名称（标题）],[作者姓名],[成果形式],[字数],[时间或#linebreak()完成年月],[出版单位或发表报刊#linebreak()名称、日期、期号],[获奖、转载、采纳或县级以上大会介绍等情况]).map(x=>cell(x,hgt:43pt))),
    ..rows.enumerate().map(((i,r))=>(cell(str(i + 1),hgt:28pt),..r.enumerate().map(((j,x))=>cell(if j==1 and not named {[]}else {x},hgt:28pt)))).flatten())
 })
 hd([六、课题资助经费总决算（有资助经费的课题组填写）])
 let years=matrix("years",5,0,private:true).at(0,default:("","","","",""))
 let funds=matrix("funds",7,5,private:true)
 let cols=(2.269fr,1.178fr,1.178fr,1.178fr,1.178fr,1.178fr,1.179fr)
 tablebase(cols,cell([批准资助金额]),cell([#pk("approved")　元],n:2),cell([资助总金额],n:2),cell([#pk("actual")　元],n:2),
  cell([经费使用情况],n:7),
  cell([开支项目]),..years.map(x=>cell([#x 年])),cell([总计]),
  ..funds.map(r=>r.map(x=>cell(x))).flatten(),
  cell([合计]),..matrix("sum_totals",6,0,private:true).at(0,default:("","","","","","")).map(x=>cell(x)))
 pass()
 hd([七、申请免于鉴定的理由（申请者填写）])
 frame([内容提示：本表由课题负责人填写，须写明免于鉴定的理由，并提供相关的证明材料，可另附页。免于鉴定的条件详见《广西教育科学规划课题结题鉴定管理细则》的相关条款。],pp("exemption"),min:297pt)
}
