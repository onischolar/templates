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
  let doc=g("degree",default:"master")=="doctor"
  let named=not meta.is_blind
  let names=meta.authors.map(a=>a.name).filter(x=>x!="" and x!=none)
  let author=if named and names.len()>0 {names.first()} else {""}
  let c(t)=block(width:100%,align(center,t))
  let next()=pagebreak(weak:true)
  let sz=tr(10.5pt,11pt)
  let baseline=15.5pt
  let lead=baseline - sz
  set document(title:meta.title,author:if author!="" {(author,)} else {()})
  set page(paper:"a4",margin:(left:28mm,right:28mm,top:25mm,bottom:23mm),numbering:none)
  set text(font:tr(zh-serif,latin-serif),size:sz,lang:tr("ja","en"),region:tr("JP","GB"),top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:sz,all:true),justify:true)
  let cover(inner:false)={
    set par(justify:false,first-line-indent:0pt,leading:9pt,spacing:0pt)
    if not doc {
      v(15pt)
      c(text(size:16pt,if ja {[千葉大学大学院融合理工学府]} else {[Chiba University#linebreak()Graduate School of#linebreak()Science and Engineering]}))
      v(8pt)
      c(text(size:19pt,tr([修士論文],[Master’s Thesis])))
      v(45pt)
      c(text(size:20pt,meta.title))
      if not ja and g("translated_title")!="" {
        v(15pt)
        c(text(size:16pt,oni-passage("ja",g("translated_title"))))
      }
      v(24pt)
      if g("date")!="" {c(text(size:16pt,if ja {[#g("date")提出]} else {[Submitted in #g("date")]}))}
      if named and g("advisor")!="" {
        v(9pt)
        c(text(size:14pt,g("advisor")))
      }
      v(1fr)
      if ja {c(text(size:16pt,[#g("division") #g("course")]))}
      else {
        if g("division")!="" {c(text(size:14pt,g("division")))}
        if g("course")!="" {c(text(size:14pt,g("course")))}
      }
      if author!="" {v(12pt);c(text(size:18pt,author))}
      v(78pt)
    } else {
      v(110pt)
      if inner {
        align(left,text(size:13pt,oni-passage("ja",[（千葉大学審査学位論文）])))
        v(11pt)
      }
      c(text(size:20pt,meta.title))
      v(31pt)
      if g("date")!="" {c(text(size:17pt,g("date")))}
      v(1fr)
      if ja {
        c(text(size:16pt,[千葉大学大学院融合理工学府]))
        if g("division")!="" or g("course")!="" {c(text(size:16pt,[#g("division")#g("course")]))}
        if author!="" {v(20pt);c(text(size:20pt,author))}
      } else {
        if author!="" {c(text(size:18pt,author));v(15pt)}
        c(text(size:16pt,[Graduate School of Science#linebreak()and Engineering]))
        c(text(size:16pt,[CHIBA UNIVERSITY]))
      }
      v(155pt)
    }
  }
  if not doc {set page(numbering:"1",footer:context align(center,counter(page).display("1")));cover()} else {cover()}
  next()
  if doc {cover(inner:true);next()}
  counter(page).update(if doc {1} else {2})
  set page(numbering:if doc {"i"} else {"1"},footer:context align(center,counter(page).display(if doc {"i"} else {"1"})))
  let h(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  set heading(numbering:(..n)=>if n.pos().len()==1 {tr([第#(n.pos().first())章],[Chapter #n.pos().first()])} else {numbering("1.1",..n.pos())},supplement:tr([章],[Chapter]))
  show heading:set text(font:tr(zh-serif,latin-serif),weight:"bold",size:sz)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(sticky:true,above:lead,below:lead)
  show heading.where(level:1):set text(size:20pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt)
  let abs(t,body)={
    set heading(numbering:none,outlined:false)
    c(heading(level:1,text(size:14pt,t)))
    body
    next()
  }
  if has("abstract") {abs(tr([概要],[Abstract]),s("abstract"))}
  if has("abstract-en") {abs([Abstract],text(font:latin-serif,lang:"en",s("abstract-en")))}
  if has("abstract-ja") {abs(oni-passage("ja",[概要]),oni-passage("ja",s("abstract-ja")))}
  context if query(heading.where(outlined:true)).len()>0 {
    h(tr([目次],[Table of Contents]),listed:false)
    {set par(first-line-indent:0pt,justify:false);outline(title:none,depth:3,indent:1em)}
    next()
  }
  context if query(figure.where(kind:image)).len()>0 {
    h(tr([図目次],[List of Figures]),listed:false)
    {set par(first-line-indent:0pt,justify:false);outline(title:none,target:figure.where(kind:image))}
    next()
  }
  context if query(figure.where(kind:table)).len()>0 {
    h(tr([表目次],[List of Tables]),listed:false)
    {set par(first-line-indent:0pt,justify:false);outline(title:none,target:figure.where(kind:table))}
    next()
  }
  if doc {counter(page).update(1)}
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  counter(heading).update(0)
  let prefix=state("chiba-se-prefix","")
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
  show figure.caption:cap=>block(width:100%,sticky:cap.position==top,align(center,cap))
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
    h(tr([謝辞],[Acknowledgements]))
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
