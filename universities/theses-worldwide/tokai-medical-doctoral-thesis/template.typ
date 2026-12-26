#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  if meta.at("lang_code", default: "ja") == "en" {
    let primary-abstract = slots.at("abstract", default: none)
    let english-abstract = slots.at("abstract-en", default: none)
    if english-abstract not in (none, [], [ ], "") {
      slots.insert("abstract", if primary-abstract in (none, [], [ ], "") or primary-abstract == english-abstract {
        english-abstract
      } else {
        [#primary-abstract #parbreak() #english-abstract]
      })
      slots.insert("abstract-en", none)
    }
  }

  show: oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let ja=meta.lang_code!="en"
  let tr(a,b)=if ja {a} else {b}
  let course=g("degree",default:"course")=="course"
  let names=meta.authors.map(a=>a.name).filter(x=>x!="" and x!=none)
  let author=if named and names.len()>0 {names.first()} else {""}
  let next()=pagebreak(weak:true)
  let c(t)=block(width:100%,align(center,t))
  let sz=if ja {14pt} else {12pt}
  let baseline=if ja {26.7pt} else {24pt}
  let lead=baseline - sz
  set document(title:meta.title,author:if author!="" {(author,)} else {()})
  set page(paper:"a4",margin:(top:30mm,bottom:30mm,left:30mm,right:25mm),numbering:none)
  set text(font:if ja {zh-serif} else {latin-serif},size:sz,lang:tr("ja","en"),region:tr("JP","GB"),top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:sz,all:true),justify:true)
  {
    set par(justify:false,first-line-indent:0pt,leading:10pt,spacing:0pt)
    v(15mm)
    c(text(size:18pt,oni-passage("ja",[東海大学大学院#g("fiscal_year",default:"令和８").replace(regex("年$"),"")年度博士論文])))
    // The Japanese institutional wording is identical for both degree routes.
    v(25mm)
    c(text(size:22pt,meta.title))
    if not ja and g("translated_title")!="" {
      v(5pt)
      c(text(size:22pt,oni-passage("ja",[(#g("translated_title"))])))
    }
    v(1fr)
    if course {
      if named and g("advisor")!="" {
        c(text(size:16pt,oni-passage("ja",[指導　#g("advisor")])))
        v(20mm)
      }
      c(text(size:14pt,oni-passage("ja",[東海大学大学院医学研究科#linebreak()先端医科学専攻])))
      v(18mm)
    }
    if author!="" {c(text(size:16pt,author))}
    v(15mm)
  }
  next()
  counter(page).update(1)
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  set heading(numbering:none,supplement:tr([節],[Section]))
  show heading:set text(size:sz,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(sticky:true,above:lead,below:lead)
  show ref: it=>{
    if it.element!=none and it.element.func()==heading and it.element.numbering==none {link(it.target,it.element.body)}
    else {it}
  }
  let h(t)=heading(level:1,numbering:none,t)
  show figure.where(kind:image):set figure(supplement:tr([図],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([表],[Table]),numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:cap=>block(width:100%,sticky:cap.position==top,align(left,cap))
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",supplement:tr([式],[Equation]))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
  if has("abstract") {
    h(tr([総括],[Summary]))
    s("abstract")
  }
  if has("abstract-en") {
    h([Summary])
    text(font: latin-serif, lang: "en", s("abstract-en"))
  }
  s("body")
  if named and has("acknowledgements") {
    h(tr([謝辞],[Acknowledgments]))
    s("acknowledgements")
  }
  if has("illustrations") {
    next()
    h(tr([表図],[Tables and Figures]))
    s("illustrations")
  }
  if has("figure_legends") {
    next()
    h(tr([表と図の説明],[Table and Figure Legends]))
    s("figure_legends")
  }
  if has("appendix") {
    next()
    h(tr([付録],[Appendix]))
    s("appendix")
  }
  if has("bibliography") or has("bib_manual") {
    next()
    {
      set text(size:11pt)
      set par(leading:8.2pt,spacing:8.2pt,first-line-indent:0pt)
      show heading:set text(size:11pt)
      h(tr([参考文献],[References]))
      render-bib(s("bibliography"),size:11pt,leading:8.2pt)
    }
  }
}
