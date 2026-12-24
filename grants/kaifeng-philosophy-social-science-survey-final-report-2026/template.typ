#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k,d:[])={let x=slots.at(k,default:d);if x==none{d}else{x}}
  let has(x)=x!=[] and x!="" and x!=[ ]
  let title=m("title")
  let fst=(..zh-fangsong,..latin-serif).dedup()
  let hei=(..zh-sans,..latin-serif).dedup()
  let kai=(..zh-kai,..latin-serif).dedup()
  let song=(..zh-serif,..latin-serif).dedup()
  let ts(t,f:fst,z:16pt,w:"regular")=text(font:f,size:z,top-edge:z,bottom-edge:0pt,weight:w,t)
  let flat(t,l:13pt)={set par(first-line-indent:0pt,leading:l,spacing:l,justify:false);t}
  let heading-face(it)=if it.level==1 {ts(it.body,f:hei)}else if it.level==2 {ts(it.body,f:kai)}else{ts(it.body,w:"bold")}
  let label(t)=block(width:100%,above:13pt,below:13pt,sticky:true,flat(ts(t,f:hei)))
  set document(title:title,author:())
  set page(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none)
  set text(font:fst,lang:"zh",size:16pt,top-edge:16pt,bottom-edge:0pt,fill:black,overhang:false)
  set par(first-line-indent:(amount:32pt,all:true),leading:13pt,spacing:13pt,justify:true)
  set heading(numbering:none)
  show heading: it=>block(width:100%,sticky:true,above:13pt,below:13pt,flat(heading-face(it)))
  show outline.entry:set text(font:fst,size:16pt,top-edge:16pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
  show figure.where(kind:image): it=>context{
    if it.placement==none {set block(above:29pt, below:29pt);it}
    else{set place(clearance:calc.max(29pt,place.clearance.to-absolute()));it}
  }
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
  v(13.55pt)
  if title!="" {
    block(width:100%,sticky:true,below:13pt,flat(ts([题目：#title],f:song,z:22pt,w:"bold"),l:7pt))
  }
  label([目录：])
  flat(outline(title:none,depth:3))
  let keywords=m("keywords_list",d:())
  if has(s("abstract")) or keywords.len()>0 {label([摘要及关键词：])}
  if has(s("abstract")) {
    block(width:100%,above:13pt,below:13pt,{
      set text(font:kai)
      set par(first-line-indent:0pt,leading:13pt,spacing:13pt,justify:true)
      s("abstract")
    })
  }
  if keywords.len()>0 {block(width:100%,below:13pt,flat(ts([关键词：#keywords.join("；")],f:kai)))}
  if has(s("body")) {label([正文：]);s("body")}
  let entries=s("bib_entries",d:())
  if entries.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    heading(level:1,numbering:none,[参考文献：])
    {
      set par(first-line-indent:0pt,leading:13pt,spacing:13pt,justify:false)
      {set par(first-line-indent:0pt,hanging-indent:2em,leading:13pt,spacing:13pt); (slots.at("bib_manual", default: none))}
      if entries.len()>0 {oni-bib-default(mode:"hanging",entries:entries,leading:13pt,entry-spacing:13pt)}
    }
  }
  if has(s("appendix")){
    heading(level:1,numbering:none,[附录：])
    s("appendix")
  }
}
