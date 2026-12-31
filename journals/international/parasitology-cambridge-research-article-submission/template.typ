#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","ethics-statement","funding","consent","ai-declaration","competing-interests") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title: if has(meta.title) { meta.title } else { "Manuscript" }, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")))
  let marks(x)=units(x).map(u=>numbering("1",orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,outlined:false,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,outlined:false,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
      else{s("bib_manual")}
    }
  }
  let contact()=if not meta.is_blind{
    if has(g("correspondence")){block(width:100%,g("correspondence"))}
    if has(s("contact-details")){s("contact-details");parbreak()}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(font:("Arial",)+latin-sans,size:14pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("equal_contribution",default:false){super("*")}#if x in author-notes{footnote(x.note)}#if has(x.at("present_address",default:"")){if x in author-notes{super(",")};footnote([Present address: #x.present_address])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(font:("Arial",)+latin-sans,size:12pt,[#super(numbering("1",i+1)) #u.name]))}
      if a.any(x=>x.at("equal_contribution",default:false)){block([#text("*") These authors contributed equally to this work.])}
    }
    contact()


    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center)
  set text(font:("Times New Roman",)+latin-serif,hyphenate:false,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:15.6pt,spacing:15.6pt,justify:true,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(font:("Arial",)+latin-sans,size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:4)):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:4)):set block(above:20pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic",weight:"bold")
  show heading.where(level:3):it=>text(weight:"regular",style:"italic",[#it.body.#h(.3em)])
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"normal")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:10.4pt)
  set table(stroke:(x:none,y:.5pt),inset:(x:4pt,y:4pt))
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:5pt) if g("line_numbers",d:true) and g("document_part",d:"main") in ("main","preview","title-page")
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  let source-art(content, main:false, tables:true) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      if f.kind==table and not tables{f;return}
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if main{block(width:100%,above:6pt,below:6pt,if n==none{[An item is supplied separately.]}else if f.kind==table{[#f.supplement #n appears at the end of the manuscript.]}else{[#f.supplement #n is supplied as a separate file.]})}
      }
    }
    show table:t=>if not tables{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>#if main{block(above:6pt,below:6pt,[An unnumbered table appears at the end of the manuscript.])}])}
    if main{content}else{
      show heading: set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let sym(n)=numbering("a",n)
  let table-body(body,after:[])=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=sym(counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    after
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if not p.above{v(6pt,weak:true);p.captions}else{[]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false, items: none)=context {
    set par.line(numbering:none)
    let items=if items==none{query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)}else{items}
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      let captions={if caption!=none{block(width:100%,above:6pt,caption)};if x.translated!=none{block(x.translated)}}
      if not legends and kind==table{
        if caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
        if x.translated!=none{block(width:100%,below:4pt,x.translated)}
        table-body(x.body)
      }else if legends{
        captions
        if x.note!=none{block(x.note)}
      }else{
        table-body(align(center,x.body))
      }
      if kind==table and x.note!=none{block(x.note)}
      if kind==table or legends{x.footnotes}
    }
  }
  let supp()={
    set heading(numbering:none)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    sec("supplementary",[Supplementary information])
  }
  let part=g("document_part",d:"main")
  if part in ("figures","tables","captions"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    source-art(s("body"))
    source-art(s("tables"))
    source-art(s("figures"))
    if part=="captions"{sec("figure-legends",[Figure captions])}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    return
  }
  let competing()={
    heading(numbering:none)[Competing interests]
    if has(s("competing-interests")){s("competing-interests")}else if g("conflict_status")=="none"{[The authors declare no competing interests.]}
  }
  if part=="cover"{if not meta.is_blind{sec("cover-letter",[Cover letter]);contact()};return}
  if part=="response"{if not meta.is_blind{[]};return}
  if part=="title-page"{author-front();return}
  if part=="highlights"{sec("highlights",[Key Findings]);return}
  if part=="graphical-abstract"{
    set page(width:13cm,height:auto,margin:0pt,numbering:none,header:none,footer:none)
    set par(leading:0pt,spacing:0pt)
    show figure:f=>f.body
    s("graphical-abstract")
    return
  }
  if part in ("preview","main"){
    author-front()
    pagebreak(weak:true)
    if has(s("abstract")){heading(numbering:none,outlined:false,level:1)[Abstract];s("abstract")}
    if has(s("trial-registration")){block([#strong[Trial registration:] #s("trial-registration")])}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join("; ")])}
    pagebreak(weak:true)
    sec("highlights",[Key Findings]);sec("abbreviations",[Abbreviations])
    let manuscript=oni-run-in-headings(s("body"),levels:(3,))
    if part=="main"{source-art(manuscript,main:true);source-art({s("tables");s("figures")},main:true)}
    else{manuscript;sec("tables",[Tables]);sec("figures",[Figures])}
    sec("supplement-summary",[Supplementary material])
    sec("data-availability",[Data availability])
    if not meta.is_blind{sec("acknowledgements",[Acknowledgements])}
    sec("ai-declaration",[Declaration of generative AI use])
    if not meta.is_blind{
      heading(numbering:none)[Author’s contribution];s("author-contributions")
    }
    {heading(numbering:none)[Financial support];if has(s("funding")){s("funding")}else if g("funding_status")=="none"{[This work received no specific grant from any funding agency, commercial or not-for-profit sectors.]}}
    competing()
    heading(numbering:none)[Ethical standards]
    if has(s("ethics-statement")){s("ethics-statement")}else if g("ethical_status")=="not-applicable"{[Not applicable]}
    sec("consent",[Consent])
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true)}
    bib([References],12pt,15.6pt)
    if has(s("appendix")){
      pagebreak(weak:true)
      set heading(numbering:"A.1",supplement:[Appendix])
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      s("appendix")
    }
    if part=="main"{context if query(<export-art>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none)[Tables];separate-art(table)}}
    if part=="main"{
      context {let images=query(<export-art>).map(m=>m.value).filter(x=>x.kind==image);if images.len()>0 or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none)[Figure legends];separate-art(image,legends:true,items:images);s("figure-legends")}}
    }else{sec("figure-legends",[Figure legends])}
    if part=="main" and has(s("supplementary")){block([Supplementary material is supplied separately.])}
    if part=="main" and has(s("graphical-abstract")){block([The graphical abstract is supplied separately.])}
    if part=="main" and not meta.is_blind and has(s("cover-letter")){block([The cover letter is supplied separately.])}
  }
  if part=="supplement" or (part=="preview" and has(s("supplementary"))){
    if part=="preview"{pagebreak(weak:true)}
    supp()
    if part=="supplement"{bib([References],12pt,15.6pt)}
  }
  if part=="preview"{
    if has(s("graphical-abstract")){pagebreak(weak:true);sec("graphical-abstract",[Graphical abstract])}
    if not meta.is_blind and has(s("cover-letter")){pagebreak(weak:true);sec("cover-letter",[Cover letter])}
  }
}
