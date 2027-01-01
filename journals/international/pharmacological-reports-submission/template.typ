#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("consent-publication","data-availability","ethics-statement","competing-interests","consent-participate","animal-studies","sponsor-role","funding","author-contributions","ai-declaration","ai-methods","code-availability","statistics-methods","integrity-statement") {k+"-blind"} else {k}, default: [])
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
        block(width:100%,[#if x in c{[#[Corresponding author: ]]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:12pt,[#x.name: #x.orcid]))}
    }
  }
  let title-line()=if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:14pt,meta.title))}
  let author-front()={
    title-line()
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote(numbering:n=>"",[#if has(x.at("note",default:"")){x.note}#if has(x.at("present_address",default:"")){[ #[Present address:] #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("1",i+1)) #u.name]))}
    }
    contact()
    if has(g("running_head")){block([Running head: #g("running_head")])}
  }
  set page(paper:"a4",margin:32mm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,lang:"en",region:"US")
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:4):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show heading.where(level:5):it=>[#emph[#it.body.]#h(.3em)]
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set footnote(numbering:"1")
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption: set text(size:12pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  let source-art(content, main:false, announce:true) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<export-art>])
      if main and announce{block(width:100%,[#f.supplement #if n!=none{n}  #if f.kind==table{[appears after the references.]}else{[is supplied separately.]}])}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]);if main and announce{block([Table appears after the references.])}}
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
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#strong([#x.supplement #x.n]) #if x.title!=none{x.title}]}
      if not legends and (i>0 or tail){pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,{set par(leading:15.6pt,spacing:15.6pt);caption})}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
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
            counter(math.equation).update(0)
            set math.equation(numbering:n=>"("+letter+"."+str(n)+")")
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:14pt,below:5pt,sticky:true,strong([#[Appendix] #letter. #if h.body!=[Appendix]{h.body}]))
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
  }
  let part=g("document_part",d:"main")
  let article=g("article_type",d:"original")
  let article-label=(original:[Research article],review:[Review article],mini:[Mini-review],systematic:[Systematic review],brief:[Brief communication],letter:[Letter to the editor]).at(article)
  let title-page()=author-front()
  let abstracts()={
    let groups=(((("abstract-background","abstract-objective"),[Background]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusions",),[Conclusions])))
    if has(s("abstract")) or groups.any(x=>x.first().any(k=>has(s(k)))) or has(g("trial_registration")){
      heading(numbering:none,[Abstract])
      s("abstract")
      for (ks,label) in groups{if ks.any(k=>has(s(k))){if article in ("original","brief"){block([*#label:* #ks.map(s).join([ ])])}else{ks.map(s).join([ ]);parbreak()}}}
      if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let manuscript-body()={
    let body=oni-run-in-headings(s("body"))
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let method=false
    let done=false
    let extras(level:2)={
      for (k,l) in (("ethics-statement",[Ethical approval]),("animal-studies",[Animal studies]),("consent-participate",[Informed consent]),("statistics-methods",[Statistical methods])){
        if has(s(k)){heading(numbering:none,level:level,l);s(k)}
      }
    }
    for e in nodes{if e.func()==heading and e.at("depth",default:0)==1{if method and not done{extras();done=true};method=e.body in ([Methods],[Materials and Methods],[Materials and methods],[Methodology])};e}
    if not done{extras(level:1)}
  }
  let integrity()=if has(s("integrity-statement")) or g("integrity_confirmed",d:false) or has(s("body")){
    heading(numbering:none,[Author declaration])
    if has(s("integrity-statement")){s("integrity-statement")}
    if g("integrity_confirmed",d:false){[The authors declare that all data were generated in-house and that the manuscript was not prepared using any paper mill services.]}
  }
  let declarations()={
    if has(s("body")) or has(s("funding")) or has(s("sponsor-role")) or has(s("acknowledgements")){
      heading(numbering:none,[Funding])
      for k in ("funding","sponsor-role"){if has(s(k)){s(k);parbreak()}}
      if not meta.is_blind and has(s("acknowledgements")){s("acknowledgements")}
    }
    if has(s("body")) or has(s("competing-interests")){heading(numbering:none,[Conflict of interest statement]);s("competing-interests")}
    if has(s("body")) or has(s("author-contributions")){heading(numbering:none,[Author contributions]);s("author-contributions")}
    integrity()
    sec("data-availability",[Data availability statement])
    sec("consent-publication",[Consent for publication])
    sec("code-availability",[Code availability])
    if has(s("body")) or has(s("ai-declaration")) or has(s("ai-methods")) or g("ai_status")=="none"{
      heading(numbering:none,[Disclosure of using artificial intelligence (AI) in the writing process])
      if has(s("ai-declaration")){s("ai-declaration");parbreak()}
      if has(s("ai-methods")){s("ai-methods")}
      if g("ai_status")=="none" and not has(s("ai-declaration")) and not has(s("ai-methods")){[No AI or AI-assisted technologies were used in the preparation of this manuscript.]}
    }
  }
  if part=="graphical-abstract"{set page(paper:"a4",margin:25mm,numbering:none);show figure:f=>f.body;s("graphical-abstract");return}
  if part=="title-page"{title-page();return}
  if part=="data-availability"{title-line();sec("data-availability",[Data availability statement]);return}
  if part=="cover-letter"{if meta.is_blind{title-line()}else{title-page();sec("cover-letter",[Cover letter])};return}
  if part in ("figures","tables","captions","supplement"){
    if part=="supplement"{
      title-line()
      sec("supplementary",[Supporting Information])
      sec("supplementary-caption",[Supplementary Legends])
      if not meta.is_blind{sec("reporting-checklist",[Reporting Checklist])}
      bib([References],12pt,15.6pt)
    }else{
      source-art({manuscript-body();s("tables");s("figures");render-appendix()})
      separate-art(if part=="tables"{table}else{image},legends:part=="captions")
      if part=="captions"{s("figure-legends")}
    }
    return
  }
  if has(s("body")){block(text(style:"italic",article-label))}
  author-front()
  if has(s("abstract")) or has(s("body")){pagebreak(weak:true)}
  abstracts()
  sec("abbreviations",[Abbreviations])
  counter(heading).update(0)
  source-art({manuscript-body();s("tables");s("figures");render-appendix()},main:true,announce:part!="preview")
  declarations()
  bib([References],12pt,15.6pt)
  context if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
    pagebreak(weak:true)
    heading(numbering:none,[Figure captions])
    separate-art(image,legends:true)
    s("figure-legends")
  }
  separate-art(table,tail:true)
  sec("supplementary-caption",[Legends to supplementary material])
  if part=="preview"{
    separate-art(image,tail:true)
    sec("supplementary",[Supporting information])
    sec("graphical-abstract",[Graphical Abstract])
    if not meta.is_blind{sec("reporting-checklist",[Reporting Checklist]);sec("cover-letter",[Cover Letter])}
  }else{
    if has(s("graphical-abstract")){block([The graphical abstract is supplied separately.])}
    if has(s("supplementary")){block([Supporting information is supplied separately.])}
    if not meta.is_blind and has(s("reporting-checklist")){block([Reporting checklist is supplied separately.])}
    if not meta.is_blind and has(s("cover-letter")){block([Cover letter is supplied separately.])}
  }
}
