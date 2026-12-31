#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","ethics-statement","funding","consent","consent-publication","trial-registration","ai-declaration","competing-interests") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title: if has(meta.title) { meta.title } else { "Manuscript" }, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")))
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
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
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("equal_contribution",default:false){super("*")}#if x in author-notes{footnote(x.note)}#if has(x.at("present_address",default:"")){if x in author-notes{super(",")};footnote([Present address: #x.present_address])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(str(i+1)) #u.name]))}
      if a.any(x=>x.at("equal_contribution",default:false)){block([#text("*") These authors contributed equally to this work.])}
    }
    contact()
    if has(g("short_title")){block([#strong[Running title:] #g("short_title")])}
    if has(g("word_count")){block([#strong[Word count:] #g("word_count")])}
  }
  set page(width:210mm,height:280mm,margin:(left:27.5mm,right:15mm,top:27.5mm,bottom:22.5mm),numbering:"1",number-align:center)
  set text(font:latin-serif,hyphenate:false,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:if g("line_numbers",d:true){"1"}else{none},numbering-scope:"document")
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
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=alt-plain(title){v}else{none})
  let source-art(content, main:false, tables:true) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      if f.kind==table and not tables{f;return}
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,alt:actual-alt(p.body,p.title).filter(has).dedup(),title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if main{block(width:100%,above:6pt,below:6pt,[Insert #f.supplement #n here.])}
      }
    }
    show table:t=>if not tables{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,alt:(),title:none,note:none,translated:none,footnotes:[]))<export-art>#if main{block(above:6pt,below:6pt)[An unnumbered table is presented at the end of the manuscript.]}])}
    if main{content}else{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body,after:[])=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=str(counter("export-table-note").get().first())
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
    oni-figure-layout(p)
    if p.kind==image{let alts=actual-alt(p.body,p.title).filter(has).dedup();block([Alt text: #if alts.len()>0{alts.join("; ")}else{[Describe the essential visual information before submission.]}])}
  })
  let separate-art(kind, legends:false,print-caption:true)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      let captions={if caption!=none{block(width:100%,above:6pt,caption)};if x.translated!=none{block(x.translated)}}
      if not legends and kind==table{
        if caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
        if x.translated!=none{block(width:100%,below:4pt,x.translated)}
        counter(footnote).update(0)
        x.body
      }else{
        table-body({if not legends{align(center,x.body)};if print-caption{captions};if x.note!=none{block(x.note)};if kind==image{block([Alt text: #if x.alt.len()>0{x.alt.join("; ")}else{[Describe the essential visual information before submission.] }])}})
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
    if part=="captions"{sec("figure-legends",[Figure captions])}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    return
  }
  let competing()={
    if has(s("competing-interests")) or g("conflict_status")=="none"{heading(numbering:none)[Competing interests]}
    if has(s("competing-interests")){s("competing-interests")}else if g("conflict_status")=="none"{[The authors report no conflict of interest.]}
  }
  let abstract-block()={
    if has(s("abstract")) or ("abstract-background","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))){
      heading(numbering:none)[Abstract]
      s("abstract")
      for (k,label) in (("abstract-background","Background"),("abstract-methods",g("abstract_method",d:"Materials and methods")),("abstract-results","Results"),("abstract-conclusions","Conclusions")){
        if has(s(k)){block([#strong[#label:] #s(k)])}
      }
    }
  }
  let cover()=if not meta.is_blind{
    s("cover-letterhead")
    sec("cover-letter",[Cover letter])
    contact()
    sec("data-verification",[Data access and verification])
    sec("suggested-reviewers",[Suggested reviewers])
    competing()
    s("cover-signature")
  }
  if part=="cover"{cover();return}
  if part=="response"{if not meta.is_blind{sec("reviewer-response",[Response to reviewers])};return}
  if part=="title-page"{author-front();competing();return}
  if part=="slovenian-abstract"{if has(g("title_sl")){block(strong(g("title_sl")))};sec("slovenian-abstract",[Povzetek]);return}
  if part in ("preview","main"){
    author-front()
    competing()
    if has(meta.title) and (has(s("abstract")) or has(s("abstract-background"))){pagebreak(weak:true)}
    abstract-block()
    if meta.keywords_list.len()>0{block([#strong[Key words:] #meta.keywords_list.join("; ")])}
    if has(s("body")) and (has(s("abstract")) or has(s("abstract-background")) or has(meta.title)){pagebreak(weak:true)}
    let body-content()={
      let pieces=s("body").at("children",default:(s("body"),))
      let at=pieces.position(h=>h.func()==heading and h.depth==1 and h.body in ([Methods],[Material and Methods],[Materials and Methods],[Materials and methods],[Patients and Methods],[Patients and methods]))
      let cut=if at==none{pieces.len()}else{range(at+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)}
      let split=if cut==none{pieces.len()}else{cut}
      for (i,p) in pieces.enumerate(){
        if i==split{sec("ethics-statement",[Ethics approval]);sec("consent",[Informed consent]);sec("trial-registration",[Trial registration])}
        if i>0 and p.func()==heading and p.depth==1{pagebreak(weak:true)}
        p
      }
      if split==pieces.len(){sec("ethics-statement",[Ethics approval]);sec("consent",[Informed consent]);sec("trial-registration",[Trial registration])}
    }
    if part=="main"{source-art(body-content(),main:true,tables:false)}else{body-content()}
    if part=="main"{source-art({s("tables");s("figures")},main:true,tables:false)}else{sec("tables",[Tables]);sec("figures",[Figures])}
    if not meta.is_blind{sec("acknowledgements",[Acknowledgments]);sec("author-contributions",[Author contributions])}
    sec("funding",[Funding])
    sec("data-availability",[Data availability])
    sec("consent-publication",[Consent for publication])
    sec("ai-declaration",[Statement on the Use of AI and AI-Assisted Technologies in the Writing Process])
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true)}
    bib([References],12pt,15.6pt)
    render-appendix()
    if part=="main"{
      context if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none)[Figure list];separate-art(image,legends:true);s("figure-legends")}
    }else{sec("figure-legends",[Figure legends])}
    if has(s("supplement-summary")){sec("supplement-summary",[Supplementary information])}
    if part=="main" and has(s("supplementary")){block([Supplementary information is supplied separately.])}
    if part=="main" and (has(g("title_sl")) or has(s("slovenian-abstract"))){block([The Slovenian title and abstract are supplied in a separate file.])}
  }
  if part=="supplement" or (part=="preview" and has(s("supplementary"))){
    if part=="preview"{pagebreak(weak:true)}
    sec("supplementary",[Supplementary information])
    if part=="supplement"{bib([References],12pt,15.6pt)}
  }
  if part=="preview"{
    if has(g("title_sl")) or has(s("slovenian-abstract")){pagebreak(weak:true);block(strong(g("title_sl")));sec("slovenian-abstract",[Povzetek])}
    if not meta.is_blind and ("cover-letter","cover-letterhead","cover-signature","data-verification").any(k=>has(s(k))){pagebreak(weak:true);cover()}
    if not meta.is_blind and has(s("reviewer-response")){pagebreak(weak:true);sec("reviewer-response",[Response to reviewers])}
  }
}
