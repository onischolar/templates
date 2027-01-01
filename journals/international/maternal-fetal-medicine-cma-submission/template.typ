#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("consent-publication","data-availability","ethics-statement","competing-interests","consent-participate","funding","author-contributions","ai-declaration","ai-methods") {k+"-blind"} else {k}, default: [])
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
        block(width:100%,[#if x in c{[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:12pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    set par(first-line-indent:0pt)
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.enumerate().map(((i,x))=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#if has(x.at("note",default:"")){x.note}#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("1",i+1)) #u.name]))}
    }
    contact()
  }
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,lang:"en",region:"US")
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:20pt,below:12pt,sticky:true)
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set footnote(numbering:"1")
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  show footnote.entry: set text(size:12pt)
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
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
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
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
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
  let main-disclosure()={
    if not meta.is_blind{sec("acknowledgements",[Acknowledgments])}
    sec("author-contributions",[Author contributions])
    if has(s("body")) or has(s("funding")) or has(s("competing-interests")){
      heading(numbering:none,[Conflicts of Interest and Source of Funding:])
      s("competing-interests")
      if has(s("funding")){block(s("funding"))}
    }
    sec("ai-declaration",[Declaration of AI-assisted technologies])
  }
  let title-front()={
    if has(s("body")){block((original:[Original Article],meta:[Meta Analysis],review:[Review],protocol:[Study Protocol],guideline:[Guideline Article],perspective:[Perspective],observation:[Clinical Observation],case:[Case Report],correspondence:[Correspondence],opinion:[Opinion],comment:[Comment],editorial:[Editorial]).at(article))}
    author-front()
    for (k,l) in (("total_pages",[Total pages]),("photo_count",[Photographs]),("word_count",[Main text word count]),("abstract_word_count",[Abstract word count]),("trial_registration",[Trial registration])){
      if has(g(k)){block([#l: #g(k)])}
    }
    main-disclosure()
  }
  let abstract()={
    let keys=("abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusions","abstract-discussion","abstract-data-sources","abstract-study-selection","abstract-registration")
    let present=has(s("abstract")) or keys.any(k=>has(s(k)))
    let permitted=article in ("original","meta","review","case","guideline","protocol")
    if article=="meta" and meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    if present and (permitted or part=="preview"){
      heading(numbering:none,[Abstract])
      s("abstract")
      let structured=article in ("original","meta","protocol") or article=="review" and g("review_abstract_format",d:"structured")=="structured"
      let labels=if article=="protocol"{((("abstract-background","abstract-objective"),[Background]),(("abstract-methods","abstract-data-sources","abstract-study-selection"),[Methods/Design]),(("abstract-results","abstract-discussion","abstract-conclusions"),[Discussion]),(("abstract-registration",),[Trial Registration]))}else if article=="review"{((("abstract-objective","abstract-background"),[Objective]),(("abstract-data-sources",),[Data sources]),(("abstract-study-selection","abstract-methods"),[Study selection]),(("abstract-results",),[Results]),(("abstract-conclusions","abstract-discussion"),[Conclusions]),(("abstract-registration",),[Trial registration]))}else{((("abstract-objective","abstract-background"),[Objective]),(("abstract-methods","abstract-data-sources","abstract-study-selection"),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusions","abstract-discussion"),[Conclusion]),(("abstract-registration",),[Trial registration]))}
      for (group,l) in labels{if group.any(k=>has(s(k))){block(if structured{[*#l:* #group.map(s).join([ ])]}else{group.map(s).join([ ])})}}

    }else if present{block([This article type does not include an abstract. The abstract is retained in the complete proof.])}
    if article!="meta" and meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let manuscript-body()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let method=false
    let done=false
    let extra(level:2)={
      for (k,l) in (("ethics-statement",[Ethics approval]),("consent-participate",[Informed consent]),("consent-publication",[Consent for publication]),("ai-methods",[Use of AI in the research])){
        if has(s(k)){heading(numbering:none,level:level,l);s(k)}
      }
    }
    for e in nodes{
      if e.func()==heading and e.at("depth",default:0)==1{
        if method and not done{extra();done=true}
        method=e.body in ([Methods],[Materials and Methods],[Materials and methods],[Method],[Methodology])
      }
      e
    }
    if not done{extra(level:1)}
  }
  if part=="title-page"{title-front();return}
  if part=="cover-letter"{title-line();if not meta.is_blind{contact();sec("cover-letter",[Cover letter])};return}
  if part=="supplement"{
    title-line()
    heading(numbering:none,[Supplemental Digital Content])
    set figure(numbering:n=>"S"+str(n))
    s("supplementary")
    s("supplementary-caption")
    bib([References],12pt,15.6pt)
    return
  }
  if part in ("figures","tables","captions"){
    source-art({manuscript-body();s("tables");s("figures");render-appendix()})
    {set par(leading:if part=="tables"{8.7pt}else{15.6pt},spacing:if part=="tables"{8.7pt}else{15.6pt});separate-art(if part=="tables"{table}else{image},legends:part=="captions")}
    if part=="captions"{s("figure-legends")}
    return
  }
  if part=="preview"{title-front();if has(s("body")) or has(s("abstract")){pagebreak(weak:true)};title-line()}
  else{author-front()}
  abstract()
  source-art({manuscript-body();s("tables");s("figures");render-appendix()},main:true)
  if part!="preview"{main-disclosure()}
  if has(s("body")) and article in ("original","meta","case","observation","correspondence") or has(s("data-availability")){heading(numbering:none,[Data Availability Statement]);s("data-availability")}
  bib([References],12pt,15.6pt)
  {set par(leading:8.7pt,spacing:8.7pt);separate-art(table,tail:true)}
  context if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
    pagebreak(weak:true)
    heading(numbering:none,[Figure legends])
    separate-art(image,legends:true)
    s("figure-legends")
  }
  if part=="preview"{
    separate-art(image,tail:true,art-only:true)
    sec("supplementary",[Supplemental Digital Content])
    sec("supplementary-caption",[Supplemental legends])
    if not meta.is_blind{sec("cover-letter",[Cover letter])}
  }else{
    if has(s("supplementary")) or has(s("supplementary-caption")){block([Supplemental digital content is supplied separately.])}
    if not meta.is_blind and has(s("cover-letter")){block([Cover letter is supplied separately.])}
  }
}
