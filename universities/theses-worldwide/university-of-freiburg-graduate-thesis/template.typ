#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let get(k)=slots.at(k,default:none)
  let has(k)=get(k) not in (none,[],[ ])
  let val(k)={let a=meta.at(k,default:"");if a==none {""} else {a}}
  let de=meta.at("lang_code",default:"de")=="de"
  let tr(a,b)=if de {a} else {b}
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name).filter(a=>a!="")} else {()}
  let work=("body","abstract","summary-de","bibliography","appendix","publications","vita","declaration","contributions","ai-disclosure","acknowledgements").any(has)
  let sz=if val("body_size")=="11" {11pt} else {12pt}
  let lead=sz/2
  let base=sz+lead
  let family=if val("body_font")=="times" {("Times New Roman",)+latin-serif} else {("Arial",)+latin-sans}
  show:oni-academic-defaults
  show:oni-figures
  set document(title:if meta.title in (none,"",[]) {[Dissertation]} else {meta.title},author:authors)
  set text(font:family,size:sz,lang:tr("de","en"),top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:25mm,binding:left,numbering:none)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:0pt)
  show link:set text(fill:black)
  {
    set text(font:("Arial",)+latin-sans,size:11pt,lang:"de")
    set par(justify:false,leading:7pt,spacing:7pt)
    align(center,{
      v(49pt)
      block(text(weight:"bold",if val("department")!="" {val("department")} else {[]}))
      block(text(weight:"bold",if val("institute")!="" {val("institute")} else {[]}))
      block(text(weight:"bold",if val("institution")=="university" {[der Albert-Ludwigs-Universität Freiburg im Breisgau]} else {[des Universitätsklinikums Freiburg im Breisgau]}))
      v(107pt)
      block(meta.title)
      v(73pt)
      block(text(weight:"bold",tracking:2.5pt,[INAUGURAL-DISSERTATION]))
      set text(weight:"bold")
      block([zur])
      block([Erlangung des #if val("degree")=="dent" { [Zahnmedizinischen] } else { [Medizinischen] } Doktorgrades])
      block([der Medizinischen Fakultät])
      block([der Albert-Ludwigs-Universität Freiburg im Breisgau])
      v(88pt)
      if val("year")!="" {block([Vorgelegt #val("year")])}
      if authors.len()>0 {block([von #authors.join(", ")])}
      if named and val("birthplace")!="" {block([geboren in #val("birthplace")])}
    })
  }
  if work {
    pagebreak(weak:true)
    {
      set text(font:("Arial",)+latin-sans,size:11pt,lang:"de",weight:"bold")
      set par(justify:false,leading:6pt,spacing:6pt)
      v(31pt)
      grid(columns:(45mm,1fr),row-gutter:6pt,align:left+top,
        [Dekan/in:],if named {val("dean")} else {[]},
        [1. Gutachter/in:],if named {val("reviewer1")} else {[]},
        [2. Gutachter/in:],if named {val("reviewer2")} else {[]},
        [Tag der Promotion:],if named {val("degree_date")} else {[]},
      )
    }
    pagebreak(weak:true)
    if named and has("dedication") {
      align(right,{v(42mm);get("dedication")})
      pagebreak(weak:true)
    }
    set page(numbering:"1",footer:context align(center,counter(page).display()))
    set heading(numbering:"1.1")
    show heading:set text(weight:"bold",size:sz)
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(above:lead,below:lead)
    show heading.where(level:1):set text(size:sz+2pt)
    if has("body") {
      heading(level:1,numbering:none,outlined:false,tr([Inhaltsverzeichnis],[Table of contents]))
      {set par(justify:false,leading:lead,spacing:lead);outline(title:none,depth:3,indent:14pt)}
      pagebreak(weak:true)
    }
    let section(k,title,language:tr("de","en"))=if has(k) {
      heading(level:1,numbering:none,title)
      {set text(lang:language);get(k)}
    }
    if has("abbreviations") {
      section("abbreviations",tr([Abkürzungsverzeichnis],[List of abbreviations]))
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:image)).len()>0 {
      heading(level:1,numbering:none,tr([Abbildungsverzeichnis],[List of figures]))
      {set par(justify:false);outline(title:none,target:figure.where(kind:image))}
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:table)).len()>0 {
      heading(level:1,numbering:none,tr([Tabellenverzeichnis],[List of tables]))
      {set par(justify:false);outline(title:none,target:figure.where(kind:table))}
      pagebreak(weak:true)
    }
    show heading.where(level:1):h=>{pagebreak(weak:true);h}
    show figure:set block(above:base,below:base)
    set figure(numbering:"1",gap:5pt)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:set text(size:10pt)
    show figure.caption:set par(justify:false,leading:3pt,first-line-indent:0pt)
    show figure.caption:set block(width:100%,sticky:true)
    set table(inset:3pt,align:left+top)
    show table.cell:set text(size:10pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
    set math.equation(numbering:"(1)",number-align:right)
    if has("body") {
      set par(spacing:lead + sz/2)
      show table.cell: set par(spacing:lead)
      show figure.caption: set par(spacing:lead)
      show footnote.entry: set par(spacing:lead)
      show heading: set block(above:lead + sz/2)
      show heading.where(level:2): set block(above:lead + sz/2)
      get("body")
    }
    section(if de and not has("abstract"){"summary-de"}else{"abstract"},tr([Zusammenfassung],[Summary]))
    if not de {section("summary-de",[Zusammenfassung],language:"de")}
  if de and has("abstract") and has("summary-de"){block(width:100%,above:8pt,below:8pt,text(weight:"regular",style:"normal",tr([Die deutsche Zusammenfassung wird bereits aus dem Feld Abstract übernommen. Führen Sie die Texte in einer einzigen Zusammenfassung zusammen.],[The German summary already uses the primary Abstract field. Combine both texts into one summary.])))}
    if has("bibliography") {
      heading(level:1,numbering:none,tr([Literaturverzeichnis],[References]))
      render-bib(get("bibliography"),size:sz,leading:0pt,entry-spacing:3pt,hanging-indent:18pt)
    }
    if has("appendix") {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Anhang],[Appendix]))
      {
        set par(spacing:lead + sz/2)
        show table.cell: set par(spacing:lead)
        show figure.caption: set par(spacing:lead)
        show footnote.entry: set par(spacing:lead)
        show heading: set block(above:lead + sz/2)
        show heading.where(level:2): set block(above:lead + sz/2)
        get("appendix")
      }
    }
    section("publications",if val("form")=="cumulative" {tr([Publikationen],[Publications])} else {tr([Publikationsverzeichnis],[List of publications])})
    if named {
      section("vita",tr([Lebenslauf],[Curriculum vitae]))
      section("declaration",[Eidesstattliche Versicherung],language:"de")
      if has("contributions") or has("ai-disclosure") {
        heading(level:1,numbering:none,tr([Erklärung zum Eigenanteil],[Declaration of individual contribution]))
        if has("contributions") {get("contributions")}
        if has("ai-disclosure") {get("ai-disclosure")}
      }
      section("acknowledgements",tr([Danksagung],[Acknowledgements]))
    }
  }
}
