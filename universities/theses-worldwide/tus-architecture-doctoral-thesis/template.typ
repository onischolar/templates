#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let ja=meta.lang_code!="en"
  let tr(a,b)=if ja {a} else {b}
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(x=>x!="" and x!=none)} else {()}
  let c(t)=block(width:100%,align(center,t))
  let next()=pagebreak(weak:true)
  let lead=7.4pt
  let chapter=state("tus-arch-chapter","")
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(left:30mm,right:30mm,top:35mm,bottom:30mm),numbering:none)
  set text(font:tr(zh-serif,latin-serif),size:10.6pt,lang:tr("ja","en"),region:tr("JP","GB"),top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:10.6pt,all:true),justify:true)
  {
    set par(justify:false,leading:14pt,spacing:0pt,first-line-indent:0pt)
    v(80pt)
    c(text(size:16pt,tr([学位論文],[Doctoral Dissertation])))
    v(1fr)
    c(text(size:18pt,meta.title))
    v(1fr)
    if g("submission_date")!="" {c(text(size:16pt,g("submission_date")));v(18pt)}
    if named and names.len()>0 {c(text(size:16pt,names.join(tr("、",", "))))}
    if named and g("roman_name")!="" {v(12pt);c(text(size:16pt,g("roman_name")))}
    v(24pt)
  }
  next()
  let h(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  let chapter-num(..n)=if n.pos().len()==1 {tr([第#n.pos().first()章],[Chapter #n.pos().first()])} else {numbering("1.1",..n.pos())}
  set heading(numbering:chapter-num,supplement:tr([章],[Chapter]))
  show heading:set text(font:tr(zh-sans,latin-sans),size:10.6pt,weight:"regular")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(sticky:true,above:lead,below:lead)
  show heading.where(level:1):set text(size:16pt)
  if has("abstract") {
    h(tr([要旨],[Abstract]),listed:false)
    s("abstract")
    next()
  }
  if has("abstract-en") {
    h([Abstract],listed:false)
    {set text(font:latin-serif,lang:"en",region:"GB");s("abstract-en")}
    next()
  }
  context if query(heading.where(outlined:true)).len()>0 {
    h(tr([目次],[Contents]),listed:false)
    {
      set par(justify:false,first-line-indent:0pt,leading:6.9pt,spacing:6.9pt)
      set text(size:11pt)
      outline(title:none,depth:3,indent:1em)
    }
    next()
  }
  set page(
    numbering:"1",
    header:context {
      if chapter.get()!="" and not query(heading.where(level:1)).any(h=>h.location().page()==here().page()) {
        set text(size:10.6pt)
        align(right,chapter.get())
      }
    },
    footer:context {
      line(length:100%,stroke:0.3pt)
      v(4pt)
      align(center,text(size:10.6pt,counter(page).display("1")))
    },
    footer-descent:7mm,
  )
  counter(heading).update(0)
  let prefix=state("tus-arch-prefix","")
  let num(n)={let p=prefix.get();if p=="" {str(n)} else {p+"-"+str(n)}}
  let start(p)={prefix.update(p);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
  show figure.where(kind:image):set figure(supplement:tr([図],[Figure]),numbering:num)
  show figure.where(kind:table):set figure(supplement:tr([表],[Table]),numbering:num)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:tr(zh-sans,latin-sans),size:10.6pt)
  show figure.caption:cap=>block(width:100%,sticky:cap.position==top,align(center,cap))
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:n=>[(#num(n))],supplement:tr([式],[Equation]))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  {
    show heading.where(level:1): it=>context {
      next()
      let n=counter(heading).get().first()
      chapter.update(tr([第#(n)章],[Chapter #n]))
      start(str(n))
      v(1fr)
      c(it)
      v(1fr)
      next()
    }
    s("body")
  }
  if named and has("publications") {
    next()
    chapter.update("")
    h(tr([査読付き論文・講演論文・講演論文],[Publications]))
    s("publications")
  }
  if named and has("acknowledgements") {
    next()
    chapter.update("")
    h(tr([謝辞],[Acknowledgements]))
    s("acknowledgements")
  }
  if has("appendix") {
    next()
    chapter.update(tr([付録],[Appendix]))
    v(1fr)
    c(h(tr([付録],[Appendix])))
    v(1fr)
    next()
    start("")
    counter(heading).update(0)
    {
      set heading(numbering:"1.1",supplement:tr([付録],[Appendix]))
      show heading.where(level:1):set text(size:10.6pt)
      s("appendix")
    }
  }
  if has("bibliography") or has("bib_manual") {
    next()
    chapter.update("")
    h(tr([参考文献],[References]))
    render-bib(s("bibliography"),size:10.6pt,leading:5pt,hanging-indent:14pt)
  }
}
