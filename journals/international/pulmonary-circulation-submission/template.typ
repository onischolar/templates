#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("consent-publication","data-availability","ethics-statement","competing-interests","consent-participate","animal-studies","funding","author-contributions","ai-declaration","permission-statement","methods-ethics-statement","guarantor","acknowledgements") {k+"-blind"} else {k}, default: [])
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
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    for x in author-notes{block([#x.name: #if has(x.at("note",default:"")){x.note} #if has(x.at("present_address",default:"")){[Present address: #x.present_address]}])}
    contact()
  }
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,lang:"en",region:"US")
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:(amount:24pt,all:true))
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:27.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set footnote(numbering:"1")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  let source-art(content, main:false, eaddenda:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes,eaddenda:eaddenda))<export-art>])
      if main and not eaddenda{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[appears after the references.]}else{[is supplied separately.] }])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[],eaddenda:eaddenda))<export-art> #if main and not eaddenda{block([Table appears after the references.])}])
    if main{content
    }else{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }
  }
  show footnote: f=>[(#f.body)]
  show footnote.entry: _=>[]
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=numbering("a",n)
          [#super(emph(mark))#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(emph(m.value.mark)) #m.value.body])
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
      if x.note!=none and (kind!=table or not legends){block(x.note)}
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
  let title-line()=if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
  let declare(k,label,none-key,fallback:[Not applicable])={
    heading(numbering:none,level:2,label)
    if has(s(k)){s(k)}else if g(none-key,d:false)==true{fallback}
  }
  let declarations()={
    pagebreak(weak:true)
    heading(numbering:none,[Acknowledgements and declarations])
    declare("acknowledgements",[Acknowledgements],"ack_na")
    heading(numbering:none,level:2,[Conflicting interests])
    if has(s("competing-interests")){s("competing-interests")}else if g("conflict_status")=="none"{[The Author(s) declare(s) that there is no conflict of interest.]}
    declare("funding",[Funding],"no_funding",fallback:[No funding was received.])
    declare("ethics-statement",[Ethical approval],"ethics_na")
    declare("guarantor",[Guarantor],"guarantor_na")
    declare("author-contributions",[Contributorship],"contribution_na")
    sec("data-availability",[Data availability])
    sec("permission-statement",[Permissions])
    sec("consent-publication",[Consent for publication])
  }
  let title-page()={
    if meta.is_blind{title-line()}else{author-front()}
    if has(g("running_head")){block([Running head: #g("running_head")])}
    if has(s("body")){
      let type-label=(original:[Research article],"state-review":[State-of-the-art review],case:[Case report],letter:[Research letter])
      block([Type of contribution: #type-label.at(g("article_type",d:"original"))])
      if has(g("manuscript_pages")){block([Total manuscript pages: #g("manuscript_pages")])}
      else if part=="main"{context block([Total manuscript pages: #counter(page).final().first()])}
      if has(g("figure_count")){block([Total figures: #g("figure_count")])}
      else if part=="main"{context block([Total figures: #query(<export-art>).filter(m=>m.value.kind==image).len()])}
      if has(g("methods_word_count")){block([Body word count: #g("methods_word_count")])}
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let manuscript-body() = {
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let ai()={
      let eth=if has(s("methods-ethics-statement")){s("methods-ethics-statement")}else{s("ethics-statement")}
      if has(eth){heading(numbering:none,level:2,[Ethics approval]);eth}
      sec("animal-studies",[Animal studies])
      sec("consent-participate",[Consent to participate])
      if has(s("ai-declaration")){heading(numbering:none,level:2,[AI disclosure]);s("ai-declaration")}
    }
    let method=false;let done=false
    for e in nodes{if e.func()==heading and e.at("depth",default:0)==1{if method and not done{ai();done=true};method=e.body in ([Methods],[Materials and Methods],[Methodology])};e}
    if not done{ai()}
  }
  if part=="title-page"{title-page();return}
  if part=="graphical-abstract"{title-line();s("graphical-abstract");return}
  if part=="cover-letter"{
    title-line()
    if not meta.is_blind{
      heading(numbering:none,[Cover Letter])
      s("cover-letter")
    }
    return
  }
  if part in ("figures","tables","captions","supplement"){
    source-art(manuscript-body());source-art(s("tables"));source-art(s("figures"));source-art(render-appendix())
    if part=="supplement"{sec("supplementary",[Supplementary material]);sec("supplementary-caption",[Supplementary legends]);sec("reporting-checklist",[Reporting checklist]);bib([References],12pt,15.6pt)}
    else{separate-art(if part=="tables"{table}else{image},legends:part=="captions");if part=="captions"{s("figure-legends")}}
    return
  }
  title-page()
  if has(s("body")) or has(s("abstract")){pagebreak(weak:true)}
  let ab=(("abstract-background","Objective"),("abstract-methods","Methods"),("abstract-results","Results"),("abstract-conclusions","Conclusions"))
  if has(s("abstract")) or ab.any(x=>has(s(x.first()))){
    heading(numbering:none,[Abstract])
    (("abstract",)+ab.map(x=>x.first())).filter(k=>has(s(k))).map(k=>s(k)).join([ ])
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
  }
  if has(s("body")){pagebreak(weak:true)}
  source-art({
    show heading.where(level:1): h=>if h.body==[Introduction]{none}else if g("article_type",d:"original")=="original" and h.body in ([Conclusion],[Conclusions]){block(above:12pt,sticky:true,emph(h.body))}else{h}
    manuscript-body();s("tables");s("figures")
  },main:true)
  if has(s("body")) or has(s("abstract")){declarations()}
  bib([References],12pt,15.6pt)
  if has(s("appendix")){pagebreak(weak:true);source-art(render-appendix(),main:true)}
  context if (query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends"))){
    pagebreak(weak:true)
    heading(numbering:none,[Figure legends])
    separate-art(image,legends:true)
    s("figure-legends")
  }
  separate-art(table,tail:true)
  if part=="preview"{separate-art(image,tail:true)}
  if part=="preview"{
    s("graphical-abstract")
    sec("supplementary",[Supplementary material])
    sec("supplementary-caption",[Supplementary legends])
    sec("reporting-checklist",[Reporting checklist])
    if not meta.is_blind{sec("cover-letter",[Cover letter])}
  }else{
    if has(s("supplementary")) or has(s("supplementary-caption")) or has(s("reporting-checklist")){block([Supplementary material, legends and reporting checklist are supplied separately.])}
    if has(s("graphical-abstract")){block([Graphical abstract is supplied separately.])}
    if not meta.is_blind and has(s("cover-letter")){block([Cover letter is supplied separately.])}
  }
}
