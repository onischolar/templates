#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("consent-publication","data-availability","ethics-statement","competing-interests","consent-participate","animal-studies","sponsor-role","funding","author-contributions","ai-declaration") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title: if has(meta.title) { meta.title } else { "Manuscript" }, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let marks(x)=units(x).map(u=>numbering("1",orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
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
      if has(x.at("orcid",default:"")){block(width:100%,text(size:10.5pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:12pt,text(weight:"bold",size:18pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("equal_contribution",default:false){super("†")}#if x.at("corresponding",default:false){super("*")}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:9pt,[#super(numbering("1",i+1)) #u.name]))}
    }
    for x in author-notes{block(text(size:9pt,[#x.name: #if has(x.at("note",default:"")){x.note} #if has(x.at("present_address",default:"")){[Present address: #x.present_address]}]))}
    contact()
  }
  set page(header:context if counter(page).get().first()==1{pdf.artifact(image("bjhm-logo.png",width:52.5mm,alt:"British Journal of Hospital Medicine"))},header-ascent:0%,paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:19.05mm,right:19.05mm),numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:10.5pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,lang:"en",region:"GB")
  set par(leading:4pt,spacing:4pt,justify:true,first-line-indent:(amount:21pt,all:true))
  set par.line(numbering:if g("line_numbers",d:true){n=>text(size:8pt,str(n))}else{none},numbering-scope:"document")
  show figure:set par.line(numbering:none)
  show figure.caption.where(kind:image):f=>context {if f.numbering==none{f.body}else{[#strong[#f.supplement #f.counter.display(f.numbering)]. #f.body]}}
  show table:set par.line(numbering:none)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:18pt,below:18pt,sticky:true)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set align(left)
  show heading.where(level:2):set text(size:10.5pt,weight:"regular",style:"italic")
  show heading.where(level:2):set block(above:12pt,below:12pt,sticky:true)
  show heading.where(level:3):set text(size:10.5pt,weight:"regular",style:"italic")
  show heading.where(level:3):set block(above:8pt,below:8pt,sticky:true)
  show heading.where(level:4):set text(size:10.5pt,weight:"regular")
  show heading.where(level:5):set text(size:10.5pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set footnote(numbering:"1")
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption: set text(size:10.5pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:10.5pt)
  show table.cell: set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  show footnote.entry: set text(size:10.5pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  let source-art(content, main:false, eaddenda:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      if main and f.kind==table{return f}
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes,eaddenda:eaddenda))<export-art>])
      if main and not eaddenda{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[appears after the references.]}else{[is supplied separately.] }])}
    }
    show table:t=>if main{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[],eaddenda:eaddenda))<export-art> #if main and not eaddenda{block([Table appears after the references.])}])}
    if main{content
    }else{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }
  }
  show footnote.entry:none
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=numbering("1",n)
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
      let caption=if x.n!=none or x.title!=none{[#strong([#x.supplement #x.n]) #if x.title!=none{x.title}]}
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
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          {
            counter(math.equation).update(0)
            set math.equation(numbering:n=>"("+letter+"."+str(n)+")")
            show figure.where(kind:image):set figure(supplement:[Appendix Fig.])
            show figure.where(kind:table):set figure(supplement:[Appendix Table])
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:14pt,below:5pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  let title-line()=if has(meta.title){block(width:100%,below:12pt,text(weight:"bold",size:18pt,meta.title))}
  let art=g("article_type",d:"original")
  let title-page()={
    if has(s("body")){block(emph((original:[Article],review:[Review],systematic:[Systematic Review],case:[Case Report],quality:[Quality Improvement],editorial:[Editorial],letter:[Letter],correspondence:[Correspondence]).at(art)))}
    if meta.is_blind{title-line()}else{author-front()}
    if not meta.is_blind{
      if has(g("phone")){block(text(size:9pt,[Telephone: #g("phone")]))}
      if has(g("fax")){block(text(size:9pt,[Fax: #g("fax")]))}
      if has(g("equal_contribution")){block([† #g("equal_contribution") contributed equally.])}
    }
    for (k,l) in (("word_count",[Word count]),("abstract_count",[Abstract word count]),("display_count",[Figures and tables])){if has(g(k)){block([#l: #g(k)])}}
  }
  let declarations()={
    sec("data-availability",[Availability of Data and Materials])
    sec("author-contributions",[Author Contributions])
    if ("ethics-statement","animal-studies","consent-participate","consent-publication").any(k=>has(s(k))){
      heading(numbering:none,[Ethics Approval and Consent to Participate])
      s("ethics-statement");s("animal-studies");s("consent-participate");s("consent-publication")
    }
    if not meta.is_blind{sec("acknowledgements",[Acknowledgment])}
    if has(s("funding")) or not meta.is_blind and g("no_funding",d:false){
      heading(numbering:none,[Funding])
      if has(s("funding")){s("funding")}else{[No funding was received.]}
    }
    sec("sponsor-role",[Role of funding])
    if has(s("body")) or has(s("competing-interests")) or (not meta.is_blind and has(s("editorial-recusal"))){
      heading(numbering:none,[Conflicts of Interest])
      if has(s("competing-interests")){s("competing-interests")}else if not meta.is_blind and g("conflict_status")=="none"{if a.len()==1{[The author declares that there are no conflicts of interest]}else{[The authors declare that there are no conflicts of interest]}}
      if not meta.is_blind{s("editorial-recusal")}
    }
    sec("ai-declaration",[Declaration of AI and AI-assisted Technologies in the Writing Process])
  }
  let manuscript-body()={
    show footnote:f=>{counter("inline-note").step();context {super(counter("inline-note").display("1")); [ (#f.body)]}}
    s("body")
  }
  if part=="title-page"{title-page();return}
  if part=="cover-letter"{title-line();if not meta.is_blind{sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Suggested reviewers]);sec("opposed-reviewers",[Opposed reviewers])};return}
  if part=="graphical-abstract"{set page(width:13cm,height:auto,margin:5mm,numbering:none);set par.line(numbering:none);show figure.where(kind:image):f=>f.body;s("graphical-abstract");return}
  if part in ("figures","tables","captions","supplement"){
    source-art({manuscript-body();s("tables");s("figures");render-appendix()})
    if part=="supplement"{
      title-line()
      sec("supplementary",[Supplementary material])
      sec("supplementary-caption",[Supplementary captions])
      sec("reporting-checklist",[Reporting checklist])
      bib([References],10.5pt,4pt)
    }else{separate-art(if part=="tables"{table}else{image},legends:part=="captions");if part=="captions"{s("figure-legends")}}
    return
  }
  title-page()
  if has(s("abstract")) or has(s("body")){pagebreak(weak:true);title-line()}
  let ab=if art=="case"{(("abstract-background","Aims/Background"),("abstract-case","Case"),("abstract-methods",""),("abstract-results",""),("abstract-conclusions","Conclusions"))}else{(("abstract-background","Aims/Background"),("abstract-methods","Methods"),("abstract-results","Results"),("abstract-conclusions","Conclusions"),("abstract-case","Case"))}
  if has(s("abstract")) or ab.any(x=>has(s(x.first()))) or has(s("abstract-case")) or has(g("trial_registration")){
    heading(numbering:none,[Abstract])
    if art in ("editorial","letter","correspondence"){block([This article type does not require an abstract; the supplied text follows.])}
    if has(s("abstract")){s("abstract")}
    for (k,l) in ab{if has(s(k)){if art in ("original","systematic","quality","case") and l!=""{block([#strong(l+":") #s(k)])}else{s(k)}}}
    if has(g("trial_registration")){block([#strong("Clinical Trial Registration:") #g("trial_registration")])}
    s("dataset-identifier")
  }
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  manuscript-body()
  s("tables");s("figures");s("figure-legends")
  if has(s("body")) or has(s("key-points")) or has(s("learning-points")){
    if art!="correspondence" or has(s("key-points")) or has(s("learning-points")){
      heading(numbering:none,if art=="case"{[Learning Points]}else{[Key Points]})
      s("key-points");s("learning-points")
    }
  }
  sec("abbreviations",[Abbreviations])
  sec("supplementary-caption",[Supplementary Materials])
  render-appendix()
  declarations()
  bib([References],10.5pt,4pt)
  if part=="preview"{
    sec("graphical-abstract",[Graphical abstract])
    sec("supplementary",[Supplementary Materials])
    sec("reporting-checklist",[Reporting checklist])
    if not meta.is_blind{sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Suggested reviewers]);sec("opposed-reviewers",[Opposed reviewers])}
  }else{
    if has(s("supplementary")) or has(s("reporting-checklist")){block([Supplementary material and reporting checklist are supplied separately.])}
    if has(s("graphical-abstract")){block([Graphical abstract is supplied separately.])}
    if not meta.is_blind and (has(s("cover-letter")) or has(s("reviewer-suggestions")) or has(s("opposed-reviewers"))){block([Cover letter and reviewer suggestions are supplied separately.])}
  }
}
