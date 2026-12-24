#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none {d}else{x}}
  let s(k,d:[])={let x=slots.at(k,default:d);if x==none {d}else{x}}
  let has(x)=x!=[] and x!=[ ] and x!=""
  let blind=m("is_blind",d:false)
  let aa=if blind {()}else{m("authors",d:())}
  let names=aa.map(a=>a.at("name",default:"")).filter(has)
  let lead=names.first(default:"")
  let members=names.slice(calc.min(1,names.len())).join("、")
  let units=aa.map(a=>a.at("affiliation_list",default:())).flatten().map(a=>a.at("name",default:"")).filter(has).dedup().join("；")
  let title=m("title")
  let date=m("date")
  let code=if blind {""}else{m("project-code")}
  let biblio=s("bibliography")
  let flat(x,f:zh-serif,z:16pt,w:"regular",pitch:30pt,i:0pt,j:false)={
    set text(font:f,size:z,top-edge:z,bottom-edge:0pt,weight:w)
    set par(first-line-indent:(amount:i,all:true),leading:pitch - z,spacing:pitch - z,justify:j)
    x
  }
  let mid(x,f:zh-sans,z:22pt)=align(center,flat(x,f:f,z:z))
  let footer=context {align(center,flat(str(counter(page).get().first()),z:9pt,pitch:18pt))}
  set document(title:title,author:names)
  set page(paper:"a4",margin:(top:30mm,bottom:25mm,left:25mm,right:25mm),footer:footer,footer-descent:14.65%)
  set text(font:zh-fangsong,size:16pt,lang:"zh",top-edge:16pt,bottom-edge:0pt,fill:black)
  set par(first-line-indent:(amount:32pt,all:true),leading:14pt,spacing:14pt,justify:true)
  let cy(n)=if n<=20 {str.from-unicode(9311+n)}else if n<=35 {str.from-unicode(12860+n)}else if n<=50 {str.from-unicode(12941+n)}else{numbering("1",n)}
  set footnote(numbering:cy)
  show footnote.entry: set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell: set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
  show table.cell: set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show figure.where(kind:table): set block(breakable:true)
  show figure.where(kind:image): it=>context {let gap=text.size+par.leading; if it.placement==none {block(above:gap,below:gap,it)} else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption: set block(sticky:true)
  show figure.caption: set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show figure.caption: set text(font:zh-serif,size:14pt,top-edge:14pt,bottom-edge:0pt)
  block(width:100%,height:660pt,breakable:false,{
    place(top+left,dy:8pt,flat([2026年度济南市哲学社会科学规划研究项目],f:zh-sans))
    place(top+center,dy:228pt,block(width:100%,align(center,flat(title,f:zh-serif,z:24pt,w:"bold",pitch:34pt))))
    if has(date) {place(top+center,dy:637pt,flat(date,f:zh-sans))}
  })
  pagebreak(weak:true)
  if not blind {
    block(width:100%,height:660pt,breakable:false,{
      if has(code) {place(top+right,dy:9pt,flat([项目编号：#code],f:zh-sans,z:14pt))}
      place(top+left,dx:42pt,dy:267pt,block(width:340pt,{
        grid(columns:(auto,1fr),align:left+top,
          flat([项目负责人：],w:"bold"),flat(lead,w:"bold"),
          if has(members){grid.cell(colspan:2,v(20pt))}else{grid.cell(colspan:2,[])},
          if has(members){flat([项目组成员：],w:"bold")}else{[]},
          if has(members){flat(members,w:"bold")}else{[]})
      }))
      if has(units){place(top+center,dy:599pt,block(width:100%,align(center,flat(units,f:zh-sans))))}
    })
    pagebreak(weak:true)
  }
  set heading(numbering:(..ns)=>{
    let vals=ns.pos()
    if vals.len()==1 {numbering("一、",vals.first())}
    else if vals.len()==2 {numbering("（一）",vals.last())}
    else if vals.len()==3 {numbering("1.",vals.last())}
    else {numbering("（1）",vals.last())}
  })
  show heading: h=>{
    let z=16pt
    let lvl=h.level
    let n=if h.numbering==none {[] }else{counter(heading).display(h.numbering)}
    block(width:100%,sticky:true,above:14pt,below:14pt,
      pad(left:32pt,flat([#n#h.body],f:if lvl==1 {zh-sans}else if lvl==2 {zh-kai}else {zh-serif},z:z,w:if lvl>=3 {"bold"}else{"regular"})))
  }
  mid([目　录])
  v(14pt)
  show outline.entry: e=>{
    let f=if e.level==1 {zh-sans}else{zh-serif}
    let z=if e.level==1 {16pt}else{15pt}
    flat(link(e.element.location(),pad(left:if e.level==1 {32pt}else{47pt},
      e.indented(e.prefix(),e.inner()))),f:f,z:z)
  }
  outline(title:none,depth:2,indent:0pt)
  pagebreak(weak:true)
  if has(s("abstract")){
    mid([摘　要])
    v(14pt)
    s("abstract")
    pagebreak(weak:true)
  }
  s("body")
  if has(s("appendix")) {s("appendix")}
  if not blind and has(s("acknowledgements")) {s("acknowledgements")}
  if has(biblio){
    pagebreak(weak:true)
    mid([参考文献],z:16pt)
    v(14pt)
    flat(render-bib(biblio,size:14pt,leading:16pt,entry-spacing:16pt),z:14pt)
  }
}
