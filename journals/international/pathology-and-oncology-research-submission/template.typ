#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("data-availability","ethics-statement","competing-interests","consent-participate","consent-publication","funding","author-contributions","ai-declaration") {k+"-blind"} else {k}, default: [])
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
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:18pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{[#if has(x.at("note",default:"")){[ (#x.note)]}#if has(x.at("present_address",default:"")){[ (Present address: #x.present_address)]}]}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:9pt,[#super(numbering("1",i+1)) #u.name]))}
    }
    contact()
  }
  set page(paper:"a4",margin:(x:19.05mm,y:25.4mm),numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:10.5pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,lang:"en",region:"US")
  set par(leading:4pt,spacing:4pt,justify:true,first-line-indent:(amount:21pt,all:true))
  let part=g("document_part",d:"main")
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:18pt,below:18pt,sticky:true)
  show heading.where(level:2):set block(above:12pt,below:12pt)
  show heading.where(level:3):set block(above:8pt,below:8pt)
  show heading.where(level:2):set text(size:10.5pt,style:"italic")
  show heading.where(level:3):set align(left)
  show heading.where(level:3):set text(size:10.5pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10.5pt,weight:"regular")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set footnote(numbering:"1")
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption: set text(size:9pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:9pt)
  show table.cell: set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  show footnote.entry: set text(size:10.5pt)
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
          let mark=str(n)
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,text(size:8pt,[#super(m.value.mark) #m.value.body]))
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
            counter(math.equation).update(0)
            show figure.where(kind:image):set figure(supplement:[Appendix Fig.])
            show figure.where(kind:table):set figure(supplement:[Appendix Table])
            set math.equation(numbering:n=>"("+letter+"."+str(n)+")")
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:14pt,below:5pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }

  let title-line()=if has(meta.title){block(width:100%,below:10pt,{set par(first-line-indent:0pt);text(weight:"bold",size:18pt,meta.title)})}
  let article=g("article_type",d:"original")
  let article-label=(original:[Original Research],review:[Review],systematic:[Systematic Review],case:[Case Report],guideline:[Guideline],brief:[Brief Research Report],mini:[Mini Review],hypothesis:[Hypothesis & Theory],protocol:[Study Protocol],letter:[Letter to the Editor],editorial:[Editorial],commentary:[Commentary]).at(article)
  let front-info()={
    let ab=("abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusions","abstract-ethics-dissemination")
    if has(s("abstract")) or ab.any(k=>has(s(k))) or has(g("trial_registration")){
      heading(numbering:none,[Abstract])
      s("abstract")
      let structured=article in ("original","systematic","case","guideline","protocol","brief")
      if structured{
        if has(s("abstract-background")) or has(s("abstract-objective")){block([*Background/Aims:* #s("abstract-background") #s("abstract-objective")])}
        let pairs=if article=="protocol"{(("abstract-methods",[Methods and Analysis]),("abstract-ethics-dissemination",[Ethics and Dissemination]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))}else{(("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]),("abstract-ethics-dissemination",[Ethics and Dissemination]))}
        for (k,l) in pairs{if has(s(k)){block([*#l:* #s(k)])}}
      }else{
        for k in ab{if has(s(k)){s(k)}}
      }
      if has(g("trial_registration")){block([*Clinical Trial Registration:* #g("trial_registration")])}
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let manuscript-body()={
    set heading(numbering:"1.1.")
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>]);[(#f.body)]}
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let method=false
    let done=false
    let extras(level:2)={
      if has(s("ethics-statement")) or has(s("consent-participate")) or has(s("consent-publication")){
        heading(numbering:none,level:level,[Ethical Considerations])
        s("ethics-statement")
        if has(s("consent-participate")){block([Consent to participate: #s("consent-participate")])}
        if has(s("consent-publication")){block([Consent for publication: #s("consent-publication")])}
      }
    }
    for e in nodes{if e.func()==heading and e.at("depth",default:0)==1{if method and not done{extras();done=true};method=e.body in ([Methods],[Research methods and design],[Materials and Methods],[Materials and methods])};e}
    if not done{extras(level:1)}
  }
  let disclosures()={
    sec("data-availability",[Availability of Data and Materials])
    sec("author-contributions",[Author Contributions])
    if has(s("ethics-statement")) or has(s("consent-participate")) or has(s("consent-publication")){heading(numbering:none,[Ethics Approval and Consent to Participate]);s("ethics-statement");s("consent-participate");s("consent-publication")}
    if not meta.is_blind{sec("acknowledgements",[Acknowledgment])}
    sec("funding",[Funding])
    if has(s("body")) or has(s("competing-interests")){
      heading(numbering:none,[Conflicts of Interest])
      if has(s("competing-interests")){s("competing-interests")}else if not meta.is_blind and g("conflict_status")=="none"{[The authors declare there are no conflicts of interest.]}
    }
    sec("ai-declaration",[Declaration of AI and AI-assisted Technologies in the Writing Process])
  }
  let title-page()={
    set par(first-line-indent:0pt,justify:false)
    block(above:18pt,text(style:"italic",article-label))
    author-front()
    if not meta.is_blind{
      for (k,l) in (("corresponding_phone",[Tel:]),("corresponding_fax",[Fax:]),("equal_contribution",[Equal contribution:])){if has(g(k)){block([#l #g(k)])}}
    }
    for (k,l) in (("word_count",[Word count:]),("abstract_word_count",[Abstract word count:]),("figure_table_count",[Figures and tables:])){if has(g(k)){block([#l #g(k)])}}
  }
  if part=="title-page"{title-page();disclosures();return}
  if part=="cover-letter"{
    title-page()
    if not meta.is_blind{sec("cover-letter",[Cover Letter]);sec("reporting-checklist",[Supporting documentation])}
    return
  }
  if part in ("figures","tables","captions"){
    source-art({manuscript-body();s("tables");s("figures");render-appendix()})
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    if part=="captions"{s("figure-legends")}
    return
  }
  if part=="graphical-abstract"{set page(width:18cm,height:auto,margin:5mm,numbering:none);show figure:f=>f.body;s("graphical-abstract");return}
  if part=="supplement"{title-line();show figure.where(kind:image):set figure(supplement:[Supplementary Fig.]);show figure.where(kind:table):set figure(supplement:[Supplementary Table]);sec("supplementary",[Supplementary Material]);if not meta.is_blind{sec("reporting-checklist",[Supporting documentation])};bib([References and Notes],9pt,4pt);return}
  if not meta.is_blind{title-page();if has(s("body")) or has(s("abstract")){pagebreak(weak:true)}}
  title-line()
  front-info()
  counter(heading).update(0)
  manuscript-body()
  s("tables")
  s("figures")
  sec("supplementary-caption",[Supplementary Material])
  disclosures()
  bib([References and Notes],9pt,4pt)
  sec("figure-legends",[Additional figure legends])
  render-appendix()
  if part=="preview"{
    sec("supplementary",[Supplementary Material])
    sec("graphical-abstract",[Graphical Abstract])
    if not meta.is_blind{sec("reporting-checklist",[Supporting documentation]);sec("cover-letter",[Cover letter])}
  }else{
    if has(s("supplementary")){block([Supplementary material is supplied separately.])}
    if has(s("graphical-abstract")){block([Graphical abstract is supplied separately.])}
    if not meta.is_blind and has(s("reporting-checklist")){block([Supporting documentation is supplied separately.])}
    if not meta.is_blind and has(s("cover-letter")){block([Cover letter details are supplied separately.])}
  }
}
