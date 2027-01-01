#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("consent-publication","data-availability","ethics-statement","competing-interests","consent-participate","animal-studies","funding","author-contributions","ai-declaration","ai-methods") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title: if has(meta.title) { meta.title } else { "Manuscript" }, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let emails=a.filter(x=>has(x.at("email",default:"")))
  let title-note=has(s("author-contributions")) or has(s("funding")) or has(s("competing-interests"))
  let note-start=if title-note{1}else{0}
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
      if x in c{
        block(width:100%,[#if x in c{[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:12pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,[#meta.title#if title-note{super("1")}]))}
    if a.len()>0{
      block(width:100%,below:8pt,a.enumerate().map(((i,x))=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in emails{super(str(note-start + emails.position(v=>v==x)+1))}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
  }
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,lang:"en",region:"US")
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:20pt,below:12pt,sticky:true)
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show table.cell: set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  show footnote.entry: set par(first-line-indent:0pt,leading:6pt)
  set table(inset:(x:4pt,y:4pt))
  let source-art(content, main:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<export-art>])
      if main{block(width:100%,if f.kind==table{[#f.supplement #if n!=none{n} appears after the references.]}else{[#f.supplement #if n!=none{n} is supplied separately. The legend follows the references.]})}
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
      if main{block([Table appears after the references.])}
    }
    if main{content
    }else{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()) and not query(<cd-text-note>).any(m=>m.value.loc==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let signs=("*","†","‡","§","||","¶")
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
  show: oni-figures
  let separate-art(kind, legends:false, tail:false, art-only:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#strong([#x.supplement #x.n]) #if x.title!=none{x.title}]}
      if not legends and (i>0 or tail){pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,if art-only{[#x.supplement #x.n]}else{caption})}
      if not art-only and x.translated!=none{block(x.translated)}
      if not art-only and x.note!=none{block(x.note)}
      if not art-only{x.footnotes}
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
  let part=g("document_part",d:"main")
  let article=g("article_type",d:"original")
  let title-line()=if has(meta.title){block(width:100%,below:10pt,strong(meta.title))}
  let front()={
    if has(s("body")){block((original:[Original Article],meta:[Meta Analysis],trial:[Trial Design],review:[Review],guideline:[Consensus and Guideline],perspective:[Perspective],correspondence:[Correspondence],editorial:[Editorial]).at(article))}
    author-front()
    if has(g("word_count")){block([Main text word count: #g("word_count")])}
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
    if has(s("body")) or has(s("funding")) or has(s("competing-interests")){
      heading(numbering:none,[Conflicts of Interest and Source of Funding:])
      s("competing-interests")
      if has(s("funding")){block(s("funding"))}
    }
  }
  let notes-page()=context{
    let entries=query(<cd-text-note>).map(m=>m.value)
    if title-note or emails.len()>0 or entries.len()>0 or author-notes.len()>0{
      pagebreak(weak:true)
      heading(numbering:none,[Footnotes])
      if title-note{block([#super("1") #s("author-contributions") #s("funding") #s("competing-interests")])}
      for (i,x) in emails.enumerate(){block([#super(str(note-start+i+1)) #x.name: #x.email])}
      for x in author-notes{block([#x.name: #if has(x.at("note",default:"")){x.note} #if has(x.at("present_address",default:"")){[Present address: #x.present_address]}])}
      for e in entries{block([#super(e.mark) #e.body])}
    }
  }
  let abstract()={
    let keys=if article=="review"{((("abstract-objective","abstract-background"),[Objective]),(("abstract-data-sources",),[Data sources]),(("abstract-study-selection","abstract-methods"),[Study selection]),(("abstract-results",),[Results]),(("abstract-conclusions",),[Conclusions]))}else{((("abstract-objective","abstract-background"),[Objective]),(("abstract-methods","abstract-data-sources","abstract-study-selection"),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusions",),[Conclusion]))}
    let present=has(s("abstract")) or keys.any(x=>x.first().any(k=>has(s(k))))
    let allowed=article not in ("perspective","editorial","correspondence")
    if present and (allowed or part=="preview"){
      pagebreak(weak:true)
      title-line()
      heading(numbering:none,[Abstract])
      s("abstract")
      let structured=article in ("original","meta") or article=="review" and g("review_abstract_format",d:"unstructured")=="structured"
      for (group,l) in keys{if group.any(k=>has(s(k))){block(if structured{[*#l:* #group.map(s).join([ ])]}else{group.map(s).join([ ])})}}
      if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    }else{
      if present{block([This article type does not include an abstract. The abstract is retained in the complete proof.])}
      if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    }
  }
  let manuscript-body()={
    show footnote:f=>context{
      if part in ("main","preview"){
        counter("cd-text-note").step()
        context{let mark=str(note-start+emails.len()+counter("cd-text-note").get().first());[#super(mark)#metadata((mark:mark,body:f.body,loc:f.location()))<cd-text-note>]}
      }
    }
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let intro=false
    let method=false
    let did-intro=false
    let did-method=false
    let extra(level:2)={
      for (k,l) in (("ethics-statement",[Ethics approval]),("consent-participate",[Informed consent]),("consent-publication",[Consent for publication]),("animal-studies",[Animal ethics]),("ai-methods",[Use of AI]),("ai-declaration",[AI-assisted technologies])){
        if has(s(k)){heading(numbering:none,level:level,l);s(k)}
      }
    }
    for e in nodes{
      if e.func()==heading and e.at("depth",default:0)==1{
        if intro and not did-intro{if has(s("reporting-statement")){block(s("reporting-statement"))};did-intro=true}
        if method and not did-method{extra();did-method=true}
        intro=e.body in ([Introduction],[Background])
        method=e.body in ([Methods],[Materials and Methods],[Materials and methods],[Methodology])
      }
      e
    }
    if not did-intro and has(s("reporting-statement")){block(s("reporting-statement"))}
    if not did-method{extra(level:1)}
  }
  if part=="title-page"{front();notes-page();return}
  if part=="cover-letter"{title-line();if not meta.is_blind{contact();sec("cover-letter",[Cover letter]);sec("funding",[Funding]);sec("competing-interests",[Conflicts of interest])};return}
  if part=="supplement"{
    title-line()
    set figure(numbering:n=>"S"+str(n))
    sec("supplementary",[Supplemental Digital Content])
    sec("supplementary-caption",[Supplemental legends])
    if not meta.is_blind{sec("reporting-checklist",[Reporting checklist])}
    bib([References],12pt,15.6pt)
    return
  }
  if part in ("figures","tables","captions"){
    source-art({manuscript-body();s("tables");s("figures");render-appendix()})
    {set par(leading:if part=="tables"{8.7pt}else{15.6pt},spacing:if part=="tables"{8.7pt}else{15.6pt});separate-art(if part=="tables"{table}else{image},legends:part=="captions")}
    if part=="captions"{s("figure-legends")}
    return
  }
  front()
  notes-page()
  if has(s("abbreviations")){pagebreak(weak:true);sec("abbreviations",[Abbreviations])}
  abstract()
  if has(s("body")){pagebreak(weak:true)}
  source-art({manuscript-body();s("tables");s("figures");render-appendix()},main:true)
  if not meta.is_blind{sec("acknowledgements",[Acknowledgments])}
  if has(s("data-availability")) or has(s("body")) and article in ("original","meta"){heading(numbering:none,[Data Availability Statement]);s("data-availability")}
  bib([References],12pt,15.6pt)
  {set par(leading:8.7pt,spacing:8.7pt);separate-art(table,tail:true)}
  context if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure legends]);separate-art(image,legends:true);s("figure-legends")}
  if part=="preview"{
    separate-art(image,tail:true,art-only:true)
    sec("supplementary",[Supplemental Digital Content])
    sec("supplementary-caption",[Supplemental legends])
    if not meta.is_blind{sec("reporting-checklist",[Reporting checklist]);sec("cover-letter",[Cover letter])}
  }else{
    if has(s("supplementary")) or has(s("supplementary-caption")){block([Supplemental digital content is supplied separately.])}
    if not meta.is_blind and has(s("reporting-checklist")){block([Reporting checklist is supplied separately.])}
    if not meta.is_blind and has(s("cover-letter")){block([Cover letter is supplied separately.])}
  }
}
