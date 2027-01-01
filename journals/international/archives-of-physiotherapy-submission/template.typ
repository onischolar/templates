#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("data-availability","ethics-statement","competing-interests","consent-participate","consent-publication","animal-studies","funding","author-contributions","ai-declaration") {k+"-blind"} else {k}, default: [])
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
  let author-front()={
    if has(meta.title){block(width:100%,below:12pt,text(size:14pt,weight:"bold",meta.title))}
    let c=a.filter(x=>x.at("corresponding",default:false))
    if c.len()==0{let e=a.filter(x=>has(x.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if x in c{super("*")}#if units(x).len()>0 or x in author-notes{super(marks(x))}]).join(", "))
    }
    for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u.name])}
    if not meta.is_blind and has(g("author_credentials")){block([Author degrees: #g("author_credentials")])}
    for x in a{
      if has(x.at("note",default:"")){block(x.note)}
      if has(x.at("present_address",default:"")){block([Present address: #x.present_address])}
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block([#x.name: #address])}
      if has(x.at("email",default:"")){block([#if x in c{[Corresponding author: ]}#x.name: #x.email])}
      if has(x.at("orcid",default:"")){block([#x.name: #x.orcid])}
    }
    if not meta.is_blind{
      if has(g("correspondence")){block(g("correspondence"))}
      if has(g("corresponding_phone")){block([Telephone: #g("corresponding_phone")])}
      
      s("contact-details")
    }
  }
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:("Arial",)+latin-sans,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,lang:"en",region:"US")
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  let part=g("document_part",d:"main")
  let journal="Archives of Physiotherapy"
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-align:right) if g("line_numbers",d:true) and part in ("main","preview")
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(above:12pt,below:7pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:3):set align(left)
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:4):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show heading.where(level:5):it=>[#emph[#it.body.]#h(.3em)]
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set figure.caption(separator:[ ])
  set footnote(numbering:"1")
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:table): set figure(numbering:"1")
  show figure.caption.where(position:top): set align(left)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set footnote.entry(separator:line(length:25%,stroke:.5pt))
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:6pt)
  set table(inset:(x:4pt,y:4pt),stroke:1pt)
  let source-art(content, main:false, announce:true) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<export-art>])
      if main{if f.kind==image{f}else if announce{block([Table #n appears before the references.])}}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]);if main and announce{block([Table appears before the references.])}}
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
    }else{
      p.body
      if p.title!=none{block(width:100%,above:4pt,[#strong(p.number) #p.title])}
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(above:3pt,p.note)}
      p.footnotes
    }
  })
  let separate-art(kind, legends:false, tail:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#strong([#x.supplement #x.n]) #if x.title!=none{x.title}]}
      if not legends and (i>0 or tail){pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,align(center,caption))}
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
  let title-line()=if has(meta.title){block(width:100%,below:12pt,text(size:14pt,weight:"bold",meta.title))}
  let article=g("article_type",d:"original")
  let abs()={
    let labels=if article=="case"{(("abstract-background",[Introduction]),("abstract-case",[Case description]),("abstract-interventions",[Interventions and Outcomes]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]))}else{(("abstract-background",[Introduction]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]),("abstract-case",[Case description]),("abstract-interventions",[Interventions and Outcomes]))}
    if (article!="letter" or part=="preview") and (has(s("abstract")) or labels.any(k=>has(s(k.first())))){
      heading(numbering:none,[Abstract]);s("abstract")
      for (k,l) in labels{if has(s(k)){if article!="viewpoint"{strong([#l: ])};s(k);parbreak()}}
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.sorted().join("; ")])}
  }
  let front()={
    block((original:[Original research article],review:[Review],viewpoint:[Viewpoint],methods:[Methodology report],case:[Case report],letter:[Correspondence]).at(article))
    author-front()
    if has(g("running_title")){block([Short title: #g("running_title")])}
    if has(g("trial_registration")){block([Clinical Trial Protocol number: #g("trial_registration")])}
    sec("supplementary-list",[List of supplementary material])
    abs()
    if (not meta.is_blind and has(s("acknowledgements"))) or has(s("ai-declaration")) or has(s("data-availability")){
      heading(numbering:none,[Acknowledgments]);if not meta.is_blind{s("acknowledgements")}
      sec("ai-declaration",[Use of artificial intelligence]);sec("data-availability",[Data Availability Statement])
    }
    sec("competing-interests",[Conflict of interest])
    sec("funding",[Funding and financial support])
    sec("author-contributions",[Author contributions (CRediT)])
    sec("consent-publication",[Consent for publication])
  }
  if part=="title-page"{front();return}
  if part=="reporting-checklist"{title-line();sec("reporting-checklist",[Reporting checklist]);return}
  if part=="cover-letter"{if meta.is_blind{title-line()}else{author-front();sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Suggested reviewers])};return}
  let manuscript()={s("body");sec("conclusion",[Conclusions]);s("figures");s("tables");render-appendix()}
  if part in ("figures","captions"){
    source-art(manuscript())
    separate-art(image,legends:part=="captions")
    if part=="captions"{s("figure-legends")}
    return
  }
  if part=="supplement"{
    set text(size:10pt);set par(leading:1.5pt,spacing:6pt)
    if not meta.is_blind{author-front()}else{title-line()}
    set figure(numbering:n=>"S"+str(n));set math.equation(numbering:n=>"(S"+str(n)+")")
    show table:set text(size:10pt)
    show table.cell:set par(leading:1.5pt,spacing:1.5pt)
    sec("supplementary",[Supplementary information]);sec("supplementary-caption",[Supplementary legends])
    bib([References],10pt,1.5pt);return
  }
  if part=="preview"{{set par.line(numbering:none);front()};if has(s("body")){pagebreak(weak:true)}}else{
    if meta.is_blind{title-line()}else{author-front()}
    abs()
  }
  if article=="letter" and has(s("abstract")) and part!="preview"{block([Correspondence has no abstract; use the complete proof to review this section.])}
  if has(s("key-known")){heading(numbering:none,[What's already known about this topic]);s("key-known")}
  if has(s("key-adds")){heading(numbering:none,[What does the study add?]);s("key-adds")}
  source-art(manuscript(),main:true,announce:true)
  sec("ethics-statement",[Ethics approval or exemption])
  if meta.is_blind and part!="preview"{
    sec("data-availability",[Data Availability Statement]);sec("competing-interests",[Conflict of interest]);sec("funding",[Funding and financial support]);sec("author-contributions",[Author contributions (CRediT)]);sec("consent-publication",[Consent for publication]);sec("ai-declaration",[Use of artificial intelligence])
  }
  context if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
    heading(numbering:none,[Figure legends])
    separate-art(image,legends:true)
    s("figure-legends")
  }
  separate-art(table,tail:true)
  bib([References],12pt,15.6pt)
  if part=="preview"{
    sec("supplementary",[Supplementary information]);sec("supplementary-caption",[Supplementary legends])
    sec("reporting-checklist",[Reporting checklist])
    if not meta.is_blind{sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Suggested reviewers])}
  }else{
    if has(s("supplementary")) or has(s("supplementary-caption")){block([Supplementary information is supplied separately.])}
    if not meta.is_blind and has(s("cover-letter")){block([Cover letter is supplied separately.])}
    if has(s("reporting-checklist")){block([Reporting checklist is supplied separately.])}
  }
}
