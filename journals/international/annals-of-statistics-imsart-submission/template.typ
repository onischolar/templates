#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let s(k) = meta.at(k, default: "")
  let units-for(a) = a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.name}}).filter(u=>u!="").dedup()
  let units=authors.map(units-for).flatten().dedup()
  let affiliation-number(u) = str(units.position(v => v == u) + 1)
  let names = authors.enumerate().map(((i, a)) => {
    let ns=units-for(a).map(affiliation-number)
    let mail = a.at("email", default: "")
    let ch = if mail == "" { "" } else { numbering("a", i+1) }
    [#smallcaps(a.name)#if ns.len()>0 or ch!=""{super((ns + (if ch!=""{(ch,)}else{()})).join(","))}]
  })
  let journal = meta.at("journal",default:"aos")
  let journal-title=(aos:"the Annals of Statistics",aop:"the Annals of Probability",aap:"the Annals of Applied Probability").at(journal,default:"the Annals of Statistics")
  let position = context {
    let p = counter(page).get().first()
    if p == 1 { align(left, text(size: 6pt, style: "italic")[Submitted to #journal-title]) }
    else {
      grid(columns: (1fr, 2fr, 1fr), align: (left, center, right),
        if calc.even(p) { text(size: 10pt, str(p)) } else { [] },
        if calc.odd(p) and s("short_title") != "" { smallcaps(text(size: 9pt, s("short_title"))) } else { [] },
        if calc.odd(p) { text(size: 10pt, str(p)) } else { [] })
    }
  }
  set document(title: if meta.title=="" {"Untitled manuscript"}else{meta.title}, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: if journal=="aop" {(x:(8.5in - 126.53mm)/2,top:68pt,bottom:11in - 68pt - 193.31mm)}else{(x:103pt,top:68pt,bottom:78pt)},
    header: position, header-ascent: 36%,
    footer: context { if counter(page).get().first() == 1 { align(center, text(size: 9pt)[1]) } })
  set text(font: if journal=="aop" {("New Computer Modern",)+latin-serif}else{latin-serif}, size: 11pt, lang: "en", region: "US", top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 1.7pt, spacing: 1.7pt, first-line-indent: (amount: 12pt, all: false))
  set heading(numbering: "1.1.1.")
  show heading: set text(size: 11pt, weight: "bold")
  show heading.where(level: 2): set text(style: "italic", weight: "regular")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4): set text(weight: "regular")
  show heading: set block(above: 11pt, below: 2pt, sticky: true)
  set table(inset: (x: 2pt, y: 3pt))
  show table: set text(size: 9pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 9pt)
  show figure.caption: set align(center)
  set math.equation(numbering: "(1)")
  show regex("[!-~]{55,}"): x => x.text.clusters().chunks(9).map(a => a.join("")).join(sym.zws)
  align(center, block(sticky: true, above: 19pt, below: 13pt, par(justify: false, first-line-indent: 0pt, strong(upper(meta.title)))))
  if names.len() > 0 {
    align(center, block(sticky: true, below: 8pt, [#smallcaps[By] #names.join(", ", last: " and ")]))
    align(center, {
      set par(first-line-indent: 0pt)
      set text(size: 8pt)
      for u in units {
        let addresses = authors.enumerate().filter(((i, a)) => u in units-for(a) and a.at("email", default: "") != "")
        block(below: 6pt)[#super(affiliation-number(u))#u#if addresses.len() > 0 {
          linebreak()
          addresses.map(((i,a)) => [#super(numbering("a",i+1))#link("mailto:" + a.email, a.email)]).join("; ")
        }]
      }
    })
  }
  if "abstract" in slots {
    block(inset: (x: 63pt), above: 9pt, below: 15pt, text(size: 9pt, slots.abstract))
  }
  if s("msc_primary") != "" or s("msc_secondary") != "" or meta.keywords_list.len() > 0 {
    footnote(numbering: i => "", {
      if s("msc_primary") != "" or s("msc_secondary") != "" {
        [MSC2020 subject classifications. #if s("msc_primary") != "" [Primary #s("msc_primary").] #if s("msc_secondary") != "" [Secondary #s("msc_secondary").]]
        parbreak()
      }
      if meta.keywords_list.len() > 0 [Keywords and phrases. #meta.keywords_list.join(", ").]
    })
    counter(footnote).update(0)
  }
  slots.body
  if not meta.is_blind {
    for (k, name) in (("acknowledgements", "Acknowledgments"), ("funding", "Funding"), ("author-contributions", "Author Contributions"), ("competing-interests", "Competing Interests")) {
      if k in slots { heading(numbering: none, name); slots.at(k) }
    }
  }
  if "appendix" in slots {
    let a=slots.appendix
    counter(heading).update(0)
    let app-num(..n)={
      let ns=n.pos()
      if ns.len()==1 {[Appendix #numbering("A",ns.first()):]}else{numbering("A.1.",..ns)}
    }
    set heading(numbering:app-num,supplement:[Appendix])
    if not a.fields().at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1) {heading(numbering:none)[Appendix]}
    a
  }
  if "supplementary-material" in slots { heading(numbering: none)[Supplementary Material]; slots.at("supplementary-material") }
  if slots.at("bibliography",default:none) not in (none,[]){
    heading(numbering: none)[References]
    render-bib(slots.bibliography,size: 9pt,leading: 2pt,entry-spacing: 2pt)
  }
}
