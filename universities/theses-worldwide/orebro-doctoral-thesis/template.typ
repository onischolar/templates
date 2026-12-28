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

  let sabon=("Sabon Next",)+latin-serif
  let trade=("Trade Gothic Next",)+latin-sans
  let school=tr([Örebro University],[Örebro universitet])
  let short-title = val("short_title")
  let automatic-title = {
    let out = ""
    for word in val("title").split(" ") {
      let next = if out == "" { word } else { out + " " + word }
      if next.len() <= 48 { out = next } else { break }
    }
    out
  }
  let t = if short-title != "" {short-title} else {automatic-title}
  set page(width:157mm,height:223mm,margin:(left:25mm,right:18mm,top:18mm,bottom:25mm),numbering:none)
  set text(font:sabon,size:11pt,lang:tr("en","sv"),top-edge:0.9em,bottom-edge:-0.15em)
  set par(justify:false,leading:2.5pt,spacing:10.5pt,first-line-indent:0pt)
  set heading(numbering:if val("numbered")=="no" {none}else{"1.1"},supplement:tr([Section],[Avsnitt]))
  show heading:set text(font:trade,size:12pt,weight:"regular")
  show heading:set block(width:100%,above:22pt,below:6pt,sticky:true)
  show heading:set par(justify:false,first-line-indent:0pt,leading:2pt)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set block(above:0pt,below:8pt)
  show heading.where(level:2):set text(size:13pt)
  show heading.where(level:3):set text(size:13pt,fill:rgb("#65656c"))
  set table(align:left+top)
  show table:set text(font:trade,size:9pt)
  show figure.caption:set text(font:trade,size:9.5pt)
  show figure.caption:set align(left)
  show figure.caption:set par(justify:false,leading:2pt,spacing:2pt)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figur]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabell]))
  show figure.where(kind:table):set figure.caption(position:top)
  show footnote.entry:set text(size:9.5pt)
  set math.equation(numbering:"(1)")
  align(center,{
    set par(leading:2pt,spacing:6pt)
    v(42pt)
    if val("series")!="" {block(width:100%,text(size:12pt,val("series")))}
    v(30pt)
    if names.len()>0 {block(width:100%,text(size:13pt,names.join(linebreak())))}
    v(8pt)
    block(width:100%,text(font:trade,size:16pt,title))
    if val("subtitle")!="" {block(width:100%,text(font:trade,size:12pt,val("subtitle")))}
  })
  if work {
    pagebreak(weak:true)
    {
      set text(size:10pt)
      set par(leading:2pt,spacing:4pt)
      v(1fr)
      if names.len()>0 {block(width:100%,[#tr([Author:],[Författare:]) #names.join([, ])])}
      [#tr([Title:],[Titel:]) #title]
      linebreak()
      [#tr([Publisher:],[Utgivare:]) #school, #val("year")]
      if val("cover_credit")!="" {linebreak();[#tr([Cover image:],[Omslagsbild:]) #val("cover_credit")]}
      v(12pt)
      if val("issn")!="" {[ISSN: #val("issn")];linebreak()}
      if val("isbn_print")!="" {[ISBN: #val("isbn_print") (print)];linebreak()}
      if val("isbn_pdf")!="" {[ISBN: #val("isbn_pdf") (pdf)]}
    }
    pagebreak(weak:true)
    if has("abstract") or (not local and has("abstract-en")) {
      heading(numbering:none,outlined:false,tr([Abstract],[Sammanfattning]))
      if has("abstract"){s("abstract")}else{s("abstract-en")}
      if not local and has("abstract") and has("abstract-en"){parbreak();s("abstract-en")}
      if meta.keywords not in (none,"",[]) {v(6pt);[#strong(tr([Keywords:],[Nyckelord:])) #meta.keywords]}
      pagebreak(weak:true)
    }
    if has("abstract-en") and local {heading(numbering:none,outlined:false,[Abstract]);s("abstract-en");pagebreak(weak:true)}
    if has("dedication") {align(center+horizon,emph(s("dedication")));pagebreak(weak:true)}
    context if query(heading.where(outlined:true)).len()>0 {
      heading(numbering:none,outlined:false,tr([Table of Contents],[Innehållsförteckning]))
      show outline.entry:set text(size:11pt)
      outline(title:none,depth:4,indent:10pt)
      pagebreak(weak:true)
    }
    set page(margin:(inside:25mm,outside:18mm,top:18mm,bottom:25mm),binding:left,footer-descent:25%,footer:context {
      set text(font:trade,size:9pt)
      let num=counter(page).get().first()
      if calc.odd(num) {
        align(right,[#if t!="" {t;[  |  ]}#num])
      }else{
        align(left,[#num#if names.len()>0 { [  |  #names.first()] }])
      }
    })
    if has("original_publications") {
      heading(numbering:none,tr([List of papers],[Lista över delarbeten]))
      s("original_publications")
      pagebreak(weak:true)
    }
    if has("acknowledgements") and not meta.is_blind {heading(numbering:none,tr([Acknowledgements],[Tack]));s("acknowledgements");pagebreak(weak:true)}
    if has("body") {
      show heading.where(level:1):it=>{
        if mode=="monograph" {pagebreak(to:"odd",weak:true)}else{pagebreak(weak:true)}
        it
      }
      s("body")
    }
    if has("bibliography") {
      pagebreak(weak:true)
      heading(numbering:none,tr([References],[Referenser]))
      render-bib(s("bibliography"),size:11pt,leading:2.5pt,entry-spacing:6pt,hanging-indent:5mm)
    }
    if has("appendix") {
      pagebreak(weak:true)
      counter(heading).update(0)
      heading(numbering:none,tr([Appendices],[Bilagor]))
      set heading(numbering:"A.1",supplement:tr([Appendix],[Bilaga]))
      s("appendix")
    }
    if has("article-title-pages") {
      pagebreak(weak:true)
      heading(numbering:none,tr([Original publications],[Originalpublikationer]))
      s("article-title-pages")
    }
  }
}
