#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("data-availability","ethics-statement","competing-interests","consent-participate","consent-publication","funding","author-contributions","ai-declaration","sponsor-role") {k+"-blind"} else {k}, default: [])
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
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#if has(x.at("note",default:"")){x.note}#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
    if not meta.is_blind and has(g("equal_contribution")){block([Equal contribution: #g("equal_contribution")])}
  }
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,lang:"en",region:"US")
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  let part=g("document_part",d:"main")
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:13pt,below:10pt,sticky:true)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set align(left)
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set footnote(numbering:"1")
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption: set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:6pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  let source-art(content) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<export-art>])
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    }

      set heading(bookmarked:false,outlined:false)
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
          let n=counter("export-table-note").get().first()
          let signs=("†","‡","§","¶")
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
  let separate-art(kind, legends:false, tail:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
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
  }

  let title-line()=if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
  let article=g("article_type",d:"original")
  let article-label=(original:[Original research],short:[Short communication],review:[Review],case:[Case report],letter:[Letter to the Editor]).at(article)
  let front-info()={
    let ab=(( "abstract-objective",[Objective]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]))
    if has(s("abstract")) or ab.any(x=>has(s(x.first()))){
      heading(numbering:none,[Abstract])
      s("abstract")
      for (k,l) in ab{if has(s(k)){if article in ("original","short"){block([*#l:* #s(k)])}else{s(k)}}}
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let manuscript-body()={
    set heading(numbering:"1.1.")
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let method=false
    let done=false
    let extras(level:2)={
      if has(s("ethics-statement")) or has(s("consent-participate")){
        heading(numbering:none,level:level,[Ethical considerations])
        s("ethics-statement")
        if has(s("consent-participate")){block([Consent: #s("consent-participate")])}
      }
    }
    for e in nodes{if e.func()==heading and e.at("depth",default:0)==1{if method and not done{extras();done=true};method=e.body in ([Methods],[Research methods and design],[Materials and Methods],[Materials and methods])};e}
    if not done{extras(level:1)}
  }
  let disclosures()={
    if not meta.is_blind{sec("acknowledgements",[Acknowledgements])}
    sec("author-contributions",[Author contributions])
    sec("funding",[Funding])
    if has(s("sponsor-role")){sec("sponsor-role",[Role of the funders])}else if not meta.is_blind and g("funding_role")=="none"{block([The funders had no role in the design, data collection, analyses or interpretation, manuscript writing or decision to publish.])}
    if has(s("body")) or has(s("competing-interests")){
      heading(numbering:none,[Declaration of competing interests])
      if has(s("competing-interests")){s("competing-interests")}else if not meta.is_blind and g("conflict_status")=="none"{[The authors declare that they have no competing interests.]}
    }
    if has(s("consent-publication")){sec("consent-publication",[Informed Consent Statement])}
    if has(s("body")) or has(s("data-availability")){heading(numbering:none,[Data Availability Statement]);s("data-availability")}
    sec("ai-declaration",[Declaration of AI use])
  }
  let bios()=if not meta.is_blind{
    show figure:f=>f.body
    if has(s("author-biography")){block(width:100%,breakable:false,{sec("author-biography",[First Author Biography])})}
    if has(s("corresponding-author-biography")){block(width:100%,breakable:false,{sec("corresponding-author-biography",[Corresponding Author Biography])})}
  }
  if part=="title-page"{author-front();return}
  if part=="biographies"{title-line();bios();return}
  if part=="graphical-abstract"{set page(width:8cm,height:auto,margin:0pt,numbering:none);show figure:f=>f.body;s("graphical-abstract");s("graphical-abstract-summary");return}
  if part=="highlights"{title-line();sec("highlights",[Highlights]);return}
  if part=="cover-letter"{
    author-front()
    if not meta.is_blind{sec("cover-letter",[Cover letter]);disclosures();sec("reporting-checklist",[Supporting documentation])}
    return
  }
  if part in ("figures","tables","captions"){
    source-art({manuscript-body();s("tables");s("figures");render-appendix()})
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    if part=="captions"{s("figure-legends")}
    return
  }
  if part=="supplement"{title-line();sec("supplementary",[Supporting information]);if not meta.is_blind{sec("reporting-checklist",[Supporting documentation])};bib([References],12pt,8.7pt);return}
  if has(s("body")){block(text(style:"italic",article-label))}
  author-front()
  front-info()
  counter(heading).update(0)
  manuscript-body()
  s("tables")
  s("figures")
  disclosures()
  if has(s("supplementary-caption")){sec("supplementary-caption",[Electronic Supplementary Material])}else if has(s("supplementary")){block([Electronic Supplementary Material is supplied separately.])}
  bib([References],12pt,8.7pt)
  bios()
  sec("figure-legends",[Additional figure legends])
  render-appendix()
  if part=="preview"{
    sec("supplementary",[Electronic Supplementary Material])
    sec("graphical-abstract",[Graphical Abstract])
    s("graphical-abstract-summary")
    sec("highlights",[Highlights])
    if not meta.is_blind{sec("reporting-checklist",[Supporting documentation]);sec("cover-letter",[Cover letter])}
  }else{
    if has(s("graphical-abstract")) or has(s("graphical-abstract-summary")){block([Graphical abstract and summary are supplied separately.])}
    if has(s("highlights")){block([Highlights are supplied separately.])}
    if not meta.is_blind and has(s("reporting-checklist")){block([Supporting documentation is supplied separately.])}
    if not meta.is_blind and has(s("cover-letter")){block([Cover letter details are supplied separately.])}
  }
}
