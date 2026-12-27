#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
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
   set par(spacing: 12pt)
   content
  }
 }
 let actual-unit=if p("unit")==""{u(lead)}else{p("unit")}
 let status=g("status")
 let c(x,i)=x.at(i,default:"")
 let hc(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
 let C(x)=table.cell(breakable:false,x)
 let mark(k)=box(width:9pt,height:9pt,stroke:.45pt,baseline:1pt,if status==k{align(center,text(font:zh-sans,size:7pt)[✓])})
 let F(x)=block(width:100%,stroke:.5pt,inset:6pt,above:0pt,below:0pt,breakable:true,x)
 let side(xs)=stack(dir:ttb,spacing:8pt,..xs)
 let optional(h,x)=context {let z=measure(block(width:390pt,x)).height;x;if z < h{v(h - z)}}
 let P(k)=p(k).replace("；",";").split(";").filter(x=>x!="")
 let line(x)=block(width:274pt,stroke:(bottom:.45pt),above:0pt,below:0pt,hc(14pt,safe(x,260pt)))
 show: oni-academic-defaults
  show std.heading: set text(size:12pt)
 set document(title:meta.title,author:authors.map(n))
 set text(font:zh-serif,size:12pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
 set par(leading:8pt,spacing:8pt)
 set page(paper:"a4",margin:(x:72pt,top:72pt,bottom:82pt),footer-descent:25%,footer:context {
  let i=counter(page).get().first()
  pad(left:if calc.odd(i){289pt}else{18pt},text(font:latin-serif,size:12pt,[— #i —]))
 })
 let cover(q)={
  v(58pt*q)
  align(center,text(font:zh-fangsong,size:18pt,fill:rgb("#ff0000"))[（仅限校级课题使用）])
  v(53pt*q)
  align(center,text(size:26pt,weight:"bold",[山东第二医科大学校级教育教学改#linebreak()革与研究项目中期检查]))
  v(38pt*q)
  align(center,text(size:26pt,weight:"bold")[报 告 书])
  v(105pt*q)
  pad(left:49pt,right:18pt,{
   set text(font:zh-sans,size:15pt)
   for (k,x) in (([项 目 编 号],p("code")),([项 目 名 称],meta.title),([立 项 时 间],p("start")),([项目主持人],n(lead)),([所 在 单 位],actual-unit),([联 系 电 话],p("phone"))){
    grid(columns:(100pt,1fr),align:horizon,k,line(x));v(8pt*q)
   }
  })
 }
 context {
  let fit(l:0.0,r:1.0,n:8)={let m=(l+r)/2;if n==0{l}else if measure(block(width:451pt,cover(m))).height < 680pt{fit(l:m,r:r,n:n - 1)}else{fit(l:l,r:m,n:n - 1)}}
  cover(fit())
 }
 pagebreak(weak:true)
 set block(spacing:0pt)
 let work-rows=rows(g("works"))
 let result-rows=rows(g("results"))
 let member-lines=authors.slice(calc.min(1,authors.len())).map(a=>n(a)).join("、")
 let head-1=side(([一、],[中期],[检查],[活动],[简况]))
 let head-2=side(([二、],[中期],[报告],[要点]))
 let label-widths=(39.25pt,70.9pt,148.85pt,15.4pt,48.4pt,24.3pt,102.9pt)
 let nw=if work-rows.len()==0{3}else{work-rows.len()}
 let nr=if result-rows.len()==0{4}else{result-rows.len()}
 let merge(k,x,l:false)=table.cell(colspan:k,align:if l{left+horizon}else{center+horizon},x)
 let B(x)=text(weight:"bold",x)
 let R(x)=text(fill:rgb("#ff0000"),x)
 let first(slot-key,h,x)=optional(h,context {
  let s=slot(slot-key)
  if measure(block(width:315pt,s)).height < 1pt{x}else{s}
 })
 table(columns:label-widths,stroke:.5pt,align:center+horizon,inset:(x:4pt,y:3pt),
  table.cell(rowspan:3,head-1),hc(31pt,B[检查时间]),merge(2,safe(p("exam_time"),154pt)),merge(2,B[检查地点]),safe(p("exam_place"),94pt),
  hc(39pt,B[评议专家#linebreak()名　单]),merge(5,safe(P("experts").join("、"),325pt),l:true),
  hc(42pt,B[项目组#linebreak()成员]),merge(5,safe(member-lines,325pt),l:true),
  table.cell(rowspan:7+nw+nr,breakable:true,head-2),hc(42pt,B[研究进展#linebreak()自　评]),merge(5,[#mark("能按时完成")能按时完成　 #mark("需延期完成")需延期完成　 #mark("研究中止")研究中止]),
  merge(6,hc(23pt,B[已完成的研究工作])),
  hc(23pt,B[完成时间]),merge(5,B[研究内容]),
  ..range(nw).map(i=>{
   let x=work-rows.at(i,default:())
   (C(hc(23pt,safe(c(x,0),62pt))),merge(5,safe(c(x,1),331pt),l:true))
  }).flatten(),
  merge(6,hc(23pt,B[取得的阶段性成果])),
  hc(32pt,B[作者]),B[成果名称],merge(2,B[成果形式]),merge(2,B[发表（出版）单位]),
  ..range(nr).map(i=>{
   let x=result-rows.at(i,default:())
   (C(hc(23pt,safe(if blind{""}else{c(x,0)},62pt))),C(safe(c(x,1),140pt)),merge(2,safe(c(x,2),55pt)),merge(2,safe(if blind{""}else{c(x,3)},118pt)))
  }).flatten(),
  B[主要创新点],merge(5,first("innovations",95pt,stack(dir:ttb,spacing:5pt,R[1.],R[2.],R[3.],R[… ])),l:true),
  B[存在问题],merge(5,optional(59pt,slot("problems")),l:true))
 slot("body")
 if slots.at("bibliography",default:none) not in (none,[],[ ]){render-bib(slots.bibliography)}
 slot("appendix")
 pagebreak(weak:true)
 let sign(x)=pad(left:282pt,stack(dir:ttb,spacing:13pt,x,[年　　月　　日]))
 block(breakable:false,F({
  [三、专家评估要点（侧重于过程性评估，检查前期课题研究计划落实情况，进行可持续性评估，调整研究计划建议等。）]
  v(5pt)
  pad(left:20pt,stack(dir:ttb,spacing:10pt,R[1.落实情况：],R[2.可持续性评估：],R[3.建议：],R[…]))
  v(138pt)
  sign([评议专家组签名：])
 }))
 F({
  [四、重要变更（侧重说明对照课题申请书、开题报告和专家意见所作的研究计划调整，如存在重大事项变更，须填写变更审批表一并提交。）]
  optional(113pt,slot("changes"))
  block(breakable:false,sign([课题负责人签名]))
 })
 block(breakable:false,F({
  [五、所在单位（部门、学院、医院）意见]
  v(82pt)
  sign([单位盖章])
 }))
}
