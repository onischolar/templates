#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let val(k) = {
    let x = meta.at(k,default:"")
    if x == none {""} else {x}
  }
  let s(k) = slots.at(k,default:none)
  let has(k) = s(k) not in (none,[],[ ])
  let nl = meta.at("lang_code",default:"nl") == "nl"
  let tr(n,e)=if nl {n} else {e}
  let named=not meta.is_blind
  let a4=val("paper")=="a4"
  let f=if a4 {1} else {.76}
  let names=if named {meta.authors.map(a=>a.name).filter(x=>x!="")} else {()}
  let joint=val("degree_mode")=="joint"
  let parts=("colophon","preface","acknowledgements","abstract","summary-nl","summary-en","popular-abstract-en","popular-abstract-nl","abbreviations","symbols","body","appendix","bibliography","contribution","ai-use","exploitation-plan","vita")
  let work=parts.any(has)
  let degree-text=tr(
    [Proefschrift voorgedragen tot het behalen van de graad van Doctor#if val("degree")!="" [ in de #val("degree")]],
    [Dissertation presented in partial fulfilment of the requirements for the degree of Doctor#if val("degree")!="" [ of #val("degree")]]
  )
  let people(k) = {
    for a in val(k).split(regex(";[ ]*")).filter(x=>x!="") {block(a)}
  }
  let mark(k) = if has(k) {
    {
      show figure:set figure(numbering:none,outlined:false)
      show figure:set align(left)
      show figure.caption:_=>none
      s(k)
    }
  }
  show: oni-academic-defaults
  show: oni-figures
  set document(title:if meta.title in (none,"",[]) {[KU Leuven Doctoral Thesis]} else {meta.title},author:names)
  set text(font:latin-serif,size:11pt,lang:tr("nl","en"),top-edge:1em,bottom-edge:0pt)
  set page(width:if a4 {210mm} else {160mm},height:if a4 {297mm} else {240mm},margin:(inside:20mm,outside:18mm,top:20mm,bottom:20mm),binding:left,numbering:none)
  set par(justify:true,leading:4.5pt,spacing:5pt)
  show link:set text(fill:black)
  if val("cover")!="inner" {
    set page(margin:(inside:16mm,outside:14mm,top:12mm,bottom:12mm))
    {
      set text(font:("Arial",)+latin-sans,size:9pt)
      set par(justify:false,leading:2pt)
      set align(left)
      move(dx:-16mm,block(width:100%+30mm,fill:rgb("#1484a5"),inset:(left:16mm,right:14mm,y:5mm),{
        set text(fill:white)
        if has("cover-logo") {
          block(width:55mm,mark("cover-logo"))
        } else {text(size:16pt,weight:"bold",[KU Leuven])}
        if joint and has("partner-logo") {block(width:40mm,mark("partner-logo"))}
        v(4mm)
        block(text(weight:"bold",[Arenberg Doctoral School]))
        if val("faculty")!="" {block(val("faculty"))}
        if joint and val("partner")!="" {block(val("partner"))}
      }))
      v(9mm)
      block(text(fill:rgb("#1484a5"),size:32pt,meta.title))
      if meta.at("subtitle",default:"") not in (none,[], "") {v(4mm);block(text(size:20pt,meta.subtitle))}
      if has("cover-picture") {v(3mm);mark("cover-picture")}
      v(1fr)
      grid(columns:(1fr,1fr),column-gutter:5mm,
        align(left+bottom,{
          if named and val("supervisors")!="" {block(tr([Promotor(en):],[Supervisor(s):]));people("supervisors")}
          if joint and named and val("partner_supervisor")!="" {people("partner_supervisor")}
        }),
        align(right+bottom,{
          if names.len()>0 {block(text(size:12pt,names.join(", ")))}
          v(3mm)
          block(degree-text)
          if joint and val("partner_degree")!="" {block(val("partner_degree"))}
          if val("month_year")!="" {v(2mm);block(val("month_year"))}
        }))
    }
    if work {
      pagebreak(weak:true)
      if val("cover")=="duplex" {v(1fr);pagebreak(weak:true)}
    }
  }
  if work or val("cover")=="inner" {
    set page(margin:(inside:20mm,outside:18mm,top:20mm,bottom:20mm))
    {
      set text(font:("Arial",)+latin-sans,size:10pt*f)
      set par(justify:false,leading:1.5pt*f)
      v(73mm*f)
      block(inset:(left:19mm*f,right:3mm),{
        block(text(size:20pt*f,weight:"bold",meta.title))
        if meta.at("subtitle",default:"") not in ("",none,[]) {block(text(size:14pt*f,meta.subtitle))}
        v(16mm*f)
        if names.len()>0 {block(text(size:12pt*f,names.join(", ")))}
      })
      if joint and has("title-partner-logo") {v(4mm);mark("title-partner-logo")}
      v(1fr)
      grid(columns:(1.3fr,1fr),column-gutter:8mm,align:bottom,
        block(inset:(left:18mm*f),{
          if named and val("supervisors")!="" {block(tr([Promotor(en):],[Supervisor(s):]));people("supervisors")}
          if named and val("committee")!="" {
            v(4mm*f)
            block(tr([Leden van de examencommissie:],[Members of the Examination Committee:]))
            people("committee")
          }
          if joint and named and val("partner_supervisor")!="" {v(3mm*f);people("partner_supervisor")}
        }),
        block({
          degree-text
          if joint and val("partner_degree")!="" {linebreak();val("partner_degree")}
        })
      )
      v(19mm*f)
      align(center,val("month_year"))
      v(20mm*f)
    }
  }
  if work {
    pagebreak(weak:true)
    {
      set text(font:("Arial",)+latin-sans,size:9pt*f)
      set par(justify:false,leading:1.5pt*f)
      if val("series_no")!="" {block([Doctoraatsproefschrift nr. #val("series_no") aan de faculteit Bio-ingenieurswetenschappen van de KU Leuven])}
      v(1fr)
      if named and val("copyright_year")!="" and names.len()>0 {block([© #val("copyright_year") #names.join(", ")])}
      if named and val("publisher_place")!="" and names.len()>0 {block([Uitgegeven in eigen beheer, #names.join(", "), #val("publisher_place")])}
      if has("colophon") {v(3mm);s("colophon")}
      if named and val("copyright_year")!="" {v(3mm);block([Alle rechten voorbehouden. All rights reserved.])}
      v(19mm*f)
    }
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"I",number-align:right)
    set heading(numbering:"1.1")
    show heading:set text(weight:"bold")
    show heading.where(level:1):set text(size:17pt)
    show heading.where(level:1):set block(above:0pt,below:14pt)
    show heading.where(level:2):set text(size:13pt)
    show heading.where(level:2):set block(above:12pt,below:12pt)
    show heading.where(level:3):set text(size:11pt)
    show heading.where(level:3):set block(above:10pt,below:9pt)
    let sec(k,t)=if has(k) {heading(level:1,numbering:none,t);s(k);pagebreak(weak:true)}
    if named {sec("preface",tr([Voorwoord],[Preface]));sec("acknowledgements",tr([Dankwoord],[Acknowledgements]))}
    sec("abstract",tr([Samenvatting],[Abstract]))
    sec("summary-nl",[Nederlandse samenvatting])
    sec("summary-en",[English Summary])
    sec("popular-abstract-en",[Popularised summary])
    sec("popular-abstract-nl",[Populariserende samenvatting])
    sec("abbreviations",tr([Afkortingen],[List of Abbreviations]))
    sec("symbols",tr([Symbolen],[List of Symbols]))
    context if query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Inhoudsopgave],[Table of Contents]))
      outline(title:none,depth:3)
      pagebreak(weak:true)
    }
    if val("lists")=="both" {
      context if query(figure.where(kind:image,outlined:true)).len()>0 {
        heading(level:1,numbering:none,tr([Lijst van figuren],[List of Figures]))
        outline(title:none,target:figure.where(kind:image,outlined:true))
        pagebreak(weak:true)
      }
      context if query(figure.where(kind:table,outlined:true)).len()>0 {
        heading(level:1,numbering:none,tr([Lijst van tabellen],[List of Tables]))
        outline(title:none,target:figure.where(kind:table,outlined:true))
        pagebreak(weak:true)
      }
    }
    counter(page).update(1)
    set page(numbering:"1",number-align:right)
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      if h.numbering!=none {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
    show figure.where(kind:image):set figure(supplement:tr([Figuur],[Figure]))
    show figure.where(kind:table):set figure(supplement:tr([Tabel],[Table]))
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:set text(size:9pt)
    show figure.caption:set par(justify:false,leading:3pt)
    show figure:set block(above:9pt,below:9pt)
    set table(inset:4pt,align:left+top)
    set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:right)
    if has("body") {
      set par(spacing:12pt)
      show table.cell: set par(spacing:5pt)
      show figure.caption: set par(spacing:5pt)
      show footnote.entry: set par(spacing:5pt)
      s("body")
    }
    if has("appendix") {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Bijlage],[Appendix]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      {
        set par(spacing:12pt)
        show table.cell: set par(spacing:5pt)
        show figure.caption: set par(spacing:5pt)
        show footnote.entry: set par(spacing:5pt)
        s("appendix")
      }
    }
    if has("bibliography") {
      heading(level:1,numbering:none,tr([Bibliografie],[References]))
      render-bib(s("bibliography"),size:11pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:5mm)
    }
    if named {
      if has("contribution") {heading(level:1,numbering:none,tr([Wetenschappelijke verantwoording en eigen bijdrage],[Scientific Acknowledgement and Personal Contribution]));s("contribution")}
      if has("ai-use") {heading(level:1,numbering:none,tr([Gebruik van generatieve AI],[Use of Generative AI]));s("ai-use")}
      if has("exploitation-plan") {heading(level:1,numbering:none,tr([Exploitatieplan],[Exploitation Plan]));s("exploitation-plan")}
      if has("vita") {heading(level:1,numbering:none,[Curriculum vitae]);s("vita")}
    }
  }
}
