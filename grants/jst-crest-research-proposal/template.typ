#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")={let x=meta.at(k,default:d);if x in (none,""){d}else{x}}
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:m("title",d:"JST 研究提案書"),author:())
  set page(paper:"a4",margin:(x:22mm,y:15.01mm),numbering:"1",number-align:center+bottom,footer-descent:8mm)
  let start=m("start_page",d:2)
  counter(page).update(calc.max(1,int(start)))
  set text(font:("BIZ UDGothic",)+zh-sans,size:10.5pt,lang:"ja",top-edge:10.5pt,bottom-edge:0pt)
  set par(leading:7.5pt,spacing:7.5pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading:set block(above:9pt,below:7.5pt,sticky:true)
  show heading.where(level:3):set text(size:10.5pt,weight:"bold")
  set figure(gap:7.5pt)
  show figure.caption:set par(leading:7.5pt,spacing:4pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:4pt,spacing:3pt)
  let part=m("document_part",d:"all")
  let bib()=if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:7.5pt,entry-spacing:7.5pt)}
  if part in ("all","concept"){
    heading(level:1,[様式2　研究構想])
    if has(s("abstract")){s("abstract")}
    if has(s("concept")){s("concept")}
    if has(s("body")){s("body")}
    bib()
  }
  if part in ("all","originality"){
    if part=="all"{pagebreak()}
    heading(level:1,[様式3　提案の独創性・優位性])
    if has(s("originality")){s("originality")}
  }
  if part in ("all","plan"){
    if part=="all"{pagebreak()}
    heading(level:1,[様式4-1　目標・実施計画])
      heading(level:2,[実施期間内の達成目標])
  heading(level:3,[(1) 中間時点での達成目標])
  if has(s("midterm-objective")){s("midterm-objective")}
  heading(level:3,[(2) 実施期間終了時の達成目標])
    if has(s("final-objective")){s("final-objective")}
    heading(level:2,[2．研究計画とその進め方])
    if has(s("work-plan")){s("work-plan")}
  }
}
