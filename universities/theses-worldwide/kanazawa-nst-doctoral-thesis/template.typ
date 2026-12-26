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
  let sz=tr(10.5pt,12pt)
  let body-line=tr(17.5pt,15.6pt)
  let lead=body-line - sz
  set document(title:meta.title,author:if author!="" {(author,)} else {()})
  set page(paper:"a4",margin:(left:tr(22mm,30mm),right:tr(22mm,30mm),top:tr(22mm,30mm),bottom:24mm),numbering:none)
  set text(font:tr(zh-serif,latin-serif),size:sz,lang:tr("ja","en"),region:tr("JP","GB"),top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:sz,all:true),justify:true)
  {
    set par(justify:false,first-line-indent:0pt,leading:9pt,spacing:0pt)
    v(21pt)
    c(text(size:tr(24pt,18pt),weight:if ja {"bold"} else {"regular"},tr([博士論文],[Dissertation])))
    v(30pt)
    c(text(size:tr(19pt,18pt),weight:"bold",meta.title))
    if g("translated_title")!="" {
      v(10pt)
      c(if ja {text(size:13pt,font:latin-serif,lang:"en",g("translated_title"))} else {text(size:13pt,oni-passage("ja",g("translated_title")))})
    }
    v(100pt)
    align(if ja {right} else {left},text(size:14pt,if ja {[金沢大学大学院自然科学研究科]} else {[Graduate School of#linebreak()Natural Science & Technology#linebreak()Kanazawa University]}))
    if kou and g("division")!="" {
      v(10pt)
      align(right,text(size:14pt,if ja {g("division")} else {[Division of #g("division")]}))
    }
    v(1fr)
    let fields=()
    if kou and named and g("student_id")!="" {fields += (tr([学籍番号],[Student ID No.:]),g("student_id"))}
    if author!="" {fields += (tr([氏名],[Name:]),author)}
    if kou and named and g("advisor")!="" {fields += (tr([主任指導教員名],[Chief advisor:]),g("advisor"))}
    if g("date")!="" {fields += (tr([提出年月],[Year and Month of Submission:]),g("date"))}
    if fields.len()>0 {
      text(size:14pt,grid(columns:(auto,1fr),align:(left+top,left+top),gutter:10pt,..fields))
    }
    v(92pt)
  }
  next()
  counter(page).update(1)
  set page(numbering:if ja {"1"} else {none},footer:context if ja {align(center,counter(page).display("1"))})
  let h(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  set heading(numbering:(..n)=>if n.pos().len()==1 {tr([第#(n.pos().first())章],[Chapter #numbering("I",n.pos().first())])} else {numbering("1.1",..n.pos())},supplement:tr([章],[Chapter]))
  show heading:set text(font:tr(zh-sans,latin-serif),weight:"bold",size:sz)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(sticky:true,above:lead,below:lead)
  show heading.where(level:1):set text(size:tr(24pt,14pt))
  show heading.where(level:2):set text(size:tr(14.5pt,12pt))
  show heading.where(level:3):set text(size:tr(12pt,12pt))
  if has("abstract") {
    h(tr([概要],[Abstract]),listed:false)
    s("abstract")
    next()
  }
  if has("abstract-en") {
    h(text(font:latin-serif,lang:"en",[Abstract]),listed:false)
    text(font:latin-serif,lang:"en",s("abstract-en"))
    next()
  }
  if has("abstract-ja") {
    h(oni-passage("ja",[概要],kind:"sans"),listed:false)
    oni-passage("ja",s("abstract-ja"))
    next()
  }
  context if query(heading.where(outlined:true)).len()>0 {
    h(tr([目次],[Contents]),listed:false)
    {set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt);outline(title:none,depth:3,indent:1em)}
    next()
  }
  if not ja {counter(page).update(1)}
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  counter(heading).update(0)
  let prefix=state("kanazawa-nst-prefix","")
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
  show figure.where(kind:image):set figure(supplement:tr([図],[Fig.]),numbering:num)
  show figure.where(kind:table):set figure(supplement:tr([表],[Table]),numbering:num)
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top,separator:[ ])
  show figure.caption:set text(size:10pt)
  show figure.caption:cap=>block(width:100%,sticky:cap.position==top,align(left,cap))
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
    h(tr([謝辞],[Acknowledgments]))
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
