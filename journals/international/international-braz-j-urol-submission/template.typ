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
      if has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let contributions(all:true)=if not meta.is_blind{
    if all or g("contribution_author",d:"all")=="all"{sec("author-contributions",[Author contributions])}
    for i in range(6){let k="author-contribution-"+str(i+1);if has(s(k)) and (all or g("contribution_author",d:"all") in ("all",str(i+1))){let x=a.at(i,default:none);block(width:100%,[#strong(if x==none{[Author #str(i+1)]}else{x.name}): #s(k)])}}
  }
  let ai-declaration()={heading(numbering:none)[Declaration on the Use of Artificial Intelligence Tools/Services];if g("ai_status")=="no"{[No AI tools or services were used.]}else if g("ai_status")=="yes"{[AI tools or services were used.]};s("ai-declaration")}
  let data-declaration()={heading(numbering:none)[Research Data and Other Materials Availability];let status=g("data_status",d:"unspecified");let choices=("in-manuscript":[Data are contained in the manuscript.],"available-now":[Data are already available.],"at-publication":[Data will be available at publication.],"reviewers-request":[Data are available on request from reviewers.],"authors-request":[Data will be available from the authors on request after publication.],"not-public":[Data cannot be made publicly available.]);if choices.keys().contains(status){choices.at(status);parbreak()};s("data-availability")}
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("equal_contribution",default:false){super("*")}#if x in author-notes{footnote(x.note)}#if has(x.at("present_address",default:"")){if x in author-notes{super(",")};footnote([Present address: #x.present_address])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
      if a.any(x=>x.at("equal_contribution",default:false)){block([#text("*") These authors contributed equally to this work.])}
    }
    contact()
    if has(g("short_title")){block([Short title: #g("short_title")])}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join("; ")])}
    if not meta.is_blind{
      if has(g("telephone")){block([Telephone: #g("telephone")])}
      if has(g("fax")){block([Fax: #g("fax")])}
      sec("funding",[Financial support])
      contributions()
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
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:10.4pt)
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
        if main{block(width:100%,above:6pt,below:6pt,if n==none{[An item is supplied separately.]}else if f.kind==table{[#f.supplement #n appears after the references.]}else{[#f.supplement #n is supplied as a separate file.]})}
      }
    }
    show table:t=>if not tables{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>#if main{block(above:6pt,below:6pt)[An unnumbered table appears after the references.]}])}
    if main{content}else{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let sym(n)=str(n)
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
  let render-appendix() = {
      if has(s("appendix")) {
        let pieces=s("appendix").at("children",default:(s("appendix"),))
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          counter(heading).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:20pt,below:15.6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
          }
        }
      }
  }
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
  let competing()={
    heading(numbering:none)[Declaration of competing interests]
    if has(s("competing-interests")){s("competing-interests")}else if g("conflict_status")=="none"{[The authors declare no competing interests.]}
  }
  let cover()=if not meta.is_blind{
    if has(meta.title){block(width:100%,text(weight:"bold",meta.title))}
    sec("cover-letter",[Submission letter])
    for (k,label) in (("cover-originality",[Originality and exclusive submission]),("cover-author-approval",[Authorship and approval]),("cover-incentives",[Commercial incentives]),("cover-funding",[Extra-institutional funding]),("cover-ethics-date",[Ethics approval number and date]),("cover-nonplagiarism",[Non-plagiarism statement]),("cover-trial",[Trial registry and registration number])){sec(k,label)}
    ai-declaration();data-declaration();contributions()
    for x in a{block(width:100%,above:15pt,[#x.name — Signature: #line(length:6cm)])}
    if has(g("cover_date_location")){block([Date and location: #g("cover_date_location")])}else{block([Date and location: #line(length:6cm)])}
  }
  if part=="cover"{cover();return}
  if part=="contributions"{if not meta.is_blind{if g("contribution_author",d:"all")!="all"{heading(numbering:none)[Author contributions]};contributions(all:false)};return}
  if part=="ai-disclosure"{if not meta.is_blind{ai-declaration();for x in a{block(width:100%,above:15pt,[#x.name — Signature: #line(length:6cm)])}};return}
  if part=="conflict-disclosure"{if not meta.is_blind{competing();for x in a{block(width:100%,above:15pt,[#x.name — Signature: #line(length:6cm)])}};return}
  if part=="response"{if not meta.is_blind{sec("reviewer-response",[Response to reviewers])};return}
  if part=="title-page"{author-front();return}
  if part in ("preview","main"){
    author-front()
    pagebreak(weak:true)
    let aps=(("abstract-objectives",[Purpose]),("abstract-methods",[Materials and Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or aps.any(x=>has(s(x.first()))){
      heading(numbering:none,outlined:false,level:1)[Abstract]
      if g("abstract_format",d:"structured")=="structured"{
        s("abstract")
        if aps.any(x=>has(s(x.first()))){for (key,label) in aps{if has(s(key)){block(width:100%,[#strong(label): #s(key)])}}}
      }else{
        show parbreak:[ ]
        (s("abstract"),..aps.map(x=>s(x.first()))).filter(has).join([ ])
      }
    }
    if has(s("trial-registration")){block([#strong[Trial registration:] #s("trial-registration")])}
    pagebreak(weak:true)
    let body-content()={
      set heading(numbering:none)
      show heading.where(level:1):h=>{pagebreak(weak:true);h}
      let pieces=s("body").at("children",default:(s("body"),))
      let at=pieces.position(h=>h.func()==heading and h.depth==1 and h.body in ([Methods],[Material and Methods],[Materials and Methods],[Materials and methods],[Subjects and Methods],[Subjects and methods]))
      let cut=if at==none{pieces.len()}else{range(at+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)}
      let split=if cut==none{pieces.len()}else{cut}
      pieces.slice(0,split).join()
      if has(s("ethics-statement")){block([#strong[Ethics statement:] #s("ethics-statement")])}
      if has(s("consent")){block([#strong[Consent:] #s("consent")])}
      pieces.slice(split).join()
    }
    if part=="main"{source-art(body-content(),main:true)}else{body-content()}
    sec("data-availability",[Data availability statement])
    if part=="main" and not meta.is_blind and has(s("author-contributions")){block([The authors' individual contribution declarations are supplied separately.])}
    competing()
    if part=="main"{source-art({s("tables");s("figures")},main:true)}else{sec("tables",[Tables]);sec("figures",[Figures])}
    if part=="main"{source-art(render-appendix(),main:true)}else{render-appendix()}
    sec("supplement-summary",[Supplementary information])
    if part=="main" and has(s("supplementary")){block([Supplementary information is supplied separately.])}
    if part=="main" and (has(s("ai-declaration")) or g("ai_status",d:"unspecified")!="unspecified"){block([A signed AI disclosure is supplied separately.])}
    if not meta.is_blind{sec("acknowledgements",[Acknowledgements])}
    pagebreak(weak:true)
    bib([References],12pt,15.6pt)
    if part=="main"{context if query(<export-art>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none)[Tables];separate-art(table)}}
    if part=="main"{
      context if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none)[Figure legends];separate-art(image,legends:true);s("figure-legends")}
    }else{sec("figure-legends",[Figure legends])}
    sec("abbreviations",[Abbreviations])
  }
  if part=="supplement" or (part=="preview" and has(s("supplementary"))){
    if part=="preview"{pagebreak(weak:true)}
    sec("supplementary",[Supplementary information])
    if part=="supplement"{bib([References],12pt,15.6pt)}
  }
  if part=="preview"{
    if not meta.is_blind and has(s("author-contributions")){block([Individual declarations are supplied separately.])}
    if has(s("ai-declaration")){pagebreak(weak:true);sec("ai-declaration",[Declaration on the Use of Artificial Intelligence Tools/Services])}
    if not meta.is_blind and ("cover-letter","cover-originality","cover-author-approval","cover-incentives","cover-funding","cover-ethics-date","cover-nonplagiarism","cover-trial").any(k=>has(s(k))){pagebreak(weak:true);cover()}
    if not meta.is_blind and has(s("reviewer-response")){pagebreak(weak:true);sec("reviewer-response",[Response to reviewers])}
  }
}
