#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let teachers=if named {meta.authors.map(a=>a.name)}else{()}
 let value(k,priv:false)={
  let z=meta.at(k,default:none)
  if z==none or (priv and not named) {""}else{str(z)}
 }
 let blocks(k,priv:false)=value(k,priv:priv).split("\n").map(x=>[#x]).join(parbreak())
 let f=zh-fangsong
 set document(title:meta.title,author:teachers)
 let folio=context {align(left,move(dx:158.2pt,text(font:latin-serif,size:9pt,str(here().page()))))}
 set page(paper:"a4",margin:(left:70.3pt,right:64.6pt,top:105pt,bottom:70.85pt),header:none,footer:folio,footer-descent:30%)
 set text(font:f,lang:"zh",size:16pt,top-edge:16pt,bottom-edge:0pt)
 set par(first-line-indent:0pt,justify:false,leading:12pt,spacing:12pt)
 set heading(numbering:"1.1")
 show heading:set block(above:7pt,below:5pt)
 set math.equation(numbering:"(1)")
 let boxline(x)=block(width:100%,above:0pt,below:0pt,x)
 let big(x)=boxline(align(center,text(font:zh-serif,size:22pt,weight:"bold",top-edge:22pt,x)))
 let localnote(x)=block(width:100%,inset:(left:9pt,right:5pt),above:0pt,below:0pt,x)
 localnote(text(font:zh-sans,[附件3：]))
 v(10pt)
 big([北京师范大学#value("year")年学生暑期社会实践])
 v(6pt)
 big([指导记录表])
 v(9pt)
 let span(n,x)=table.cell(colspan:n,x)
 let normal(min,x)=context {
  let h=measure(block(width:433pt,above:0pt,below:0pt,x)).height
  x
  if min > h {block(height:min - h,breakable:true,above:0pt,below:0pt)}
 }
 let lcell(n,x)=table.cell(colspan:n,align:top+left,breakable:true,x)
 let instruction=text(fill:rgb("#ff0000"),[每次指导填写一行，至少开展6次指导并记录内容，超出可自行添加行。])
 let dates=value("guidance_entries",priv:true).split("\n").filter(x=>x!="").map(x=>{
  let a=x.split("｜")
  if a.len()>1 {(a.first(),a.slice(1).join("｜"))}else{("",x)}
 })
 let email=context {
  let rows=()
  let partial=""
  for c in value("email",priv:true).clusters() {
   if measure(text(partial+c)).width>86pt {rows.push(partial);partial=c}
   else {partial+=c}
  }
  rows.push(partial)
  rows.map(text).join(linebreak())
 }
 let len=calc.max(6,dates.len())
 let entries=range(len).map(i=>{
  let (d,x)=dates.at(i,default:("",""))
  (d,lcell(4,{
   if x!="" {[#x]}
   if i==len - 1 {if x!="" {parbreak()};instruction}
  }))
 })
 let summary=boxline({
  [（500字以上，可附页）]
  if slots.body != [] {parbreak();slots.body}
  if slots.at("bibliography",default:none) not in (none,[],[ ]){
   block(sticky:true,above:8pt,below:4pt,[参考文献])
   slots.at("bib_manual", default: none)
   if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:12pt,entry-spacing:12pt)}
  }
  if "appendix" in slots {slots.appendix}
 })
 let signature(mark)=block(width:100%,breakable:false,above:0pt,below:0pt,align(right,[#mark#linebreak()年　月　日]))
 {
  show table:set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
  table(columns:(103.7pt,122.8pt,92.1pt,42.6pt,99.2pt),stroke:.5pt,inset:(x:5pt,y:6pt),align:center+horizon,
   [队伍编号],value("team_id",priv:true),[队伍名称],span(2,blocks("team",priv:true)),
   [指导教师#linebreak()姓名],teachers.join("、"),span(2,[带队教师#linebreak()姓名（若有）]),blocks("lead",priv:true),
   [手机],value("phone",priv:true),span(2,[邮箱]),email,
   [实践时间],span(4,value("practice_time",priv:true)),
   span(5,[指导记录]),[日期],span(4,[指导内容]),..entries.flatten(),
   span(5,[指导教师工作总结]),lcell(5,{normal(255pt,summary);signature([（签名）])}),
   span(5,[带队教师工作总结（若有）]),lcell(5,{normal(105pt,[（500字以上，可附页）#parbreak()#blocks("lead_summary",priv:true)]);signature([（签名）])}),
   span(5,[指导单位意见]),lcell(5,{normal(180pt,blocks("unit_opinion",priv:true));signature([（签章）])}),
   table.cell(colspan:5,inset:0pt,align:top+left,breakable:value("committee_opinion",priv:true).clusters().len()>180,{
    block(width:100%,sticky:true,inset:6pt,above:0pt,below:0pt,stroke:(bottom:.5pt),align(center,[校团委意见]))
    block(width:100%,inset:5pt,above:0pt,below:0pt,normal(48pt,blocks("committee_opinion",priv:true)))
   }))
 }
 v(8pt)
 let date=value("submission_deadline")
 block(breakable:false,localnote([注：#linebreak()#(if date!="" {[#date 前，]})请各队伍将此表完成指导教师签字、指导单位盖章的扫描件提交至共青团组织工作系统（xgqt.bnu.edu.cn，账号与密码同数字京师）。]))
}
