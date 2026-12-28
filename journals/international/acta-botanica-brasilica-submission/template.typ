#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",(),[],[ ])
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named { meta.authors } else { () }
  let category=g("article_type",d:"Original Article")
  let lead=15.6pt
  show: oni-academic-defaults
  show: oni-figures
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:0pt,all:true))
  set par.line(numbering:if g("line_numbers",d:"yes")=="yes" and mode in ("main","complete") { n=>text(size:9pt,str(n)) } else { none },numbering-scope:"page",number-clearance:7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Tab.])
  set figure.caption(separator:[: ])
  set table(align:left+top,inset:4pt,stroke:(_,y)=>if y==0{(top:.5pt)})
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  let field(label,v)=if has(v) { block(width:100%,[#strong(label) #v]) }
  let section(k,label)=if has(s(k)) { heading(label);s(k);parbreak() }
  let safe(k,label)=section(if named { k } else { "anonymous-"+k },label)
  let title-page()={
    set par(first-line-indent:0pt)
    block(width:100%,strong(category))
    block(width:100%,align(center,strong(meta.title)))
    if named {
      let units=authors.map(a=>a.affiliation_list.map(u=>u.at("name",default:""))).flatten().filter(has).dedup()
      let corr=authors.position(a=>a.at("corresponding",default:false))
      let names=authors.enumerate().map(((i,a))=>{
        let n=a.affiliation_list.map(u=>units.position(x=>x==u.at("name",default:""))).filter(x=>x!=none).map(x=>str(x+1))
        [#a.name#super(n.join(","))#if i==corr or corr==none and i==0 { text("*") }#if has(a.at("orcid",default:"")) { [ #text(size:10pt,link("https://orcid.org/"+a.orcid))] }]
      })
      if names.len()>0 { names.join([, ]);parbreak() }
      for (i,u) in units.enumerate() { block(width:100%)[#super(str(i+1))#u] }
      let a=authors.at(if corr==none { 0 } else { corr },default:(:))
      if has(a.at("email",default:"")) { field([Corresponding author:],a.email) }
    }
  }
  let abstracts()={
    section("abstract",[Abstract])
    field([Keywords:],meta.keywords_list.join(", "))
  }
  let appendix()=if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context { block(width:100%,above:lead,below:lead,sticky:true)[Appendix #numbering(h.numbering,..counter(heading).at(h.location())) — #h.body] }
    if not s("appendix").at("children",default:(s("appendix"),)).any(h=>h.func()==heading and h.depth==1) { heading([Additional material]) }
    s("appendix")
  }
  let supplementary()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    show figure.where(kind:image):set figure(supplement:[Figure])
    show figure.where(kind:table):set figure(supplement:[Table])
    if has(s("supplementary-material")) { section("supplementary-material",[Supplementary material]) }
    appendix()
  }
  let declarations()={
    if named {
      if has(s("acknowledgements")) or has(s("funding")) { heading([Acknowledgments]);s("acknowledgements");if has(s("funding")) { parbreak();s("funding") } }
      section("author-contributions",[Authors’ Contributions])
    }
    if has(s("body")) or has(s(if named { "competing-interests" } else { "anonymous-competing-interests" })) { heading([Conflict of Interest]);s(if named { "competing-interests" } else { "anonymous-competing-interests" });parbreak() }
    safe("data-availability",[Data Availability])
  }
  let references-list()=if has(s("bibliography")) or has(s("bib_manual")) {
    heading([References])
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0pt)
  }
  let record(f, external: false) = context {
    let p = oni-parts(f)
    if p == none { return f }
    let n = f.counter.at(f.location()).first()
    pdf.artifact([#metadata((kind: f.kind, n: n, external: external, target: f.at("label", default: none), numbering: f.numbering, supplement: if f.kind==table { [Table] } else { f.supplement }, body: p.body, title: p.title, translated: p.translated, note: p.note, footnotes: p.footnotes))<botany-art>])
    if mode == "main" and not external {
      block(width: 100%, above: lead, below: lead, align(center, [#[Insert] #f.supplement #numbering(f.numbering, n) #[here.]]))
    }
  }
  let record-raw(t,external:false)=context{
    pdf.artifact([#metadata((kind:table,raw:true,body:t,external:external,target:none))<botany-art>])
    if mode=="main" and not external{pdf.artifact(block(width:100%,above:lead,below:lead,align(center,[Insert unnumbered table here. See Separate tables.])))}
  }
  let artwork() = context {
    for (index,i) in query(<botany-art>).map(x => x.value).filter(x=>mode=="complete" or mode=="tables" and x.kind==table or mode=="figures" and x.kind==image).enumerate() {
      if index>0 or mode=="complete" { pagebreak(weak: true) }
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      if i.at("raw",default:false){i.body;continue}
      let cap = block(width: 100%, above: 6pt, below: 6pt, sticky: i.kind == table)[#strong[#i.supplement #numbering(i.numbering, i.n).] #if i.title != none { i.title }]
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
    let items = query(<botany-art>).map(x => x.value).filter(x => x.external)
    let used = ()
    let groups = c.at("children", default: (c,)).fold(([],), (acc, el) => {
      if el.func() == parbreak { acc + ([],) } else { acc.slice(0,-1) + (acc.last() + el,) }
    }).filter(has)
    let marker(i) = block(width: 100%, above: lead, below: lead, align(center, if i.at("raw",default:false){[Insert unnumbered table here. See Separate tables.]}else{[#[Insert] #i.supplement #numbering(i.numbering, i.n) #[here.]]}))
    let result = []
    for paragraph in groups {
      result += paragraph + parbreak()
      let targets = references(paragraph)
      if mode == "main" {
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
    if mode == "main" { for i in range(items.len()).filter(i => i not in used) { result += marker(items.at(i)) } }
    result
  }
  let narrative()={
    if has(s("body")) { body-with-markers(s("body")) }
  }
  let capture-files()={
    show figure.where(kind:image):f=>record(f,external:true)
    show figure.where(kind:table):f=>record(f,external:true)
    show table:t=>record-raw(t,external:true)
    s("tables")
    s("figures")
  }
  let caption-list()=context {
    let items=query(<botany-art>).map(x=>x.value).sorted(key:x=>if x.kind==table {0} else {1})
    if items.len()>0 {
      heading([Table and Figure Captions])
      for i in items {
        if i.at("raw",default:false){continue}
        block(width:100%,above:lead,below:lead)[#strong[#i.supplement #numbering(i.numbering,i.n):] #if i.title!=none { i.title }]
        if i.translated!=none { block(i.translated) }
        if i.note!=none { block(i.note) }
      }
      if mode=="main" { block([The tables and figures are available in their separate exports.]) }
    }
  }
  set footnote.entry(separator:none) if mode in ("tables","figures")
  show footnote.entry:e=>context { if not query(<botany-hidden-note>).any(x=>x.value==e.note.location()) { e } }
  if mode=="cover-letter" { if named { title-page();section("cover-letter",[Cover letter]) } }
  else if mode=="ethics" { if named { block(strong(meta.title));section("ethics-approval",[Ethics approval]) } }
  else if mode=="supplement" { title-page();supplementary() }
  else if mode in ("tables","figures") {
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak):_=>[]
      show footnote:f=>context { pdf.artifact([#metadata(f.location())<botany-hidden-note>]) }
      show figure.where(kind:image):record
      show figure.where(kind:table):record
      show table:record-raw
      pdf.artifact([#s("body") #s("tables") #s("figures")])
    }
    counter(footnote).update(0)
    artwork()
  } else {
    title-page()
    if has(s("abstract")) or has(s("body")) or has(s("tables")) or has(s("figures")) { pagebreak(weak:true) }
    abstracts()
    {
      show figure.where(kind:image):record
      show figure.where(kind:table):record
      show table:record-raw
      narrative()
    }
    declarations()
    references-list()
    capture-files()
    if mode=="complete" { artwork() } else { caption-list() }
    if has(s("supplementary-material")) or has(s("appendix")) {
      heading([Supplementary Data])
      if mode=="complete" { supplementary() } else { block([Supplementary content is available in the Supplementary material export.]) }
    }
    if named {
      if mode=="complete" { section("cover-letter",[Cover letter]);section("ethics-approval",[Ethics approval]) }
      else if has(s("cover-letter")) or has(s("ethics-approval")) { block([Cover letter and ethics approval are available in their separate exports.]) }
    }
  }
}
