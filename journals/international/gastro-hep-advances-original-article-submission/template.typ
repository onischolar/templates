#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","competing-interests","funding","author-contributions","ethics-statement","consent","trial-registration","ai-declaration","ai-research","reporting-guidelines","reporting-checklist") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title: if has(meta.title) { meta.title } else { "Manuscript" }, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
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
    let val=g("correspondence")
    if has(val){block(width:100%,val)}
    if has(s("contact-details")){s("contact-details");parbreak()}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if has(g("short_title")){block(width:100%,[Short title: #g("short_title")])}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    if has(g("author_positions")){block(width:100%,g("author_positions"))}
  }
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:20pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(size:11pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption: set text(size:9pt)
  show table: set text(size:9pt)
  show table.cell: set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  let source-art(content) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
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
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let render-appendix() = {
      if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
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
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  if part in ("figures","tables","captions"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    for content in (s("body"),s("tables"),s("figures"),render-appendix()){
      source-art(content)
    }
    if part=="captions"{sec("figure-legends",[Figure captions])}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    return
  }
  let cover()=if not meta.is_blind {
    author-front()
    sec("cover-letter",[Cover letter])
  }
  if part=="cover-letter"{cover();return}
  if part=="reporting-checklist"{sec("reporting-checklist",[Reporting checklist]);return}
  if part=="reporting-flow-diagram"{s("reporting-flow-diagram");return}
  let competing()=if has(s("competing-interests")){sec("competing-interests",[Declaration of competing interest])}else if not meta.is_blind{heading(numbering:none,outlined:false,[Declaration of competing interest]);if g("conflict_none",d:false){[The authors declare no competing interests.]}}
  let front-field(k,label)=if has(s(k)){block(width:100%,[#strong(label) #s(k)])}
  let title-front()={
    author-front()
    if not meta.is_blind{front-field("funding",[Funding:])}
    front-field("abbreviations",[Abbreviations:]);contact()
    if not meta.is_blind and has(g("correspondence_phone")){block(width:100%,[Telephone: #g("correspondence_phone")])}
    if not meta.is_blind{if has(s("competing-interests")){front-field("competing-interests",[Disclosures:])}else if g("conflict_none",d:false){[Disclosures: The authors declare no competing interests.]}
      for (k,label) in (("transcript-profiling",[Transcript profiling:]),("writing-assistance",[Writing assistance:]),("data-availability",[Data transparency statement:]),("reporting-guidelines",[Reporting guidelines:]),("ethics-statement",[Ethical statement:]),("author-contributions",[Author contributions:])){front-field(k,label)}}
  }
  if part=="title-page"{title-front();return}
  if part=="declaration"{author-front();competing();return}
  if part in ("preview","main"){
    show figure.where(kind:image):f=>context{
      if part=="main" and g("submission_stage",d:"initial")=="revision"{
        let p=oni-parts(f)
        block(width:100%,breakable:true,{
          if p!=none{block(width:100%,sticky:true,p.captions);if p.note!=none{p.note};p.footnotes}
          else if f.caption!=none{block(width:100%,sticky:true,f.caption)}
          text(style:"italic",[Figure supplied as a separate artwork file.])
        })
      }else{f}
    }
    show figure.where(kind:table):f=>context{
      if part=="main" and g("submission_stage",d:"initial")=="revision"{
        let p=oni-parts(f)
        if p!=none{p.captions}else if f.caption!=none{f.caption}
        [Table supplied as a separate editable file.]
      }else{f}
    }
    show table:t=>if part=="main" and g("submission_stage",d:"initial")=="revision"{[Table supplied as a separate editable file.]}else{t}
    title-front()
    pagebreak(weak:true)
    if has(s("abstract")) or ("abstract-background","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))){
      heading(numbering:none,outlined:false,level:1,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in (("abstract-background",[Background and Aims:]),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-conclusions",[Conclusion:])){if has(s(k)){[#strong(label) #s(k)];parbreak()}}
    }
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if has(g("word_count")){block(width:100%,text(size:10pt,[Word count: #g("word_count")]))}
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    let ethics()={
      if meta.is_blind and has(s("ethics-statement")){heading(level:2,numbering:none,[Ethics approval]);s("ethics-statement")}
      if has(s("consent")){heading(level:2,numbering:none,[Consent]);s("consent")}
      if has(s("trial-registration")){heading(level:2,numbering:none,[Registration]);s("trial-registration")}
      if has(s("ai-research")){heading(level:2,numbering:none,[Use of AI in research]);s("ai-research")}
    }
    if method!=none{
      let next=nodes.slice(method+1).position(e=>e.func()==heading and e.depth==1)
      let stop=if next==none{nodes.len()}else{method+1+next}
      nodes.slice(0,stop).join();ethics();nodes.slice(stop).join()
    }else{nodes.join();if ("ethics-statement","consent","trial-registration","ai-research").any(k=>has(s(k))){heading(numbering:none,[Materials and Methods]);ethics()}}
    if meta.is_blind{sec("funding",[Funding]);competing();sec("data-availability",[Data transparency statement]);sec("reporting-guidelines",[Reporting guidelines])}
    sec("tables",[Tables]);sec("figures",[Figures]);render-appendix()
    if not meta.is_blind{sec("acknowledgements",[Acknowledgements])}
    sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process])
    bib([References],11pt,14.3pt)
    if part=="main" and has(s("figure-legends")){sec("figure-legends",[Figure captions])}
    if part == "main" {
      if has(s("reporting-checklist")){[Reporting checklist is supplied separately.]}
      if has(s("reporting-flow-diagram")){[Reporting flow diagram is supplied separately.]}
      if not meta.is_blind and (has(s("cover-letter"))){block(width:100%,[The cover letter is submitted separately.])}
      if has(s("graphical-abstract")) {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [The graphical abstract is supplied in a separate file.]))
      }
      if has(s("supplementary")) {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supplementary material is supplied in a separate file.]))
      }
    }
  }
  if part=="preview" and not meta.is_blind and (has(s("cover-letter"))){pagebreak(weak:true);cover()}
  if part=="preview" and has(s("reporting-checklist")){pagebreak(weak:true);sec("reporting-checklist",[Reporting checklist])}
  if part=="preview" and has(s("reporting-flow-diagram")){pagebreak(weak:true);sec("reporting-flow-diagram",[Reporting flow diagram])}
  if part=="graphical-abstract" {
    set page(width:5in,height:auto,margin:0pt,numbering:none)
    show figure:it=>it.body
    s("graphical-abstract")
  }else if part=="preview" and has(s("graphical-abstract")){
    pagebreak(weak:true)
    sec("graphical-abstract",[Graphical abstract])
  }
  if part=="supplement" or (part=="preview" and has(s("supplementary"))) {
    if part=="preview"{pagebreak(weak:true)}
    sec("supplementary",[Supplementary material])
    if part=="supplement" and has(s("supplementary")) {bib([References],11pt,14.3pt)}
  }
  if part=="preview" and has(s("figure-legends")) {
    pagebreak(weak:true)
    sec("figure-legends",[Figure captions])
  }
}
