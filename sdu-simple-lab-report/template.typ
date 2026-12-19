#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k)=meta.at(k,default:"")
  let f=(..latin-serif,..zh-serif)
  let fld(l,v)=block(width:100%,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    grid(columns:(auto,1fr),column-gutter:3pt,align:left+bottom,l,
      block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),v))
  })
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:26mm,bottom:23mm,x:20mm),header:none,numbering:none,
    footer:context align(center,text([- #counter(page).display("1")/#locate(<sdu-end>).page() -],size:9pt,font:f)))
  set text(font:f,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5pt,spacing:5pt)
  if not blind{
    block(width:100%,{
      set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
      grid(columns:(23mm,1fr,37mm),column-gutter:3mm,align:center+horizon,
        image("university.png",width:20mm),
        block(width:100%,inset:(bottom:3pt),stroke:(bottom:.5pt),align(center,text([山东大学实验报告],size:20pt))),
        block(width:100%,inset:(bottom:3pt),stroke:(bottom:.5pt),align(center,g("date"))))
      v(10pt)
      grid(columns:(1fr,1fr,1fr,1fr),column-gutter:4pt,
        fld([姓名],names.join("、")),fld([系年级],g("grade")),fld([组别],g("group")),fld([同组者],g("partner")))
      v(10pt)
      grid(columns:(1fr,2fr,1fr),column-gutter:4pt,fld([科目],g("course")),fld([题目],meta.title),fld([仪器编号],g("tool_group")))
    })
  }else{align(center,text(meta.title,size:20pt))}
  let hn(..a)={
    let b=a.pos()
    if b.len()<=1{[]}
    else if b.len()==2{numbering("1.",b.last())}
    else if b.len()==3{numbering("(1)",b.last())}
    else{numbering("1.1",..b.slice(1))}
  }
  set heading(numbering:hn)
  show heading:hd=>block(width:100%,above:9pt,below:7pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    let c=if hd.numbering==none or hd.level==1{hd.body}else{context [#counter(heading).display(hd.numbering)#h(.4em)#hd.body]}
    align(if hd.level==1{center}else{left},text(c,font:f,size:12pt,weight:"bold"))
  })
  show math.equation.where(block:true):set math.equation(numbering:i=>context numbering("(1-1)",counter(heading).get().at(0,default:0),i))
  show raw.where(block:false):box.with(fill:luma(240),inset:(x:3pt,y:0pt),radius:2pt)
  show raw.where(block:true):r=>block(width:100%,inset:8pt,fill:luma(240),radius:4pt,{
    if r.lang!=none{align(right,text(r.lang,size:9pt,style:"italic",fill:gray))}
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    grid(columns:(1.5em,1fr),column-gutter:6pt,
      ..r.lines.enumerate().map(((n,l))=>(align(right,text(str(n+1),fill:gray)),l)).flatten())
  })
  show link:set text(fill:blue)
  set list(indent:6pt)
  set enum(indent:6pt,numbering:"1)a.",full:true)
  if "abstract" in slots{heading([摘要],numbering:none);slots.abstract}
  if "abstract-en" in slots{heading([Abstract],numbering:none);slots.at("abstract-en")}
  slots.body
  if slots.bibliography not in (none,[]){heading([参考文献],numbering:none);render-bib(slots.bibliography)}
  if "appendix" in slots{heading([附录],numbering:none);slots.appendix}
  if not blind and "acknowledgements" in slots{heading([致谢],numbering:none);slots.acknowledgements}
  [#metadata(none)<sdu-end>]
}
