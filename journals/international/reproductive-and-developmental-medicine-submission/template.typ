#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("consent-publication","data-availability","ethics-statement","competing-interests","consent-participate","animal-studies","funding","author-contributions","ai-methods") {k+"-blind"} else {k}, default: [])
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
      heading(numbering:none,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      pagebreak(weak:true)
      heading(numbering:none,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
      else{s("bib_manual")}
    }
  }
  let contact()=if not meta.is_blind{
    let val=g("correspondence")
    if has(val){block(width:100%,val)}
    if has(s("contact-details")){s("contact-details");parbreak()}
    let c=a.filter(x=>x.at("corresponding",default:false))
    if c.len()==0{let e=a.filter(x=>has(x.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x in c{[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:12pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    set par(first-line-indent:0pt)
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.enumerate().map(((i,x))=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#if has(x.at("note",default:"")){x.note}#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
  }
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,lang:"en",region:"US")
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:20pt,below:12pt,sticky:true)
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption.where(position:top): set block(sticky:true)
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:6pt)
  set table(inset:(x:4pt,y:4pt))
  let source-art(content, main:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<export-art>])
      if main{block(width:100%,if f.kind==table{[#f.supplement #if n!=none{n} appears after the references.]}else{[#f.supplement #if n!=none{n} is supplied separately. The legend follows the references.]})}
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
      if main{block([Table appears after the references.])}
    }
    if main{content
    }else{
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
          let n=counter("export-table-note").get().first()
          let signs=("†","‡","§","||","¶")
          let mark=signs.at(calc.rem(n - 1,signs.len())) * calc.ceil(n/signs.len())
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
  let separate-art(kind, legends:false, tail:false, art-only:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#strong([#x.supplement #x.n]) #if x.title!=none{x.title}]}
      if not legends and (i>0 or tail){pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,if art-only{[#x.supplement #x.n]}else{caption})}
      if not art-only and x.translated!=none{block(x.translated)}
      if not art-only and x.note!=none{block(x.note)}
      if not art-only{x.footnotes}
    }
  }
  let render-appendix() = if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          {
            counter(figure.where(kind:image)).update(0)
            counter(figure.where(kind:table)).update(0)
            counter(math.equation).update(0)
            set figure(numbering:n=>letter+"."+str(n))
            set math.equation(numbering:n=>"("+letter+"."+str(n)+")")
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:14pt,below:5pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
  }

  let part=g("document_part",d:"main")
  let article=g("article_type",d:"original")
  let title-line()=if has(meta.title){block(width:100%,below:10pt,strong(meta.title))}
  let title-front()={
    if has(s("body")){block((original:[Original Article],systematic:[Systematic Review],meta:[Meta-analysis],review:[Narrative Review],mini:[Mini Review],clinical:[Clinical Practice Review],expert:[Expert Review],guideline:[Clinical Guideline],consensus:[Expert Consensus],correspondence:[Correspondence],editorial:[Editorial],perspective:[Perspective],commentary:[Commentary],letter:[Letter to the Editor]).at(article))}
    author-front()
    for (k,l) in (("running_head",[Running title]),("trial_registration",[Study registration]),("word_count",[Main text word count]),("figure_table_count",[Number of figures and tables])){
      if has(g(k)){block([#l: #g(k)])}
    }
  }
  let abstract()={
    let keys=((("abstract-objective","abstract-background"),[Objective]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusions",),[Conclusions]))
    let present=has(s("abstract")) or keys.any(x=>x.first().any(k=>has(s(k))))
    let permitted=article not in ("correspondence","editorial","perspective","commentary","letter")
    let structured=article in ("original","systematic","meta","guideline","consensus")
    if present and (permitted or part=="preview"){
      heading(numbering:none,[Abstract])
      s("abstract")
      for (group,l) in keys{if group.any(k=>has(s(k))){block(if structured{[*#l:* #group.map(s).join([ ])]}else{group.map(s).join([ ])})}}
      if has(g("trial_registration")){block([Study registration: #g("trial_registration")])}
      if has(g("data_identifier")){block([Data identifier: #g("data_identifier")])}
    }else{
      if present{block([This article type does not include an abstract. The abstract is retained in the complete proof.])}
      if has(g("data_identifier")){block([Data identifier: #g("data_identifier")])}
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let manuscript-body()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let method=false
    let done=false
    let extra(level:2)={
      for (k,l) in (("ethics-statement",[Ethics approval]),("consent-participate",[Informed consent]),("animal-studies",[Animal ethics]),("ai-methods",[Use of AI in the research])){
        if has(s(k)){heading(numbering:none,level:level,l);s(k)}
      }
    }
    for e in nodes{
      if e.func()==heading and e.at("depth",default:0)==1{
        if method and not done{extra();done=true}
        method=e.body in ([Methods],[Materials and Methods],[Materials and methods],[Method],[Methodology])
      }
      e
    }
    if not done{extra(level:1)}
    if has(s("key-recommendations")) or article=="guideline" and has(body){
      block(width:100%,inset:8pt,stroke:.5pt,[*Key recommendations* #parbreak() #s("key-recommendations")])
    }
  }
  let declarations()={
    if not meta.is_blind{sec("acknowledgements",[Acknowledgments])}
    for (k,l) in (("author-contributions",[Author contributions]),("funding",[Funding]),("competing-interests",[Conflicts of interest]),("ethics-statement",[Ethical statement]),("consent-publication",[Informed consent statement]),("data-availability",[Data availability statement])){
      if has(s(k)) or has(s("body")) and k in ("author-contributions","funding","competing-interests","data-availability"){heading(numbering:none,l);s(k)}
    }
  }
  if part=="title-page"{title-front();return}
  if part=="cover-letter"{title-line();if not meta.is_blind{contact();sec("cover-letter",[Cover letter]);sec("competing-interests",[Conflicts of interest])};return}
  if part=="disclosure"{title-line();sec("competing-interests",[Conflicts of interest]);return}
  if part=="supplement"{
    title-line()
    set figure(numbering:n=>"S"+str(n))
    sec("supplementary",[Supplementary material])
    sec("supplementary-caption",[Supplementary legends])
    if not meta.is_blind{sec("reporting-checklist",[Reporting checklist])}
    bib([References],12pt,15.6pt)
    return
  }
  if part in ("figures","tables","captions"){
    source-art({manuscript-body();s("tables");s("figures");render-appendix()})
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    if part=="captions"{s("figure-legends")}
    return
  }
  {
    set par.line(numbering:if g("line_numbers",d:false){"1"}else{none},numbering-scope:"document",number-clearance:9pt)
    title-front()
    if has(s("body")) or has(s("abstract")){pagebreak(weak:true);title-line()}
    abstract()
    source-art({manuscript-body();s("tables");s("figures");render-appendix()},main:true)
    declarations()
    bib([References],12pt,15.6pt)
  }
  separate-art(table,tail:true)
  context if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
    pagebreak(weak:true)
    heading(numbering:none,[Figure legends])
    separate-art(image,legends:true)
    s("figure-legends")
  }
  if part=="preview"{
    separate-art(image,tail:true,art-only:true)
    sec("supplementary",[Supplementary material])
    sec("supplementary-caption",[Supplementary legends])
    if not meta.is_blind{sec("reporting-checklist",[Reporting checklist]);sec("cover-letter",[Cover letter])}
  }else{
    if has(s("supplementary")) or has(s("supplementary-caption")){block([Supplementary material is supplied separately.])}
    if not meta.is_blind and has(s("reporting-checklist")){block([Reporting checklist is supplied separately.])}
    if not meta.is_blind and has(s("cover-letter")){block([Cover letter is supplied separately.])}
  }
}
