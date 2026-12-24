#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let doctoral=g("degree",default:"master")=="doctor"
  let names=meta.authors.map(a=>a.name).filter(x=>x!="" and x!=none)
  let author=if named and names.len()>0 {names.first()} else {""}
  let ja=meta.lang_code=="ja"
  let tr(a,b)=if ja {a} else {b}
  let next()=pagebreak(weak:true)
  let h0(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  let lead=1.65pt
  let gap=14.3pt
  let committee=g("committee").split(";").filter(x=>x!="")
  set document(title:meta.title,author:if author!="" {(author,)} else {()})
  set page(paper:"a4",margin:25mm,numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:8mm)
  set text(font:if ja {zh-serif} else {latin-serif},size:11pt,lang:tr("ja","en"),region:tr("JP","GB"),top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:gap,justify:g("justify",default:"yes")=="yes",first-line-indent:0pt)
  {
    set page(margin:25mm)
    set text(size:12pt)
    set par(justify:false,leading:1.8pt,spacing:0pt)
    block(width:100%,text(size:14pt,weight:"bold",meta.title))
    if g("translated_title")!="" {
      v(10pt)
      block(width:100%,oni-passage("ja",g("translated_title")))
    }
    if author!="" {
      v(28pt)
      [by]
      v(14pt)
      author
    }
    v(1fr)
    block(width:100%,if doctoral {
      [A dissertation submitted in partial fulfillment of the requirements for the degree of Doctor of Engineering]
    } else {
      [A thesis submitted in partial fulfillment of the requirements for the degree of Master of Engineering]
    })
    v(1fr)
    if named and (g("supervisor")!="" or committee.len()>0) {
      grid(columns:(49mm,1fr),gutter:2pt,align:left+top,
        [Examination Committee:],[
          #if g("supervisor")!="" {block(width:100%,g("supervisor"))}
          #for member in committee {block(width:100%,member)}
        ],
      )
    }
    v(1fr)
    if g("division")!="" {[Division of #g("division")];linebreak()}
    [Graduate School of Engineering, Hokkaido University]
    if g("issue_date")!="" {linebreak();g("issue_date")}
    v(88pt)
  }
  next()
  set heading(numbering:(..n)=>if n.pos().len()==1 {numbering("1.",..n.pos())} else {numbering("1.1",..n.pos())},supplement:tr([節],[Section]))
  show heading: set text(weight:"bold",size:11pt)
  show heading: set par(first-line-indent:0pt)
  show heading: set block(sticky:true,above:gap,below:gap)
  show heading.where(level:1): set block(above:26.95pt)
  show heading.where(level:1): h=>upper(h)
  show heading.where(level:2): h=>upper(h)
  let front(t,b)={
    h0(t,listed:false)
    b
    next()
  }
  if named and has("acknowledgements"){front(tr([謝辞],[Acknowledgements]),s("acknowledgements"))}
  if has("abstract"){
    front(tr([要旨],[Abstract]),{
      s("abstract")
      if meta.keywords!="" {parbreak();[#strong(tr([キーワード],[Keywords])): #meta.keywords]}
      if has("abstract-en") {parbreak();block(width:100%,s("abstract-en"))}
      if has("abstract-ja") {parbreak();block(width:100%,oni-passage("ja",s("abstract-ja")))}
    })
  }
  if has("symbols"){front(tr([記号一覧],[List of symbols]),s("symbols"))}
  outline(title:tr([目次],[Table of contents]),depth:3)
  next()
  counter(page).update(1)
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  counter(heading).update(0)
  let ap=state("hokkaido-e3-appendix","")
  let num(n)={let p=ap.get();if p=="" {str(n)} else {p+"."+str(n)}}
  show figure.where(kind:image):set figure(supplement:tr([図],[Figure]),numbering:num)
  show figure.where(kind:table):set figure(supplement:tr([表],[Table]),numbering:num)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:cap=>block(width:100%,sticky:cap.position==top,align(left,cap))
  show figure:set block(above:25.3pt,below:25.3pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set par(justify:false,first-line-indent:0pt,spacing:lead)
  set math.equation(numbering:n=>[(#num(n))],supplement:tr([式],[Eq.]))
  show ref: r=>if not ja and r.element!=none and r.element.func()==math.equation and r.supplement==auto {
    let loc=r.element.location()
    let prefix=ap.at(loc)
    let number=counter(math.equation).at(loc).first()
    link(r.target,[Eq.#if prefix=="" {number} else {prefix+"."+str(number)}])
  } else {r}
  show math.equation.where(block:true):set block(above:12.65pt,below:12.65pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  s("body")
  if has("bibliography") or has("bib_manual"){
    h0(tr([参考文献],[REFERENCES]))
    render-bib(s("bibliography"),size:11pt,leading:lead,hanging-indent:18pt)
  }
  if has("appendix"){
    h0(tr([付録],[APPENDICES]))
    counter(heading).update(0)
    {
      set heading(numbering:"A.1",supplement:tr([付録],[Appendix]))
      show heading.where(level:1):h=>context{
        ap.update(numbering("A",counter(heading).get().first()))
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        h
      }
      s("appendix")
    }
  }
}
