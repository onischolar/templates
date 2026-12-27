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
 let slot(k) = {
  let content = slots.at(k, default: [])
  if content in (none, [], [ ], "") or k in ("bibliography", "bib_manual") { content }
  else {
   set block(spacing: 8pt)
   set par(spacing: 14pt)
   content
  }
 }
 let c(x,i)=x.at(i,default:"")
 let funding=split(p("funds"))
 let lead-info=split(p("lead_info"))
 let results=split(g("outcomes"))
 let team=rows(p("team"))
 let unit=if p("unit")==""{u(lead)}else{p("unit")}
 let hc(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
 let F(x)=block(width:100%,above:0pt,below:0pt,stroke:.5pt,inset:6pt,breakable:true,x)
 let H(x,font:zh-serif)=block(sticky:true,above:7pt,below:8pt,text(font:font,size:15pt,x))
 let C(x)=table.cell(breakable:false,x)
 let vertical(x)=stack(dir:ttb,spacing:41pt,..x.clusters())
 let cover-rule(x)=block(width:262pt,stroke:(bottom:.5pt),above:0pt,below:0pt,hc(17pt,safe(x,246pt)))
 let optional(m,w,x)=context {let z=measure(block(width:w,x)).height;x;if z < m{v(m - z)}}
 show: oni-academic-defaults
  show std.heading: set text(size:14pt)
 set document(title:meta.title,author:authors.map(n))
 set text(font:zh-serif,size:14pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
 set par(leading:10pt,spacing:10pt)
 show footnote.entry: it=>pad(bottom:12pt,it)
 show figure.where(kind:"proof"):set block(above:5pt,below:5pt)
 show figure.where(kind:"algorithm"): it=>block(above:6pt,below:6pt,{
  show line:rule=>block(above:3pt,below:3pt,rule)
  it
 })
 show raw.where(block:true):set block(above:5pt,below:5pt)
 set page(paper:"a4",margin:(left:71pt,right:58pt,top:75pt,bottom:74pt),footer-descent:2%,footer:context {
  let num=counter(page).get().first()
  if num > 0 {align(center,text(font:latin-serif,size:10pt,str(num)))}
 })
 counter(page).update(0)
 let cover(q)={
  text(font:zh-sans,size:16pt,weight:"bold")[附件1]
  v(12pt*q)
  align(center,text(font:zh-sans,size:22pt,weight:"bold")[西昌学院中华传统文化学院])
  v(66pt*q)
  align(center,text(size:26pt,weight:"bold")[结项审批书])
  v(164pt*q)
  pad(left:50pt,right:9pt,{
   set text(size:16pt)
   for (k,x) in (([项 目 编 号 ：],p("code")),([项 目 名 称 ：],meta.title),([项目负责人：],n(lead)),([所 在 单 位 ：],unit),([填 表 日 期 ：],if p("date")==""{"年　　月　　日"}else{p("date")})){
    grid(columns:(119pt,1fr),align:horizon,k,cover-rule(x));v(6pt*q)
   }
  })
  v(54pt*q)
  align(center,text(size:16pt)[西昌学院中华传统文化学院])
  v(12pt*q)
  align(center,text(size:16pt)[2026年制])
 }
 context {
  let fit(l:0.0,r:1.0,n:8)={let m=(l+r)/2;if n==0{l}else if measure(block(width:466pt,cover(m))).height < 682pt{fit(l:m,r:r,n:n - 1)}else{fit(l:l,r:m,n:n - 1)}}
  cover(fit())
 }
 pagebreak(weak:true)
 v(38pt)
 align(center,text(size:18pt,weight:"bold")[说　明])
 v(48pt)
 pad(left:0pt,right:20pt,{
  set text(font:zh-fangsong,size:16pt)
  set par(leading:13pt,spacing:13pt)
  [#h(1.8em)一、按照表内栏目和有关规定认真如实填写，所填栏目不够用时可加附页。]
  parbreak()
  [#h(2em)二、结项审批书一式2份。]
  parbreak()
  [#h(2em)三、所附结项成果应与合同承诺成果一致。]
 })
 pagebreak(weak:true)
 counter(page).update(0)
 H[一、数据表]
 set block(spacing:0pt)
 let span(k,x,a:center+horizon)=table.cell(colspan:k,align:a,x)
 table(columns:(99pt,124pt,110pt,1fr),stroke:.5pt,inset:(x:5pt,y:4pt),align:center+horizon,
  span(4,hc(23pt,[项　目　基　本　情　况])),
  hc(23pt,[项目名称]),span(3,safe(meta.title,342pt),a:left+horizon),
  hc(23pt,[项目类别]),safe(g("kind"),112pt),[项目批准号],safe(p("code"),120pt),
  hc(56pt,[原计划成果形式]),safe(c(results,0),112pt),[最终成果形式],safe(c(results,1),120pt),
  hc(56pt,[原计划完成时间]),safe(if blind{""}else{c(results,2)},112pt),[最终完成时间],safe(if blind{""}else{c(results,3)},120pt),
  span(4,hc(23pt,[项目负责人及课题组成员情况])),
  hc(23pt,[项目负责人]),safe(n(lead),112pt),[所在单位],safe(unit,120pt),
  hc(23pt,[行政职务]),safe(c(lead-info,0),112pt),[专业职务],safe(c(lead-info,1),120pt),
  hc(23pt,[研究特长]),safe(c(lead-info,2),112pt),[联系电话],safe(c(lead-info,3),120pt))
 let cols=(30pt,83pt,92pt,78pt,1fr)
 let th=([姓 名],[单 位],[职 称],[承 担 任 务])
 if authors.len() <= 1{
  table(columns:cols,stroke:.5pt,inset:(x:4pt,y:4pt),align:center+horizon,
   table.cell(rowspan:6,vertical("课题组成员")),hc(23pt,th.first()),..th.slice(1),
   ..range(5).map(_=>(hc(40pt,[]),[],[],[])).flatten())
 }else{
  table(columns:cols,stroke:.5pt,inset:(x:4pt,y:4pt),align:center+horizon,
   table.cell(rowspan:authors.len(),breakable:true,stack(dir:ttb,spacing:12pt,.."课题组成员".clusters())),hc(23pt,th.first()),..th.slice(1),
   ..range(authors.len() - 1).map(i=>{
    let a=authors.at(i+1);let z=team.at(i,default:())
    (C(hc(27pt,safe(n(a),74pt))),C(safe(u(a),83pt)),C(safe(c(z,0),69pt)),C(safe(c(z,1),169pt)))
   }).flatten())
 }
 pagebreak(weak:true)
 F({
  block(sticky:true,below:2pt,align(center,text(size:12pt,weight:"bold")[最终成果（包括成果名称、字数、完成人、出版单位及时间、获奖情况等）]))
  line(length:100%,stroke:.45pt)
  v(4pt)
  optional(213pt,450pt,if blind{[]}else{slot("achievements")})
 })
 v(9pt)
 text(size:12pt)[注：课题组主要成员按成果(计划)出版或发表时的实际署名顺序填写。]
 v(46pt)
 H[二、课题研究情况摘要]
 F(optional(205pt,450pt,slot("summary")))
 H[三、研究工作总结（本栏可加页）]
 F({
  block(sticky:true,below:5pt,[要内容提示：1.项目预期研究计划的执行情况；2.成果研究内容及方法的创新程度、突出特色和主要建树；3.成果的学术价值和应用价值，以及社会影响和效益；4.成果存在的不足或欠缺，尚需深入研究的问题等。2000字左右。])
  optional(285pt,450pt,slot("body"))
  if slots.at("bibliography",default:none) not in (none,[]){render-bib(slots.bibliography)}
  slot("appendix")
 })
 H[四、经费决算表（各项支出均须填写细目）]
 let items=([实拨经费],[合计支出],[1.　设备费],[2.　材料费],[3.　测试化验加工费],[4.　差旅费],[5.　会议费],[6.　国际合作与交流费],[7.　出版/文献/信息传播/知识产权事务费],[8.　劳务费],[9.　专家咨询费],[10. 其他支出],[节余经费])
 table(columns:(159pt,1fr),stroke:.5pt,inset:(x:5pt,y:4pt),align:(left+horizon,center+horizon),
  table.header(align(center,hc(23pt,[项目])),[经费数（万元）]),
  ..items.enumerate().map(((i,k))=>(C(hc(23pt,k)),C(safe(c(funding,i),296pt)))).flatten())
 H([五、项目负责人所在单位科研部门审核意见],font:zh-sans)
 block(breakable:false,F({
  context {
   let review=p("department_review")
   let opinion=block(above:0pt,below:0pt,width:100%,safe(review,430pt))
   if review!="" {opinion}
   v(calc.max(16pt,146pt - if review==""{0pt}else{measure(opinion).height}))
  }
  align(right,[项目负责人所在单位科研部门负责人签字：　（公章）])
  v(23pt)
  align(right,[年　　月　　日])
  v(14pt)
 }))
 pad(left:11pt,text(size:12pt)[（注：西昌学院校内人员由项目负责人所在部门签署意见并加盖公章）])
 v(51pt)
 H([六、西昌学院中华传统文化学院审核意见],font:zh-sans)
 block(breakable:false,F({
  v(301pt)
  align(right,[负责人签字：　　（公章）])
  v(23pt)
  align(right,[年　　月　　日])
  v(14pt)
 }))
}
