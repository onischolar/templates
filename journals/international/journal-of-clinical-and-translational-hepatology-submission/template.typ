#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","ethics-statement","funding","ai-declaration","competing-interests") {k+"-blind"} else {k}, default: [])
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
      if has(x.at("orcid",default:"")){block([#x.name: ORCID #x.orcid])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    block(g("article_type",d:"Original Article"))
    if has(meta.title){block(width:100%,below:6pt,text(weight:"bold",size:14pt,meta.title))}
    if has(g("running_title")){block([Short title: #g("running_title")])}
    if a.len()>0{
      block(width:100%,below:8pt,text(size:11pt,weight:"bold",a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x.at("equal_contribution",default:false){super("†")}#if x in author-notes{footnote(x.note)}#if has(x.at("present_address",default:"")){if x in author-notes{super(",")};footnote([Present address: #x.present_address])} ]).join(", ")))
      if a.any(x=>x.at("equal_contribution",default:false)){block([† These authors contributed equally.])}
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(str(i+1)) #u.name]))}
    }
    contact()
    if not meta.is_blind{for (k,l) in (("correspondence_phone",[Telephone]),("correspondence_fax",[Fax])){if has(g(k)){block([#l: #g(k)])}}}
  }
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:("Times New Roman",)+latin-serif,hyphenate:false,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:15.6pt,spacing:15.6pt,justify:true,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:15.6pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic",weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:"normal")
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
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:true)
  show selector(raw).or(figure).or(footnote.entry):set par.line(numbering:none)
  let source-art(content, main:false, tables:true) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      if f.kind==table and not tables{f;return}
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if main{block(width:100%,above:6pt,below:6pt,if n==none{[An item is supplied separately.]}else if f.kind==table{[#f.supplement #n appears after the references.]}else{if g("figure_placement",d:"tail")=="tail"{[#f.supplement #n appears after the references.]}else{[#f.supplement #n is supplied as a separate file.]}})}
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
  let symbols=range(26).map(i=>numbering("a",i+1))
  let sym(n)=symbols.at(calc.rem(n - 1,symbols.len())) * (calc.floor((n - 1)/symbols.len()) + 1)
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
      x.footnotes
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
            show heading.where(level:1): h=>block(width:100%,above:15.6pt,below:8pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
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
  if part=="figures"{
    set page(numbering:none)
    set footnote.entry(separator:none)
    source-art(s("body"))
    source-art(s("tables"))
    source-art(s("figures"))
    separate-art(image)
    return
  }
  let ga()={
    set page(width:17.6cm,height:13.2cm,margin:0pt,numbering:none)
    set par.line(numbering:none)
    show figure:it=>it.body
    show image:set image(width:17.6cm,height:13.2cm,fit:"contain")
    align(center+horizon,s("graphical-abstract"))
  }
  let cover()=if not meta.is_blind{
    sec("cover-letter",[Cover letter])
    sec("suggested-reviewers",[Suggested reviewers])
    sec("excluded-reviewers",[Excluded reviewers])
  }
  let images-only()=context{
    for x in query(<export-art>).map(m=>m.value).filter(x=>x.kind==image){
      pagebreak(weak:true)
      if x.n!=none{block([#x.supplement #x.n.])}
      align(center,x.body)
    }
  }
  if part=="graphical-abstract"{ga();return}
  if part=="cover"{cover();return}
  if part=="response"{if not meta.is_blind{sec("response-letter",[Response letter])};return}
  if part=="title-page"{author-front();return}
  if part in ("preview","main"){
    author-front()
    pagebreak(weak:true)
    let standard=g("abstract_format",d:"structured")=="standard" or g("article_type")=="Review"
    let first=if g("article_type")=="Systematic Review and Meta-analysis"{[Background and Objectives]}else{[Background and Aims]}
    let fields=(("abstract-background",first),("abstract-methods",[Methods]),("abstract-key-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or fields.any(x=>has(s(x.first()))){
      heading(numbering:none)[Abstract]
      for (k,l) in fields{
        if has(s(k)){if standard{s(k);parbreak()}else{block(width:100%,[#strong(l): #s(k)])}}
      }
      if has(s("abstract")){s("abstract")}
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.map(k=>lower(k)).join("; ")])}
    if has(s("graphical-abstract")){if part=="main"{block([The graphical abstract is supplied separately.])}else{sec("graphical-abstract",[Graphical abstract])}}
    let body-content()={
      let body=s("body")
      if has(g("reporting_guideline")){
        let pieces=body.at("children",default:(body,))
        let at=pieces.position(h=>h.func()==heading and h.depth==1 and h.body in ([Methods],[Method],[Materials and Methods],[Material and Methods],[Materials and methods]))
        let cut=if at==none{pieces.len()}else{range(at+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)}
        let split=if cut==none{pieces.len()}else{cut}
        pieces.slice(0,split).join()
        block([Reporting guideline: #g("reporting_guideline")])
        pieces.slice(split).join()
      }else{body}
    }
    source-art(body-content(),main:true)
    source-art({s("tables");s("figures")},main:true)
    heading(numbering:none)[Declarations]
    if not meta.is_blind{sec("acknowledgements",[Acknowledgments])}
    if has(s("funding")){sec("funding",[Funding])}else if g("funding_status")=="none"{heading(numbering:none)[Funding];[No funding was received.]}
    heading(numbering:none)[Conflict of interest]
    if has(s("competing-interests")){s("competing-interests")}else if g("conflict_status")=="none"{[The authors have no conflict of interests related to this publication.]}
    if not meta.is_blind{sec("author-contributions",[Author contributions])}
    sec("ethics-statement",[Ethical statement])
    if has(s("data-availability")){sec("data-availability",[Data sharing statement])}else if g("data_status")=="none"{heading(numbering:none)[Data sharing statement];[No additional data are available.]}
    sec("ai-declaration",[Declaration of AI use])
    bib([References],12pt,15.6pt)
    context if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none)[Figure legends];separate-art(image,legends:true);s("figure-legends")
    }
    context if query(<export-art>).any(x=>x.value.kind==table){
      pagebreak(weak:true);separate-art(table)
    }
    if part=="preview" or g("figure_placement",d:"tail")=="tail"{images-only()}
    if has(s("appendix")) or has(s("supplementary")) or has(s("reporting-checklist")){
      if part=="main"{block([Supplementary material and reporting checklist are supplied separately.])}
      else{pagebreak(weak:true);render-appendix();sec("supplementary",[Supplementary material]);sec("reporting-checklist",[Reporting checklist])}
    }
    if part=="preview" and not meta.is_blind{
      if has(s("cover-letter")) or has(s("suggested-reviewers")) or has(s("excluded-reviewers")){pagebreak(weak:true);cover()}
      if has(s("response-letter")){pagebreak(weak:true);sec("response-letter",[Response letter])}
    }
  }
  if part=="supplement"{render-appendix();sec("supplementary",[Supplementary material]);sec("reporting-checklist",[Reporting checklist])}
}
