#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("consent-publication","data-availability","ethics-statement","competing-interests","consent-participate","animal-studies","funding","author-contributions","ai-declaration","methods-ethics-statement","permission-statement","aia-reporting-statement") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title: if has(meta.title) { meta.title } else { "Manuscript" }, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let initials(x)=x.name.split(" ").filter(w=>w!="").map(w=>w.clusters().first()).join("")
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
      if has(x.at("orcid",default:"")){block(width:100%,text(size:12pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:15.6pt,text(weight:"bold",size:12pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:15.6pt,a.map(x=>x.name).join(", "))
      for u in orgs{block(width:100%,[#u.name (#a.filter(x=>units(x).any(v=>v.name==u.name)).map(initials).join(", "))])}
      for x in author-notes{block([#x.name: #if has(x.at("note",default:"")){x.note} #if has(x.at("present_address",default:"")){[Present address: #x.present_address]}])}
    }
    contact()
    if not meta.is_blind{if has(g("phone")){block([Telephone: #g("phone")])};if has(g("fax")){block([Fax: #g("fax")])}}
  }
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Arial",)+latin-sans,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,lang:"en",region:"US")
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:14pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set footnote(numbering:"1")
  set par.line(numbering:if g("line_numbers",d:true){n=>text(size:8pt,str(n))}else{none},numbering-scope:"document")
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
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
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt),align:left)
  let source-art(content, main:false, eaddenda:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes,eaddenda:eaddenda))<export-art>])
      if main and not eaddenda{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[is supplied separately.]}else{[is supplied separately.] }])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[],eaddenda:eaddenda))<export-art> #if main and not eaddenda{block([Table is supplied separately.])}])
    if main{content
    }else{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }
  }
  show footnote:f=>if f.numbering=="*"{f}else{[(#f.body)]}
  show footnote.entry:f=>if f.note.numbering=="*"{f}else{[]}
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
      let caption=if x.n!=none or x.title!=none{[#strong([#x.supplement #(x.n).]) #if x.title!=none{x.title}]}
      if not legends and (i>0 or tail){pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:if legends{15.6pt}else{6pt},caption)}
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
  let title-line()=if has(meta.title){block(width:100%,below:15.6pt,text(weight:"bold",size:12pt,meta.title))}
  let art=g("article_type",d:"original")
  let title-page()={
    if meta.is_blind{title-line()}else{author-front()}
    if has(meta.title) or has(s("body")){block([#(original:[Full-length manuscript],review:[Review],brief:[Brief Communication],case:[Case Report],diagnostic:[Diagnostic Challenge],letter:[Letter]).at(art)#if g("uniform_requirements",d:false){footnote(numbering:"*",[Prepared in the Uniform Requirements format.])}])}
    if not meta.is_blind{sec("editorial-board-disclosure",[Declaration of Conflicting Interests])}
  }
  let declarations()={
    if not meta.is_blind{sec("acknowledgements",[Acknowledgements])}
    if has(s("body")) or has(s("competing-interests")){
      heading(numbering:none,[Declaration of Conflicting Interests])
      if has(s("competing-interests")){s("competing-interests")}else if g("conflict_status")=="none"{[The authors declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}
      heading(numbering:none,[Funding])
      if has(s("funding")){s("funding")}else if g("no_funding",d:false){[The authors received no financial support for the research, authorship, and/or publication of this article.]}
      heading(numbering:none,[Authors’ Contributions])
      s("author-contributions")
    }
    sec("consent-participate",[Consent to participate])
    sec("consent-publication",[Consent for publication])
    sec("permission-statement",[Permissions])
  }
  let manuscript-body() = {
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let ai(level:2)={
      let ethics=if has(s("methods-ethics-statement")){s("methods-ethics-statement")}else{s("ethics-statement")}
      if has(ethics){heading(numbering:none,level:level,[Ethics approval]);ethics}
      if has(s("methods-ethics-statement")) and has(s("ethics-statement")){sec("ethics-statement",[Ethical considerations])}
      sec("animal-studies",[Animal studies])
      sec("aia-reporting-statement",[Automated image analysis reporting])
      if has(s("ai-declaration")){heading(numbering:none,level:level,[AI disclosure]);s("ai-declaration")}
      if (art=="original" and has(body)) or has(s("data-availability")){heading(numbering:none,level:level,[Data availability]);s("data-availability")}
    }
    let method=false;let done=false
    for e in nodes{if e.func()==heading and e.at("depth",default:0)==1{if method and not done{ai();done=true};method=e.body in ([Methods],[Materials and Methods],[Materials and methods],[Methodology])};if e.func()==heading and (e.body==[Introduction] or art in ("brief","case")){if e.body!=[Introduction]{block(e.body)}}else{e}}
    if not done{ai(level:1)}
  }
  if part=="title-page"{title-page();return}
  if part=="cover-letter"{title-line();if not meta.is_blind{sec("cover-letter",[Cover letter]);if g("uniform_requirements",d:false){block([Prepared in the Uniform Requirements format.])}};return}
  if part=="graphical-abstract"{title-line();s("graphical-abstract");return}
  if part in ("figures","tables","captions","supplement"){
    source-art({manuscript-body();s("tables");s("figures");render-appendix()})
    if part=="supplement"{title-line();block([Veterinary Pathology]);sec("supplementary",[Supplementary material]);sec("reporting-checklist",[Reporting checklist]);bib([References],12pt,15.6pt)}
    else{separate-art(if part=="tables"{table}else{image},legends:part=="captions");if part=="captions"{s("figure-legends")}}
    return
  }
  title-page()
  if not meta.is_blind and (has(s("abstract")) or has(s("body"))){pagebreak(weak:true)}
  let ab=(("abstract-background","Background"),("abstract-methods","Methods"),("abstract-results","Results"),("abstract-conclusions","Conclusion(s)"))
  if has(s("abstract")) or ab.any(x=>has(s(x.first()))){
    heading(numbering:none,[Abstract])
    if art in ("diagnostic","letter"){block([This article type does not require an abstract.])}
    (("abstract",)+ab.map(x=>x.first())).filter(k=>has(s(k))).map(k=>s(k)).join([ ])
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
  }
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.sorted().join(", ")]);if art=="diagnostic"{block([Diagnostic Challenges do not include keywords.])}}
  source-art({manuscript-body();s("tables");s("figures");render-appendix()},main:true)
  declarations()
  bib([References],12pt,15.6pt)

  context if (query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends"))){
    pagebreak(weak:true)
    heading(numbering:none,[Figure legends])
    separate-art(image,legends:true)
    s("figure-legends")
  }
  sec("supplementary-caption",[Supporting Information])
  if part=="preview"{separate-art(table,tail:true);separate-art(image,tail:true)}
  if part=="preview"{
    s("graphical-abstract")
    sec("supplementary",[Supplementary material])
    sec("reporting-checklist",[Reporting checklist])
    if not meta.is_blind{sec("cover-letter",[Cover letter]);if g("uniform_requirements",d:false){block([Prepared in the Uniform Requirements format.])}}
  }else{
    if has(s("supplementary")) or has(s("reporting-checklist")){block([Supplementary material and reporting checklist are supplied separately.])}
    if has(s("graphical-abstract")){block([Graphical abstract is supplied separately.])}
    if not meta.is_blind and (has(s("cover-letter"))){block([Cover letter is supplied separately.])}
  }
}
