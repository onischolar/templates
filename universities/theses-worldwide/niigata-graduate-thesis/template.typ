#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("lang_code", default: "ja") == "en" { "abstract-en" } else { "abstract-ja" }
  if same-abstract-key != none {
    let primary-abstract = slots.at("abstract", default: none)
    let language-abstract = slots.at(same-abstract-key, default: none)
    if language-abstract not in (none, [], [ ], "") {
      slots.insert("abstract", if primary-abstract in (none, [], [ ], "") or primary-abstract == language-abstract {
        language-abstract
      } else {
        [#primary-abstract #parbreak() #language-abstract]
      })
      slots.insert(same-abstract-key, none)
    }
  }

  show: oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let ja=meta.lang_code!="en"
  let tr(a,b)=if ja {a} else {b}
  let degree=g("degree",default:"master")
  let modern=degree=="master"
  let doc=degree=="doctor"
  let named=not meta.is_blind
  let names=meta.authors.map(a=>a.name).filter(x=>x!="" and x!=none)
  let author=if named and names.len()>0 {names.first()} else {""}
  let c(t)=block(width:100%,align(center,t))
  let next()=pagebreak(weak:true)
  let sz=tr(11pt,12pt)
  let baseline=tr(20pt,20.6pt)
  let lead=baseline - sz
  set document(title:meta.title,author:if author!="" {(author,)} else {()})
  set page(paper:"a4",margin:(left:30mm,right:30mm,top:28mm,bottom:25mm),numbering:none)
  set text(font:tr(zh-serif,latin-sans),size:sz,lang:tr("ja","en"),region:tr("JP","GB"),top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:if ja {sz} else {0pt},all:true),justify:true)
  {
    set par(justify:false,first-line-indent:0pt,leading:11pt,spacing:0pt)
    v(92pt)
    c(text(size:20pt,meta.title))
    if g("subtitle")!="" {
      v(18pt)
      c(text(size:15pt,[— #g("subtitle") —]))
    }
    v(1fr)
    if not modern and author!="" {
      c(text(size:16pt,if ja {[氏名 #author]} else {[Name #author]}))
      v(25pt)
    }
    if modern {
      if ja {
        c(text(size:15pt,[新潟大学大学院総合学術研究科修士課程]))
        if g("division")!="" {v(10pt);c(text(size:15pt,g("division")))}
        if g("program")!="" {v(10pt);c(text(size:15pt,g("program")))}
      } else {
        if g("program")!="" {
          c(text(size:15pt,[Master's Program of #g("program")]))
          if g("division")!="" and g("division")!=g("program") {c(text(size:15pt,g("division")))}
        } else if g("division")!="" {c(text(size:15pt,[Master's Program of #g("division")]))}
        v(10pt)
        c(text(size:15pt,[Graduate School of Integrated Arts and Sciences,#linebreak()Niigata University]))
      }
      if author!="" {
        v(20pt)
        c(text(size:16pt,if ja {[氏名 #author]} else {[Name #author]}))
      }
    } else {
      if ja {
        c(text(size:15pt,if doc {[新潟大学大学院自然科学研究科博士後期課程]} else {[新潟大学大学院自然科学研究科博士前期課程]}))
        if g("division")!="" {v(12pt);c(text(size:15pt,g("division")))}
      } else {
        if g("division")!="" {
          c(text(size:15pt,[#(if doc {[Doctoral Program in]} else {[Master's Program in]}) #g("division")]))
          v(12pt)
        }
        c(text(size:15pt,[Graduate School of Science and Technology#linebreak()Niigata University]))
      }
    }
    v(128pt)
  }
  next()
  counter(page).update(if ja {1} else {2})
  set page(numbering:if ja {"1"} else {"i"},footer:context align(center,counter(page).display(if ja {"1"} else {"i"})))
  let h(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  set heading(numbering:(..n)=>if n.pos().len()==1 {tr([第#numbering("一",n.pos().first())章],[Chapter #n.pos().first():])} else {numbering("1.1",..n.pos())},supplement:tr([章],[Chapter]))
  show heading:set text(font:tr(zh-serif,latin-sans),weight:"bold",size:sz)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(sticky:true,above:lead,below:lead)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set align(if ja {center} else {left})
  show heading.where(level:2):set text(size:sz)
  if has("abstract") {
    h(tr([概要],[Summary]),listed:false)
    s("abstract")
    next()
  }
  if has("abstract-en") {
    h(text(font:latin-sans,lang:"en",[Abstract]),listed:false)
    text(font:latin-sans,lang:"en",s("abstract-en"))
    next()
  }
  if has("abstract-ja") {
    h(oni-passage("ja",[概要]),listed:false)
    oni-passage("ja",s("abstract-ja"))
    next()
  }
  context if query(heading.where(outlined:true)).len()>0 {
    h(tr([目次],[Table of contents]),listed:false)
    {set par(first-line-indent:0pt,justify:false,spacing:lead);outline(title:none,depth:3,indent:1em)}
    next()
  }
  context if query(figure.where(kind:table)).len()>0 {
    h(tr([表の目次],[List of tables]),listed:false)
    {set par(first-line-indent:0pt,justify:false);outline(title:none,target:figure.where(kind:table))}
    next()
  }
  context if query(figure.where(kind:image)).len()>0 {
    h(tr([図の目次],[List of figures]),listed:false)
    {set par(first-line-indent:0pt,justify:false);outline(title:none,target:figure.where(kind:image))}
    next()
  }
  if not ja {counter(page).update(1)}
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  counter(heading).update(0)
  let prefix=state("niigata-prefix","")
  let num(n)={
    let p=prefix.get()
    if p=="" {str(n)} else {p+tr("-",".")+str(n)}
  }
  let start(p)={
    prefix.update(p)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  show figure.where(kind:image):set figure(supplement:tr([図],[Figure]),numbering:num)
  show figure.where(kind:table):set figure(supplement:tr([表],[Table]),numbering:num)
  show figure.where(kind:image):set figure.caption(position:bottom,separator:tr([．],[: ]))
  show figure.where(kind:table):set figure.caption(position:top,separator:tr([．],[: ]))
  show figure.caption:set text(size:tr(10pt,11pt))
  show figure.caption:cap=>block(width:100%,sticky:cap.position==top,align(if ja {center} else {left},cap))
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:n=>[(#num(n))],supplement:tr([式],[Equation]))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  {
    show heading.where(level:1):it=>context {
      next()
      start(str(counter(heading).get().first()))
      it
    }
    s("body")
  }
  if has("bibliography") or has("bib_manual") {
    next()
    h(tr([参考文献],[References]))
    render-bib(s("bibliography"),size:sz,leading:lead,hanging-indent:14pt)
  }
  if named and has("acknowledgements") {
    next()
    h(tr([謝辞],[Acknowledgment]))
    s("acknowledgements")
  }
  if has("appendix") {
    next()
    h(tr([付録],[Appendix]))
    counter(heading).update(0)
    {
      set heading(numbering:"A.1",supplement:tr([付録],[Appendix]))
      show heading.where(level:1):it=>context {
        start(numbering("A",counter(heading).get().first()))
        it
      }
      s("appendix")
    }
  }
}
