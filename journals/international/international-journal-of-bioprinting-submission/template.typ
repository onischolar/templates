#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("data-availability","ethics-statement","competing-interests","consent-participate","consent-publication","animal-studies","funding","author-contributions","ai-methods","ai-declaration","further-disclosure") {k+"-blind"} else {k}, default: [])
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
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x in c{super("*")}#if x in author-notes or x in c{
        footnote(numbering:n=>"",[#if x in c and has(x.at("email",default:"")){[Correspondence: #x.name, #x.email]}#if has(x.at("note",default:"")){[ #x.note]}#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])
      }]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("1",i+1)) #u.name])}
    }
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block([#x.name: #address])}
      if x not in c and has(x.at("email",default:"")){block([#x.name: #x.email])}
      if has(x.at("orcid",default:"")){block([#x.name: #x.orcid])}
    }
    if not meta.is_blind{
      if has(g("correspondence")){block(g("correspondence"))}
      if has(g("corresponding_phone")){block([Telephone: #g("corresponding_phone")])}
      s("contact-details")
    }
  }
  set page(paper:"us-letter",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,lang:"en",region:"US")
  set par(leading:8.7pt,spacing:8.7pt,justify:true,first-line-indent:0pt)
  let part=g("document_part",d:"main")
  let journal=[International Journal of Bioprinting]
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(above:12pt,below:7pt,sticky:true)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set align(left)
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:4):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show heading.where(level:5):it=>[#emph[#it.body.]#h(.3em)]
  set math.equation(numbering:"(I)")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  set footnote(numbering:"1")
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption: set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:6pt)
  set table(inset:(x:4pt,y:4pt))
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
      if p.title!=none{block(width:100%,above:4pt,[#if has(p.number){[#strong(p.number). ]}#p.title])}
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
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,[#strong([#x.supplement #x.n]). #if x.title!=none{x.title}])}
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
            set math.equation(numbering:n=>"("+letter+"."+numbering("I",n)+")")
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
  let front()={
    if has(s("body")){block((original:[Original Research Article],short:[Short Communication],review:[Review Article],case:[Case Report],letter:[Letter to Editor],perspective:[Perspective Article],comment:[Commentary],editorial:[Editorial]).at(article))}
    author-front()
    if not meta.is_blind and has(g("equal_contribution")){block(g("equal_contribution"))}
  }
  let abstract()={
    if has(s("abstract")){heading(numbering:none,[Abstract]);s("abstract")}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let manuscript-body()={
    let body=oni-run-in-headings(s("body"))
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let method=false
    let done=false
    let extra(level:2)=if has(s("ai-methods")){heading(numbering:none,level:level,[Use of artificial intelligence]);s("ai-methods")}
    for e in nodes{
      if e.func()==heading and e.at("depth",default:0)==1{
        if method and not done{extra();done=true}
        method=e.body in ([Methods],[Materials and methods],[Materials and Methods],[Methodology])
      }
      e
    }
    if not done{extra(level:1)}
  }
  let declarations()={
    if not meta.is_blind{heading(numbering:none,[Acknowledgments]);s("acknowledgements")}
    for (k,l) in (("funding",[Funding]),("competing-interests",[Conflict of interest]),("author-contributions",[Author contributions]),("ethics-statement",[Ethics approval and consent to participate]),("consent-publication",[Consent for publication]),("data-availability",[Availability of data]),("further-disclosure",[Further disclosure]),("ai-declaration",[AI-assisted writing declaration])){
      if has(s(k)) or k in ("funding","competing-interests","ethics-statement","consent-publication","data-availability") and has(s("body")) or k=="author-contributions" and article in ("original","review") and has(s("body")) or k=="ethics-statement" and (has(s("consent-participate")) or has(s("animal-studies"))){
        heading(numbering:none,l);s(k)
        if k=="ethics-statement"{s("consent-participate");s("animal-studies")}
      }
    }
  }
  let graph()={
    set page(width:13cm,height:5cm,margin:4mm,numbering:none)
    show figure:set figure(numbering:none)
    if has(s("graphical-abstract")){s("graphical-abstract")}
    if has(s("graphical-abstract-summary")){s("graphical-abstract-summary")}
  }
  if part=="title-page"{front();declarations();return}
  if part=="back-matter"{title-line();declarations();return}
  if part=="graphical-abstract"{graph();return}
  if part=="cover-letter"{
    if meta.is_blind{title-line()}
    if not meta.is_blind{author-front();sec("cover-letter",[Cover letter])}
    return
  }
  if part in ("figures","tables"){
    source-art({manuscript-body();s("tables");s("figures");render-appendix()})
    separate-art(if part=="tables"{table}else{image})
    return
  }
  if part=="supplement"{
    block(journal)
    if meta.is_blind{title-line()}else{author-front()}
    set figure(numbering:"1")
    show figure.where(kind:image):set figure(supplement:[Supplementary Figure])
    show figure.where(kind:table):set figure(supplement:[Supplementary Table])
    set math.equation(numbering:n=>"(S"+str(n)+")")
    sec("supplementary",[Supplementary information])
    sec("supplementary-caption",[Supplementary legends])
    bib([References],12pt,8.7pt)
    return
  }
  front()
  if has(s("body")) or has(s("abstract")){pagebreak(weak:true)}
  counter(footnote).update(0)
  counter(figure.where(kind:image)).update(0)
  abstract()
  manuscript-body()
  s("tables")
  s("figures")
  render-appendix()
  if part=="preview"{declarations()}else if has(s("body")){block([The title page and back matter are supplied separately.])}
  bib([References],12pt,8.7pt)
  sec("figure-legends",[Additional figure legends])
  if part=="preview"{
    if has(s("graphical-abstract")) or has(s("graphical-abstract-summary")){heading(numbering:none,[Graphical abstract]);s("graphical-abstract");s("graphical-abstract-summary")}
    sec("supplementary",[Supplementary information])
    sec("supplementary-caption",[Supplementary legends])
    if not meta.is_blind{sec("cover-letter",[Cover letter])}
  }else{
    if has(s("graphical-abstract")) or has(s("graphical-abstract-summary")){block([Graphical abstract is supplied separately.])}
    if has(s("supplementary")) or has(s("supplementary-caption")){block([Supplementary information is supplied separately.])}
    if not meta.is_blind and (has(s("cover-letter")) ){block([Cover letter is supplied separately.])}
  }
}
