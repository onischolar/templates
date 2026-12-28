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
  let title=g("title")
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading.where(level:1): set par(first-line-indent:0pt,leading:10pt,spacing:15.6pt,justify:false)
  show heading.where(level:2): set par(first-line-indent:0pt,leading:10pt,spacing:15.6pt,justify:false)
  show heading.where(level:3): set par(first-line-indent:0pt,leading:10pt,spacing:15.6pt,justify:false)
  show heading.where(level:6): set par(first-line-indent:0pt,leading:10pt,spacing:15.6pt,justify:false)
  show heading.where(level:1): set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:2): set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:3): set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:6): set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:1): set align(center)
  show heading.where(level:2): set text(size:12pt,weight:"bold")
  show heading.where(level:3): set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:4): it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5): it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show heading.where(level:6): set text(size:12pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt,sticky:true)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:12pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  // The two journal guides distinguish table note symbols from consecutive text notes.
  set footnote.entry(separator:context{
    if query(<bps-table-note>).len()==0{line(length:30%,stroke:.5pt)}
  })
  show footnote.entry:e=>context{
    if not query(<bps-table-note>).any(x=>x.value.origin==e.note.location()){e}
  }
  let symbol-note(i)=("†","‡","§","¶").at(calc.rem(i - 1,4)) * (1 + int(calc.floor((i - 1)/4)))
  show figure.where(kind:table): f=>context{
    let owner=f.location()
    let tnote=counter("bps-table-note")
    tnote.update(0)
    {
      show footnote:n=>context{
        tnote.step()
        context{
          let i=tnote.get().first()
          [#metadata((owner:owner,index:i,body:n.body,origin:n.location()))<bps-table-note>#super(symbol-note(i))]
        }
      }
      if query(<bps-table-note>).any(x=>x.value.owner==owner){block(sticky:true,f)}else{f}
      context{
        let entries=query(<bps-table-note>).map(x=>x.value).filter(x=>x.owner==owner)
        for n in entries{
          block(width:100%,above:4pt,[#super(symbol-note(n.index)) #n.body])
        }
        if entries.len()>0{counter(footnote).update(n=>calc.max(0,n - entries.len()))}
      }
    }
  }
  show raw.where(block:true): oni-raw-block

  let first-title(t:title) = {
    if has(t) {block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  }
  let section(t,k) = {
    if available(k) {heading(numbering:none,t);s(k);parbreak()}
  }
  let keywords() = {
    if meta.keywords_list.len()>0 {block([#emph[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let abstract() = {
    if g("abstract_format",d:"unstructured")=="structured" {
      let parts=(("Background","abstract-background"),("Aims","abstract-aims"),("Sample(s)","abstract-sample"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusions","abstract-conclusions"),("Comments","abstract-comments"))
      if parts.any(p=>available(p.at(1))) {
        heading(numbering:none)[Abstract]
        for (title,key) in parts {if available(key){block([#strong(title): #s(key)])}}
      } else {section("Abstract","abstract")}
    } else {section("Abstract","abstract")}
    keywords()
    section("Statement of contribution","contribution-known")
    section("What this study adds","contribution-adds")
  }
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
    section("AI use statement","ai-declaration")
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
  let flow(x) = {if has(x){oni-run-in-headings(x,levels:(4,5,))}}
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
          set math.equation(numbering:n=>[(#letter#n)])
          pieces.slice(start,end).join()
        }
      }
    }
  }

  set footnote.entry(separator:none) if mode in ("figures","tables","figure-captions")
  show footnote.entry:e=>context if not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let artwork(k,legends:false)={
    {
      show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
        let p=oni-parts(f)
        if p!=none and f.kind==k{
          let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
          pdf.artifact([#metadata((raw:false,body:p.body,n:n,supplement:f.supplement,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes,alt:f.at("alt",default:none)))<export-art>])
        }
      }
      show table:t=>if k==table{context{pdf.artifact([#metadata((raw:true,body:t))<export-art>])}}
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact([#s("body") #s("tables") #s("figures")])
    }
    counter(footnote).update(0)
    context for (i,x) in query(<export-art>).map(m=>m.value).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if x.raw{x.body;continue}
      if legends{
        block(width:100%,above:8pt,[#if x.n!=none{strong([#x.supplement #x.n. ])}#x.title])
      }else if k==table{
        block(width:100%,below:6pt,sticky:true,align(center,[#if x.n!=none{[#x.supplement #x.n: ]}#x.title]))
        counter("bps-table-note").update(0)
        {
          show footnote:n=>context{
            counter("bps-table-note").step()
            context{
              let j=counter("bps-table-note").get().first()
              pdf.artifact([#metadata((owner:i,index:j,body:n.body,origin:n.location()))<bps-table-note>])
              super(symbol-note(j))
            }
          }
          x.body
        }
        context for n in query(<bps-table-note>).map(m=>m.value).filter(n=>n.owner==i){
          block(width:100%,above:4pt,[#super(symbol-note(n.index)) #n.body])
        }
      }else{
        figure(x.body,kind:k,supplement:x.supplement,numbering:if x.n==none{none}else{n=>x.n},caption:x.title,alt:x.alt)
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  if mode=="title" {first-title();if named{ident();abstract();private()}}
  else if mode=="supplement" {first-title(t:[Supplementary material]);first-title();flow(s("supplement"));if available("supplement"){refs()}}
  else if mode=="figures" {first-title(t:[Figures]);artwork(image)}
  else if mode=="tables" {first-title(t:[Tables]);artwork(table)}
  else if mode=="figure-captions" {first-title(t:[Figure legends]);artwork(image,legends:true);parbreak();s("figure-captions")}
  else {
    first-title()
    if named{ident()}
    abstract()
    flow(s("body"))
    if named{private()}
    refs()
    if mode=="review-copy" {
      if available("figures") {heading(numbering:none)[Figures];slots.at("figures",default:none)}
      if available("tables") {heading(numbering:none)[Tables];slots.at("tables",default:none)}
    }
    appendices()
    if mode=="review-copy"{section("Supplementary material","supplement")}
  }

  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
  if meta.at("document_part",default:"manuscript")=="manuscript" {
    if omitted-slot("supplement") {omission-notice("Supplementary material is not included in this main export. Select Separate supplementary material to view or export it.")}
    if omitted-slot("figures") {omission-notice("The separate Figures section is not included in this main export. Select Separate figures to view or export them.")}
    if omitted-slot("tables") {omission-notice("The separate Tables section is not included in this main export. Select Separate tables to view or export them.")}
  }
}
