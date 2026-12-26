#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let val(k) = {
    let x = meta.at(k, default: "")
    if x == none { "" } else { str(x) }
  }
  let names = if meta.is_blind { () } else { meta.authors.map(a => a.name).filter(n => n not in (none, "")) }
  let title = meta.at("title", default: "")
  let local = val("language") == "sv"
  let tr(a,b) = if local { b } else { a }
  let mode = val("original_type")
  let work = ("body","abstract","abstract-en","abstract-sv","acknowledgements","bibliography","appendix","ai_statement","original_publications","contribution","article-title-pages","abbreviations","summary","dedication").any(has)
  show: oni-academic-defaults
  set document(title: if title in (none,"",[]) { [Thesis] } else { title }, author:names)

  let georgia=("Georgia",)+latin-serif
  let arial=("Arial",)+latin-sans
  set page(paper:"a4",margin:(top:28mm,bottom:30mm,left:34mm,right:34mm),numbering:none)
  set text(font:georgia,size:13pt,lang:tr("en","sv"),top-edge:0.9em,bottom-edge:-0.15em)
  set par(justify:true,leading:3pt,spacing:3pt,first-line-indent:0pt)
  set heading(numbering:"1.1",supplement:tr([Section],[Avsnitt]))
  show heading:set text(font:arial,size:10pt,weight:"bold")
  show heading:set block(width:100%,above:31pt,below:16pt,sticky:true)
  show heading:set par(justify:false,first-line-indent:0pt,leading:3pt)
  show heading.where(level:1):set text(size:15pt)
  show heading.where(level:2):set text(size:13pt)
  show heading.where(level:3):set text(size:13pt,style:"italic")
  show heading.where(level:4):set text(size:13pt,style:"italic",weight:"regular")
  set table(align:left+top)
  show table:set text(size:10pt)
  show figure.caption:set text(font:georgia,size:10pt,style:"italic")
  show figure.caption:set align(left)
  show figure.caption:set par(justify:false,leading:2pt,spacing:2pt)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figur]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabell]))
  show figure.where(kind:table):set figure.caption(position:top)
  show footnote.entry:set text(font:georgia,size:9pt)
  show quote.where(block:true):set text(size:10pt)
  set math.equation(numbering:"(1)")
  {
    set par(justify:false,leading:3pt,spacing:8pt)
    block(width:100%,text(font:arial,size:15pt,weight:"bold",title))
    if val("subtitle")!="" {block(width:100%,text(size:13pt,val("subtitle")))}
    if names.len()>0 {block(width:100%,names.join(linebreak()))}
    if val("faculty")!="" {block(width:100%,val("faculty"))}
    block(width:100%,[Karlstad University Studies #val("series")])
    if val("year")!="" {val("year")}
  }
  if work {
    pagebreak(weak:true)
    set page(numbering:"1",number-align:center+bottom,footer-descent:30%)
    let front(k,l)=if has(k){
      heading(numbering:none,outlined:false,l)
      s(k)
      pagebreak(weak:true)
    }
    front("abstract",tr([Abstract],[Sammanfattning]))
    front("abstract-en",[Abstract])
    context if query(heading.where(outlined:true)).len()>0 {
      heading(numbering:none,outlined:false,tr([Table of contents],[Innehållsförteckning]))
      show outline.entry:set text(font:georgia,size:12pt)
      outline(title:none,depth:4,indent:12pt)
      pagebreak(weak:true)
    }
    if not meta.is_blind {front("acknowledgements",tr([Foreword],[Förord]))}
    if has("body") { s("body") }
    if has("bibliography") {
      pagebreak(weak:true)
      heading(numbering:none,tr([References],[Referenser]))
      set text(font:("Times New Roman",)+latin-serif)
      render-bib(s("bibliography"),size:11pt,leading:2pt,entry-spacing:2pt,hanging-indent:6mm)
    }
    if has("appendix") {
      pagebreak(weak:true)
      heading(numbering:none,tr([Appendices],[Bilagor]))
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Appendix],[Bilaga]))
      s("appendix")
    }
    if has("article-title-pages") {
      pagebreak(weak:true)
      heading(numbering:none,tr([Original Publications],[Originalpublikationer]))
      s("article-title-pages")
    }
  }
}
