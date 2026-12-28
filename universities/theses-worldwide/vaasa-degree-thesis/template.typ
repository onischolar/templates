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
  let local = val("language") == "fi"
  let sv = val("language") == "sv"
  let loc(a,b,c) = if local {b} else if sv {c} else {a}
  let tr(a,b) = if local { b } else { a }
  let mode = val("original_type")
  let work = ("body","abstract","abstract-en","abstract-fi","abstract-sv","acknowledgements","bibliography","appendix","ai_statement","original_publications","contribution","article-title-pages","abbreviations","summary","dedication").any(has)
  show: oni-academic-defaults
  set document(title: if title in (none,"",[]) { [Thesis] } else { title }, author:names)

  let calibri=("Calibri",)+latin-sans
  let school=loc([UNIVERSITY OF VAASA],[VAASAN YLIOPISTO],[VASA UNIVERSITET])
  let year=val("year")
  set page(paper:"a4",margin:30mm,numbering:none)
  set text(font:calibri,size:12pt,lang:loc("en","fi","sv"),top-edge:0.9em,bottom-edge:-0.15em)
  set par(justify:false,leading:8.1pt,spacing:24pt,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:8.1pt)
  show heading:set block(width:100%,above:42pt,below:24pt,sticky:true)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set block(above:0pt,below:24pt)
  show heading.where(level:2):set text(size:14pt)
  set table(align:left+top)
  show table:set par(leading:3pt,spacing:3pt)
  set figure(numbering:"1",gap:5pt)
  show figure.caption:set align(left)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:2pt,spacing:2pt)
  show figure.where(kind:image):set figure(supplement:loc([Figure],[Kuvio],[Figur]))
  show figure.where(kind:table):set figure(supplement:loc([Table],[Taulukko],[Tabell]))
  show figure.where(kind:table):set figure.caption(position:top)
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(leading:2pt)
  set math.equation(numbering:"(1)")
  block(width:100%,height:100%,{
    set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
    align(center,text(size:17pt,weight:"bold",school))
    v(1fr)
    align(center,{
      if names.len()>0 {block(width:100%,text(size:16pt,names.join(linebreak())))}
      v(12pt)
      block(width:100%,text(size:20pt,weight:"bold",title))
      if val("subtitle")!="" {v(6pt);text(size:14pt,val("subtitle"))}
    })
    v(1fr)
    align(right,{
      if val("faculty")!="" {block(width:100%,val("faculty"))}
      if val("major")!="" {block(width:100%,val("major"))}
      if val("programme")!="" {block(width:100%,val("programme"))}
    })
    v(20mm)
    align(center,[Vaasa #year])
  })
  if work {
    set page(numbering:"1",number-align:top+center,header-ascent:50%)
    let selected=if val("abstract_language") in ("","auto") {loc("en","fi","sv")}else{val("abstract_language")}
    let abskey=if has("abstract") {"abstract"}else if has("abstract-"+selected){"abstract-"+selected}else{("abstract-en","abstract-fi","abstract-sv").find(has)}
    let al=if abskey==none or abskey=="abstract"{selected}else{abskey.split("-").last()}
    let a(k,e,f,v)=if al=="fi" {f} else if al=="sv" {v}else{e}
    if abskey!=none and has(abskey) {
      {
        set text(size:11pt)
        set par(justify:false,leading:2pt,spacing:4pt)
        strong(a(0,[UNIVERSITY OF VAASA],[VAASAN YLIOPISTO],[VASA UNIVERSITET]))
        if val("faculty")!="" {linebreak();strong(val("faculty"))}
        let pairs=(
          (a(0,[Author:],[Tekijä:],[Författare:]),if meta.is_blind {none}else{names.join([, ])}),
          (a(0,[Title of the thesis:],[Tutkielman nimi:],[Avhandlingens titel:]),title),
          (a(0,[Degree:],[Tutkinto:],[Examen:]),val("degree")),
          (a(0,[Degree Programme:],[Koulutusohjelma:],[Utbildningsprogram:]),val("programme")),
          (a(0,[Supervisor:],[Työn ohjaaja:],[Handledare:]),if meta.is_blind {none}else{val("supervisor")}),
          (a(0,[Year:],[Vuosi:],[År:]),year),
          (a(0,[Pages:],[Sivumäärä:],[Sidor:]),context counter(page).final().first()),
        ).filter(x=>x.at(1) not in (none,"",[],[ ]))
        grid(columns:(45mm,1fr),row-gutter:2pt,align:left+top,..pairs.map(x=>(strong(x.first()),x.last())).flatten())
        v(8pt)
        block(width:100%,strong(a(0,[ABSTRACT:],[TIIVISTELMÄ:],[ABSTRAKT:])))
        s(abskey)
        if meta.keywords not in (none,"",[],[ ]) { v(6pt); [#strong(a(0,[KEYWORDS:],[AVAINSANAT:],[NYCKELORD:])) #meta.keywords] }
      }
      pagebreak(weak:true)
    }
    context if query(heading.where(outlined:true)).len()>0 {
      heading(numbering:none,outlined:false,loc([Contents],[Sisällys],[Innehåll]))
      show outline.entry:set outline.entry(fill:none)
      show outline.entry:set block(above:0pt,below:6pt)
      outline(title:none,depth:4,indent:5mm)
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:image)).len()>0 {
      heading(numbering:none,outlined:false,loc([Figures],[Kuviot],[Figurer]))
      show outline.entry:set outline.entry(fill:none)
      outline(title:none,target:figure.where(kind:image))
      v(25pt)
    }
    context if query(figure.where(kind:table)).len()>0 {
      heading(numbering:none,outlined:false,loc([Tables],[Taulukot],[Tabeller]))
      show outline.entry:set outline.entry(fill:none)
      outline(title:none,target:figure.where(kind:table))
      pagebreak(weak:true)
    }
    if has("body") {
      show heading.where(level:1):it=>{if it.numbering!=none {pagebreak(weak:true)};it}
      s("body")
    }
    if has("summary") {heading(numbering:none,loc([Summary],[Yhteenveto],[Sammanfattning]));s("summary")}
    if has("acknowledgements") and not meta.is_blind {heading(numbering:none,loc([Acknowledgements],[Kiitokset],[Tack]));s("acknowledgements")}
    if has("bibliography") {
      pagebreak(weak:true)
      heading(numbering:none,loc([References],[Lähteet],[Referenser]))
      render-bib(s("bibliography"),size:12pt,leading:8.1pt,entry-spacing:6pt,hanging-indent:12.5mm)
    }
    if has("appendix") {
      pagebreak(weak:true)
      counter(heading).update(0)
      let app-name=loc([Appendix],[Liite],[Bilaga])
      let multi=val("appendix_mode")=="multiple"
      set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{if multi {[#app-name #n.first().]}else{[#app-name.]}}else{numbering("1.1",..n)}},supplement:app-name)
      s("appendix")
    }
  }
}
