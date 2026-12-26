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
  let master=degree in ("master","project")
  let project=degree=="project"
  let review=degree=="doctoral-review"
  let named=not meta.is_blind
  let names=meta.authors.map(a=>a.name).filter(x=>x!="" and x!=none)
  let author=if named and names.len()>0 {names.first()} else {""}
  let c(t)=block(width:100%,align(center,t))
  let next()=pagebreak(weak:true)
  let sz=if master {tr(13pt,12pt)} else {tr(11pt,12pt)}
  let baseline=if master {22.4pt} else {tr(22.4pt,17.4pt)}
  let lead=baseline - sz
  set document(title:meta.title,author:if author!="" {(author,)} else {()})
  set page(paper:"a4",margin:if master {(left:40mm,right:30mm,top:30mm,bottom:30mm)} else {30mm},numbering:none)
  set text(font:tr(zh-serif,latin-serif),size:sz,lang:tr("ja","en"),region:tr("JP","GB"),top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:sz,all:true),justify:true)
  let cover()={
    set par(justify:false,first-line-indent:0pt,leading:11pt,spacing:0pt)
    v(40pt)
    if master {
      c(text(size:18pt,if project {tr([特定課題研究成果報告書],[Research Project Report])} else {tr([学位論文],[Master’s Thesis])}))
    } else {
      if not review {c(text(size:18pt,tr([信州大学審査学位論文],[Doctoral Dissertation (Shinshu University)])))}
    }
    v(42pt)
    c(text(size:20pt,weight:if ja {"regular"} else {"bold"},meta.title))
    if g("translated_title")!="" {
      v(14pt)
      c(if ja {text(size:14pt,font:latin-serif,lang:"en",g("translated_title"))} else {text(size:14pt,oni-passage("ja",g("translated_title")))})
    }
    v(1fr)
    if g("date")!="" {c(text(size:16pt,g("date")));v(70pt)}
    if master {
      c(text(size:16pt,if ja {[信州大学大学院#linebreak()総合理工学研究科]} else {[Graduate School of Science and Technology#linebreak()Shinshu University]}))
    } else {
      c(text(size:16pt,if ja {[信州大学大学院#linebreak()総合医理工学研究科]} else {[Graduate School of Medicine, Science and Technology#linebreak()Shinshu University]}))
    }
    if g("division")!="" {v(12pt);c(text(size:15pt,g("division")))}
    if author!="" {v(24pt);c(text(size:17pt,if master and ja {[氏名 #author]} else {author}))}
    v(45pt)
  }
  cover()
  next()
  if master {cover();next()}
  let h(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  set heading(numbering:(..n)=>if n.pos().len()==1 {tr([第#numbering("一",n.pos().first())章],[Chapter #n.pos().first()])} else {numbering("1.1",..n.pos())},supplement:tr([章],[Chapter]))
  show heading:set text(font:tr(zh-serif,latin-serif),weight:"bold",size:sz)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(sticky:true,above:lead,below:lead)
  show heading.where(level:1):set text(size:tr(14pt,17pt))
  show heading.where(level:2):set text(size:tr(13pt,14pt))
  show heading.where(level:3):set text(size:sz)
  if not master and not ja {
    counter(page).update(2)
    set page(numbering:"i",footer:context align(center,counter(page).display("i")))
  }
  let abstracts()={
    if has("abstract") {
      h(tr([要旨],[Abstract]),listed:false)
      s("abstract")
      next()
    }
    if has("abstract-en") {
      h(text(font:latin-serif,lang:"en",[Abstract]),listed:false)
      text(font:latin-serif,lang:"en",s("abstract-en"))
      next()
    }
    if has("abstract-ja") {
      h(oni-passage("ja",[要旨]),listed:false)
      oni-passage("ja",s("abstract-ja"))
      next()
    }
  }
  if not master {abstracts()}
  context if query(heading.where(outlined:true)).len()>0 {
    h(tr([目次],[Table of Contents]),listed:false)
    {set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt);outline(title:none,depth:3,indent:1em)}
    next()
  }
  if master {abstracts()}
  counter(page).update(1)
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  counter(heading).update(0)
  let prefix=state("shinshu-st-prefix","")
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
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[: ])
  show figure.where(kind:table):set figure.caption(position:top,separator:[: ])
  show figure.caption:set text(size:10pt)
  show figure.caption:cap=>block(width:100%,sticky:cap.position==top,align(if ja {left} else {center},cap))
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
