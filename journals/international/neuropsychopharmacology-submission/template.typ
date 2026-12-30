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
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x.at("equal_contribution",default:false){super("†")}#if x in author-notes{footnote(x.note)}#if has(x.at("present_address",default:"")){if x in author-notes{super(",")};footnote([Present address: #x.present_address])}]).join(", "))
      if a.any(x=>x.at("equal_contribution",default:false)){block([† These authors contributed equally.])}
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
    if not meta.is_blind and has(s("consortium")){block([#strong[Collaborative author group:] #s("consortium")])}
  }
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center)
  set text(font:("Times New Roman",)+latin-serif,hyphenate:false,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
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
  show footnote.entry: set par(first-line-indent:0pt,leading:3pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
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
            show heading.where(level:1): h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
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
    heading(numbering:none)[Competing interests]
    if has(s("competing-interests")){s("competing-interests")}else if g("conflict_status")=="none"{[The authors have nothing to disclose.]}
  }
  let ga()=if has(s("graphical-abstract")) or has(s("graphical-summary")){
    heading(numbering:none)[Graphical abstract]
    {
      show image:set image(width:13cm,fit:"contain")
      set figure(numbering:none)
      align(center,s("graphical-abstract"))
    }
    s("graphical-summary")
  }
  if part=="cover"{if not meta.is_blind{sec("cover-letter",[Cover letter])};return}
  if part=="response"{if not meta.is_blind{sec("reviewer-response",[Rebuttal letter])};return}
  if part=="title-page"{author-front();return}
  if part=="graphical-abstract"{ga();return}
  if part=="checklist"{sec("reporting-checklist",[Reporting checklist]);return}
  if part in ("preview","main"){
    author-front()
    if has(meta.title){pagebreak(weak:true)}
    sec("abstract",[Abstract])
    let reg=g(if meta.is_blind{"trial_registration_blind"}else{"trial_registration"})
    if has(reg){block([Trial registration: #reg])}
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if has(s("abstract")){pagebreak(weak:true)}
    let body-content()={
      let pieces=s("body").at("children",default:(s("body"),))
      let at=pieces.position(h=>h.func()==heading and h.depth==1 and h.body in ([Methods],[Material and Methods],[Materials and Methods],[Materials and methods],[Subjects and Methods],[Subjects and methods]))
      let cut=if at==none{pieces.len()}else{range(at+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)}
      let split=if cut==none{pieces.len()}else{cut}
      pieces.slice(0,split).join()
      if has(s("ethics-statement")){heading(level:if at==none{1}else{2},numbering:none)[Ethics statement];s("ethics-statement")}
      pieces.slice(split).join()
    }
    let tail=g("table_placement",d:"inline")=="tail"
    if part=="main"{source-art(body-content(),main:true,tables:tail)}else{body-content()}
    heading(numbering:none)[Data Availability Statement]
    s("data-availability")
    if part=="main" and tail{source-art(s("tables"),main:true)}else{sec("tables",[Tables])}
    if part=="main"{source-art(s("figures"),main:true)}
    sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process])
    if has(s("supplement-summary")){sec("supplement-summary",[Supplementary material captions])}
    if part=="main" and (has(s("supplementary")) or has(s("reporting-checklist"))){block([Supplementary material is supplied separately.])}
    bib([References],12pt,8.7pt)
    if not meta.is_blind{
      sec("acknowledgements",[Acknowledgments])
      heading(numbering:none)[Author Contributions]
      if has(s("author-contributions")){s("author-contributions");parbreak()}
      s("credit")
    }
    heading(numbering:none)[Funding]
    if has(s("funding")){s("funding")}else if g("funding_status")=="none"{[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]}
    competing()
    if not meta.is_blind{sec("consortia-members",[Collaborative author group members])}
    if part=="main"{source-art(render-appendix(),main:true,tables:tail)}else{render-appendix()}
    if part=="main"{
      context if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none)[Figure legends];separate-art(image,legends:true);s("figure-legends")}
      if tail{context if query(<export-art>).any(x=>x.value.kind==table){pagebreak(weak:true);separate-art(table)}}
      if has(s("graphical-abstract")) or has(s("graphical-summary")){block([The graphical abstract is supplied separately.])}
    }else{sec("figure-legends",[Figure legends]);sec("figures",[Figures])}
  }
  if part=="supplement" or (part=="preview" and (has(s("supplementary")) or has(s("reporting-checklist")))){
    if part=="preview"{pagebreak(weak:true)}
    sec("supplementary",[Supplementary material])
    if part=="preview"{sec("reporting-checklist",[Reporting checklist])}
    if part=="supplement"{bib([References],12pt,8.7pt)}
  }
  if part=="preview"{
    if has(s("graphical-abstract")) or has(s("graphical-summary")){pagebreak(weak:true);ga()}
    if not meta.is_blind and has(s("cover-letter")){pagebreak(weak:true);sec("cover-letter",[Cover letter])}
    if not meta.is_blind and has(s("reviewer-response")){pagebreak(weak:true);sec("reviewer-response",[Response to reviewers])}
  }
}
