#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("data-availability","ethics-statement","competing-interests","consent-participate","funding","acknowledgements","author-contributions") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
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
      if g("include_orcid",d:false) and has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(x.at("degree",default:"")){[, #x.degree]}#if has(x.at("position",default:"")){[, #x.position]}#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#if has(x.at("note",default:"")){x.note}#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
  }
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:true) and g("document_part",d:"main")=="main"
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:14pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)

  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  // Collect original numbered figures and raw tables only in the separate export.
  let source-art(content, main:false, eaddenda:false) = {

    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes,eaddenda:eaddenda))<export-art>])
      if main and not eaddenda{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[appears after the references.]}else{[is supplied separately.] }])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[],eaddenda:eaddenda))<export-art> #if main and not eaddenda{block([Table appears after the references.])}])
    if main{content}else{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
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
  let separate-art(kind, legends:false, tail:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind and not x.eaddenda)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and (i>0 or tail){pagebreak(weak:true)}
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
          let letter=str(i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:14pt,below:8.7pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  let title-line()=if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
  let disclosures()={
    if has(s("competing-interests")){sec("competing-interests",[Disclosure of Interests])}
    else if not meta.is_blind and g("conflict_status",d:"unspecified")=="none"{block([*Disclosure of Interests:* None declared.])}
    else if meta.is_blind{heading(numbering:none)[Disclosure of Interests];[Withheld for anonymous review.]}
    else{heading(numbering:none)[Disclosure of Interests]}
  }
  let title-page()={
    author-front()
    if not meta.is_blind{
      if has(g("word_count")){block([Main text word count: #g("word_count")])}
      sec("ethics-statement",[Ethics approval]);sec("consent-participate",[Informed consent]);disclosures()
    }
  }
  let manuscript-body()={
    set heading(numbering:"1.1")
    let body=s("body")
    let nodes=body.at("children",default:(body,))
    let intro=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body))=="introduction")
    let methods=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)).contains("method"))
    let intro-end=if intro==none{if methods==none{0}else{methods}}else{range(intro+1,nodes.len()).find(i=>nodes.at(i).func()==heading and nodes.at(i).depth==1)}
    let iend=if intro-end==none{nodes.len()}else{intro-end}
    let mend=if methods==none{nodes.len()}else{range(methods+1,nodes.len()).find(i=>nodes.at(i).func()==heading and nodes.at(i).depth==1)}
    let mstop=if mend==none{nodes.len()}else{mend}
    let fields=(("patients",[Patients],("patients",)),("procedures",[Methods],("methods","procedures")),("assessment",[Methods of assessment],("methods of assessment","assessment")),("statistical-analysis",[Statistical analysis],("statistical analysis","statistical analyses")))
    let q()={if has(s("research-questions")){s("research-questions");parbreak()};if has(s("research-hypothesis")){s("research-hypothesis");parbreak()}}
    let pos(fields)=nodes.position(e=>e.func()==heading and e.depth==2 and lower(number-text(e.body)) in fields.last())
    let missing()={for f in fields{if has(s(f.first())) and pos(f)==none{heading(level:2,f.at(1));s(f.first());parbreak()}}}
    let has-med=fields.any(f=>has(s(f.first())))
    for (i,e) in nodes.enumerate(){
      if i==iend{if intro==none and (has(s("research-questions")) or has(s("research-hypothesis"))){heading[Introduction]};q()}
      if i==mstop and methods!=none{missing()}
      e
      for f in fields{if has(s(f.first())) and pos(f)==i{s(f.first());parbreak()}}
    }
    if iend==nodes.len(){if intro==none and (has(s("research-questions")) or has(s("research-hypothesis"))){heading[Introduction]};q()}
    if mstop==nodes.len(){if methods==none and has-med{heading[Patients and Methods]};missing()}
    if has(s("conclusions")){parbreak();s("conclusions")}
  }
  if part in ("figures","tables","captions","supplement"){
    set footnote.entry(separator:none)
    source-art(manuscript-body())
    source-art(s("tables"))
    source-art(s("figures"))
    if part=="supplement"{
      render-appendix()
      sec("supplementary",[Supporting information])
      bib([References],12pt,15.6pt)
    }else{
      if part=="captions"{sec("figure-legends",[Figure captions])}
      separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    }
    return
  }
  if part=="title-page"{title-page();return}
  if part=="conflict"{title-page();return}
  if part=="highlights"{sec("highlights",[Highlights]);return}
  if part=="reporting-checklist"{sec("reporting-checklist",[Reporting checklist]);return}
  if part=="graphical-abstract"{show figure:it=>it.body;s("graphical-abstract");return}
  if part=="preview"{title-page();pagebreak(weak:true);title-line()}else{if meta.is_blind{title-line()}else{author-front()}}

  {
    set par(leading:15.6pt,spacing:15.6pt,justify:false)
    let ab=(("abstract-background",[Background]),("abstract-hypothesis",[Hypothesis]),("abstract-patients-methods",[Patients and Methods]),("abstract-results",[Results]),("abstract-discussion",[Discussion]))
    if has(s("abstract")) or ab.any(x=>has(s(x.first()))) or has(g("trial_registration")) or has(g("level_of_evidence")) or has(s("abbreviations")){
      heading(numbering:none,outlined:false)[Abstract]
      for (k,label) in ab{if has(s(k)){block(width:100%,[#strong(label): #s(k)])}}
      if has(s("abstract")){s("abstract")}
      if has(g("trial_registration")){block([*Trial registration:* #g("trial_registration")])}
      if has(g("level_of_evidence")){block([*Level of Evidence:* #g("level_of_evidence")])}
      if has(s("abbreviations")){[Abbreviations#footnote(s("abbreviations"))]}
    }
  }
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  if has(s("body")){pagebreak(weak:true)}
  source-art({manuscript-body();s("tables");s("figures")},main:true)
  if part=="main"{source-art({render-appendix();s("supplementary")},eaddenda:true)}
  sec("data-availability",[Data availability])
  sec("consent-participate",[Informed consent])
  sec("acknowledgements",[Acknowledgements])
  if has(s("ethics-statement")){sec("ethics-statement",[Ethical Approval])}
  else{heading(numbering:none)[Ethical Approval];if meta.is_blind{[Withheld for anonymous review.]}}
  if has(s("funding")){sec("funding",[Funding])}
  else{
    heading(numbering:none)[Funding]
    if not meta.is_blind and g("no_funding",d:false){[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]}else if meta.is_blind{[Withheld for anonymous review.]}
  }
  disclosures()
  sec("author-contributions",[Contribution of coauthors])
  sec(if meta.is_blind or not has(s("ai-declaration")){"ai-declaration-blind"}else{"ai-declaration"},[Declaration of generative AI and AI-assisted technologies in the writing process])
  bib([References],12pt,15.6pt)
  separate-art(table,tail:true)
  if part=="preview"{separate-art(image,tail:true);sec("figure-legends",[Additional figure legends])}
  else{pagebreak(weak:true);heading(numbering:none)[Figure legends];separate-art(image,legends:true);s("figure-legends")}
  if part=="main" and (has(s("appendix")) or has(s("supplementary"))){block([Supporting information is supplied separately.])}
  if part=="preview"{
    render-appendix()
    sec("supplementary",[Supporting information])
    if has(s("highlights")){pagebreak(weak:true);sec("highlights",[Highlights])}
    if has(s("graphical-abstract")){pagebreak(weak:true);show figure:it=>it.body;sec("graphical-abstract",[Graphical abstract])}
    if has(s("reporting-checklist")){pagebreak(weak:true);sec("reporting-checklist",[Reporting checklist])}
  }else{
    if ("highlights","graphical-abstract","reporting-checklist").any(k=>has(s(k))){block([Highlights, graphical abstract and reporting checklist are supplied as separate files where applicable.])}
  }
}
