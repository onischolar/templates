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
  let work = ("body","abstract","abstract-en","acknowledgements","bibliography","appendix","ai_statement","original_publications","article-title-pages","abbreviations","popular-summary","copyright").any(has)
  show: oni-academic-defaults
  set document(title: if title in (none,"",[]) { [Thesis] } else { title }, author:names)

  let recto()={
    [#metadata(none)<uw-recto-end>]
    pagebreak(to:"odd",weak:true)
    [#metadata(none)<uw-recto-start>]
  }
  let nofolio(p)=query(<uw-recto-end>).any(m=>m.location().page()==p - 1) and query(<uw-recto-start>).any(m=>m.location().page()==p + 1)
  let book=("Garamond",)+latin-serif
  let arial=("Arial",)+latin-sans
  let school=tr([University West],[Högskolan Väst])
  set page(width:165mm,height:242mm,margin:(top:20mm,bottom:27mm,left:22mm,right:22mm),numbering:none)
  set text(font:book,size:11pt,lang:tr("en","sv"),top-edge:.9em,bottom-edge:-.15em)
  set par(justify:true,leading:2pt,spacing:12pt,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(font:arial,size:11pt,weight:"bold")
  show heading:set block(width:100%,above:20pt,below:10pt,sticky:true)
  show heading:set par(justify:false,leading:3pt,first-line-indent:0pt)
  show heading.where(level:1):set text(size:17pt)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4):set text(size:11pt,style:"italic")
  set table(align:left+top)
  show table:set text(font:arial,size:9pt)
  show table:set par(justify:false,leading:3pt,spacing:3pt)
  show figure.caption:set text(font:arial,size:9pt)
  show figure.caption:set align(center)
  show figure.caption:set par(justify:false,leading:2pt,spacing:2pt)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figur]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabell]))
  show figure.where(kind:table):set figure.caption(position:top)
  show footnote.entry:set text(size:9pt)
  set math.equation(numbering:"(1)")
  // The printer supplies the final cover and title page; this is the author's manuscript.
  if not work or (not has("abstract") and not has("abstract-en") and not has("popular-summary")) {
    align(center,{
      set par(justify:false,leading:4pt,spacing:8pt)
      v(1fr)
      block(width:100%,text(font:arial,size:17pt,weight:"bold",title))
      if val("subtitle")!="" {block(width:100%,val("subtitle"))}
      v(12pt)
      block(width:100%,names.join(linebreak()))
      v(1fr)
      school
      if val("faculty")!="" {linebreak();val("faculty")}
      if val("degree")=="licentiate" {linebreak();tr([Licentiate thesis],[Licentiatuppsats])}else{linebreak();tr([Doctoral thesis],[Doktorsavhandling])}
      if val("year")!="" {linebreak();val("year")}
    })
    if work{pagebreak(weak:true)}
  }
  if work{
    if not meta.is_blind and (names.len()>0 or has("copyright") or val("isbn_print")!="" or val("isbn_electronic")!=""){
      align(bottom, {
        set par(justify:false,leading:2pt,spacing:3pt)
        block(width:100%,[#school \ SE-46186 Trollhättan \ Sweden \ +46 520 22 30 00 \ www.hv.se])
        v(9pt)
        if names.len()>0 {block(width:100%,[© #names.join([, ]) #val("year")])}
        if val("author_orcid")!="" {block(width:100%,[ORCID: #val("author_orcid")])}
        if has("copyright"){s("copyright")}
        if val("license")!=""{block(width:100%,val("license"))}
        if val("cover_artist")!="" {block(width:100%,[#tr([Cover image:],[Omslagsbild:]) #val("cover_artist")])}
        if val("printer")!="" {block(width:100%,val("printer"))}
        if val("isbn_print")!="" {block(width:100%,[ISBN #val("isbn_print") (#tr([printed],[tryckt]))])}
        if val("isbn_electronic")!="" {block(width:100%,[ISBN #val("isbn_electronic") (#tr([electronic],[elektroniskt]))])}
        block(width:100%,link("https://hv.diva-portal.org"))
      })
      pagebreak(weak:true)
    }
    set page(footer:context if not nofolio(here().page()){align(center,text(font:arial,size:9pt,counter(page).display("i")))})
    counter(page).update(1)
    let front(k,label,private:false)=if has(k) and (not private or not meta.is_blind) {
      block(sticky:true,width:100%,above:0pt,below:8pt,text(font:arial,size:12pt,weight:"bold",label))
      s(k)
      pagebreak(weak:true)
    }
    front("ai_statement",tr([Declaration about the use of generative AI],[Deklaration om användning av generativ AI]),private:true)
    front("acknowledgements",tr([Acknowledgements],[Tack till]),private:true)
    if has("popular-summary") or (local and has("abstract")){
      block(sticky:true,width:100%,below:8pt,text(font:arial,size:12pt,weight:"bold",[Populärvetenskaplig sammanfattning]))
      if val("title_local")!="" {block(width:100%,emph([Titel: #val("title_local")]))}
      if val("keywords_local")!="" {block(width:100%,emph([Nyckelord: #val("keywords_local")]))}
      if local and has("abstract"){s("abstract");if has("popular-summary") and s("abstract")!=s("popular-summary"){parbreak();s("popular-summary")}}else{s("popular-summary")}
      pagebreak(weak:true)
    }
    let abs=if has("abstract-en") {"abstract-en"}else if not local {"abstract"}else {none}
    if abs!=none and has(abs){
      block(sticky:true,width:100%,below:8pt,text(font:arial,size:12pt,weight:"bold",[Abstract]))
      block(width:100%,emph([Title: #if val("title_en")!="" {val("title_en")}else{title}]))
      if val("keywords_en")!="" {block(width:100%,emph([Keywords: #val("keywords_en")]))}
      else if meta.keywords_list.len()>0 {block(width:100%,emph([Keywords: #meta.keywords_list.join("; ")]))}
      if val("isbn_print")!="" {block(width:100%,emph([ISBN: #val("isbn_print") (printed)]))}
      if val("isbn_electronic")!="" {block(width:100%,emph([ISBN: #val("isbn_electronic") (electronic)]))}
      if not local and has("abstract") and has("abstract-en") {s("abstract");if s("abstract")!=s("abstract-en"){parbreak();s("abstract-en")}}else{s(abs)}
      pagebreak(weak:true)
    }
    front("abbreviations",tr([Abbreviations],[Förkortningar]))
    front("original_publications",tr([List of papers],[Lista över delarbeten]))
    context if query(heading.where(outlined:true)).len()>0{
      block(sticky:true,width:100%,below:12pt,text(font:arial,size:14pt,weight:"bold",tr([Table of Contents],[Innehållsförteckning])))
      show outline.entry:set text(font:arial,size:11pt)
      show outline.entry.where(level:1):set text(size:14pt,weight:"bold")
      show outline.entry.where(level:1):set block(above:12pt,below:3pt)
      outline(title:none,depth:3,indent:10pt)
    }
    recto()
    set page(footer:context if not nofolio(here().page()){align(center,text(font:arial,size:9pt,counter(page).display("1")))})
    counter(page).update(1)
    if has("body") {
      show heading.where(level:1):it=>{
        if it.numbering!=none {recto()}
        it
      }
      s("body")
    }
    if has("bibliography"){
      pagebreak(weak:true)
      heading(numbering:none,tr([References],[Referenser]))
      render-bib(s("bibliography"),size:11pt,leading:2pt,entry-spacing:5pt,hanging-indent:10mm)
    }
    set page(footer:none)
    if has("appendix"){
      pagebreak(weak:true)
      heading(numbering:none,outlined:false,tr([Appendices],[Bilagor]))
      counter(heading).update(0)
      set heading(numbering:"A.1",outlined:false,supplement:tr([Appendix],[Bilaga]))
      s("appendix")
    }
    if has("article-title-pages"){
      recto()
      set heading(numbering:"A",outlined:false)
      show heading:set text(font:arial,size:17pt,weight:"bold")
      s("article-title-pages")
    }
  }
}
