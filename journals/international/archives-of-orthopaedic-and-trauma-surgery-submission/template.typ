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
    if not meta.is_blind{if has(g("phone")){block([Telephone: #g("phone")])};if has(g("fax")){block([Fax: #g("fax")])}}
  }
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,lang:"en",region:"GB")
  set par(leading:3.8pt,spacing:3.8pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  set par.line(numbering:if g("line_numbers",d:true){n=>text(size:8pt,str(n))}else{none},numbering-scope:"document")
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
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
    if has(s("body")){let types=(original:[Original research],review:[Review],case:[Case report],technical:[Technical report]);block(types.at(art))}
    if not meta.is_blind{sec("acknowledgements",[Acknowledgements])}
    if has(s("body")) or ("funding","competing-interests","author-contributions").any(k=>has(s(k))){
      heading(numbering:none,[Statements and Declarations])
      heading(numbering:none,level:2,[Funding])
      if has(s("funding")){s("funding")}else if g("no_funding",d:false){[The authors declare that no funds, grants, or other support were received during the preparation of this manuscript.]}
      heading(numbering:none,level:2,[Competing Interests])
      if has(s("competing-interests")){s("competing-interests")}else if g("conflict_status")=="none"{[The authors have no relevant financial or non-financial interests to disclose.]}
      if has(s("author-contributions")){heading(numbering:none,level:2,[Author Contributions]);s("author-contributions")}
  
    }
  }
  let declarations()={
    let sub(k,label)={if has(s(k)){heading(numbering:none,level:2,label);s(k)}}
    if has(s("body")) or ("data-availability","ethics-statement","animal-studies","consent-participate","consent-publication","code-availability","materials-availability").any(k=>has(s(k))) or (meta.is_blind and ("author-contributions","funding","competing-interests").any(k=>has(s(k)))){
      heading(numbering:none,[Declarations])
      sub("ethics-statement",[Ethics approval])
      sub("animal-studies",[Animal studies])
      sub("consent-participate",[Consent to participate])
      sub("consent-publication",[Consent to publish])
      if meta.is_blind{
        sub("author-contributions",[Author contributions])
        sub("funding",[Funding])
        sub("competing-interests",[Competing interests])
      }
      if art=="original" and has(s("body")) or has(s("data-availability")){heading(numbering:none,level:2,[Data availability]);s("data-availability")}
      sub("code-availability",[Code availability])
      sub("materials-availability",[Materials availability])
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
  if part=="cover-letter"{title-line();if not meta.is_blind{sec("cover-letter",[Cover letter])};return}
  if part=="graphical-abstract"{title-line();s("graphical-abstract");return}
  if part in ("figures","tables","captions","supplement"){
    source-art({manuscript-body();s("tables");s("figures");render-appendix()})
    if part=="supplement"{
      title-line()
      block([Archives of Orthopaedic and Trauma Surgery]);if not meta.is_blind{author-front()}
      sec("supplementary",[Supplementary material])
      sec("supplementary-caption",[Supplementary captions])
      sec("reporting-checklist",[Reporting checklist])
      bib([References],10pt,3.8pt)
    }else{separate-art(if part=="tables"{table}else{image},legends:part=="captions");if part=="captions"{s("figure-legends")}}
    return
  }
  if part=="preview"{title-page();if has(s("abstract")) or has(s("body")){pagebreak(weak:true)}}else{if meta.is_blind{title-line()}else{author-front()}}
  let ab=("abstract-background","abstract-methods","abstract-results","abstract-conclusions")
  if has(s("abstract")) or ab.any(k=>has(s(k))){
    heading(numbering:none,[Abstract])
    if has(s("abstract")){s("abstract")}
    for (k,label) in ab.zip(("Introduction","Materials and Methods","Results","Conclusions")){if has(s(k)){if art=="original"{block([#strong(label+":") #s(k)])}else{s(k)}}}
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
  }
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
    manuscript-body()
  s("tables")
  s("figures")
  s("figure-legends")
  render-appendix()
  declarations()
  if part!="preview" and ("funding","competing-interests","ethics-statement","author-contributions","consent-participate","consent-publication","acknowledgements").any(k=>has(s(k))){block([Author declarations are supplied in the title page and submission system.])}
  bib([References],10pt,3.8pt)
  sec("supplementary-caption",[Online Resource captions])
  if part=="preview"{
    s("graphical-abstract")
    sec("supplementary",[Supplementary material])
    sec("reporting-checklist",[Reporting checklist])
    if not meta.is_blind{sec("cover-letter",[Cover letter])}
  }else{
    if has(s("supplementary")) or has(s("reporting-checklist")){block([Supplementary material and reporting checklist are supplied separately.])}
    if has(s("graphical-abstract")){block([Graphical abstract is supplied separately.])}
    if not meta.is_blind and has(s("cover-letter")){block([Cover letter is supplied separately.])}
  }
}
