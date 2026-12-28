#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let fr=meta.at("manuscript_language",default:"en")=="fr"
  let l(en,fr-text)=if fr { fr-text } else { en }
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  set footnote.entry(separator:none) if mode in ("artwork",)
  let main = mode in ("manuscript", "revision")
  let complete = mode == "complete"
  let named = not meta.is_blind and mode not in ("supplement", "artwork")
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: top + right)
  set text(font: ("Times New Roman",)+latin-serif, lang: if fr { "fr" } else { "en" }, size: 12pt)
  set par(justify: false, first-line-indent: 0pt, leading: 14.4pt, spacing: 14.4pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 17pt, below: 10pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  set figure(gap: 6pt)
  show figure: set block(above: 10pt, below: 10pt)
  show figure.caption: set align(left)
  show figure.caption: set block(width: 100%)
  show figure.caption.where(position: top): set block(sticky: true, below: 5pt)
  set table(align: left + top, inset: (x: 5pt, y: 4pt))
  show table.cell: set par(justify: false, leading: 5pt, first-line-indent: 0pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 4pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  let capture-art(body,only:false) = {
      show figure:f=>context {
        let p=oni-parts(f)
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        if p!=none {pdf.artifact([#metadata((kind:f.kind,body:p.body,title:p.title,translated:p.translated,note:p.note,numbering:f.numbering,n:n,supplement:f.supplement))<submission-art>])}
        if not only {l([#if f.kind==table {[Table #n appears after References.]}else{[Figure #n is supplied separately. Select Export mode → Separate artwork.]}],[#if f.kind==table {[Le tableau #n suit les références.]}else{[La figure #n est soumise séparément. Choisir Mode d’exportation → Figures et tableaux.]}])}
      }
      show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,numbering:none,n:none,supplement:[Table]))<submission-art>#if not only {l([Unnumbered table follows References.],[Le tableau non numéroté suit les références.])}])
    if only {
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      body
    } else {body}
  }
  let replay-art(kind:none,legends:false)=context {
      for item in query(<submission-art>).map(m=>m.value).filter(v=>kind==none or v.kind==kind) {
        let title=if item.n!=none {block(width:100%,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])}
        if legends {title} else if item.kind==table {title;item.body} else {align(center,item.body);title}
        if item.translated!=none {block(item.translated)}
        if item.note!=none {block(item.note)}
      }
    }
  let field(label, value, level: 1) = {
    if has(value) {
      heading(level: level, numbering: none, outlined: false, label)
      value
      parbreak()
    }
  }
  let pair(label, value) = {
    if has(value) { [*#label:* #value]; parbreak() }
  }
  let refs() = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering:none,outlined:false,l([References],[Références]))
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 14.4pt, entry-spacing: 14.4pt) }
      else { s("bib_manual") }
    }
  }
  let title-page() = {
    if has(meta.title) { block(width: 100%, sticky: true, below: 12pt, text(size: 16pt, weight: "bold", meta.title)) }
    let jobtitles = meta.at("author_titles", default: "").split(";")
    if authors.len() > 0 {
      for (i, a) in authors.enumerate() {
        let tags = units(a).map(u => str(orgs.position(v => v == u) + 1)).join(",")
        [#a.name#if has(tags) { super(tags) }]
        let job = jobtitles.at(i, default: "")
        if has(job) { [, #job] }
        parbreak()
      }
      for (i,u) in orgs.enumerate() { [#super(str(i + 1)) #u]; parbreak() }
      for a in authors.filter(a => a.at("corresponding", default:false)) {
        pair(l([Correspondence],[Correspondance]), [#a.name#if has(a.at("email", default:"")) { [, #a.email] }])
      }
      if authors.any(a => has(a.at("orcid", default:""))) {
        pair([ORCID], authors.filter(a => has(a.at("orcid", default:""))).map(a => [#a.name: #a.orcid]).join([; ]))
      }
    }
    if named {
      for (k,label) in (("correspondence_address",l([Address],[Adresse])),("correspondence_phone",l([Telephone],[Téléphone])),("running_title",l([Running title],[Titre abrégé])),("word_count",l([Word count],[Nombre de mots])),("abstract_word_count",l([Abstract word count],[Mots du résumé])),("figure_table_count",l([Figures and tables],[Figures et tableaux]))) {
        pair(label,meta.at(k,default:""))
      }
      pair(l([Acknowledgments],[Remerciements]), s("acknowledgements"))
      pair(l([Translation preference],[Préférence de traduction]),s("translation-preference"))
      heading(numbering:none,outlined:false,l([Declarations],[Déclarations]))
      let contributions = ("author-contributions","credit").filter(k=>has(s(k))).map(s)
      let declarations = (
        (l([Funding],[Financement]),s("funding")),
        (l([Conflict of interest],[Conflits d’intérêts]),s("conflict-of-interest")),
        (l([Ethics approval],[Approbation éthique]),s("ethics")),
        (l([Consent to participate],[Consentement à participer]),s("consent")),
        (l([Consent for publication],[Consentement à la publication]),s("consent-publication")),
        (l([Availability of data and material],[Disponibilité des données et du matériel]),s("data-availability")),
        (l([Code availability],[Disponibilité du code]),s("code-availability")),
        (l([Author contributions],[Contributions des auteurs]),if contributions.len()>0 {contributions.join([ ])}else{none}),
      )
      for (label,value) in declarations {
        heading(level:2,numbering:none,outlined:false,label)
        if has(value) { value } else { l([Not applicable],[Sans objet]) }
        parbreak()
      }
    }
  }
  let abstract-block() = {
    let parts=((("abstract-objective",),l([Objectives],[Objectifs])),(("abstract-methods",),l([Methods],[Méthodes])),(("abstract-results",),l([Results],[Résultats])),(("abstract-conclusion","abstract-conclusions"),l([Conclusion],[Conclusion])))
    let abstract-present=has(s("abstract")) or has(s("abstract-background")) or parts.any(((keys,label))=>keys.any(k=>has(s(k))))
    if has(s("abstract-en")) { field([Abstract],text(lang:"en",s("abstract-en"))) }
    if abstract-present {
      heading(numbering:none,outlined:false,l([Abstract],[Résumé]))
      if has(s("abstract")) { s("abstract"); parbreak() }
      if has(s("abstract-background")) { s("abstract-background"); parbreak() }
      for (keys,label) in parts {
        let vals=keys.filter(k=>has(s(k))).map(s)
        if vals.len()>0 { pair(label,vals.join([ ])) }
      }
    }
    if has(s("abstract-fr")) { field([Résumé],text(lang:"fr",s("abstract-fr"))) }
    if has(s("keywords-en")) { pair([Keywords],s("keywords-en")) }
    if meta.keywords_list.len()>0 { pair(l([Keywords],[Mots-clés]),meta.keywords_list.join("; ")) }
    if has(s("keywords-fr")) { pair([Mots-clés],s("keywords-fr")) }
    pair(l([Trial registration],[Enregistrement de l’essai]),meta.at("trial_registration",default:""))
  }
  let method-notes(level: 2) = {
  }
  let print-body() = {
    let contents = s("body")
    let titles = ([Méthodes],[MÉTHODES],[Methods], [METHODS], [Method], [Materials and Methods], [Materials and methods], [Design and methods], [Methods/Methodology], [Methodology])
    let is-method(el) = el.func() == heading and el.at("body", default: none) in titles
    let in-body = has(contents) and contents.at("children", default: (contents,)).any(is-method)
    field(l([Introduction],[Objectifs]), s("introduction"))
    field(l([Methods],[Méthodes]), s("methods"))
    if has(s("methods")) { method-notes() }
    if has(contents) {
      if in-body and not has(s("methods")) {
        let level = none
        let inserted = false
        for el in contents.at("children", default: (contents,)) {
          if level != none and el.func() == heading and el.depth <= level and not inserted {
            method-notes(level: level + 1)
            inserted = true
          }
          el
          if is-method(el) and level == none { level = el.depth }
        }
        if level != none and not inserted { method-notes(level: level + 1) }
      } else { contents }
      parbreak()
    }
    if not has(s("methods")) and not in-body { method-notes(level:1) }
    field(l([Results],[Résultats]), s("results"))
    field(l([Discussion],[Discussion]), s("discussion"))
    field(l([Conclusion],[Conclusion]), s("conclusions"))
  }
  let print-appendix() = context {
    let doc=s("appendix")
    if not has(doc) { return }
    let hs=counter(heading).get()
    counter(heading).update(0)
    set heading(numbering:(..a)=>{
      let ns=a.pos()
      if ns.len()==1 { (if fr { "Annexe " } else { "Appendix " })+numbering("A",ns.first()) }
      else { numbering("A.1",..ns) }
    },supplement:l([Appendix],[Annexe]))
    let items=doc.at("children",default:(doc,))
    if not items.any(it=>it.func()==heading and it.depth==1) { heading(l([Additional details],[Détails supplémentaires])) }
    doc
    counter(heading).update(hs)
  }
  let supplement-content() = {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind:image): set figure(numbering:"S1")
    show figure.where(kind:table): set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")) { s("supplementary"); parbreak() }
    field(l([Supplementary references],[Références supplémentaires]), s("supplementary-references"))
  }
  let supplement-present = ("supplementary","supplementary-references").any(k => has(s(k)))
  if mode == "supplement" {
    heading(numbering:none,outlined:false,l([Supplementary material],[Matériel supplémentaire]))
    if has(meta.title) { strong(meta.title); parbreak() }
    supplement-content()
    refs()
  } else if mode == "artwork" {
    show footnote.entry: entry=>context {if not query(<submission-source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
    if has(meta.title) { strong(meta.title); parbreak() }
    capture-art({print-body();print-appendix()},only:true)
    replay-art()
    for k in ("tables", "figures", "figure-legends") {
      if has(s(k)) { s(k); parbreak() }
    }
  } else if mode == "cover" {
    field(l([Cover letter],[Lettre de présentation]), s("cover-letter"))
    pair(l([Translation preference],[Préférence de traduction]),s("translation-preference"))
  } else if mode == "title-page" {
    title-page()
  } else {
    if named { 
      title-page()
      if has(s("abstract")) or has(s("body")) or has(s("abstract-background")) or has(s("abstract-objective")) { pagebreak(weak:true) }
    } else if has(meta.title) { block(width:100%, sticky:true, below:12pt,text(size:16pt, weight:"bold", meta.title)) }
    abstract-block()
    if main {capture-art(print-body())} else {print-body()}
    field(l([Declaration of generative AI],[Déclaration d’utilisation de l’IA générative]),s("ai-disclosure"))
    if has(s("contributions-knowledge")) or has(s("contributions-practice")) {
      heading(numbering:none,outlined:false,l([Contributions to knowledge],[Contributions aux connaissances]))
      if has(s("contributions-knowledge")) { l([What does this study add to existing knowledge?],[Qu’apporte cette étude aux connaissances existantes?]); parbreak(); s("contributions-knowledge"); parbreak() }
      if has(s("contributions-practice")) { l([What are the key implications for public health interventions, practice, or policy?],[Quelles sont les principales implications pour les interventions, la pratique ou les politiques de santé publique?]); parbreak(); s("contributions-practice"); parbreak() }
    }
    refs()
    if main {replay-art(kind:table);replay-art(kind:image,legends:true)}
    if has(s("tables")) {
      s("tables")
      parbreak()
    }
    if has(s("figures")) {
      if main { block(above:8pt)[#l([Figures are submitted separately. Select Export mode → Separate artwork.],[Les figures sont soumises séparément. Choisir Mode d’exportation → Figures et tableaux.])] }
      else { s("figures"); parbreak() }
    }
    if main {capture-art(print-appendix())} else {print-appendix()}
    field(l([Figure legends],[Légendes des figures]),s("figure-legends"))
    if supplement-present {
      if complete {
        heading(numbering:none,outlined:false,l([Supplementary material],[Matériel supplémentaire]))
        supplement-content()
      } else { block(above:8pt)[#l([Supplementary material is supplied separately. Select Export mode → Supplementary material.],[Les documents supplémentaires sont séparés. Choisir Mode d’exportation → Matériel supplémentaire.])] }
    }
    if named and has(s("cover-letter")) { block(above:8pt)[#l([Select Export mode → Cover letter to export the separate submission letter.],[Choisir Mode d’exportation → Lettre de présentation.])] }
  }
}
