#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let get(k)=slots.at(k,default:none)
  let has(k)=get(k) not in (none,[],[ ])
  let val(k)={let a=meta.at(k,default:"");if a==none {""} else {a}}
  let lng=meta.at("lang_code",default:"fi")
  let tr(f,s,e)=if lng=="fi" {f} else if lng=="sv" {s} else {e}
  let university=tr([Helsingin yliopisto],[Helsingfors universitet],[University of Helsinki])
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name).filter(a=>a!="")} else {()}
  let work=("body","abstract","summary-en","preface","acknowledgements","abbreviations","publications","contributions","bibliography","appendix","papers").any(has)
  let sans=("Arial",)+latin-sans
  let serif=("Georgia",)+latin-serif
  show:oni-academic-defaults
  show:oni-figures
  set document(title:if meta.title in (none,[], "") {[Doctoral thesis]} else {meta.title},author:authors)
  set text(font:serif,size:12pt,lang:tr("fi","sv","en"),top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:3pt,spacing:3pt,first-line-indent:17pt)
  set page(paper:"a4",margin:(top:27mm,bottom:29mm,left:28mm,right:28mm),numbering:"i",footer:context if counter(page).get().first()>1 {align(center,text(font:sans,size:11pt,counter(page).display()))})
  show link:set text(fill:black)
  {
    set par(justify:false,leading:7pt,spacing:7pt,first-line-indent:0pt)
    align(center,{
      v(20pt)
      if val("department")!="" {block(val("department"))}
      block(university)
      if val("series")!="" {block(val("series"))}
      if val("series_id")!="" {block(val("series_id"))}
      v(1fr)
      block(text(font:sans,weight:"bold",size:24pt,meta.title))
      if val("subtitle")!="" {block(text(font:sans,style:"italic",size:14pt,val("subtitle")))}
      v(36pt)
      if authors.len()>0 {block(text(font:sans,size:14pt,authors.join(", ")))}
      v(1fr)
      block(tr([AKATEEMINEN VÄITÖSKIRJA],[AKADEMISK AVHANDLING],[DOCTORAL DISSERTATION]))
      if val("faculty")!="" {
        block(tr(
          [Esitetään Helsingin yliopiston #val("faculty") suostumuksella julkisesti tarkastettavaksi],
          [Framlägges med tillstånd av #val("faculty") vid Helsingfors universitet till offentlig granskning],
          [To be presented for public examination with the permission of #val("faculty") of the University of Helsinki],
        ))
      }
      if val("defense_venue")!="" {block(val("defense_venue"))}
      if val("defense_date")!="" {block(val("defense_date"))}
      if val("year")!="" {v(18pt);block([Helsinki #val("year")])}
    })
  }
  if work {
    pagebreak(weak:true)
    {
      set text(size:11pt)
      set par(justify:false,leading:5pt,spacing:5pt,first-line-indent:0pt)
      let field(k,l)=if val(k)!="" {block([#l: #val(k)])}
      let group(k,l)=if named and val(k)!="" {
        block(text(weight:"bold",l))
        block(val(k))
        v(11pt)
      }
      field("department",tr([Tutkimuspaikka],[Forskningsplats],[Research location]))
      field("programme",tr([Tohtoriohjelma],[Doktorandprogram],[Doctoral programme]))
      group("examiners",tr([Esitarkastajat],[Förhandsgranskare],[Preliminary examiners]))
      group("custos",tr([Kustos],[Kustos],[Custos]))
      group("supervisors",tr([Ohjaajat],[Handledare],[Supervisors]))
      group("opponent",tr([Vastaväittäjä],[Opponent],[Opponent]))
      v(1fr)
      block([#tr([Julkaisija],[Utgivare],[Publisher]): #university])
      field("series",tr([Sarja],[Serie],[Series]))
      field("series_id",tr([Sarjanumero],[Serienummer],[Series number]))
      if named {field("cover_credit",tr([Kansikuva],[Omslagsbild],[Cover image]))}
      field("isbn_print",[ISBN (print)])
      field("isbn_pdf",[ISBN (PDF)])
      field("issn_print",[ISSN (print)])
      field("issn_pdf",[ISSN (PDF)])
      if val("printer")!="" {block(val("printer"))}
      if val("printing_place")!="" or val("year")!="" {block([#val("printing_place") #val("year")])}
    }
    pagebreak(weak:true)
    if named and has("dedication") {
      align(right,{v(1fr);get("dedication");v(1fr)})
      pagebreak(weak:true)
      {
        set page(numbering:none,footer:none,header:none)
        v(1fr)
        pagebreak()
      }
    }
    set heading(numbering:"1.1")
    show heading:set text(font:sans,weight:"bold",size:14pt)
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(above:24pt,below:12pt)
    show heading.where(level:1):set text(size:20pt)
    show heading.where(level:1):set block(above:0pt,below:100pt)
    show heading.where(level:2):set text(size:16pt)
    show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt)
    let front(k,title,language:lng,compact:false)=if has(k) {
      heading(level:1,numbering:none,title)
      {
        set text(size:if compact {11pt} else {12pt},lang:language)
        set par(first-line-indent:if compact {0pt} else {17pt},leading:if compact {5pt} else {3pt},spacing:if compact {6pt} else {3pt})
        get(k)
        let keys=if k=="summary-en" {val("keywords_en")} else {val("keywords")}
        let label=if language=="en" {[Keywords]} else if language=="sv" {[Nyckelord]} else {[Avainsanat]}
        if compact and keys!="" {v(6pt);block([#label: #keys])}
      }
      pagebreak(weak:true)
    }
    if has("abstract") {front("abstract",tr([Tiivistelmä],[Sammandrag],[Abstract]),compact:true)}
    if lng!="en" {front("summary-en",[Abstract],language:"en",compact:true)}
    if named {front("preface",tr([Esipuhe],[Förord],[Preface]));front("acknowledgements",tr([Kiitokset],[Tack],[Acknowledgements]))}
    front("abbreviations",tr([Lyhenteet],[Förkortningar],[List of abbreviations]))
    if has("body") {
      heading(level:1,numbering:none,outlined:false,tr([Sisällys],[Innehåll],[Table of contents]))
      {set par(justify:false,leading:4pt,spacing:4pt,first-line-indent:0pt);outline(title:none,depth:3,indent:17pt)}
      pagebreak(weak:true)
    }
    front("publications",if val("form")=="articles" {tr([Lista alkuperäisistä artikkeleista],[Lista över ursprungliga artiklar],[List of original publications])} else {tr([Julkaisut],[Publikationer],[Publications])})
    if named {front("contributions",tr([Tekijän osuus artikkeleista],[Författarens insats i artiklarna],[Author’s contribution to the publications]))}
    context if calc.even(here().page()) {
      set page(numbering:none,footer:none,header:none)
      v(1fr)
      pagebreak()
    }
    counter(page).update(1)
    set page(numbering:"1",footer:context align(center,text(font:sans,size:11pt,counter(page).display())))
    set figure(numbering:"1",gap:5pt)
    show figure:set block(above:12pt,below:12pt)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:set text(font:sans,size:10pt)
    show figure.caption:set par(justify:false,leading:2pt,first-line-indent:0pt)
    show figure.caption:set block(width:100%,sticky:true)
    set table(inset:3pt,align:left+top)
    show table.cell:set text(font:sans,size:10pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
    set math.equation(numbering:"(1)",number-align:right)
    if has("body") {
      show heading.where(level:1):h=>{pagebreak(weak:true);h}
      get("body")
    }
    if has("bibliography") {
      pagebreak(weak:true)
      heading(level:1,numbering:none,tr([Lähteet],[Källor],[References]))
      render-bib(get("bibliography"),size:12pt,leading:0pt,entry-spacing:6pt,hanging-indent:35pt)
    }
    if has("appendix") {
      pagebreak(weak:true)
      heading(level:1,numbering:none,tr([Liitteet],[Bilagor],[Appendices]))
      counter(heading).update(0)
      let supplement=tr([Liite],[Bilaga],[Appendix])
      set heading(numbering:(..n)=>[#supplement #numbering("1.1",..n.pos()).],supplement:[])
      show heading.where(level:1):set text(size:16pt)
      show heading.where(level:1):set block(above:24pt,below:12pt)
      show heading.where(level:1):h=>context {
        if counter(heading).at(h.location()).first()>1 {pagebreak(weak:true)}
        h
      }
      get("appendix")
    }
    if has("papers") {
      pagebreak(weak:true)
      heading(level:1,numbering:none,tr([Alkuperäisartikkelit],[Originalartiklar],[Original publications]))
      get("papers")
    }
  }
}
