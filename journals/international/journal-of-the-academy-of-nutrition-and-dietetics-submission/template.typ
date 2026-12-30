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
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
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
      if has(x.at("orcid",default:"")){block(width:100%,text(size:12pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(g("author_credentials").split(regex("\s*;\s*")).at(a.position(y=>y==x),default:"")){[, #g("author_credentials").split(regex("\s*;\s*")).at(a.position(y=>y==x),default:"")]}#if has(marks(x)){super(marks(x))}#if x.at("equal_contribution",default:false){super("*")}#if x in author-notes{footnote(x.note)}#if has(x.at("present_address",default:"")){if x in author-notes{super(",")};footnote([Present address: #x.present_address])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("a",i+1)) #u.name]))}
      if a.any(x=>x.at("equal_contribution",default:false)){block([#text("*") These authors contributed equally to this work.])}
    }
    contact()
    if not meta.is_blind{
      sec("author-contact-details",[Author contact information])
      if has(g("reprint_contact")){block([Reprint contact: #g("reprint_contact")])}
      if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join("; ")])}
      if has(g("abstract_word_count")){block([Abstract word count: #g("abstract_word_count")])}
      if has(g("text_word_count")){block([Text word count: #g("text_word_count")])}
      sec("trial-registration-title",[Trial registration])
      sec("author-contributions",[Author contributions])
      heading(numbering:none)[Funding/Support disclosure]
      if has(s("funding")){s("funding")}else if g("funding_status")=="none"{[No funding or material support was received.]}
      heading(numbering:none)[Conflict of interest disclosure]
      if has(s("competing-interests")){s("competing-interests")}else if g("conflict_status")=="none"{[The authors declare no conflicts of interest.]}
      sec("acknowledgements",[Acknowledgements])
      sec("acknowledgement-permission",[Permission to acknowledge])
    }
  }
  set page(paper:"a4",margin:3cm,numbering:"1",number-align:center)
  set text(font:("Times New Roman",)+latin-serif,hyphenate:false,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:20pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic",weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"normal")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt)
  set table(stroke:(x:none,y:1pt),inset:(x:4pt,y:4pt))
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
        if main{block(width:100%,above:6pt,below:6pt,if n==none{[An item is supplied separately.]}else if f.kind==table{[#f.supplement #n is supplied separately.]}else{[#f.supplement #n is supplied as a separate file.]})}
      }
    }
    show table:t=>if not tables{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>#if main{block(above:6pt,below:6pt)[An unnumbered table is supplied separately.]}])}
    if main{content}else{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()) and not query(<jand-body-note>).any(m=>m.value.loc==f.note.location()){f}}
  let sym(n)=numbering("a",n)
  let text-note(n)=if n<=6{("*","**","†","††","‡","‡‡").at(n - 1)}else{numbering("a",n - 6)}
  let body-notes(content)={
    counter("body-note").update(0)
    show footnote:f=>{
      counter("body-note").step()
      context{let mark=text-note(counter("body-note").get().first());[#super(mark)#metadata((mark:mark,body:f.body,loc:f.location()))<jand-body-note>]}
    }
    content
  }
  let tail-notes()=context{let notes=query(<jand-body-note>);if notes.len()>0{pagebreak(weak:true);heading(numbering:none)[Footnotes];for x in notes{block(width:100%,[#super(x.value.mark) #x.value.body])}}}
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
    }else{table-body(oni-figure-layout(p))}
  })
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      let captions={if caption!=none{block(width:100%,above:6pt,caption)};if x.translated!=none{block(x.translated)}}
      if not legends and kind==table{
        if caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
        if x.translated!=none{block(width:100%,below:4pt,x.translated)}
        table-body(x.body)
      }else{
        table-body({if not legends{align(center,x.body)};captions;if x.note!=none{block(x.note)}})
      }
      if kind==table and x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let render-appendix()=sec("appendix",[Appendix])
  let part=g("document_part",d:"main")
  if part in ("figures","tables","captions"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    source-art(s("body"))
    source-art(s("tables"))
    source-art(s("figures"))
    source-art(render-appendix())
    if part=="captions"{sec("figure-legends",[Figure captions])}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    return
  }
  if part=="cover"{if not meta.is_blind{sec("cover-letter",[Cover letter]);contact()};return}
  if part=="response"{if not meta.is_blind{sec("reviewer-response",[Response to reviewers])};return}
  if part=="title-page"{author-front();return}
  let practice()={heading(numbering:none)[Practice Implications];for (k,label) in (("practice-current",[What is the current knowledge on this topic?]),("practice-adds",[How does this research add to knowledge on this topic?]),("practice-impact",[How might this knowledge impact current dietetics practice?])){if has(s(k)){block(width:100%,[#strong(label) #s(k)])}}}
  if part=="practice-implications"{practice();return}
  if part=="abstract-translation"{sec("abstract-translation",[Translated abstract]);return}
  if part=="graphical-abstract"{
    set page(paper:"a4",flipped:true,margin:1cm,numbering:none)
    s("graphical-abstract")
    return
  }
  if part in ("preview","main"){
    if part=="preview"{author-front();pagebreak(weak:true)}else if not meta.is_blind{author-front();pagebreak(weak:true)}
    set par.line(numbering:if g("line_numbers",d:true){"1"}else{none},number-align:left)
    if has(meta.title){block(width:100%,text(weight:"bold",meta.title))}
    if has(s("research-question")) or has(s("key-findings")){heading(numbering:none)[Research Snapshot];if has(s("research-question")){block([#strong[Research Question:] #s("research-question")])};if has(s("key-findings")){block([#strong[Key Findings:] #s("key-findings")])}}
    let aps=(("abstract-background",[Background]),("abstract-objectives",[Objective]),("abstract-design",[Design]),("abstract-participants",[Participants/setting]),("abstract-intervention",[Intervention]),("abstract-methods",[Methods]),("abstract-measurements",[Main outcome measures]),("abstract-statistics",[Statistical analyses performed]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or aps.any(x=>has(s(x.first()))){
      heading(numbering:none,outlined:false,level:1)[Abstract]
      if g("abstract_format",d:"structured") in ("structured","review"){
        s("abstract")
        if aps.any(x=>has(s(x.first()))){for (key,label) in aps{if has(s(key)){if g("abstract_format")=="review" and key in ("abstract-design","abstract-participants","abstract-intervention","abstract-measurements","abstract-statistics"){block(s(key))}else{block(width:100%,[#strong(label): #s(key)])}}}}
      }else{
        show parbreak:[ ]
        (s("abstract"),..aps.map(x=>s(x.first()))).filter(has).join([ ])
      }
    }
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
    sec("abbreviations",[Abbreviations])
    let body-content()={
      set heading(numbering:none)
      let pieces=s("body").at("children",default:(s("body"),))
      let at=pieces.position(h=>h.func()==heading and h.depth==1 and h.body in ([Methods],[Material and Methods],[Materials and Methods],[Materials and methods],[Subjects and Methods],[Subjects and methods]))
      let cut=if at==none{pieces.len()}else{range(at+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)}
      let split=if cut==none{pieces.len()}else{cut}
      pieces.slice(0,split).join()
      sec("ethics-statement",[Ethics statement])
      sec("consent",[Consent])
      sec("trial-registration",[Trial registration])
      pieces.slice(split).join()
    }
    if part=="main"{source-art(body-notes(body-content()),main:true)}else{body-notes(body-content())}
    sec("data-availability",[Data availability statement])
    if part=="main"{source-art({s("tables");s("figures")},main:true);source-art(render-appendix(),main:true)}else{sec("tables",[Tables]);sec("figures",[Figures]);render-appendix()}
    sec("supplement-summary",[Supplementary information])
    if part=="main" and has(s("supplementary")){block([Supplementary information is supplied separately.])}
    if part=="main" and ("practice-current","practice-adds","practice-impact").any(k=>has(s(k))){block([Practice Implications are supplied separately.])}
    if part=="main" and has(s("abstract-translation")){block([The translated abstract is supplied separately.])}
    if part=="main" and has(s("graphical-abstract")){block([The graphical abstract is supplied separately.])}
    sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies])
    pagebreak(weak:true)
    bib([References],12pt,15.6pt)
    set par.line(numbering:none)
    tail-notes()
    if part=="main"{
      context if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none)[Figure legends];separate-art(image,legends:true);s("figure-legends")}
    }else{sec("figure-legends",[Figure legends])}
  }
  if part=="supplement" or (part=="preview" and has(s("supplementary"))){
    if part=="preview"{pagebreak(weak:true)}
    sec("supplementary",[Supplementary information])
    if part=="supplement"{bib([References],12pt,15.6pt)}
  }
  if part=="preview"{
    if ("practice-current","practice-adds","practice-impact").any(k=>has(s(k))){pagebreak(weak:true);practice()}
    if has(s("abstract-translation")){pagebreak(weak:true);sec("abstract-translation",[Translated abstract])}
    if has(s("graphical-abstract")){pagebreak(weak:true);sec("graphical-abstract",[Graphical abstract])}
    if not meta.is_blind and has(s("cover-letter")){pagebreak(weak:true);sec("cover-letter",[Cover letter])}
    if not meta.is_blind and has(s("reviewer-response")){pagebreak(weak:true);sec("reviewer-response",[Response to reviewers])}
  }
}
