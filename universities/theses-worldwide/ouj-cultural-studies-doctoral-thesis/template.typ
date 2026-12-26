#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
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
  let g(k,default:"") = meta.at(k,default:default)
  let s(k) = slots.at(k,default:none)
  let has(k) = s(k) not in (none,[])
  let ja = meta.lang_code != "en"
  let tr(a,b) = if ja {a} else {b}
  let program = g("program",default:"human")
  let programs = (human:"人間科学",life:"生活健康科学",social:"社会経営科学",humanities:"人文学",information:"情報学",natural:"自然科学")
  let human = ja and program == "human"
  let named = not meta.is_blind
  let names = meta.authors.map(a=>a.name).filter(x=>x!="" and x!=none)
  let author = if named and names.len()>0 {names.first()} else {""}
  let cover-name = if named and g("japanese_name")!="" {g("japanese_name")} else {author}
  let sz = if ja and program=="information" {10.5pt} else {12pt}
  let baseline = if ja {if program=="information" {17.5pt} else {22.5pt}} else {27pt}
  let lead = baseline - sz
  let next() = pagebreak(weak:true)
  let center-line(t) = block(width:100%,align(center,t))
  set document(title:meta.title,author:if author!="" {(author,)} else {()})
  set page(paper:"a4",margin:(left:30mm,right:30mm,top:35mm,bottom:28mm),numbering:none)
  set text(font:tr(zh-serif,latin-serif),lang:tr("ja","en"),region:tr("JP","GB"),size:sz,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:sz,all:true),justify:true)
  {
    set par(leading:10pt,spacing:1pt,first-line-indent:0pt,justify:false)
    v(70pt)
    center-line(text(size:18pt,weight:tr("bold","regular"),meta.title))
    if g("subtitle")!="" {
      v(16pt)
      center-line(text(size:14pt,g("subtitle")))
    }
    if g("translated_title")!="" {
      v(18pt)
      center-line(if ja {text(font:latin-serif,lang:"en",size:14pt,g("translated_title"))} else {text(size:14pt,oni-passage("ja",[(#g("translated_title"))]))})
    }
    v(1fr)
    center-line(oni-passage("ja",text(size:15pt,[放送大学大学院文化科学研究科文化科学専攻])))
    center-line(oni-passage("ja",text(size:15pt,[博士後期課程#programs.at(program,default:"人間科学")プログラム])))
    if g("entry_year")!="" {center-line(oni-passage("ja",text(size:15pt,[#g("entry_year") 年度入学])))}
    v(28pt)
    if cover-name!="" {
      center-line(oni-passage("ja",text(size:15pt,cover-name)))
    }
    if g("award_date")!="" {center-line(oni-passage("ja",text(size:15pt,[#g("award_date") 授与])))}
    v(80pt)
  }
  next()
  let h(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  let hnum(..n) = {
    let ns=n.pos()
    if ns.len()==1 {tr([第 #ns.first() 章],[Chapter #ns.first():])}
    else if human and ns.len()==2 {[第 #ns.last() 節]}
    else {numbering("1.1",..ns)}
  }
  set heading(numbering:hnum,supplement:tr([章],[Chapter]))
  show heading:set text(font:tr(zh-serif,latin-serif),size:sz,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set align(if human {center} else {left})
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:2):set align(if human {center} else {left})
  if ja { counter(page).update(1) }
  set page(numbering: if ja { "1" } else { none },
    footer: if ja { context align(center,text(size:10.5pt,counter(page).display())) } else { none })
  context if query(heading.where(outlined:true)).len()>0 {
    h(tr([目次],[Table of contents]),listed:false)
    {
      set par(leading:6pt,spacing:4pt,first-line-indent:0pt,justify:false)
      outline(title:none,depth:3,indent:1em)
    }
    next()
  }
  if not ja { counter(page).update(1) }
  set page(numbering:"1",footer:context align(center,text(size:10.5pt,counter(page).display())))
  if has("abstract") {
    h(tr([要旨],[Abstract]))
    s("abstract")
    next()
  }
  if has("abstract-ja") {
    h(oni-passage("ja",[要旨]))
    oni-passage("ja",s("abstract-ja"))
    next()
  }
  if has("abstract-en") {
    h(text(font:latin-serif,lang:"en",[Abstract]))
    text(font:latin-serif,lang:"en",s("abstract-en"))
    next()
  }
  counter(heading).update(0)
  let prefix=state("ouj-chapter-prefix","")
  let num(n) = {
    let p=prefix.get()
    if p=="" {str(n)} else {p+"."+str(n)}
  }
  let start(p) = {
    prefix.update(p)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let figword=if human {[Figure]} else {tr([図],[Figure])}
  let tabword=if human {[Table]} else {tr([表],[Table])}
  show figure.where(kind:image):set figure(supplement:figword,numbering:num)
  show figure.where(kind:table):set figure(supplement:tabword,numbering:num)
  show figure.where(kind:image):set figure.caption(position:if human {top} else {bottom},separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top,separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:cap=>block(width:100%,sticky:cap.position==top,align(if ja and not human {center} else {left},cap))
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:5pt)
  set math.equation(numbering:n=>[(#num(n))],supplement:tr([式],[Equation]))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  {
    show heading.where(level:1):it=>context {
      if ja {next()}
      start(str(counter(heading).get().first()))
      it
    }
    if human {
      show heading.where(level:3):set heading(numbering:none)
      show heading.where(level:4):set heading(numbering:none)
      show heading.where(level:5):set heading(numbering:none)
      show ref:it=>{
        if it.element!=none and it.element.func()==heading and it.element.numbering==none {link(it.target,it.element.body)}
        else {it}
      }
      s("body")
    } else {s("body")}
  }
  if has("bibliography") or has("bib_manual") {
    next()
    h(if human {[引用文献]} else {tr([参考文献],[References])})
    render-bib(s("bibliography"),size:sz,leading:lead,hanging-indent:20pt)
  }
  if named and has("acknowledgements") {
    next()
    h(tr([謝辞],[Acknowledgments]))
    s("acknowledgements")
  }
  if has("appendix") {
    next()
    h(if human {[資料]} else {tr([付録],[Appendix])})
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
