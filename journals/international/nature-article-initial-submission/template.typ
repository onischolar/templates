#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  set document(title: if meta.title == "" { "Untitled manuscript" } else { meta.title }, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 11pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 8pt)
  block(sticky: true, below: 10pt, text(font: latin-sans, size: 17pt, weight: "bold", meta.title))
  if authors.len() > 0 {
    let unit(a) = a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.name}}).filter(u=>u!="").dedup().join("; ")
    let grouped=authors.map(unit).dedup().map(u=>authors.filter(a=>unit(a)==u)).flatten()
    if grouped==authors {
      for u in authors.map(unit).dedup() {
        let members=authors.filter(a=>unit(a)==u)
        let names=members.map(a=>[#a.name#if a in contacts {super("*")}]).join(", ")
        block(sticky:u!="",below:if u=="" {3pt}else{0pt},names)
        if u!="" {block(below:5pt,text(size:10pt,u))}
      }
    }else{
      // Grouping non-adjacent coauthors by affiliation would change the submitted author order.
      let affiliations(a)=a.at("affiliation_list",default:()).map(u=>{
        let en=u.at("name_en",default:"")
        if en!=""{en}else{u.name}
      }).filter(u=>u!="").dedup()
      let institutions=authors.map(affiliations).flatten().dedup()
      let names=authors.map(a=>{
        let marks=affiliations(a).map(u=>str(institutions.position(v=>v==u)+1)).join(",")
        [#a.name#if marks!=""{super(marks)}#if a in contacts{super("*")}]
      }).join(", ")
      block(sticky:true,below:4pt,names)
      for (i,u) in institutions.enumerate(){block(below:3pt,text(size:10pt,[#super(str(i+1)) #u]))}
    }
    if "present-addresses" in slots {
      block(below: 4pt, text(size: 10pt, slots.at("present-addresses")))
    }
    v(5pt)
  }
  if authors.len()==0 and not meta.is_blind and slots.at("present-addresses",default:none) not in (none,[],[ ]) {
    block(below: 4pt, text(size:10pt, slots.at("present-addresses")))
  }
  if "abstract" in slots {
    block(below: 10pt, text(weight: "bold", slots.abstract))
  }
  let section(k, title, level: 1) = {
    if k in slots {
      if k=="methods"{let section-content=slots.at(k)
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      for it in section-nodes {
        if it.func()==heading and it.depth==1 { {set heading(numbering:none,outlined:false);it} } else {it}
      }
    } else { heading(level:level,numbering:none,outlined:false,title);section-content }}else{heading(level: level, numbering: none, outlined: false, title)
      slots.at(k)}
    }
  }
  set heading(numbering: none)
  show heading: set block(sticky: true, above: 10pt, below: 4pt)
  show heading: set text(font: latin-sans, weight: "bold", size: 12pt)
  show heading.where(level: 3): set text(style: "italic")
  set math.equation(numbering: "(1)", number-align: right)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set par(justify: false, leading: 4pt, first-line-indent: 0pt)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set align(left)
  set figure.caption(separator: [ | ])
  set table(inset: (x: 2pt, y: 3pt))
  show table: set text(size: 10pt)
  show figure.where(kind: image): f => block(f)
  show figure.where(kind: "oni-subfigure"): f => {show grid: g => block(breakable:false,sticky:true,g);f}
  show regex("[!-~]{50,}"): s => s.text.clusters().chunks(9).map(x => x.join("")).join(sym.zws)
  slots.body
  section("methods", [Methods])
  section("data-availability", [Data availability], level: 2)
  section("code-availability", [Code availability], level: 2)
  if slots.at("bibliography",default:none) not in (none,[]){
    heading(numbering: none, outlined: false)[References]
    render-bib(slots.bibliography, size: 10pt, leading: 4pt, entry-spacing: 3pt)
  }
  if not meta.is_blind {
    section("acknowledgements", [Acknowledgements])
    section("funding", [Funding])
    section("author-contributions", [Author contributions])
    section("competing-interests", [Competing interests])
  }
  if "additional-information" in slots or (not meta.is_blind and ("correspondence" in slots or contacts.len() > 0)) {
    heading(numbering: none, outlined: false)[Additional information]
    slots.at("additional-information", default: [])
    if not meta.is_blind {
      if "correspondence" in slots { slots.correspondence }
      else if contacts.len() > 0 {
        let line = contacts.map(a => {
          let mail = a.at("email", default: "")
          if mail == "" { a.name } else { link("mailto:" + mail, a.name) }
        })
        [Correspondence should be addressed to #line.join(", ", last: " or ").]
      }
    }
  }
  section("extended-data", [Extended Data])
  if "appendix" in slots {
    let ap=slots.appendix
    let nodes=if ap.has("children"){ap.children}else{(ap,)}
    let titled=nodes.any(x=>x.func()==heading and x.at("depth",default:1)==1)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1 {[Appendix #numbering("A",n.first()):]}
      else {numbering("A.1",..n)}
    },supplement:[Appendix])
    show heading.where(level:1): h=>{
      counter(math.equation).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      h
    }
    let app-number(n)=numbering("A.1",calc.max(1,counter(heading).get().first()),n)
    set figure(numbering:app-number)
    set math.equation(numbering:n=>[(#app-number(n))])
    if not titled{heading(level:1,numbering:none)[Appendix A]}
    ap
  }
}
