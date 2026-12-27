#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ],"")
  set document(title:meta.at("title",default:""),author:())
  set heading(numbering:"1.1")
  show heading: set block(above:7.5pt,below:7.5pt,sticky:true)
  set table(align:left+top,inset:4pt)
  show figure.caption: set block(width:100%,sticky:true)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set page(paper:"a4",margin:(left:62.35pt,right:62.35pt,top:42.55pt,bottom:42.55pt),
    footer:context align(center,text(size:10.5pt,counter(page).display("1"))))
  counter(page).update(2)
  set text(font:("BIZ UDGothic",)+zh-sans,size:10.5pt,lang:"ja",top-edge:10.5pt,bottom-edge:0pt)
  set par(leading:7.5pt,spacing:7.5pt,justify:false)
  show heading: set text(size:10.5pt,weight:"bold")
  let title(x)=block(width:100%,below:7.5pt,sticky:true,align(center,text(size:12pt,weight:"bold",x)))
  let field(x)=block(above:12pt,below:6pt,sticky:true,text(size:10.5pt,weight:"bold",x))
  title([様式2　研究構想の要旨])
  s("abstract")
  pagebreak()
  title([様式3　研究提案の独創性・優位性])
  field([① 背景])
  s("rationale")
  field([② 研究目的及び方法])
  s("body")
  field([③ 将来展望])
  s("outcomes")
  field([④ 前回提案との差異・改善点])
  s("improvements")
  if has("bibliography") or has("bib_manual") or slots.at("bib_entries",default:()).len()>0{
    field([参考文献])
    render-bib(s("bibliography"),size:10.5pt,leading:7.5pt,entry-spacing:7.5pt)
  }
  pagebreak()
  title([様式4　目標・研究計画])
  field([フェーズ１における研究計画])
  s("research-plan")
  field([フェーズ１の研究スケジュール])
  s("schedule")
}
