#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("language",default:"") == "en" or (meta.at("language",default:"")=="" and str(meta.at("lang",default:"de")).starts-with("en")) { "abstract-en" } else { "abstract-de" }
  if same-abstract-key != none {
    let primary-abstract = slots.at("abstract", default: none)
    let language-abstract = slots.at(same-abstract-key, default: none)
    if language-abstract not in (none, [], [ ], "") {
      slots.insert("abstract", if primary-abstract in (none, [], [ ], "") or primary-abstract == language-abstract {
        language-abstract
      } else {
        [#primary-abstract #parbreak() #language-abstract]
      })
      slots.insert(same-abstract-key, none)
    }
  }

  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let val(k) = {
    let x = meta.at(k, default: "")
    if x == none { "" } else {str(x)}
  }
  let en = val("language") == "en" or (val("language") == "" and str(meta.at("lang", default: "de")).starts-with("en"))
  let tr(d,e) = if en { e } else { d }
  let master = val("degree") == "master"
  let kind = if master { tr([Masterarbeit],[Master's thesis]) } else { tr([Bachelorarbeit],[Bachelor's thesis]) }
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name).filter(a => a not in ("", none)) } else { () }
  let title = meta.at("title", default: "")
  let with-paper = ("abstract","abstract-en","abstract-de","acknowledgements","declaration","abbreviations","body","bibliography","appendix").any(has)
  let margin = (top:25mm,bottom:20mm,left:35mm,right:25mm)

  show: oni-academic-defaults
  set document(title: if title in (none,"",[]) {kind} else {title}, author: names)
  set page(paper: "a4", margin: margin, numbering: none)
  set text(font: ("Arial",)+latin-sans, size: 11pt, lang: if en {"en"} else {"de"}, top-edge: 1em, bottom-edge: 0pt, fill: black)
  set par(justify: true, leading: 5.7pt, spacing: 11.7pt, first-line-indent: 0pt)
  {
    set par(justify: false, leading: 5.7pt, spacing: 0pt)
    // The official sample has a thin decorative rule. No institutional mark is embedded.
    grid(columns:(1fr,1fr,1fr), gutter:0pt,
      line(length:100%,stroke:2pt+rgb("#c81e2b")),
      line(length:100%,stroke:2pt+rgb("#ed6d15")),
      line(length:100%,stroke:2pt+rgb("#a61b88")))
    block(above: 2pt, below: 22pt, width:100%, text(size:20pt, title))
    if val("degree_name") != "" { [#kind #tr([zur Erlangung des akademischen Grades],[for the degree of])]; linebreak(); emph(val("degree_name")); linebreak() }
    else {kind;linebreak()}
    if val("programme") != "" { [#tr([im Studiengang],[in the degree programme]) #val("programme")];linebreak() }
    if val("faculty") != "" { [#tr([an der Fakultät für],[at the Faculty of]) #val("faculty")];linebreak() }
    tr([der Technischen Hochschule Köln],[TH Köln – University of Applied Sciences])
    parbreak()
    // Flexible blank space follows the sample, but long title/metadata may extend.
    v(1fr)
    let field(a,b)=if b not in (none,"",[],[ ]) {(a,b)} else {()}
    let data=()
    if named {
      data += field(tr([vorgelegt von:],[submitted by:]),names.join(", "))
      data += field(tr([Matrikel-Nr.:],[Student ID:]),val("student_id"))
      data += field(tr([Adresse:],[Address:]),val("address"))
      data += field(tr([E-Mail:],[Email:]),val("email"))
      data += field(tr([eingereicht bei:],[submitted to:]),val("supervisor"))
      data += field(tr([Zweitgutachter*in:],[Second examiner:]),val("examiner"))
    }
    if data.len()>0 {
      grid(columns:(106.3pt,1fr), row-gutter:4pt, align:left+top, ..data)
    }
    if val("date") != "" {v(8pt); val("date")}
    v(58mm)
  }
  if with-paper {
    pagebreak(weak:true)
    let header-body(style,marker) = context {
      set text(size:8.5pt)
      set par(justify:false,leading:0pt,spacing:0pt)
      let pg=here().page()
      let hs=query(heading.where(level:1)).filter(h => h.location().page()<=pg)
      let on-page=hs.filter(h=>h.location().page()==pg)
      let current=on-page.first(default:hs.last(default:none))
      let anchor=query(marker).first(default:none)
      let first=if anchor==none {pg} else {anchor.location().page()}
      grid(columns:(1fr,auto),gutter:10pt,align:left+top,
        if current!=none { current.body } else {[]},
        numbering(style,calc.max(1,pg - first + 1)))
    }
    set page(numbering:"I", number-align:right, header: header-body("I",<th-front>), footer:none, header-ascent: 57%)
    counter(page).update(1)
    [#metadata(none) <th-front>]
    set heading(numbering:"1.1", supplement:tr([Abschnitt],[Section]))
    show heading:set par(justify:false,first-line-indent:0pt)
    show heading:set block(sticky:true)
    show heading.where(level:1):set text(size:15.5pt,weight:"regular")
    show heading.where(level:1):set block(above:17pt,below:8pt)
    show heading.where(level:2):set text(size:13pt,weight:"regular")
    show heading.where(level:2):set block(above:17pt,below:6pt)
    show heading.where(level:3):set text(size:11pt,weight:"bold")
    show heading.where(level:3):set block(above:11pt,below:5.5pt)
    show heading.where(level:4):set text(size:11pt,style:"italic")
    show heading.where(level:4):set block(above:11pt,below:5.5pt)
    let front(k,h,show-keywords:false) = if has(k) {
      heading(level:1,numbering:none,h)
      s(k)
      if show-keywords and meta.keywords not in (none,"",[],[ ]) {
        v(6pt)
        [#emph(tr([Schlagwörter:],[Keywords:])) #meta.keywords]
      }
      pagebreak(weak:true)
    }
    let declaration-page() = if named and has("declaration") {
      heading(level:1,numbering:none,tr([Erklärung],[Declaration]))
      s("declaration")
      v(30mm)
      grid(columns:(1fr,1fr),gutter:12mm,align:left+top,
        [#line(length:100%,stroke:.5pt)#linebreak()#text(size:10pt,tr([Ort, Datum],[Place, date]))],
        [#line(length:100%,stroke:.5pt)#linebreak()#text(size:10pt,tr([Unterschrift],[Signature]))])
    }
    if val("declaration_place") == "front" and named and has("declaration") {declaration-page();pagebreak(weak:true)}
    front("abstract",tr([Kurzfassung],[Abstract]),show-keywords:true)
    front("abstract-en",[Abstract])
    front("abstract-de",[Kurzfassung])
    if named { front("acknowledgements",tr([Danksagung],[Acknowledgements])) }
    context if has("body") and query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Inhalt],[Contents]))
      show outline.entry: set block(above:0pt,below:5.7pt)
      show outline.entry.where(level:1):set text(weight:"bold")
      outline(title:none,depth:3,indent:11pt)
      pagebreak(weak:true)
    }
    context {
      if query(figure.where(kind:table,outlined:true)).len()>0 {
        heading(level:1,numbering:none,tr([Tabellenverzeichnis],[List of Tables]))
        outline(title:none,target:figure.where(kind:table,outlined:true))
        pagebreak(weak:true)
      }
      if query(figure.where(kind:image,outlined:true)).len()>0 {
        heading(level:1,numbering:none,tr([Abbildungsverzeichnis],[List of Figures]))
        outline(title:none,target:figure.where(kind:image,outlined:true))
        pagebreak(weak:true)
      }
    }
    front("abbreviations",tr([Abkürzungsverzeichnis],[List of Abbreviations]))
    set page(numbering:"1", header:header-body("1",<th-body>), footer:none)
    counter(page).update(1)
    [#metadata(none) <th-body>]
    set figure(gap:6pt,numbering:"1")
    show figure.where(kind:table):set figure(supplement:tr([Tabelle],[Table]))
    show figure.where(kind:image):set figure(supplement:tr([Abbildung],[Figure]))
    // The official Word sample uses captions below both illustrated objects.
    show figure.where(kind:table):set figure.caption(position:bottom)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set text(size:7.5pt,weight:"regular")
    show figure.caption:set align(left)
    show figure.caption:set block(width:100%)
    show figure:set block(above:10pt,below:13pt)
    set table(align:left+top,inset:4pt)
    show table.cell:set text(size:9.5pt)
    show footnote.entry:set text(size:7.5pt)
    set math.equation(numbering:"(1)",number-align:right)
    if has("body") {s("body")}
    if has("bibliography") {
      pagebreak(weak:true)
      heading(level:1,numbering:none,tr([Literaturverzeichnis],[References]))
      render-bib(s("bibliography"),size:11pt,leading:5.7pt,entry-spacing:6pt,hanging-indent:22.7pt)
    }
    if has("appendix") {
      pagebreak(weak:true)
      heading(level:1,numbering:none,tr([Anhang],[Appendix]))
      set heading(numbering:none)
      s("appendix")
    }
    if named and val("declaration_place") != "front" and has("declaration") {
      pagebreak(weak:true)
      declaration-page()
    }
  }
}
