#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 let blind=meta.is_blind
 let authors=if blind{()}else{meta.authors}
 let lead=authors.at(0,default:(:))
 let n(a)=a.at("name",default:"")
 let u(a)=a.at("affiliation_list",default:()).map(e=>e.name).join("；")
 let g(k)={let z=meta.at(k,default:"");if z==none{""}else{str(z)}}
 let p(k)=if blind{""}else{g(k)}
 let split(x)=x.replace("｜","|").split("|")
 let rows(x)=x.replace("；",";").split(";").filter(y=>y!="").map(split)
 let safe(x,w)=context {
  let v=if x==none{""}else{str(x)}
  for k in v.matches(regex("[!-~]+|[^!-~]+")){
   let z=k.text
   if z.match(regex("^[!-~]+$"))==none or measure(text(z)).width<=w{text(z)}
   else{let buf="";for c in z.clusters(){if buf!="" and measure(text(buf+c)).width>w{text(buf);linebreak();buf=c}else{buf+=c}};text(buf)}
  }
 }
 let slot(k)=slots.at(k,default:[])
 let c(x,i)=x.at(i,default:"")
 let unit=if p("unit")==""{u(lead)}else{p("unit")}
 let vertical(x)=stack(dir:ttb,spacing:16pt,..x.clusters())
 let hc(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
 let field-line(x)=block(width:295pt,stroke:(bottom:.45pt),above:0pt,below:0pt,hc(15pt,safe(x,286pt)))
 let H(x)=block(sticky:true,above:0pt,below:7pt,pad(left:18pt,text(font:zh-sans,size:16pt,x)))
 let F(x)=block(width:100%,stroke:.55pt,above:0pt,below:0pt,inset:4pt,breakable:true,x)
 let C(x)=table.cell(breakable:false,x)
 let field(k,x)=grid(columns:(103pt,1fr),align:horizon,k,field-line(x))
 show: oni-academic-defaults
  show std.heading: set text(size:12pt)
 set document(title:meta.title,author:authors.map(n))
 set text(font:zh-serif,size:14pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
 set par(leading:10pt,spacing:10pt)
 set page(paper:"a4",margin:(x:72pt,top:74pt,bottom:89pt),footer-descent:30%,footer:context {
  let i=counter(page).get().first()
  if i > 1{align(center,text(font:latin-serif,size:9pt,str(i)))}
 })
 let cover(q)={
  v(25pt*q)
  pad(left:24pt,text(size:12pt)[（2026年度）])
  v(58pt*q)
  align(center,text(font:zh-serif,size:20pt,weight:"bold")[教育部福建师范大学基础教育课程研究中心])
  v(48pt*q)
  align(center,text(font:zh-sans,size:24pt,weight:"bold")[开放课题结项审批书])
  v(88pt*q)
  pad(left:28pt,right:13pt,{
   set text(font:zh-fangsong,size:16pt)
   for (k,x) in (([课 题 名 称],meta.title),([课题批准号],p("code")),([负责人姓名],n(lead)),([所 在 单 位],unit),([填 表 日 期],p("date"))){
    field(k,x);v(20pt*q)
   }
  })
  v(112pt*q)
  align(center,text(size:16pt,weight:"bold")[教育部福建师范大学基础教育课程研究中心])
  v(9pt*q)
  align(center,text(size:16pt)[2026年6月修订])
 }
 context {
  let fit(l:0.0,r:1.0,n:8)={let m=(l+r)/2;if n==0{l}else if measure(block(width:451pt,cover(m))).height < 670pt{fit(l:m,r:r,n:n - 1)}else{fit(l:l,r:m,n:n - 1)}}
  cover(fit())
 }
 pagebreak(weak:true)
 v(42pt)
 align(center,text(font:zh-sans,size:18pt)[声　明])
 v(34pt)
 pad(x:18pt,{
  set par(leading:11pt,spacing:11pt,first-line-indent:2em)
  [#h(2em)本课题研究成果不存在知识产权和课题组成员排序争议；教育部福建师范大学基础教育课程研究中心保护作者的知识产权，拥有宣传介绍、推广应用本成果的权力。特此声明。]
 })
 v(21pt)
 pad(left:203pt,[课题负责人（签字）])
 v(12pt)
 pad(left:312pt,[年　月　日])
 pagebreak(weak:true)
 H[一、基本信息]
 v(6pt)
 set block(spacing:0pt)
 table(columns:(70pt,1fr,90pt,120pt),stroke:.55pt,align:center+horizon,inset:(x:4pt,y:5pt),
  hc(44pt,box(width:100%,[课题名称])),safe(meta.title,165pt),[课题批准号],safe(p("code"),110pt))
 table(columns:(31pt,84pt,102pt,91pt,1fr),stroke:.55pt,align:center+horizon,inset:(x:5pt,y:4pt),
  table.cell(rowspan:3,vertical("负责人")),
  hc(23pt,[姓 名]),safe(n(lead),91pt),[职务/职称],safe(p("rank"),132pt),
  hc(23pt,[工作单位]),table.cell(colspan:3,align:left+horizon,grid(columns:(1fr,159pt),align:horizon,safe(unit,150pt),align(right,text(font:zh-kai,fill:rgb("#ff0000"))[（本页加盖单位公章）]))),
  hc(23pt,[手机号码]),safe(p("phone"),91pt),[电子邮箱],safe(p("email"),132pt))
 let memb=rows(p("team"))
 let cols=(31pt,92pt,92pt,82pt,1fr)
 let group=[课题组成员名单（不包含课题负责人，最多不超过14人）]
 let th=([姓 名],[单 位],[职 称],[承担任务])
 if authors.len() <= 1{
  table(columns:cols,stroke:.55pt,align:center+horizon,inset:(x:4pt,y:3pt),
   table.cell(rowspan:12,vertical("主要成员")),table.cell(colspan:4,hc(29pt,group)),..th,
   ..range(10).map(_=>(hc(23pt,[]),[],[],[])).flatten())
 } else {
  table(columns:cols,stroke:.55pt,align:center+horizon,inset:(x:4pt,y:3pt),
   table.header([主要成员],table.cell(colspan:4,hc(25pt,group)),[],..th),
   ..range(authors.len() - 1).map(i=>{
    let a=authors.at(i+1)
    let m=memb.at(i,default:())
    (C(hc(22pt,[])),C(safe(n(a),83pt)),C(safe(u(a),83pt)),C(safe(c(m,0),73pt)),C(safe(c(m,1),144pt)))
   }).flatten())
 }
 pagebreak(weak:true)
 set block(spacing:10pt)
 let narrative(title,prompt,x,bib:false)={
  H(title)
  let contents={
   block(sticky:true,below:0pt,prompt)
   line(length:100%,stroke:.45pt)
   v(3pt)
   x
   if bib and (slots.at("bibliography",default:none) not in (none,[],[ ])){render-bib(slots.bibliography)}
  }
  context {
   let z=measure(block(width:443pt,contents)).height
   let page-frame=if bib{578pt}else{640pt}
   if z < page-frame - 22pt{block(width:100%,height:page-frame,stroke:.55pt,inset:4pt,breakable:false,contents)}
   else{F(contents)}
  }
 }
 set text(size:12pt)
 narrative([二、课题研究报告（不超过5000字）],[#text(size:14pt,weight:"bold")[内容提示：]1.内容与方法；2.结论与对策；3.成果与影响；4.改进与完善。],slot("body"),bib:true)
 pagebreak(weak:true)
 narrative([三、课题工作情况],[课题研究的主要过程和活动；研究计划执行情况；课题公开报告会、公开课简况（时间、地点、听众）；同行听众反馈意见；研究变更情况（课题负责人、主要成员、完成时间等）。],slot("work"))
 pagebreak(weak:true)
 H[四、主要成果]
 let rs=rows(g("results"))
 table(columns:(46pt,67pt,176pt,51pt,1fr),stroke:.55pt,align:center+horizon,inset:(x:4pt,y:4pt),
  table.header(table.cell(colspan:5,hc(22pt,[研究成果])),hc(38pt,[序号]),[作者],[成果名称（标题）],[成果形式],[出版单位或发表刊物名称、期号（时间）]),
  ..range(if rs.len()==0{8}else{rs.len()}).map(i=>{
   let a=rs.at(i,default:())
   (C(hc(34pt,safe(c(a,0),37pt))),C(safe(if blind{""}else{c(a,1)},58pt)),C(safe(c(a,2),167pt)),C(safe(c(a,3),42pt)),C(safe(if blind{""}else{c(a,4)},101pt)))
  }).flatten())
 v(12pt)
 H[五、申请免于鉴定的理由（申请者填写此栏）]
 F({
  [符合以下条件，可申请免于鉴定：课题研究成果在南京大学“中文社会科学引文索引来源期刊目录”（CSSCI）或北京大学“中文核心期刊要目总览”公开发表；研究成果在《人民日报》《光明日报》《中国教育报》国家级报纸上发表；研究成果被《中国人民大学复印报刊资料》全文转载等。]
  v(10pt)
  [理由：]
  slot("exemption")
  if slot("exemption")==[]{v(21pt)}
  block(sticky:true,above:10pt,[证明材料（可另附页）])
  slot("appendix")
  if slot("appendix")==[]{v(25pt)}
 })
 pagebreak(weak:true)
 set text(size:14pt)
 H[六、课题负责人所在单位审核意见]
 block(breakable:false,F({
  text(fill:rgb("#ff0000"))[审核意见示例：]
  v(7pt)
  text(fill:rgb("#ff0000"))[第一，已完成立项申请表预期研究目标，符合结题条件。]
  v(7pt)
  text(fill:rgb("#ff0000"))[第二，不存在成果完成单位或者人员名次排序异议和权属方面的争议。]
  v(7pt)
  text(fill:rgb("#ff0000"))[第三，课题资料齐全，符合结题通知的各项要求。]
  v(101pt)
  grid(columns:(1fr,1fr),align:center,[单位公章],[单位负责人（签字）])
  v(31pt)
  pad(left:304pt,[年　月　日])
  v(14pt)
 }))
 v(17pt)
 H[七、教育部福建师范大学基础教育课程研究中心鉴定意见]
 let box-mark=box(width:10pt,height:10pt,stroke:.55pt,baseline:1pt)
 table(columns:(126pt,1fr),stroke:.55pt,align:center+horizon,inset:(x:6pt,y:4pt),
  hc(28pt,[是否通过鉴定]),[通过　#box-mark#h(42pt)不通过　#box-mark],
  hc(47pt,[综合等级]),stack(dir:ttb,spacing:6pt,[优　　#box-mark#h(35pt)良　　　#box-mark],[合格　#box-mark#h(35pt)不合格　#box-mark]))
 block(breakable:false,F({
  v(126pt)
  grid(columns:(1fr,1fr),align:center,[公章],[负责人签名])
  v(33pt)
  pad(left:309pt,[年　月　日])
  v(15pt)
 }))
}
