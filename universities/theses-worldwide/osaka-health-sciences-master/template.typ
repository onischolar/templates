#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let ja=meta.lang_code!="en"
  let tr(a,b)=if ja {a} else {b}
  let author=if named {meta.authors.map(a=>a.name).filter(x=>x!="" and x!=none).join(tr("、",", "))} else {""}
  let j(t)=oni-passage("ja",t)
  let other(t)=if ja {text(font:latin-serif,lang:"en",region:"GB",t)} else {j(t)}
  let next()=pagebreak(weak:true)
  let centered(t)=block(width:100%,align(center,t))
  let lead=8pt
  let h0(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  set document(title:meta.title,author:if named {meta.authors.map(a=>a.name)} else {()})
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:if ja {zh-serif} else {latin-serif},size:12pt,lang:tr("ja","en"),region:tr("JP","GB"),top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:12pt,all:true))
  {
    set page(margin:(top:35mm,left:30mm,right:30mm,bottom:30mm))
    set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:0pt)
    v(70pt)
    centered(text(size:18pt,j([修　　 士　　 論　　 文])))
    v(53pt)
    {
      set text(size:20pt)
      set par(leading:12pt)
      grid(
        columns:(auto,1fr),
        gutter:4pt,
        align:left+top,
        j([題　目：]),
        block(width:100%,meta.title),
        [],
        if g("translated_title")!="" {other([(#g("translated_title"))])} else {[]},
      )
    }
    v(1fr)
    set text(size:14pt)
    centered(j([大阪大学大学院医学系研究科保健学専攻]))
    if g("program")!="" {v(18pt);centered(j(g("program")))}
    v(18pt)
    {
      set par(leading:8pt)
      align(center,block(width:88%,grid(
        columns:(auto,1fr),
        column-gutter:5pt,
        row-gutter:18pt,
        align:(right+top,left+top),
        ..if named and (g("laboratory")!="" or g("supervisor")!="") {
          (j([(指　導：]),j([#g("laboratory") #g("supervisor") )]))
        } else {()},
        ..if named and author not in (none, "") {(j([氏　名：]),author)} else {()},
      )))
    }
    if g("submission_date")!="" {v(18pt);centered(j([（#g("submission_date")　提出）]))}
    v(70pt)
  }
  next()
  set heading(numbering:"1.1.",supplement:tr([節],[Section]))
  show heading: set par(first-line-indent:0pt)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(sticky:true,above:lead,below:lead)
  show heading.where(level:1): set text(size:14pt)
  show heading.where(level:1): set block(above:6pt)
  show heading.where(level:4): set text(style:"italic")
  show heading.where(level:5): set text(weight:"regular",style:"italic")
  if has("abstract"){
    {
      let abstract-lead=6.25pt
      set par(leading:abstract-lead,spacing:abstract-lead,first-line-indent:(amount:12pt,all:true))
      {
        show heading: set text(size:14pt,weight:"regular")
        centered(h0(j([修士論文の内容要旨]),listed:false))
      }
      v(18.25pt)
      if g("program")!="" {
        j([【学位プログラム名】　#g("program")])
        v(18.25pt)
      }
      block(width:100%,j([【題　名】]))
      block(width:100%,meta.title)
      if g("translated_title")!="" {block(width:100%,other([(#g("translated_title"))]))}
      v(18.25pt)
      if named and (g("laboratory")!="" or author not in (none, "")){
        align(center,[#j(g("laboratory")) #h(2em) #author])
        v(18.25pt)
      }
      {
        show heading: set heading(numbering:none,outlined:false)
        show heading: set text(size:12pt,weight:"regular")
        show heading: set block(above:18.25pt,below:abstract-lead)
        show heading: h=>[【#h.body】]
        s("abstract")
      }
    }
    next()
  }
  if has("abstract-en") {
    set text(font:latin-serif,lang:"en",region:"GB")
    h0([Abstract],listed:false)
    s("abstract-en")
    next()
  }
  context if query(heading.where(outlined:true)).len()>0 {
    h0(j([目　次]),listed:false)
    {
      set par(justify:false,first-line-indent:0pt)
      outline(title:none,depth:3,indent:1.5em)
    }
    next()
  }
  counter(page).update(1)
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  counter(heading).update(0)
  let chapter=state("osaka-health-chapter","")
  let num(n)={
    let prefix=chapter.get()
    if prefix=="" {str(n)} else {prefix+"-"+str(n)}
  }
  let start-number(x)={
    chapter.update(x)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  show figure.where(kind:image): set figure(supplement:tr([図],[Figure]),numbering:num)
  show figure.where(kind:table): set figure(supplement:tr([表],[Table]),numbering:num)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(size:11pt)
  show figure.caption: cap=>block(width:100%,sticky:cap.position==top,align(left,cap))
  show figure: set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell: set align(left+top)
  show table.cell: set par(justify:false,first-line-indent:0pt)
  set math.equation(numbering:n=>[(#num(n))],supplement:tr([式],[Equation]))
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(leading:3pt,first-line-indent:0pt)
  {
    show heading.where(level:1): h=>context {
      start-number(str(counter(heading).get().first()))
      h
    }
    s("body")
  }
  if named and has("acknowledgements"){
    h0(j([謝　辞]))
    s("acknowledgements")
  }
  if has("bibliography") or has("bib_manual"){
    h0(j([引用文献]))
    render-bib(s("bibliography"),size:12pt,leading:lead,hanging-indent:20pt)
  }
  if has("appendix"){
    next()
    h0(j([資　料]))
    counter(heading).update(0)
    {
      set heading(numbering:"A.1.",supplement:tr([資料],[Appendix]))
      show heading.where(level:1): h=>context {
        start-number(numbering("A",counter(heading).get().first()))
        h
      }
      s("appendix")
    }
  }
}
