#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let ja=meta.lang_code!="en"
  let author=if named {meta.authors.map(a=>a.name).filter(x=>x!="" and x!=none).join(if ja {"、"} else {", "})} else {""}
  let tr(a,b)=if ja {a} else {b}
  let lead=8pt
  let next()=pagebreak(weak:true)
  let c(t)=block(width:100%,align(center,t))
  let h0(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  set document(title:meta.title,author:if named {meta.authors.map(a=>a.name)} else {()})
  set page(paper:"a4",margin:30mm,numbering:none)
  set text(font:if ja {("MS Mincho",)+zh-serif} else {latin-serif},size:12pt,lang:if ja {"ja"} else {"en"},region:if ja {"JP"} else {"GB"},top-edge:1em,bottom-edge:0pt)
  show regex("[\\p{Latin}\\p{Nd}][\\p{Latin}\\p{Nd}\\p{M}]*"): it => text(font:latin-serif,it)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:if ja {12pt} else {11pt},all:true))
  {
    set par(justify:false,first-line-indent:0pt,leading:8pt,spacing:0pt)
    set text(size:16pt,weight:"bold")
    v(if ja {89pt} else {79pt})
    c(tr([修士論文],[Master Thesis]))
    v(72pt)
    c(text(size:18pt,meta.title))
    v(1fr)
    if named and author!="" {c(author)}
    v(if ja {34pt} else {20pt})
    if ja {
      c([東京大学大学院理学系研究科])
      v(24pt)
      c([地球惑星科学専攻])
      if g("research_group")!="" {v(24pt);c(g("research_group"))}
    } else {
      if g("research_group")!="" {c(g("research_group"));v(14pt)}
      c([Department of Earth & Planetary Science])
      v(14pt)
      c([Graduate School of Science, The University of Tokyo])
    }
    v(1fr)
    if g("deadline")!="" {c(g("deadline"))}
    v(if ja {56pt} else {116pt})
  }
  next()
  set heading(numbering:"1.1.",supplement:tr([節],[Section]))
  show heading: set par(first-line-indent:0pt)
  show heading: set text(size:12pt,weight:"regular")
  show heading: set block(sticky:true,above:28pt,below:lead)
  show heading.where(level:1): set text(size:14pt,weight:"bold")
  show heading.where(level:1): set block(above:46pt)
  show heading.where(level:3): set text(weight:"bold")
  show heading.where(level:4): set text(style:"italic")
  show heading.where(level:5): set text(weight:"regular",style:"italic")
  let abstract-ja(body)={
    oni-passage("ja",{
      h0(text(tracking:1em,[要旨]),listed:false)
      body
    })
    next()
  }
  let abstract-en(body)={
    set text(font:latin-serif,lang:"en",region:"GB")
    h0([Abstract],listed:false)
    body
    next()
  }
  if ja {
    if has("abstract"){abstract-ja(s("abstract"))}
    if has("abstract-en"){abstract-en(s("abstract-en"))}
  } else {
    if has("abstract"){abstract-en(s("abstract"))}
    if has("abstract-en"){abstract-en(s("abstract-en"))}
    if has("abstract-ja"){abstract-ja(s("abstract-ja"))}
  }
  context if query(heading.where(outlined:true)).len()>0 {
    h0(tr(text(tracking:1em,[目次]),[Contents]),listed:false)
    {
      set par(justify:false,first-line-indent:0pt)
      outline(title:none,depth:3,indent:1.5em)
    }
    next()
  }
  if has("symbols"){
    h0(tr([記号一覧],[List of Symbols]),listed:false)
    s("symbols")
    next()
  }
  counter(page).update(1)
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  counter(heading).update(0)
  let chapter=state("eps-current-chapter","")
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
  show figure.caption: cap=>block(width:100%,sticky:cap.position==top,align(center,cap))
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
  if has("appendix"){
    next()
    h0(tr([付録],[Appendix]))
    counter(heading).update(0)
    {
      set heading(numbering:"A.1.",supplement:tr([付録],[Appendix]))
      show heading.where(level:1): h=>context {
        start-number(numbering("A",counter(heading).get().first()))
        h
      }
      s("appendix")
    }
  }
  if named and has("acknowledgements"){
    h0(tr(text(tracking:1em,[謝辞]),[Acknowledgements]))
    s("acknowledgements")
  }
  if has("bibliography") or has("bib_manual"){
    next()
    h0(tr([引用文献],[References]))
    render-bib(s("bibliography"),size:12pt,leading:lead,hanging-indent:27pt)
  }
}
