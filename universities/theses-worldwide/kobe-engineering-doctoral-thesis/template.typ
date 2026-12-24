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
  let names=meta.authors.map(a=>a.name).filter(x=>x!="" and x!=none)
  let author=if named and names.len()>0 {names.first()} else {""}
  let c(t)=block(width:100%,align(center,t))
  let next()=pagebreak(weak:true)
  let sz=if ja {12pt} else {11pt}
  let baseline=if ja {18pt} else {19pt}
  let lead=baseline - sz
  let chapter=state("kobe-eng-chapter",[])
  let front=state("kobe-eng-front",[])
  let prefix=state("kobe-eng-prefix","")
  set document(title:meta.title,author:if author!="" {(author,)} else {()})
  set page(paper:"a4",margin:if ja {22.5mm} else {25.4mm},numbering:none)
  set text(font:tr(zh-serif,latin-serif),size:sz,lang:tr("ja","en"),region:tr("JP","GB"),top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:sz,all:true),justify:true)
  {
    set par(justify:false,leading:14pt,spacing:0pt,first-line-indent:0pt)
    v(66pt)
    c(text(size:tr(20pt,24pt),weight:tr("regular","bold"),tr([博 士 論 文],[Doctoral Dissertation])))
    v(1fr)
    c(text(size:tr(20pt,18pt),weight:tr("regular","bold"),meta.title))
    if not ja and g("translated_title")!="" {
      v(28pt)
      c(text(size:18pt,oni-passage("ja",[(#g("translated_title"))])))
    }
    v(1fr)
    if g("submission_month")!="" {c(text(size:tr(20pt,16pt),weight:tr("regular","bold"),g("submission_month")))}
    v(if ja {48pt} else {16pt})
    c(text(size:tr(20pt,16pt),weight:tr("regular","bold"),tr([神戸大学大学院工学研究科],[Graduate School of Engineering#linebreak()Kobe University])))
    v(if ja {48pt} else {44pt})
    if author!="" {c(text(size:tr(20pt,16pt),weight:tr("regular","bold"),author))}
    v(35pt)
  }
  next()
  let h(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  set heading(numbering:(..n)=>if n.pos().len()==1 {tr([第#(n.pos().first())章],[CHAPTER #n.pos().first()])} else {numbering("1.1",..n.pos())},supplement:tr([章],[Section]))
  show heading:set text(font:tr(zh-sans,latin-serif),weight:"bold",size:sz)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(sticky:true,above:lead,below:lead)
  show heading.where(level:1):set text(size:tr(20pt,22pt))
  show heading.where(level:2):set text(size:tr(16pt,14pt))
  show heading.where(level:3):set text(size:tr(14pt,12pt))
  counter(page).update(1)
  set page(
    numbering:"i",
    header:context {
      set text(size:tr(12pt,11pt))
      let here-head=query(heading.where(level:1)).filter(h=>h.location().page()==here().page())
      let f=if here-head.len()>0 {here-head.first().body} else {front.get()}
      align(tr(right,left),f)
      line(length:100%,stroke:0.4pt)
    },
    footer:context align(tr(center,right),counter(page).display("i")),
    footer-descent:6mm,
  )
  if has("abstract") {
    front.update(tr([要旨],[ABSTRACT]))
    h(tr([要旨],[ABSTRACT]),listed:false)
    s("abstract")
    next()
  }
  if has("abstract-en") {
    front.update([ABSTRACT])
    h([ABSTRACT],listed:false)
    {set text(font:latin-serif,lang:"en",region:"GB");s("abstract-en")}
    next()
  }
  context if query(heading.where(outlined:true)).len()>0 {
    front.update(tr([目次],[CONTENTS]))
    h(tr([目次],[CONTENTS]),listed:false)
    {
      set text(font:tr(zh-sans,latin-serif),size:tr(10.6pt,11pt))
      set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
      outline(title:none,depth:3,indent:1em)
    }
    next()
  }
  counter(page).update(1)
  set page(
    numbering:"1",
    header:context {
      let current=query(heading.where(level:1)).filter(q=>q.location().page()==here().page())
      set text(size:tr(12pt,11pt),font:tr(zh-sans,latin-serif))
      let title=if current.len()>0 {
        let q=current.first()
        if q.numbering==none {q.body} else {[#counter(heading).at(q.location()).first() #q.body]}
      } else {chapter.get()}
      if ja {
        if current.len()>0 and current.first().numbering!=none {
          align(right,[第#(counter(heading).at(current.first().location()).first())章 #current.first().body])
        } else {align(right,title)}
        line(length:100%,stroke:0.4pt)
      } else {
        align(left,if current.len()>0 and current.first().numbering!=none {[CHAPTER #title]} else {title})
        line(length:100%,stroke:0.4pt)
      }
    },
    footer:context align(tr(center,right),counter(page).display("1")),
    footer-descent:6mm,
  )
  counter(heading).update(0)
  let num(n)={let p=prefix.get();if p=="" {str(n)} else {p+"."+str(n)}}
  let start(p)={prefix.update(p);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
  show figure.where(kind:image):set figure(supplement:tr([図],[Figure]),numbering:num)
  show figure.where(kind:table):set figure(supplement:tr([表],[Table]),numbering:num)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:tr(11pt,10pt))
  show figure.caption:cap=>block(width:100%,sticky:cap.position==top,align(center,cap))
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:n=>[(#num(n))],supplement:tr([式],[Equation]))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
  {
    show heading.where(level:1): it=>context {
      next()
      let n=counter(heading).get().first()
      chapter.update(tr([第#(n)章 #it.body],[CHAPTER #n – #it.body]))
      start(str(n))
      it
    }
    s("body")
  }
  if has("bibliography") or has("bib_manual") {
    next()
    chapter.update(tr([参考文献],[REFERENCES]))
    h(tr([参考文献],[REFERENCES]))
    render-bib(s("bibliography"),size:sz,leading:lead,hanging-indent:18pt)
  }
  if named and has("acknowledgements") {
    next()
    chapter.update(tr([謝辞],[ACKNOWLEDGEMENTS]))
    h(tr([謝辞],[ACKNOWLEDGEMENTS]))
    s("acknowledgements")
  }
  if has("appendix") {
    next()
    chapter.update(tr([付録],[APPENDIX]))
    h(tr([付録],[APPENDIX]))
    counter(heading).update(0)
    {
      set heading(numbering:"A.1",supplement:tr([付録],[Appendix]))
      show heading.where(level:1):it=>context {
        let letter=numbering("A",counter(heading).get().first())
        start(letter)
        it
      }
      s("appendix")
    }
  }
  next()
  let total=context counter(page).get().first() - 1
  set page(numbering:none,header:none,footer:none)
  {
    set text(size:10.6pt)
    set par(first-line-indent:0pt,justify:false,leading:7.4pt,spacing:7.4pt)
    v(1fr)
    if ja {
      par([神戸大学博士論文「#meta.title」全#total 頁])
      if g("submission_date")!="" {par([提 出 日 #g("submission_date")])}
      par([本博士論文が神戸大学機関リポジトリ Kernel にて掲載される場合、掲載登録日（公開日）はリポジトリの該当ページ上に掲載されます。])
      if author!="" {align(right,[© #author])}
      align(right,[本論文の内容の一部あるいは全部を無断で複製・転載・翻訳することを禁じます。])
    } else {
      par([Doctoral Dissertation, Kobe University#linebreak()“#meta.title”, #total pages])
      if g("submission_date")!="" {par([Submitted on #g("submission_date")])}
      par([When published on the Kobe University institutional repository Kernel, the publication date shall appear on the cover of the repository version.])
      if author!="" {align(right,[© #author#linebreak()All Rights Reserved#if g("copyright_year")!="" {[, #g("copyright_year")]}])}
    }
    if named and has("related_papers") {
      v(14pt)
      par(tr([本論文に基づく学位審査にあたっては、以下の参考論文とともに審査された。],[Following paper(s) was/were submitted with the doctoral dissertation for doctoral dissertation defense.]))
      s("related_papers")
    }
  }
}
