
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let author=if blind {()}else {meta.authors.map(a=>a.name)}
  let v0(k)=meta.at(k,default:"")
  let id(k)=if blind {""}else {v0(k)}
  let data(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let c(x)=table.cell(align:center+horizon,inset:(x:1pt,y:0pt),x)
  let span(n,x)=table.cell(colspan:n,align:center+horizon,x)
  let tx(n,x)=table.cell(colspan:n,align:left+top,inset:(x:5pt,y:6pt),breakable:true,x)
  let g=data("research-goal")
  let m=data("research-method")
  let b=data("literature-review")
  let body=data("body")
  let zh=data("abstract")
  let en=data("abstract-en")
  let refs=slots.at("bib_entries",default:())
  let plain=not (has(zh) or has(en))
  let sg=latin-serif+zh-serif
  set document(title:meta.title,author:author)
  set page(paper:"a4",margin:(top:36pt,bottom:35pt,left:36pt,right:36pt),header:none,footer:none)
  set text(font:sg,lang:"zh",size:11pt,top-edge:11pt,bottom-edge:0pt)
  set par(leading:4.6pt,spacing:4.6pt,first-line-indent:0pt)
  v(23.35pt)
  align(center,text(font:zh-strong,weight:"bold",size:18pt,top-edge:18pt,bottom-edge:0pt,[中国科学技术大学本科毕业论文（设计）开题任务书]))
  v(34.10pt)
  let review=if has(b) {b}else if plain and has(body) {body}else {none}
  let row-prompt(x,p)=if has(x) {x}else {p}
  let date-blank=[年　月　日-　年　月　日]
  let cols=(70.9pt,77.95pt,55.6pt,8.2pt,89.1pt,59.75pt,125.65pt)
  let ht=(27.75pt,27.1pt,27.1pt,27.3pt,27.8pt,95.6pt,95.5pt,134.7pt,27pt,26.75pt,26.75pt,26.5pt,27.35pt,44.9pt,60pt)
  let cw(i,x)=c(grid(columns:(0pt,1fr),align:(left,center+horizon),block(height:ht.at(i)),x))
  align(center,table(
    columns:cols, rows:(auto,)*15, stroke:1.5pt+black,inset:(x:3pt,top:0pt,bottom:7pt),
    align:center+horizon,
    cw(0,[学生学号]),c(id("student_id")),c([学生姓名]),span(2,author.join("、")),c([联系方式]),c(id("contact")),
    cw(1,[行政院系]),c(id("home_school")),c([修读院系]),span(2,id("degree_school")),c([修读专业]),c(id("major")),
    cw(2,[导师姓名]),c(id("supervisor")),c([导师职称]),span(2,id("supervisor_rank")),c([导师单位]),c(id("supervisor_unit")),
    cw(3,[中文课题名称]),span(4,meta.title),c([课题类型]),c(v0("project_type")),
    cw(4,[英文课题名称]),span(6,v0("title_en")),
    cw(5,[课题研究目标]),tx(6,row-prompt(g,[阐述该论文拟解决的主要问题、预期达到的目标和取得的成果。])),
    cw(6,[课题研究方法]),tx(6,row-prompt(m,[拟采用的设计方法，技术路线，实践方案的可行性分析。])),
    cw(7,[文献综述]),tx(6,{
      row-prompt(review,[结合文献总结选题背景、国内外研究现状与研究意义、附上国内外主要参考文献（列出作者、论文名称、期刊名称、出版年月）。])
      if plain and (refs.len()>0 or slots.at("bib_manual", default: none) not in (none,[])) {parbreak();slots.at("bib_manual", default: none);if refs.len()>0{oni-bib-default(entries:refs)}}
    }),
    table.cell(rowspan:5,align:center+horizon,[工作计划与时间安排]),
    span(3,box(height:ht.at(8),align(center+horizon,[起讫时间]))),span(3,[计划完成内容]),
    ..range(1,5).map(i=>{
      let d=v0("date_"+str(i))
      (span(3,grid(columns:(0pt,1fr),align:center+horizon,block(height:ht.at(i+8)),if has(d) {d}else {date-blank})),span(3,v0("plan_"+str(i))))
    }).flatten(),
    cw(13,[导师意见]),tx(6,block(width:100%,height:32pt,breakable:false,align(bottom+right,[导师签名：　　　　]))),
    cw(14,[学院答辩意见]),table.cell(colspan:6,align:left+top,inset:(x:5pt,y:6pt),breakable:false,block(width:100%,breakable:false,spacing:0pt,[
      □ 通过 \
      □ 不通过 \
      #align(right,[答辩负责人签名：　　　　])
    ])),
  ))
  if not plain or has(data("appendix")) {
    pagebreak(weak:true)
    if has(zh) {heading(numbering:none,[摘要]);zh}
    if has(en) {heading(numbering:none,[Abstract]);en}
    if not plain and has(body) {body}
    if not plain and (refs.len()>0 or slots.at("bib_manual", default: none) not in (none,[])) {heading(numbering:none,[参考文献]);slots.at("bib_manual", default: none);if refs.len()>0{oni-bib-default(entries:refs)}}
    if has(data("appendix")) {data("appendix")}
    if not blind and has(data("acknowledgements")) {data("acknowledgements")}
  }
}
