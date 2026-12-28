#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let val(k, d: "") = {
    let x = meta.at(k, default: d)
    if x == none {d} else {str(x)}
  }
  let en = val("language") == "en"
  let tr(f, e) = if en {e} else {f}
  let doc = val("degree") in ("doctoral", "joint")
  let degree = val("degree_name", d: if doc {"Philosophiæ Doctor"} else {"Maîtrise ès sciences appliquées"})
  let title = meta.at("title", default: "")
  let names = if meta.is_blind {()} else {meta.authors.map(a => a.name)}
  let candidate = names.first(default: "")
  let jury = val("jury").split("\n").filter(x => x != "")
  let font = ("Times New Roman",) + latin-serif
  let seq(c) = if c.has("children") {c.children.map(seq).flatten()} else {(c,)}
  let is-top(c) = c.func() == heading and {let l = c.fields().at("level", default: auto); if l == auto {c.fields().at("depth", default: 1) == 1} else {l == 1}}
  let has-paper = ("body", "abstract", "abstract-fr", "abstract-en", "appendix", "bibliography", "bib_manual").any(has)
  set document(title: title, author: names)
  set page(paper: "us-letter", margin: 25mm, numbering: none)
  set text(font: font, size: 12pt, lang: if en {"en"} else {"fr"}, top-edge: 12pt, bottom-edge: 0pt, fill: black)
  set par(leading: 6pt, spacing: 12pt, first-line-indent: 0pt, justify: true)
  show: oni-academic-defaults.with(continued:(none, tr("(suite)","(continued)"), tr("(suite)","(continued)")),repeat-caption:true)
  let institution = {
    [POLYTECHNIQUE MONTRÉAL]
    linebreak()
    [affiliée à l’Université de Montréal]
    if val("degree") == "joint" and val("partner") != "" {linebreak(); val("partner")}
  }
  align(center, {
    set par(leading: 6pt, spacing: 3pt, justify: false)
    v(30pt)
    institution
    v(1fr)
    title
    v(1fr)
    if candidate != "" {upper(candidate); linebreak()}
    val("department")
    v(1fr)
    [#if doc {[Thèse présentée]} else {[Mémoire présenté]} en vue de l’obtention du diplôme de #degree]
    if val("program") != "" {linebreak(); val("program")}
    v(25pt)
    val("date")
    v(1fr)
    if candidate != "" {align(left,[© #candidate#if val("year") != "" {[, #val("year")]}.])}
  })
  if has-paper {
    pagebreak(weak: true)
    align(center, {
      set par(leading: 6pt, spacing: 3pt, justify: false)
      v(25pt)
      institution
      v(1fr)
      if doc {[Cette thèse intitulée :]} else {[Ce mémoire intitulé :]}
      v(1fr)
      title
      v(1fr)
      [#if doc {[présentée par]} else {[présenté par]} #candidate]
      linebreak()
      [en vue de l’obtention du diplôme de #degree]
      linebreak()
      [a été dûment #if doc {[acceptée]} else {[accepté]} par le jury d’examen constitué de :]
      v(1fr)
      align(left, for j in jury {j; linebreak()})
      v(1fr)
    })
    pagebreak(weak: true)
    set page(numbering: "i", number-align: top+right, header-ascent: 8mm)
    counter(page).update(3)
    let front(n, c, outline: true) = {
      pagebreak(weak: true)
      {
        show heading: set text(size:14pt, weight:"bold")
        show heading: set block(width:100%, above:0pt, below:24pt, sticky:true)
        show heading: set align(center)
        heading(level:1,numbering:none,outlined:outline,n)
      }
      c
    }
    if not meta.is_blind and has("dedication") {front(tr([DÉDICACE],[DEDICATION]),align(right,s("dedication")))}
    if not meta.is_blind and has("acknowledgements") {front(tr([REMERCIEMENTS],[ACKNOWLEDGMENTS]),s("acknowledgements"))}
    if not meta.is_blind and has("acknowledgements-en") and not en {front([ACKNOWLEDGMENTS],s("acknowledgements-en"))}
    let fr = if has("abstract-fr") {s("abstract-fr")} else if not en {s("abstract")}
    let eng = if has("abstract-en") {s("abstract-en")} else if en {s("abstract")}
    if fr not in (none,[],[ ]) {front([RÉSUMÉ],fr)}
    if eng not in (none,[],[ ]) {front([ABSTRACT],eng)}
    if en and has("extended-abstract") {front([CONDENSÉ EN FRANÇAIS],s("extended-abstract"))}
    front(tr([TABLE DES MATIÈRES],[TABLE OF CONTENTS]), {
      set par(leading:3pt, spacing:5pt, justify:false)
      show outline.entry: e => block(above:if e.level == 1 {9pt} else {0pt}, below:0pt, sticky:e.level==1, link(e.element.location(), e.indented(e.prefix(), [#e.body() #box(width:1fr,repeat([.],gap:.2em)) #e.page()])))
      outline(title:none,depth:3,indent:12pt)
    },outline:false)
    for (k,n) in ((table,tr([LISTE DES TABLEAUX],[LIST OF TABLES])),(image,tr([LISTE DES FIGURES],[LIST OF FIGURES]))) {
      context if query(figure.where(kind:k,outlined:true)).len()>0 {
        front(n,{
          set par(leading:3pt,spacing:6pt)
          outline(title:none,target:figure.where(kind:k,outlined:true))
        })
      }
    }
    if has("abbreviations") {front(tr([LISTE DES SIGLES ET ABRÉVIATIONS],[LIST OF SYMBOLS AND ABBREVIATIONS]),s("abbreviations"))}
    if has("symbols") {front(tr([LISTE DES SYMBOLES],[LIST OF SYMBOLS]),s("symbols"))}
    if has("appendix") {
      front(tr([LISTE DES ANNEXES],[LIST OF APPENDICES]),{
        set par(leading:3pt,spacing:6pt)
        outline(title:none,target:heading.where(level:1,supplement:tr([Annexe],[Appendix])))
      })
    }
    if has("preface") {front(tr([AVANT-PROPOS],[PREFACE]),s("preface"))}
    pagebreak(weak:true)
    set page(numbering:"1",number-align:top+right)
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering:"1.1",supplement:tr([Chapitre],[Chapter]))
    show heading:set text(size:14pt,weight:"bold")
    show heading:set par(justify:false,leading:6pt)
    show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
    show heading.where(level:1):set heading(numbering:n=>[ #tr([CHAPITRE],[CHAPTER]) #n ])
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:24pt,sticky:true,align(center,[#if it.numbering!=none {context counter(heading).display(it.numbering);h(12pt)} #upper(it.body)]))
    show heading.where(level:4):set heading(numbering:none,outlined:false)
    show heading.where(level:5):set heading(numbering:none,outlined:false)
    show heading.where(level:6):set heading(numbering:none,outlined:false)
    show heading.where(level:4):set text(size:12pt)
    show heading.where(level:5):set text(size:12pt,style:"italic")
    show heading.where(level:6):set text(size:12pt,weight:"regular",style:"italic")
    show heading.where(level:2):set heading(supplement:tr([Section],[Section]))
    set figure.caption(separator:[ ])
    set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
    show figure.where(kind:table):set figure(supplement:tr([Tableau],[Table]))
    show figure.where(kind:image):set figure(supplement:[Figure])
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:set text(size:12pt,weight:"regular")
    show figure.caption:set block(width:100%)
    show figure.caption:set align(center)
    show figure:set block(above:12pt,below:12pt)
    set table(align:left+top,inset:4pt)
    show table:set par(leading:3pt,spacing:3pt,justify:false)
    set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
    show footnote.entry:set text(size:10pt)
    let reset() = {
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    if has("body") {
      for c in seq(s("body")) {
        if is-top(c) {pagebreak(weak:true);reset()}
        c
      }
    }
    if has("bibliography") or has("bib_manual") {
      front(tr([RÉFÉRENCES],[REFERENCES]),{
        set par(leading:3pt,spacing:6pt,justify:false)
        if has("bibliography") {render-bib(s("bibliography"),size:12pt,leading:3pt,entry-spacing:6pt)} else if has("bib_manual") {s("bib_manual")}
      })
    }
    if has("appendix") {
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Annexe],[Appendix]))
      show heading.where(level:1):set heading(numbering:n=>[#tr([ANNEXE],[APPENDIX]) #numbering("A",n)])
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      let nodes=seq(s("appendix"))
      if not nodes.any(is-top) {heading(level:1,tr([Compléments],[Supplementary material]))}
      for c in nodes {
        if is-top(c){pagebreak(weak:true);reset()}
        c
      }
    }
  }

  if (not en) and ("extended-abstract",).any(k=>slots.at(k,default:none) not in (none,"",[],[ ],())) {
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(if meta.lang_code == "fr" { "Le condensé en français est une page additionnelle du mémoire ou de la thèse rédigé en anglais. Sélectionnez Anglais dans Langue pour le vérifier, ou placez le texte dans le résumé français du document rédigé en français." } else { "The extended French abstract is an additional front page of an English-language thesis. Choose English under Language to review it, or place the text in the French abstract for a French-language thesis." }))
  }
}
