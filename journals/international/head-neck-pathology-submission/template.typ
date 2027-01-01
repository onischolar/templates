#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("consent-publication","data-availability","ethics-statement","competing-interests","consent-participate","animal-studies","funding","author-contributions","ai-declaration","methods-ethics-statement","code-availability","materials-availability","prisma-statement") {k+"-blind"} else {k}, default: [])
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
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:10pt)}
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
      if has(x.at("orcid",default:"")){block(width:100%,text(size:10pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:10pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:10pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    for x in author-notes{block([#x.name: #if has(x.at("note",default:"")){x.note} #if has(x.at("present_address",default:"")){[Present address: #x.present_address]}])}
    contact()
    if not meta.is_blind{if has(g("phone")){block([Telephone: #g("phone")])}}
  }
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,lang:"en",region:"GB")
  set par(leading:3.8pt,spacing:3.8pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:14pt,below:3.8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:4):h=>text(size:10pt,weight:"regular",h.body)
  show heading.where(level:5):h=>text(size:10pt,weight:"regular",style:"italic",h.body)
  show heading.where(level:6):h=>text(size:10pt,weight:"regular",h.body)
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set figure.caption(separator:[ ])
  set footnote(numbering:"1")
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption: set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt,justify:false)
  show figure.caption: set text(size:10pt)
  show figure.caption.where(kind:image):it=>context {if it.numbering==none{it.body}else{[#strong[#it.supplement #it.counter.display(it.numbering)] #it.body]}}
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:10pt)
  show table.cell: set par(leading:3.8pt,spacing:3.8pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:3.8pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  let source-art(content, main:false, eaddenda:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes,eaddenda:eaddenda))<export-art>])
      if main and not eaddenda{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[appears at the end of the manuscript.]}else{[is supplied separately.] }])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[],eaddenda:eaddenda))<export-art> #if main and not eaddenda{block([Table appears at the end of the manuscript.])}])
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
          let mark=numbering("a",n)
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
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:14pt,below:5pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  let title-line()=if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:10pt,meta.title))}
  let art=g("article_type",d:"original")
  let title-page()={
    if meta.is_blind{title-line()}else{author-front()}
    if has(s("body")){block((original:[Research],review:[Review],correspondence:[Correspondence],case:[Case Report],comment:[Comment],perspective:[Perspective],image:[Image],meeting:[Meeting Report]).at(art))}
    for (k,l) in (("page_count",[Text pages]),("table_count",[Tables]),("figure_count",[Figures]),("anatomic_site",[Anatomic site])){if has(g(k)){block([#l: #g(k)])}}
    if g("invited",d:"unspecified")!="unspecified"{block([Invited article: #g("invited")])}
    if not meta.is_blind{sec("acknowledgements",[Acknowledgements])}
  }
  let declarations()={
    if has(s("body")) or ("funding","competing-interests","ethics-statement","animal-studies","consent-participate","consent-publication","data-availability","code-availability").any(k=>has(s(k))){
      heading(numbering:none,[Declarations])
      let field(k,l,confirmed,statement)={
        heading(numbering:none,level:2,l)
        if has(s(k)){s(k)}else if confirmed and not meta.is_blind{statement}
      }
      field("funding",[Funding],g("no_funding",d:false),[This study was not supported by any funding.])
      field("competing-interests",[Conflict of Interest],g("conflict_status")=="none",[The authors declare that they have no conflict of interest.])
      field("ethics-statement",[Ethical approval],g("ethics_na",d:false) and not has(s("animal-studies")),[This article does not contain any studies with human participants or animals performed by any of the authors.])
      s("animal-studies")
      field("consent-participate",[Consent to Participate],g("consent_na",d:false),[For this type of study informed consent is not required.])
      field("consent-publication",[Consent for publication],g("publication_na",d:false),[For this type of study consent for publication is not required.])
      field("data-availability",[Availability of data and materials],g("data_na",d:false),[Not applicable.])
      field("code-availability",[Code Availability],g("code_na",d:false),[Not applicable.])
      sec("materials-availability",[Materials availability])
      sec("author-contributions",[Author Contributions])
    }
  }
  let manuscript-body() = {
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let ai(level:2)={if has(s("methods-ethics-statement")){heading(numbering:none,level:level,[Ethics approval]);s("methods-ethics-statement")};if has(s("ai-declaration")){heading(numbering:none,level:level,[AI disclosure]);s("ai-declaration")};if has(s("prisma-statement")){heading(numbering:none,level:level,[Reporting guideline]);s("prisma-statement")}}
    let method=false;let done=false
    for e in nodes{if e.func()==heading and e.at("depth",default:0)==1{if method and not done{ai();done=true};method=e.body in ([Methods],[Materials and Methods],[Methodology])};e}
    if not done{ai(level:1)}
  }
  if part=="title-page"{title-page();return}
  if part=="cover-letter"{title-line();if not meta.is_blind{sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Suggested reviewers]);if has(s("statistical-declaration")){sec("statistical-declaration",[Statistical methods])}else if g("stat_none",d:false){block([No statistical analysis was performed in the preparation of this manuscript.])}};return}
  if part in ("figures","tables","captions","supplement"){
    source-art({manuscript-body();s("tables");s("figures");render-appendix()})
    if part=="supplement"{
      block([Head and Neck Pathology])
      if meta.is_blind{title-line()}else{author-front()}
      sec("supplementary",[Supplementary material])
      sec("supplementary-caption",[Supplementary captions])
      sec("reporting-checklist",[Reporting checklist])
      bib([References],10pt,3.8pt)
    }else{separate-art(if part=="tables"{table}else{image},legends:part=="captions");if part=="captions"{s("figure-legends")}}
    return
  }
  title-page()
  if has(s("abstract")) or has(s("body")){pagebreak(weak:true)}
  let ab=("abstract-background","abstract-methods","abstract-results","abstract-conclusions")
  if has(s("abstract")) or ab.any(k=>has(s(k))){
    heading(numbering:none,[Abstract])
    if has(s("abstract")){s("abstract")}
    for (k,label) in ab.zip(("Purpose","Methods","Results","Conclusion")){if has(s(k)){if art in ("original","review"){block([#strong(label+":") #s(k)])}else{s(k)}}}
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
  }
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  source-art({manuscript-body();s("tables");s("figures")},main:true)
  source-art(render-appendix(),main:true)
  declarations()
  if art=="meeting"{separate-art(table,tail:true)}
  bib([References],10pt,3.8pt)
  if art!="meeting"{separate-art(table,tail:true)}
  if part=="preview"{separate-art(image,tail:true);s("figure-legends")}
  else{context if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
    heading(numbering:none,[Figure legends])
    separate-art(image,legends:true)
    s("figure-legends")
  }}
  sec("supplementary-caption",[Online Resource captions])
  if part=="preview"{
    sec("supplementary",[Supplementary material])
    sec("reporting-checklist",[Reporting checklist])
    if not meta.is_blind{sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Suggested reviewers]);sec("statistical-declaration",[Statistical methods])}
  }else{
    if has(s("supplementary")) or has(s("reporting-checklist")){block(if art=="comment"{[Supplementary material is not accepted for Comments; it is retained in the complete proof.]}else{[Supplementary material and reporting checklist are supplied separately.]})}
    if not meta.is_blind and (has(s("cover-letter")) or has(s("reviewer-suggestions")) or has(s("statistical-declaration"))){block([Cover letter and submission declarations are supplied separately.])}
  }
}
