#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("lang_code", default: "de") == "de" { "abstract-de" } else { "abstract-en" }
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
  let present(k) = s(k) not in (none, [], [ ])
  let val(k) = {
    let v = meta.at(k, default: "")
    if v == none { "" } else { v }
  }
  let german = meta.at("lang_code", default: "de") == "de"
  let tr(d,e) = if german { d } else { e }
  let names = if meta.is_blind { () } else { meta.authors.map(a => a.name).filter(x => x != "") }
  let work = ("dedication","acknowledgements","abstract","abstract-en","abstract-de","symbols","body","appendix","bibliography","assistance").any(present)
  let primary = val("reviewer1")
  let secondary = val("reviewer2")
  let other = val("reviewer_more").split(";").filter(x => x != "")
  show: oni-academic-defaults
  show: oni-figures
  set document(title: if meta.title in (none,"",[]) { [Dissertation Universität Bonn] } else { meta.title }, author: names)
  set text(font: latin-serif, size: 11pt, lang: tr("de","en"), top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: (inside: 25mm, outside: 25mm, top: 27mm, bottom: 25mm), numbering: none)
  set par(justify: true, leading: 4.5pt, spacing: 7pt)
  show link: set text(fill: black)
  {
    set text(font: latin-sans, size: 10pt)
    set par(justify: false, leading: 7.5pt)
    align(center, {
      v(23mm)
      block(text(size: 18pt, weight: "bold", meta.title))
      v(1fr)
      block([
        Dissertation\
        zur\
        Erlangung des Doktorgrades (Dr. rer. nat.)\
        der\
        Mathematisch-Naturwissenschaftlichen Fakultät\
        der\
        Rheinischen Friedrich-Wilhelms-Universität Bonn
      ])
      v(1fr)
      if names.len() > 0 {
        block([vorgelegt von\ #names.join(", ")])
      }
      if not meta.is_blind and val("birthplace") != "" { block([aus\ #val("birthplace")]) }
      v(1fr)
      block([Bonn#if val("submission_year") != "" [ #val("submission_year")]])
      v(25mm)
    })
  }
  if work {
    pagebreak(weak: true)
    {
      set text(font: latin-sans, size: 10pt)
      set par(justify: false, leading: 7.5pt)
      v(42mm)
      align(center, [
        Angefertigt mit Genehmigung der Mathematisch-Naturwissenschaftlichen Fakultät\
        der Rheinischen Friedrich-Wilhelms-Universität Bonn
      ])
      v(1fr)
      if not meta.is_blind {
        let rows = ()
        if primary != "" { rows += ("Gutachter*in/Betreuer*in:",primary) }
        if secondary != "" { rows += ("Gutachter*in:",secondary) }
        for x in other { rows += ("Gutachter*in:",x) }
        if val("defence_date") != "" { rows += ([Tag der Promotion:],val("defence_date")) }
        if val("publication_year") != "" { rows += ([Erscheinungsjahr:],val("publication_year")) }
        if rows.len()>0 { grid(columns: (auto,1fr),column-gutter: 5mm,row-gutter: 5pt,align: left + top,..rows) }
      }
      v(46mm)
    }
    pagebreak(weak: true)
    let pg = state("bonn-page-form", "i")
    set page(numbering: "i", footer: context { align(center, counter(page).display(pg.get())) })
    set heading(numbering: "1.1")
    show heading: set text(weight: "bold")
    show heading.where(level:1): set text(size: 18pt)
    show heading.where(level:1): set block(above: 0pt, below: 14pt)
    show heading.where(level:1): h => {
      pagebreak(weak:true)
      if h.numbering != none {
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    show heading.where(level:2): set text(size: 13pt)
    show heading.where(level:2): set block(above: 14pt, below: 12pt)
    show heading.where(level:3): set text(size: 11pt)
    show heading.where(level:3): set block(above: 12pt, below: 10pt)
    let front(k,title) = if present(k) {
      heading(level:1,numbering:none,title)
      s(k)
    }
    if not meta.is_blind {
      if present("dedication") { v(1fr); align(right,s("dedication")); v(2fr); pagebreak(weak:true) }
      front("acknowledgements",tr([Danksagung],[Acknowledgments]))
    }
    if present("abstract") {
      heading(level:1,numbering:none,tr([Zusammenfassung],[Abstract]))
      s("abstract")
      if meta.keywords_list.len()>0 {
        block([*#tr([Schlüsselwörter:], [Keywords:])* #meta.keywords_list.join(", ")])
      }
    }
    front("abstract-en",[Abstract])
    front("abstract-de",[Zusammenfassung])
    context if query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Inhaltsverzeichnis],[Contents]))
      outline(title:none,depth:3)
    }
    context if query(figure.where(kind:image)).len()>0 {
      heading(level:1,numbering:none,tr([Abbildungsverzeichnis],[List of Figures]))
      outline(title:none,target:figure.where(kind:image))
    }
    context if query(figure.where(kind:table)).len()>0 {
      heading(level:1,numbering:none,tr([Tabellenverzeichnis],[List of Tables]))
      outline(title:none,target:figure.where(kind:table))
    }
    front("symbols",tr([Abkürzungsverzeichnis],[List of Abbreviations]))
    pagebreak(weak:true)
    set page(numbering: "1")
    pg.update("1")
    counter(page).update(1)
    if present("body") or present("appendix") {
      set figure(numbering: n => [#counter(heading).get().first().#n],gap:6pt)
      show figure.where(kind:image): set figure(supplement:tr([Abbildung],[Figure]))
      show figure.where(kind:table): set figure(supplement:tr([Tabelle],[Table]))
      show figure.where(kind:image): set figure.caption(position:bottom)
      show figure.where(kind:table): set figure.caption(position:top)
      show figure.caption:set text(size:10pt)
      show figure.caption:set par(justify:false,leading:3pt)
      show figure:set block(above:10pt,below:10pt)
      set table(inset:4pt,align:left+top)
      set math.equation(numbering: n => [(#counter(heading).get().first().#n)],number-align:right)
      if present("body") { s("body") }
      if present("appendix") {
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:tr([Anhang],[Appendix]))
        set figure(numbering: n => [#numbering("A",counter(heading).get().first()).#n])
        set math.equation(numbering: n => [(#numbering("A",counter(heading).get().first()).#n)])
        s("appendix")
      }
    }
    if present("bibliography") {
      heading(level:1,numbering:none,tr([Literaturverzeichnis],[Bibliography]))
      render-bib(s("bibliography"),size:11pt,leading:4.5pt,entry-spacing:5pt,hanging-indent:5mm)
    }
    if not meta.is_blind { front("assistance",tr([Angaben zu Hilfen und Hilfsmitteln],[Statement of assistance and resources])) }
  }
}
