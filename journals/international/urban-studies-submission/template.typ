#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title","review-copy","cover","data-sheet","manuscript")
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title: title, author: authors.map(a => a.name))
  set page(paper:"a4",margin:3cm,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=if g("line_spacing",d:"double")=="one-half"{8.7pt}else{15.6pt}
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading: set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading: set block(width:100%,above:2*lead,below:lead,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:2): set text(style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:12pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show raw.where(block:true): oni-raw-block

  let first-title(t:title) = {
    if has(t) { block(width:100%,below:15.6pt,sticky:true,align(center,strong(t))) }
  }
  let section(t,k) = {
    if available(k) { heading(numbering:none,t); s(k); parbreak() }
  }
  let abstract() = {
    section("Abstract","abstract")
    if meta.keywords_list.len()>0 { block([#emph[Keywords:] #meta.keywords_list.join("; ")]) }
    }
  let ident() = {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    for a in authors {
      block(width:100%,sticky:true,strong(a.name))
      for field in (affiliations(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")) {
        if has(field) { block(field) }
      }
      if a.at("corresponding",default:false) { block([Corresponding author]) }
    }
    if has(g("word_count")) { block([Word count: #g("word_count")]) }
    if has(g("short_title")) { block([Short title: #g("short_title")]) }
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      heading(numbering:none)[References]
      if available("bibliography") {
        render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)
      } else { s("bib_manual") }
    }
  }
  let flow(x,levels:()) = {
    if has(x) { if levels.len()>0 { oni-run-in-headings(x,levels:levels) } else {x} }
  }
  let private() = {
    section("Acknowledgments","acknowledgements")
    section("Author contributions","author-contributions")
    section("Ethical considerations","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    section("Declaration of conflicting interest","conflicts")
    section("Funding","funding")
    section("Data availability","data-availability")
    section("AI use statement","ai-declaration")
  }
  let suppl() = {
    first-title(t:[Supplementary material])
    first-title()
    s("supplement")
    
  }

  let art-num(f)=numbering(f.numbering,counter(figure.where(kind:f.kind)).at(f.location()).first())
  let record(f)=context {
    let p=oni-parts(f)
    if p==none{return f}
    pdf.artifact([#metadata((kind:f.kind,raw:false,n:art-num(f),supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<urban-art>])
    if mode=="manuscript" {
      block(width:100%,above:12pt,below:12pt,align(center,[
        Insert #f.supplement #art-num(f) here — #if f.kind==table{[select Separate Tables for the file.]}else{[select Separate Figures for the file.]}
      ]))
    }
  }
  let record-table(t)={
    pdf.artifact([
      #metadata((kind:table,raw:true,body:t))<urban-art>
      #if mode=="manuscript" {block(width:100%,above:12pt,below:12pt,align(center,[Insert table here — select Separate Tables for the file.]))}
    ])
  }
  let manuscript-body(material) = {
    show ref: r => context {
      let f=r.element
      if mode=="manuscript" and f!=none and f.func()==figure and f.kind in (image,table) {
        [#f.supplement #art-num(f)]
      } else {r}
    }
    if mode=="manuscript" {
      show figure.where(kind:image): set figure(alt:"Figure placement; artwork supplied separately.")
      show figure.where(kind:image):record
      show figure.where(kind:table): set figure(alt:"Table placement; data supplied separately.")
      show figure.where(kind:table):record
      show table:record-table
      material
    } else {material}
  }
  let strip-source-notes(x)=if has(x){
    if x.has("children"){x.children.filter(y=>y.func()!=footnote).join()}else if x.func()!=footnote{x}
  }
  let artwork(k)={
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<urban-source-note>).any(m=>m.value==e.note.location()){e}}
    {
      set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<urban-source-note>])}
      show figure:_=>[]
      show figure.where(kind:image):record
      show figure.where(kind:table):record
      show table:record-table
      pdf.artifact({strip-source-notes(s("body"));strip-source-notes(s("appendix"));strip-source-notes(s("figures"));strip-source-notes(s("tables"))})
    }
    counter(footnote).update(0)
    context {
      let rows=query(<urban-art>).map(e=>e.value).filter(r=>r.kind==k)
      for (j,r) in rows.enumerate(){
        if j>0{pagebreak(weak:true)}
        if r.raw {r.body;continue}
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:none)
          oni-figure(r.body,kind:r.kind,caption:r.title)
        }
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        if r.footnotes!=none{r.footnotes}
      }
      let key=if k==table{"tables"}else{"figures"}
      if rows.len()==0 and available(key){s(key)}
    }
  }
  let appendix() = if available("appendix") {
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1 {[Appendix #numbering("A",n.pos().first())]} else {numbering("A.1",..n.pos())},supplement:[Appendix])
    manuscript-body(s("appendix"))
  }

  if mode=="title" {first-title();if named{ident();private(); }}
  else if mode=="supplement" {suppl();if available("supplement"){refs()}}
  else if mode=="abstract" {first-title();abstract()}
  else if mode=="cover" {first-title(t:[Cover letter]);if named{ident();s("cover-letter")}}
  else if mode=="figures" {first-title(t:[Figures]);artwork(image)}
  else if mode=="tables" {first-title(t:[Tables]);artwork(table)}
  else {
    first-title()
    if named{ident()}
    abstract()
    manuscript-body(s("body"))
    if named{private()}
    refs()
    appendix()
    if mode=="review-copy"{section("Additional figure files","figures");section("Additional table files","tables")} else {manuscript-body(s("figures"));manuscript-body(s("tables"))}
    if mode=="review-copy"{section("Supplementary material","supplement")}
  }

  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
  if meta.at("document_part",default:"manuscript")=="manuscript" {
    if omitted-slot("supplement") {omission-notice("Supplementary material is not included in this main export. Select Supplementary material to view or export it.")}
    if omitted-slot("figures") {omission-notice("The separate Figures section is not included in this main export. Select Separate Figures to view or export them.")}
    if omitted-slot("tables") {omission-notice("The separate Tables section is not included in this main export. Select Separate Tables to view or export them.")}
  }
}
