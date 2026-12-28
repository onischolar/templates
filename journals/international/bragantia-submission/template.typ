#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", (), [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let mode = g("document_part", d: "main")
  let lead = 15.6pt
  show: oni-academic-defaults
  show: oni-figures
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  set page(paper: "a4", margin: 3cm, numbering: "1", number-align: right)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt, lang: "en")
  set par(leading: lead, spacing: lead, justify: true, first-line-indent: 0pt)
  set par.line(numbering: if g("line_numbers", d: "yes") == "yes" and mode in ("main", "complete") { n=>text(size:9pt,str(n)) } else { none }, numbering-scope:"document",number-clearance:7pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(width: 100%, above: lead, below: lead, sticky: true)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set align(left)
  show heading.where(level: 2): set text(style:"italic",weight:"regular")
  show heading.where(level: 3): set text(style:"italic",weight:"regular")
  set figure(numbering:"1", gap:6pt)
  show figure.where(kind: image): set figure(supplement: [Figure])
  show figure.where(kind: table): set figure(supplement: [Table])
  set table(align:left+top, inset:4pt, stroke:(x:none,y:.5pt))
  show table.cell: set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true): set align(left)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let field(label,v) = if has(v) { block(width:100%)[#strong(label) #v] }
  let section(k,label) = if has(s(k)) { heading(label); s(k); parbreak() }
  let safe(k,label) = { heading(label); let value=s(if named { k } else { "anonymous-"+k }); if has(value) { value; parbreak() } }
  let affiliations = authors.map(a=>a.affiliation_list.map(u=>u.at("name",default:""))).flatten().filter(has).dedup()
  let cover() = {
    block(width:100%,align(center,strong(meta.title)))
    if named {
      v(lead)
      let corr = authors.position(a=>a.at("corresponding",default:false))
      let rows = authors.enumerate().map(((i,a))=>{
        let nums = a.affiliation_list.map(u=>affiliations.position(x=>x==u.at("name",default:""))).filter(x=>x!=none).map(x=>str(x+1))
        [#a.name#super(nums.join(","))#if i == corr { text("*") }#if has(a.at("orcid",default:"")) { [ #text(size:8pt,link("https://orcid.org/"+a.orcid))] }]
      })
      if rows.len()>0 { rows.join([, ]); parbreak() }
      for (i,u) in affiliations.enumerate() { block(width:100%)[#super(str(i+1))#u] }
      for (i,a) in authors.enumerate() { if has(a.at("email",default:"")) and (i==corr or corr==none and i==0) { block(text("*Corresponding author <"+a.email+">")) } }
      for a in authors { if has(a.at("email",default:"")) { block[#a.name: #a.email] } }
      
    }
  }
  let abstracts() = {
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0 { field([Keywords:],meta.keywords_list.join(", ")) }
  }
  let record(f, external: false) = context {
    let p = oni-parts(f)
    if p == none { return f }
    let n = f.counter.at(f.location()).first()
    pdf.artifact([#metadata((kind: f.kind, n: n, external: external, target: f.at("label", default: none), numbering: f.numbering, supplement: f.supplement, body: p.body, title: p.title, translated: p.translated, note: p.note, footnotes: p.footnotes))<cropstudy-art>])
    if mode != "artwork" and not external {
      block(width: 100%, above: lead, below: lead, align(center, [#[Insert] #f.supplement #numbering(f.numbering, n) #[here.]]))
    }
  }
  let bare-record(t,external:false,position:none)=context {
    pdf.artifact([#metadata((kind:table,n:none,external:external,target:none,numbering:"1",supplement:none,body:t,title:none,translated:none,note:none,footnotes:[]))<cropstudy-art>])
    if position!=none {pdf.artifact([#metadata(position)<cropstudy-bare-position>])}
  }
  let artwork() = context {
    for (index,i) in query(<cropstudy-art>).map(x => x.value).enumerate() {
      if mode!="artwork" or index>0 {pagebreak(weak:true)}
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      let cap = if i.n==none{[]}else{block(width: 100%, above: 6pt, below: 6pt, sticky: i.kind == table)[#strong[#i.supplement #numbering(i.numbering, i.n).] #if i.title != none { i.title }]}
      if i.kind == table { cap; i.body } else { i.body; cap }
      if i.translated != none { block(i.translated) }
      if i.note != none { block(i.note) }
      i.footnotes
    }
  }
  let references(c) = {
    if c.func() == ref { return (c.target,) }
    if c.has("children") { return c.children.map(references).flatten() }
    if c.has("body") { return references(c.body) }
    if c.has("child") { return references(c.child) }
    ()
  }
  let body-with-markers(c) = context {
    let items = query(<cropstudy-art>).map(x => x.value).filter(x => x.external and x.n!=none)
    let used = ()
    let groups = c.at("children", default: (c,)).fold(([],), (acc, el) => {
      if el.func() == parbreak { acc + ([],) } else { acc.slice(0,-1) + (acc.last() + el,) }
    }).filter(has)
    let marker(i) = block(width: 100%, above: lead, below: lead, align(center, [#[Insert] #i.supplement #numbering(i.numbering, i.n) #[here.]]))
    let result = []
    for (index,paragraph) in groups.enumerate() {
      result += {show table:t=>bare-record(t,position:index);paragraph} + parbreak()
      if mode!="artwork" and query(<cropstudy-bare-position>).any(m=>m.value==index) {
        result += block(width:100%,above:lead,below:lead,align(center,[Uncaptioned table: see the illustrations after the references.]))
      }
      let targets = references(paragraph)
      if mode != "artwork" {
        for target in targets.dedup() {
          let matching = range(items.len()).filter(i => items.at(i).target != none and items.at(i).target == target)
          if matching.len() == 1 and matching.first() not in used {
            let i = matching.first()
            result += marker(items.at(i))
            used += (i,)
          }
        }
      }
    }
    if mode != "artwork" { for i in range(items.len()).filter(i => i not in used) { result += marker(items.at(i)) } }
    result
  }
  let article() = {
    if has(s("body")) { body-with-markers(s("body")) }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1): h=>context { block(width:100%,above:lead,below:lead,sticky:true)[Appendix #numbering(h.numbering,..counter(heading).at(h.location())) — #h.body] }
      if not s("appendix").at("children",default:(s("appendix"),)).any(x=>x.func()==heading and x.depth==1) { heading([Supplementary material]) }
      s("appendix")
    }
  }
  let declarations() = {
    safe("competing-interests",[Conflict of interest])
    safe("ai-declaration",[Declaration of use of AI Technologies])
    safe("data-availability",[Data availability statement])
    if named {
      if mode=="complete" { section("author-contributions",[Authors’ contributions]) }
      else if has(s("author-contributions")) { block([Author contributions are exported separately for the submission system.]) }
      section("funding",[Funding])
      section("acknowledgements",[Acknowledgments])
    }
  }
  let references-list() = if has(s("bibliography")) or has(s("bib_manual")) {
    heading([References])
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0pt)
  }
  set footnote.entry(separator:none) if mode=="artwork"
  show footnote.entry: e=>context { if not query(<cropstudy-hidden-note>).any(x=>x.value==e.note.location()) { e } }
  if mode == "cover-letter" { if named { cover(); section("cover-letter",[Cover letter]) } }
  else if mode == "contributions" { if named { block(strong(meta.title)); section("author-contributions",[Authors’ contributions]) } }
  else if mode == "artwork" {
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak): _=>[]
      show footnote: f=>context { pdf.artifact([#metadata(f.location())<cropstudy-hidden-note>]) }
      show figure.where(kind:image): record
      show figure.where(kind:table): record
      article()
      show table:t=>bare-record(t,external:true)
      s("tables")
      s("figures")
    }
    artwork()
  } else {
    cover()
    abstracts()
    {
      show figure.where(kind:image): record
      show figure.where(kind:table): record
      article()
    }
    references-list()
    declarations()
    {
      show figure.where(kind:image): f=>record(f,external:true)
      show figure.where(kind:table): f=>record(f,external:true)
      show table:t=>bare-record(t,external:true)
      s("tables")
      s("figures")
    }
    artwork()
    if named and mode=="complete" { section("cover-letter",[Cover letter]) }
    else if named and has(s("cover-letter")) { block([The cover letter is available in the Cover letter export.]) }
      }
}
