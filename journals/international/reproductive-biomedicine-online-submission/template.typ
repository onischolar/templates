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
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,[#text(weight:"bold",size:16pt,meta.title)#if has(s("abbreviations")){footnote([Abbreviations: #s("abbreviations")])}])}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("equal_contribution",default:false){super("*")}#if has(x.at("note",default:"")){footnote(x.note)}#if has(x.at("present_address",default:"")){if has(x.at("note",default:"")){super(",")};footnote([Present address: #x.present_address])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
      if a.any(x=>x.at("equal_contribution",default:false)){block([#text("*") These authors contributed equally to this work.])}
    }
    contact()
    if not meta.is_blind and has(g("consortium_name")){block([Collaborative author group: #g("consortium_name")])}
  }
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center)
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
  show footnote.entry: set text(size:12pt,top-edge:.85em,bottom-edge:-.15em)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(stroke:(_,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none},inset:(x:4pt,y:4pt))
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
      show heading:set heading(bookmarked:false,outlined:false)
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
    }else{table-body(oni-figure-layout(p))}
  })
  let separate-art(kind, legends:false, items: none)=context {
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
  let supp()={
    if has(s("supplementary")){sec("supplementary",[Supplementary information])}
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
    if part=="figures" and not meta.is_blind and has(s("lead-author-photo")){pagebreak(weak:true);set figure(numbering:none);s("lead-author-photo")}
    return
  }
  let competing()={
    if has(s("competing-interests")) or g("conflict_status")=="none"{heading(numbering:none)[Declaration of competing interests]}
    if has(s("competing-interests")){s("competing-interests")}else if g("conflict_status")=="none"{[The authors declare no competing interests.]}
  }
  if part=="cover"{if not meta.is_blind{sec("cover-letter",[Cover letter]);contact()};return}
  if part=="response"{if not meta.is_blind{sec("reviewer-response",[Response to reviewers])};return}
  if part=="title-page"{author-front();return}
  let proposal()={if not meta.is_blind{author-front();for (k,l) in (("proposal-eligibility",[Authors and eligibility]),("proposal-rationale",[Rationale]),("proposal-methodology",[Methodology]),("proposal-findings",[Findings]),("proposal-impacts",[Impacts]),("proposal-conflicts",[Declaration of interest]),("proposal-timing",[Expected timing])){sec(k,l)}}}
  let has-proposal=("proposal-eligibility","proposal-rationale","proposal-methodology","proposal-findings","proposal-impacts","proposal-conflicts","proposal-timing").any(k=>has(s(k)))
  let portrait()={if not meta.is_blind{set figure(numbering:none);s("lead-author-photo")}}
  let graphic()={set figure(numbering:none);s("graphical-abstract")}
  if part=="review-proposal"{proposal();return}
  if part=="lead-author-portrait"{portrait();return}
  if part=="graphical-abstract"{set page(width:15cm,height:auto,margin:1cm,numbering:none);graphic();return}
  if part=="highlights"{sec("highlights",[Highlights]);return}
  if part=="editor-comments"{if not meta.is_blind{sec("editor-comments",[Comments to the Editor]);sec("reviewer-suggestions",[Suggested reviewers])};return}
  if part=="declaration"{if not meta.is_blind{block(text(size:16pt,weight:"bold",meta.title));block(a.map(x=>x.name).join(", "));competing()};return}
  if part in ("preview","main"){
    author-front()
    pagebreak(weak:true)
    let question=(s("abstract-research-question"),s("abstract-background"),s("abstract-objective")).filter(has).join([ ])
    let design=(s("abstract-design"),s("abstract-methods")).filter(has).join([ ])
    let aps=((question,[Research question]),(design,[Design]),(s("abstract-results"),[Results]),(s("abstract-conclusions"),[Conclusions]))
    if has(s("abstract")) or aps.any(x=>has(x.first())){
      heading(numbering:none,outlined:false,level:1)[Abstract]
      if g("article_type",d:"original") in ("original","short"){
        s("abstract")
        for (value,label) in aps{if has(value){block(width:100%,[#strong(label): #value])}}
      }else{
        show parbreak:[ ]
        (s("abstract"),..aps.map(x=>x.first())).filter(has).join([ ])
      }
    }
    if has(s("trial-registration")){block([#strong[Trial registration:] #s("trial-registration")])}
    if has(s("key-message")){block([*Key message:* #s("key-message")])}
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
    pagebreak(weak:true)
    let body-content()={
      let pieces=s("body").at("children",default:(s("body"),))
      let at=pieces.position(h=>h.func()==heading and h.depth==1 and h.body in ([Methods],[Material and Methods],[Materials and Methods],[Materials and methods],[Subjects and Methods],[Subjects and methods]))
      let cut=if at==none{pieces.len()}else{range(at+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)}
      let split=if cut==none{pieces.len()}else{cut}
      pieces.slice(0,split).join()
      sec("ethics-statement",[Ethics statement])
      sec("consent",[Consent])
      pieces.slice(split).join()
    }
    if part=="main"{source-art(body-content(),main:true);source-art({s("tables");s("figures")},main:true);source-art(render-appendix(),main:true)}else{body-content();sec("tables",[Tables]);sec("figures",[Figures]);render-appendix()}
    if has(s("funding")){sec("funding",[Funding])}else if g("funding_status")=="none"{block([This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.])}
    sec("data-availability",[Data availability])
    if not meta.is_blind{sec("author-contributions",[CRediT authorship contribution statement])}
    competing()
    if part=="main" and has(s("supplementary")){block([Supplementary information is supplied separately.])}
    if part=="main" and has(s("highlights")){block([Highlights are supplied separately.])}
    sec("supplement-summary",[Supplementary information])
    sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process])
    if not meta.is_blind and (has(s("acknowledgements")) or has(s("consortium-members"))){heading(numbering:none)[Acknowledgements];s("acknowledgements");s("consortium-members")}
    bib([References],12pt,15.6pt)
    if part=="main"{
      context {let images=query(<export-art>).map(m=>m.value).filter(x=>x.kind==image);if images.len()>0 or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none)[Figure legends];separate-art(image,legends:true,items:images);s("figure-legends")}}
    }else{sec("figure-legends",[Figure legends])}
    if part=="main"{context if query(<export-art>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none)[Tables];separate-art(table)}}
    if not meta.is_blind and has(s("lead-author-biography")){heading(numbering:none)[Lead author biography];if has(g("lead_author_name")){strong(g("lead_author_name"));parbreak()};s("lead-author-biography")}
    if not meta.is_blind and has(s("lead-author-photo")){if part=="preview"{portrait()}else{block([Lead author portrait accompanies the separately supplied figures.])}}
    if part=="main" and has(s("graphical-abstract")){block([Graphical abstract is supplied separately.])}
    if part=="main" and not meta.is_blind and has-proposal{block([Review proposal is supplied separately.])}
    if part=="main" and not meta.is_blind and (has(s("editor-comments")) or has(s("reviewer-suggestions"))){block([Comments to the Editor and reviewer suggestions are supplied separately.])}
    if part=="main" and not meta.is_blind and has(s("cover-letter")){block([The cover letter is supplied separately.])}
    if part=="main" and not meta.is_blind and has(s("reviewer-response")){block([The response to reviewers is supplied separately.])}
  }
  if part=="supplement" or (part=="preview" and has(s("supplementary"))){
    if part=="preview"{pagebreak(weak:true)}
    supp()
    if part=="supplement"{bib([References],12pt,15.6pt)}
  }
  if part=="preview"{
    if has(s("highlights")){pagebreak(weak:true);sec("highlights",[Highlights])}
    if has(s("graphical-abstract")){pagebreak(weak:true);heading[Graphical abstract];graphic()}
    if not meta.is_blind and has-proposal{pagebreak(weak:true);heading[Review proposal];proposal()}
    if not meta.is_blind and (has(s("editor-comments")) or has(s("reviewer-suggestions"))){pagebreak(weak:true);sec("editor-comments",[Comments to the Editor]);sec("reviewer-suggestions",[Suggested reviewers])}
    if not meta.is_blind and has(s("cover-letter")){pagebreak(weak:true);sec("cover-letter",[Cover letter])}
    if not meta.is_blind and has(s("reviewer-response")){pagebreak(weak:true);sec("reviewer-response",[Response to reviewers])}
  }
}
