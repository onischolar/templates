#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
  show std.heading: set text(size:12pt)
 let named=not meta.is_blind
 let m(k)=meta.at(k,default:"")
 let p(k)=if named {m(k)}else {""}
 let s(k)=slots.at(k,default:none)
 let ps(k)=if named {s(k)}else {none}
 let names=if named {meta.authors.map(a=>a.name)}else {()}
 let lead=if p("lead") in ("",none) {names.at(0,default:"")}else {p("lead")}
 let song=zh-serif+latin-serif
 let tx(n,x,f:song,b:false)=text(size:n,font:f,weight:if b {"bold"}else {"regular"},x)
 let ctr(n,x,f:song,b:false)=align(center,tx(n,x,f:f,b:b))
 let br()=pagebreak(weak:true)
 let hd(x)=block(sticky:true,above:0pt,below:9pt,tx(16pt,x,f:zh-strong,b:true))
 let cell(x,n:1)=table.cell(colspan:n,align:center+horizon,
   grid(columns:(1fr,0pt),align:(center+horizon,left+horizon),if x==none {[]}else {tx(10.5pt,x)},box(width:0pt,height:17pt)))
 let pairs(xs)=xs.map(x=>cell(x.first(),n:x.last()))
 let table0(cols,..rows,inset:(x:2pt,y:4.5pt))=table(columns:cols,stroke:.5pt,inset:inset,..rows)
 let frame(x,min:0pt)=block(width:100%,breakable:true,above:0pt,below:0pt,stroke:.5pt,inset:7pt,{
   if x!=none {x}
   context{
     let ht=if x==none {0pt}else {measure(block(width:401pt,above:0pt,below:0pt,x)).height}
     if ht < min {v(min - ht)}
   }
 })
 let sign(x)=block(width:100%,above:6pt,below:0pt,breakable:false,align(right,[#x#linebreak()#v(12pt)年　月　日]))
 let seal=[公　章　　　　负责人（签章）]
 set document(title:meta.title,author:names)
 set page(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer-descent:12pt,footer:context{
   if here().page()>1 {ctr(11pt,str(here().page()-1))}
 })
 set text(font:song,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(leading:8pt,spacing:8pt)
 let line0(k,x)=grid(columns:(108pt,1fr),align:left+bottom,tx(14pt,k),
   block(width:100%,above:0pt,below:0pt,inset:(bottom:3pt),tx(14pt,x)))
 v(86pt);ctr(24pt,[广东省哲学社会科学规划项目],f:zh-strong,b:true)
 v(72pt);ctr(24pt,[鉴定结项审批书],f:zh-strong,b:true)
 context {
 let entries=(([项目批准号],p("number")),([项目类别],m("project_kind")),([学科分类],m("discipline")),([项目名称],meta.title),([项目负责人],lead),([所在单位],p("unit")),([填表日期],if p("dated") not in (none,"") {p("dated")}else {[年　月　日]}))
 let details(px,example:false)=pad(x:px,{
   for (i,item) in entries.enumerate(){line0(item.first(),if example{[字]}else{item.last()});if i < 6 {v(if i in (1,2) {15pt}else {9pt})}}
 })
 let px=if measure(block(width:415pt,details(68pt))).height>240pt{45pt}else{68pt}
 let extra=calc.max(0pt,measure(block(width:415pt,details(px))).height - measure(block(width:415pt,details(px,example:true))).height)
 v(calc.max(28pt,106pt - extra))
 details(px)
 v(calc.max(20pt,81pt - calc.max(0pt,extra - 78pt)));ctr(14pt,[广东省哲学社会科学规划专项小组])
 v(8pt);ctr(14pt,[二〇二四年九月修订])
 }
 br()
 v(23pt)
 set text(size:14pt,top-edge:14pt)
 ctr(22pt,[声　明],f:zh-strong,b:true);v(11pt)
 set par(first-line-indent:(amount:28pt,all:true),leading:14pt,spacing:14pt)
 par([本人所提交的广东省哲学社会科学规划项目研究成果不存在知识产权争议，无虚构成果名称、发表刊物信息或作者署名等问题；成果形式和内容符合预期研究目标；引文、注释和参考文献等标注符合学术规范要求。])
 par([广东省哲学社会科学规划专项小组享有宣传介绍、推广应用本成果的权力，但保留作者的署名权。])
 par([特此声明])
 block(width:100%,above:30pt,below:0pt,breakable:false,{
   pad(left:112pt,tx(14pt,[项目负责人（签章）：]));v(4pt);pad(left:134pt,tx(14pt,[年　月　日]))
 })
 v(60pt);ctr(16pt,[填 表 说 明],f:zh-strong,b:true);v(12pt)
 par([一、本表适用于广东省哲学社会科学规划各类项目鉴定结项申请。])
 par([二、表内各栏目按有关规定认真如实填写。无内容填写的栏目可空白。])
 par([三、本表用 A4 纸双面打印，左侧装订，经项目负责人所在单位审核后，报送省哲学社会科学规划专项小组。])
 br()
 set text(size:12pt,top-edge:12pt)
 set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
 hd([一、数据表])
 table0((1.937fr,2.509fr,1.575fr,2.626fr),
   ..pairs((([鉴定结项成果名称],1),(m("result_title"),3),([预期成果形式],1),(m("expected_media"),1),([最终成果形式],1),(m("result_media"),1),([预期完成时间],1),(m("expected_date"),1),([实际完成时间],1),(m("done_date"),1),([成果字数],1),([#m("size_wan") 万字],1),([计划出版时间及出版单位],1),(m("publication"),1),([获省部级以上奖项情况],1),(m("awards"),3),([转摘、引用情况],1),(m("reuse"),3))))
 v(9pt)
 table0((.558fr,1.080fr,1.057fr,.660fr,.675fr,.705fr,.366fr,.975fr,1.095fr,1.470fr),
   table.cell(rowspan:5,align:center+horizon,tx(10.5pt,[项#linebreak()目#linebreak()负#linebreak()责#linebreak()人])),
   ..pairs((
     ([姓　名],1),
     (lead,1),
     ([性别],1),
     (p("gender"),1),
     ([民　族],2),
     (p("ethnicity"),1),
     ([出生日期],1),
     (p("dob"),1),
     ([所在单位],1),
     (p("unit"),3),
     ([行政职务],2),
     (p("job"),1),
     ([专业职务],1),
     (p("professional_job"),1),
     ([研究专长],1),
     (p("specialty"),3),
     ([学　历],2),
     (p("education"),1),
     ([学　位],1),
     (p("degree"),1),
     ([通信地址],1),
     (p("address"),6),
     ([邮政编码],1),
     (p("postal"),1),
     ([手机号码],1),
     (p("phone"),4),
     ([电子邮箱],2),
     (p("email"),2),
   )))
 let rows(k,w,min,inprivate:false)={
   let x=if inprivate {p(k)}else {m(k)}
   let lines=if x in (none,"") {()}else {x.split("\n").filter(line=>line!="").map(line=>{
     let xs=line.split("｜")
     range(w).map(j=>if j==w - 1 {xs.slice(calc.min(j,xs.len())).join("｜")}else {xs.at(j,default:"")})
   })}
   lines + range(calc.max(0,min - lines.len())).map(i=>range(w).map(j=>""))
 }
 let mr=if named and p("members") in (none,"") and names.len() > 1 {
   let ns=names.slice(1).map(n=>(n,"","",""))
   ns + range(calc.max(0,8 - ns.len())).map(i=>("","","",""))
 }else {rows("members",4,8,inprivate:true)}
 let member-table(xs,first:false)=table0((.504fr,1.428fr,2.96fr,1.324fr,2.445fr),
   table.header(cell(if first {[课题组]}else {[]}),cell([姓　名]),cell([单　位]),cell([职　称]),cell([承担任务])),
   ..xs.enumerate().map(((i,r))=>(cell(if first and i >= 2 {(("主","要","成","员").at(i - 2,default:""))}),..r.map(x=>cell(x)))).flatten())
 v(7pt)
 member-table(mr.slice(0,8),first:true)
 if mr.len() > 8 {member-table(mr.slice(8))}
 br()
 hd([二、项目及成果简介])
 frame({
   tx(10.5pt,[内容提示：1、研究的目的和意义；2、立项设计（基本思路）及执行情况；3、成果的主要内容和重要观点或对策建议（详写）；4、成果的学术价值、实践意义和社会影响；5、成果的不足或欠缺等。5000 字左右。])
   v(13pt)
   for (k,v0) in (([项目批准号],p("number")),([项目名称],meta.title),([成果名称],m("result_title")),([成果形式],m("result_media"))){block(above:0pt,below:8pt,[#k：#v0])}
   v(13pt)
   let ab=s("abstract")
   if ab!=none {ab}
   slots.body
   let bib=if slots.at("bibliography",default:none) not in (none,[],[ ]) {slots.at("bib_manual",default:none);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}}else {none}
   if bib!=none and bib!=[] {bib}
 },min:568pt)
 br()
 hd([三、课题组主要阶段性成果])
 let outcomes=rows("stages",5,6)
 table0((.437fr,1.095fr,3.105fr,.780fr,3.178fr),table.header(..([序号],[作　者],[成果名称],[成果形式],[出版或发表单位、时间#linebreak()收录、转摘、引用和应用情况#linebreak()（如发表在核心期刊请加粗期刊名）]).map(x=>cell(x))),
   ..outcomes.enumerate().map(((i,r))=>(cell(if i < 3 or r.any(x=>x!=""){str(i + 1)}),..r.slice(0,4).enumerate().map(((j,x))=>cell(if j==3 and r.at(4)!="" {[#text(weight:"bold",r.at(4))#if x!="" {linebreak(); x}]}else if j!=0 or named {x}else {[]})))).flatten())
 v(14pt);hd([四、建议回避鉴定的专家名单])
 frame({tx(10.5pt,[课题组须填写专家姓名、工作单位、职称等信息，并说明建议回避鉴定的理由；建议回避专家人数不超过 3 人。])
   let rx=rows("recusals",4,0,inprivate:true)
   for row in rx.slice(0,calc.min(3,rx.len())){linebreak();row.filter(x=>x!="").join("　")}
 },min:174pt)
 br()
 hd([五、申请免于鉴定的理由])
 frame({
   tx(10.5pt,[
  重大项目凡符合下列条件之一的，可申请免于鉴定：①项目成果（含阶段性成果）获得省部级二等奖及以上奖项；②项目成果（含阶段性成果）得到省部级正职以上（含）领导肯定性批示；③项目成果以项目负责人作为第一署名人在 CSSCI 来源期刊和中央“三报一刊”即《人民日报》、《光明日报》、《经济日报》和《求是》杂志发表理论文章 3 篇（含 3 篇）以上；④最终成果涉及党和国家秘密不宜公开鉴定，且成果质量已得到相关省部级以上部门采纳的。

  常规项目和研究专项符合下列条件之一的，可申请免于鉴定：①项目成果（含阶段性成果）获得省部级三等奖及以上奖项；②项目成果（含阶段性成果）提出的理论观点、对策建议得到省部级副职及以上领导肯定性批示，或被厅（局）级及以上党政机关采纳；③项目成果以项目负责人作为第一署名人在 CSSCI 来源期刊和中央“三报一刊”发表理论文章 2 篇（含 2 篇）以上；④最终成果涉及党和国家秘密不宜公开鉴定，且成果质量已得到相关厅局级及以上部门采纳的。
  ]);v(10pt)
   if ps("exemption")!=none {ps("exemption")}
   v(154pt);sign([项目负责人（签章）：])
 },min:430pt)
 br()
 hd([六、经费决算])
 table0((1.236fr,1.545fr,1.245fr,1.5fr,1.351fr,1.673fr),..pairs((([批准经费],1),([#p("budget") 万元],1),([实拨经费],1),([#p("allocated") 万元],1),([已支出经费],1),([#p("spent") 万元],1))),
   table.cell(rowspan:2,align:center+horizon,[剩余经费]),cell([已拨经费剩余：#p("remainder") 万元],n:2),table.cell(rowspan:2,colspan:3,align:left+top,[剩余经费支出计划：#p("finance_plan")]),cell([未拨预留经费：#p("reserved") 万元],n:2))
 frame({
   [为确保拨付预留经费的准确性，请务必填写所在单位现使用的账户：];v(7pt)
   for (k,x) in (([户　名],p("account_name")),([账　号],p("account_no")),([开户行],p("bank"))){block(above:0pt,below:7pt,[#k　#x])}
 },min:95pt)
 frame({ctr(13pt,[单位财务部门意见])
   if ps("finance-opinion")!=none {ps("finance-opinion")}
   v(48pt);sign(seal)
 },min:104pt)
 br()
 hd([七、所在单位审核意见])
 frame({
   par([项目负责人填报的信息属实，提交的材料复印件与原件相符。])
   par([项目研究成果无政治导向问题，无违反学术道德和学术规范的情况；阶段性成果在项目研究期间完成，与研究主题直接相关；最终成果形式和内容符合预期研究目标。])
   par([经费使用符合相关规定。])
   v(32pt);sign(seal)
 },min:235pt)
 v(18pt);hd([八、附件材料])
 for q in ([项目立项申请书签字盖章版（可为扫描复印件）；],[项目经费支出明细（由项目负责人所在单位财务部门出具并加盖公章）；],[文献查重报告首页纸质版（由出具报告的机构或项目负责人所在单位科研管理部门加盖公章；研究报告、专著及未发表的论文需查重，已发表的论文可不提供）；],[《广东省哲学社会科学规划项目重要事项变更审批表》复印件（如无变更可不提供）；],[申请免于鉴定的相关佐证材料；],[其他。]).enumerate(){par([#(q.first()+1)、#q.last()])}
 if named and ps("attachments")!=none {ps("attachments")}
}
