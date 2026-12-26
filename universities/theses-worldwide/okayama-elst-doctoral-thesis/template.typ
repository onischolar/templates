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
  let kou=g("route",default:"kou")=="kou"
  let named=not meta.is_blind
  let names=meta.authors.map(a=>a.name).filter(x=>x!="" and x!=none)
  let author=if named and names.len()>0 {names.first()} else {""}
  let c(t)=block(width:100%,align(center,t))
  let next()=pagebreak(weak:true)
  let sz=tr(11pt,10.6pt)
  let baseline=tr(19.2pt,27pt)
  let lead=baseline - sz
  set document(title:meta.title,author:if author!="" {(author,)} else {()})
  set page(paper:"a4",margin:(left:30mm,right:30mm,top:30mm,bottom:25mm),numbering:none)
  set text(font:tr(zh-serif,latin-serif),size:sz,lang:tr("ja","en"),region:tr("JP","GB"),top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:sz,all:true),justify:true)
  {
    set par(justify:false,first-line-indent:0pt,leading:10pt,spacing:0pt)
    v(74pt)
    c(text(size:18pt,if ja {[博士論文]} else {if kou {[Dissertation]} else {[Title of Dissertation]}}))
    v(45pt)
    c(text(size:20pt,weight:"bold",meta.title))
    v(1fr)
    if g("date")!="" {c(text(size:16pt,g("date")));v(32pt)}
    if author!="" {c(text(size:16pt,author))}
    v(72pt)
    if kou or g("show_otsu_school",default:false) {
      if ja {
        c(text(size:14pt,if kou {[岡山大学大学院#linebreak()環境生命自然科学研究科]} else {[岡山大学大学院#linebreak()自然科学研究科]}))
      } else {
        c(text(size:14pt,if kou {[Graduate School of#linebreak()Environmental, Life,#linebreak()Natural Science and Technology#linebreak() (Doctor’s Course)#linebreak()OKAYAMA UNIVERSITY]} else {[Graduate School of#linebreak()Natural Science and Technology#linebreak() (Doctor’s Course)#linebreak()OKAYAMA UNIVERSITY]}))
      }
    }
    v(38pt)
  }
  next()
  let h(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  set heading(numbering:(..n)=>if n.pos().len()==1 {tr([第#(n.pos().first())章],[CHAPTER #n.pos().first()])} else {numbering("1.1",..n.pos())},supplement:tr([章],[Chapter]))
  show heading:set text(font:tr(zh-sans,latin-serif),weight:"bold",size:sz)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(sticky:true,above:lead,below:lead)
  show heading.where(level:1):set text(size:tr(22pt,14pt))
  show heading.where(level:1):set align(if ja {left} else {center})
  show heading.where(level:2):set text(size:tr(14pt,12pt))
  show heading.where(level:3):set text(size:tr(12pt,11pt))
  counter(page).update(1)
  set page(numbering:"i",footer:context align(center,counter(page).display("i")))
  if named and has("preface") {
    h(tr([序文],[PREFACE]))
    s("preface")
    next()
  }
  if named and has("acknowledgements") {
    h(tr([謝辞],[ACKNOWLEDGMENTS]))
    s("acknowledgements")
    next()
  }
  if named and has("publications") {
    h(tr([関連発表論文リスト],[PUBLICATIONS]))
    s("publications")
    next()
  }
  if has("abstract") {
    h(tr([概要],[ABSTRACT]))
    s("abstract")
    next()
  }
  if has("abstract-en") {
    h(text(font:latin-serif,lang:"en",[Abstract]))
    text(font:latin-serif,lang:"en",s("abstract-en"))
    next()
  }
  if has("abstract-ja") {
    h(oni-passage("ja",[概要],kind:"sans"))
    oni-passage("ja",s("abstract-ja"))
    next()
  }
  context if query(heading.where(outlined:true)).len()>0 {
    h(tr([目次],[CONTENTS]),listed:false)
    {set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt);outline(title:none,depth:3,indent:1em)}
    next()
  }
  counter(page).update(1)
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  counter(heading).update(0)
  let prefix=state("okayama-elst-prefix","")
  let num(n)={
    let p=prefix.get()
    if p=="" {str(n)} else {p+"."+str(n)}
  }
  let start(p)={
    prefix.update(p)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  show figure.where(kind:image):set figure(supplement:tr([図],[Figure]),numbering:num)
  show figure.where(kind:table):set figure(supplement:tr([表],[Table]),numbering:num)
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top,separator:[. ])
  show figure.caption:set text(size:tr(10pt,11pt))
  show figure.caption:cap=>block(width:100%,sticky:cap.position==top,align(if ja {center} else {left},cap))
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:5pt)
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
    h(tr([参考文献],[REFERENCES]))
    render-bib(s("bibliography"),size:sz,leading:lead,hanging-indent:14pt)
  }
  if has("appendix") {
    next()
    h(tr([付録],[APPENDIX]))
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
