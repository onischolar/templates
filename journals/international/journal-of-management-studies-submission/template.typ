#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let selected-file=g("document_part",d:"manuscript")
  let mode=selected-file
  let named = not meta.is_blind and mode in ("title","review-copy","cover","data-sheet","manuscript")
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title=g("title")
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading.where(level:1): set par(first-line-indent:0pt,leading:10pt,spacing:15.6pt,justify:false)
  show heading.where(level:2): set par(first-line-indent:0pt,leading:10pt,spacing:15.6pt,justify:false)
  show heading.where(level:4): set par(first-line-indent:0pt,leading:10pt,spacing:15.6pt,justify:false)
  show heading.where(level:5): set par(first-line-indent:0pt,leading:10pt,spacing:15.6pt,justify:false)
  show heading.where(level:6): set par(first-line-indent:0pt,leading:10pt,spacing:15.6pt,justify:false)
  show heading.where(level:1): set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:2): set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:4): set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:5): set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:6): set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:1): it=>block(width:100%,above:24pt,below:15.6pt,sticky:true,strong(upper(it.body)))
  show heading.where(level:2): set text(size:12pt,weight:"bold")
  show heading.where(level:3): it=>[#text(weight:"regular",style:"italic",[#it.body.])#h(.3em)]
  show heading.where(level:4): set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:5): set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:6): set text(size:12pt,weight:"regular",style:"italic")
  show figure.where(kind:table): set figure(numbering:"I")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt,sticky:true)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:12pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show raw.where(block:true): oni-raw-block

  let first-title(t:title) = {
    if has(t) {block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  }
  let section(t,k) = {
    if available(k) {heading(numbering:none,t);s(k);parbreak()}
  }
  let keywords() = {
    if meta.keywords_list.len()>0 {block([#emph[Keywords:] #meta.keywords_list.sorted(key: lower).join("; ")])}
  }
  let abstract() = {section("Abstract","abstract");keywords()}
  let ident() = {
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    for a in authors {
      block(width:100%,sticky:true,strong(a.name))
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      for field in (units.join("; "),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")) {
        if has(field) {block(field)}
      }
      if a.at("corresponding",default:false) {block([Corresponding author])}
    }
    if has(g("short_title")) {block([Short title: #g("short_title")])}
    if has(g("word_count")) {block([Word count: #g("word_count")])}
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let private() = {
    section("Acknowledgements","acknowledgements")
    section("Funding","funding")
    section("Declaration of competing interest","conflicts")
    section("Author contributions","author-contributions")
    section("Ethics statement","ethics")
    section("Data availability","data-availability")
    section("AI use statement",if available("ai-declaration"){"ai-declaration"}else{"ai-use-blind"})
    section("Author biographies","biography")
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if available("bibliography") {render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
      else {s("bib_manual")}
    }
  }
  let flow(x) = {if has(x){oni-run-in-headings(x,levels:(3,))}}
  let appendices()={
    let material=s("appendix")
    if has(material){
      let pieces=if material.has("children"){material.children}else{(material,)}
      let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      let count=calc.max(1,cuts.len())
      for i in range(count){
        pagebreak(weak:true)
        let letter=numbering("A",i+1)
        heading(numbering:none)[Appendix#if count>1{[ #letter]}]
        let start=if i==0{0}else{cuts.at(i)}
        let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        {
          set figure(numbering:n=>[#letter#n])
          show figure.where(kind:table): set figure(numbering:n=>[#letter#n])
          set math.equation(numbering:n=>[(#letter#n)])
          pieces.slice(start,end).join()
        }
      }
    }
  }
  let endnote-counter = counter("submission-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry: it=>[]
  show footnote: it => context {
    endnote-counter.step()
    context {
      let i = endnote-counter.get().first()
      [#metadata((index:i,body:it.body))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]
    }
  }
  let endnotes(include-manual:true) = context {
    let entries = query(<submission-endnote>).map(e => e.value)
    if entries.len()>0 or (include-manual and available("notes")) {
      if include-manual {pagebreak(weak:true)}
      heading(numbering:none)[NOTES]
      for e in entries {
        block(width:100%,[#metadata(none)#label("submission-endnote-"+str(e.index))#super(str(e.index)) #e.body])
      }
      if include-manual and available("notes") {s("notes")}
    }
  }

  let fnum(f) = counter(figure.where(kind:f.kind)).at(f.location()).first()
  let dest(k,n) = label("submission-display-"+(if k==table{"table"}else{"image"})+"-"+str(n))
  show ref: r => context {
    let f = r.element
    if f!=none and f.func()==figure and f.kind in (image,table) and query(<submission-deferred>).any(x => x.value.origin==f.location()) {
      let name = if r.supplement==auto { f.supplement } else {r.supplement}
      link(dest(f.kind,fnum(f)),[#if name!=none{[#name ]}#numbering(f.numbering,fnum(f))])
    } else {r}
  }
  let alt-list(c) = {
    if c==none {return ()}
    if c.func()==image { return if has(c.at("alt",default:none)) {(c.alt,)}else{()} }
    let result=()
    if "children" in c.fields() { for child in c.children {result += alt-list(child)} }
    if "body" in c.fields() { result += alt-list(c.body) }
    result
  }
  let mark(f) = context {
    let p = oni-parts(f)
    if p==none { return f }
    let n=fnum(f)
    block(width:100%,above:12pt,below:12pt,align(center,link(dest(f.kind,n),[Insert #f.supplement #numbering(f.numbering,n) about here])))
    [#metadata((origin:f.location(),kind:f.kind,n:n,lab:numbering(f.numbering,n),body:p.body,title:p.title,translated:p.translated,note:p.note,supplement:f.supplement,alt:alt-list(p.body)))<submission-deferred>]
  }
  let deferred(k) = context {
    for item in query(<submission-deferred>).map(x=>x.value).filter(x => x.kind==k) {
      pagebreak(weak:true)
      set par(first-line-indent:0pt)
      [#metadata(none)#dest(k,item.n)]
      let caption() = {
        if item.title!=none {
          block(width:100%,above:0pt,below:8pt,sticky:k==table,strong([#item.supplement #item.lab]))
          block(width:100%,below:8pt,sticky:k==table,item.title)
        }
        if item.kind==image and false and item.alt.len()>0 {
          block(width:100%,below:8pt,[#strong[Alt text:] #item.alt.join("; ")])
        }
      }
      if k==table {caption()}
      item.body
      if k==image {v(8pt); caption()}
      if item.translated!=none {block(above:6pt,item.translated)}
      if item.note!=none {block(above:5pt,item.note)}
    }
  }

  let manuscript-body() = {
    show figure.where(kind:image): mark
    show figure.where(kind:table): mark
    flow(s("body"))
  }
  if mode=="title" {first-title();if named{ident();private()}}
  else if mode=="supplement" {first-title(t:[Supplementary material]);first-title();flow(s("supplement"))}
  else {
    first-title()
    if named{ident()}
    abstract()
    manuscript-body()
    endnotes()
    if named{private()}
    if not named{section("AI use statement",if available("ai-use-blind"){"ai-use-blind"}else{"ai-declaration"})}
    refs()
    appendices()
    deferred(table)
    deferred(image)
    if mode=="review-copy"{section("Supplementary material","supplement")}
  }
  if mode not in ("manuscript","review-copy") {endnotes(include-manual:false)}
  if mode=="supplement" and (available("supplement")){refs()}

  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
  if meta.at("document_part",default:"manuscript")=="manuscript" {
    if omitted-slot("supplement") {omission-notice("Supplementary material is not included in this main export. Select Separate supplementary material to view or export it.")}
  }
}
