#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"),("competing-interests","anonymous-competing-interests"),("ai-declaration","anonymous-ai-declaration"),("ethics-statement","anonymous-ethics-statement")) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let part=g("document_part",d:"main")
  let body-size=if g("font_size",d:"12")=="14"{14pt}else{12pt}
  let lead=1.3*body-size
  let face=if g("font_family",d:"times")=="arial"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif}
  set document(title: meta.title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x) = units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,outlined:false,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering:none,outlined:false,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
      else{s("bib_manual")}
    }
  }
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:face,size:body-size,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:0pt)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:true) and part in ("main","preview")
  show selector(figure).or(footnote.entry).or(raw):set par.line(numbering:none)
  set heading(numbering:"1.1")
  show heading:set text(size:body-size,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:20pt,below:lead,sticky:true)
  show heading.where(level:2):set text(size:body-size,style:"italic")
  show heading.where(level:3):set text(size:body-size,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption: set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show table.cell: set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  set table(inset:(x:4pt,y:4pt))
  let printed(f)=numbering(f.numbering,counter(figure.where(kind:f.kind)).at(f.location()).first())
  let dest(kind,num)=label("ceri-deferred-"+(if kind==table{"table"}else{"image"})+"-"+str(num))
  let record(f)=context {
    let p=oni-parts(f)
    if p==none{return f}
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,num:printed(f),supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<ceri-deferred>])
  }
  let raw-record(body)=pdf.artifact([#metadata((origin:none,kind:table,num:none,supplement:[Table],body:body,title:none,translated:none,note:none,footnotes:[]))<ceri-deferred>])
  show ref:r=>context {
    let x=r.element
    if x!=none and x.func()==figure and x.kind in (image,table) and query(<ceri-deferred>).any(m=>m.value.origin==x.location()){
      let label-text=if r.supplement==auto{x.supplement}else{r.supplement}
      link(dest(x.kind,query(<ceri-deferred>).position(m=>m.value.origin==x.location())),[#if label-text!=none{[#label-text ]}#printed(x)])
    }else{r}
  }
  show footnote.entry:f=>context {
    if not query(<composite-table-note>).any(m=>m.value.loc==f.note.location()){f}
  }
  let table-body(body)=context {
    let start=here()
    counter("composite-table-note").update(0)
    {
      show footnote:f=>{
        counter("composite-table-note").step()
        context{
          let mark=numbering("a",counter("composite-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<composite-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<composite-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let deferred(kind,images:false)=context {
    let items=query(<ceri-deferred>).enumerate().filter(((i,m))=>m.value.kind==kind)
    for (i,m) in items{
      let x=m.value
      if kind==table or images{pagebreak(weak:true)}
      let cap=if x.num==none and x.title==none{none}else{[#strong[#x.supplement #x.num.] #if x.title!=none{x.title}]}
      if not images{pdf.artifact([#metadata(none)#dest(kind,i)])}
      if kind==table{
        if cap!=none{block(width:100%,below:6pt,sticky:true,cap)}
        table-body(x.body)
      }else if images{
        block(width:100%,sticky:true,strong[#x.supplement #x.num])
        align(center,x.body)
      }else{block(width:100%,cap)}
      if not images{
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        x.footnotes
      }
    }
  }
  let front()={
    if has(meta.title){block(width:100%,below:10pt,text(size:body-size+2pt,weight:"bold",meta.title))}
    if a.len()>0{
      let contacts=a.filter(x=>x.at("corresponding",default:false))
      if contacts.len()==0{contacts=a.filter(x=>has(x.at("email",default:""))).slice(0,calc.min(1,a.filter(x=>has(x.at("email",default:""))).len()))}
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(","))}#if x in contacts{footnote(numbering:_=>"*",[#x.name #x.at("email",default:"") #g("phone_fax") #g("correspondence")])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u.name])}
      if has(g("short_title")){block([Running title: #g("short_title")])}
      if has(g("present_address")){block([Present address: #g("present_address")])}
      if has(s("contact-details")){s("contact-details");parbreak()}
    }
  }
  let title-fields()={
    if not meta.is_blind{
      sec("acknowledgements",[Acknowledgments])
      sec("funding",[Funding])
      sec("author-contributions",[CREDIT Author Statement])
      sec("competing-interests",[Conflict of Interest])
    }
  }
  if part=="title-page"{front();title-fields()}
  let manuscript-art-source() = {
    let body=s("body")
    let is-method(h)=h.func()==heading and h.depth==1 and lower(h.body.at("text",default:"")) in ("methods","material and methods","materials and methods","experimental","methodology","patients and methods")
    if has(s("ethics-statement")){
      if body.at("children",default:(body,)).any(is-method){
        show heading.where(level:1):h=>{h;if is-method(h){heading(level:2,numbering:none)[Ethics statement];s("ethics-statement")}}
        body
      }else{
        body
        heading(numbering:none)[Material and methods]
        heading(level:2,numbering:none)[Ethics statement]
        s("ethics-statement")
      }
    }else{body}
    if part=="preview"{title-fields()}
    if meta.is_blind{sec("competing-interests",[Conflict of Interest])}
    if part=="main" and not meta.is_blind and ("acknowledgements","funding","author-contributions","competing-interests").any(k=>has(s(k))){block(width:100%,text(style:"italic",[Named declarations are supplied with the separate title page.]))}
    sec("data-availability",[Data availability])
    sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies])
    if has(s("tables")){s("tables")}
    if has(s("figures")){s("figures")}
    if has(s("appendix")) {
      let ap=s("appendix")
      let pieces=if ap.has("children"){ap.children}else{(ap,)}
      let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,starts.len())) {
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{starts.at(i)}
        let stop=starts.at(i+1,default:pieces.len())
        counter(heading).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
          show heading.where(level:1): h=>block(width:100%,above:20pt,below:lead,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
          show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
          show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          if starts.len()==0{heading(level:1,[Appendix])}
          pieces.slice(start,stop).join()
        }
      }
    }
  }
  if part in ("preview","main") {
    front()
    if has(s("abstract")) or ("abstract-background","abstract-aim","abstract-methods","abstract-results","abstract-conclusions","abstract-key-concepts").any(k=>has(s(k))){
      heading(numbering:none)[Abstract]
      s("abstract")
      let review=g("article_type",d:"original")=="review"
      for (k,t) in (("abstract-background",if review{[Background]}else{[Introduction]}),("abstract-aim",if review{[Aim of Review]}else{[Objectives]}),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]),("abstract-key-concepts",[Key Scientific Concepts of Review])){
        if has(s(k)){block(width:100%,[#strong[#t:] #s(k)])}
      }
      if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
    }
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    sec("abbreviations",[Abbreviations])
    {
      show figure.where(kind:image):it=>record(it)
      show figure.where(kind:table):it=>record(it)
      show table:raw-record
      manuscript-art-source()
    }
    bib([References],body-size,lead)
    deferred(table)
    if part == "main" {
      if has(s("highlights")){block(width:100%,text(style:"italic",[Research Highlights are supplied separately.]))}
      if has(s("graphical-abstract")){block(width:100%,text(style:"italic",[Graphical abstract is supplied separately.]))}
      if not meta.is_blind and has(s("cover-letter")){block(width:100%,text(style:"italic",[The cover letter is supplied separately.]))}
      if has(s("supplementary")) {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supplementary material supplied separately.]))
      }
    }
    context {
      if query(<ceri-deferred>).any(m=>m.value.kind==image) or has(s("figure-legends")){
        pagebreak(weak:true)
        heading(numbering:none,outlined:false)[Figure captions]
        s("figure-legends")
        deferred(image)
        if part=="main" and query(<ceri-deferred>).any(m=>m.value.kind==image){
          block(width:100%,above:6pt,text(style:"italic",[Figure sheets follow the legends.]))
        }
      }
    }
    deferred(image,images:true)
    if not meta.is_blind and has(s("author-biographies")){
      if part=="preview"{pagebreak(weak:true);sec("author-biographies",[Author Biographies])}else{block(width:100%,text(style:"italic",[Author biographies and portraits are supplied separately.]))}
    }
  }
  if part=="supplement" or (part=="preview" and has(s("supplementary"))) {
    if part=="preview"{pagebreak(weak:true)}
    sec("supplementary",[Supplementary material])
    if part=="supplement" and has(s("supplementary")) {bib([References],body-size,lead)}
  }
  if part=="highlights" or (part=="preview" and has(s("highlights"))){
    if part=="preview"{pagebreak(weak:true)}
    sec("highlights",[Research Highlights])
  }
  if part=="graphical-abstract" or (part=="preview" and has(s("graphical-abstract"))){
    if part=="preview"{pagebreak(weak:true)}
    show figure:f=>f.body
    s("graphical-abstract")
  }
  if not meta.is_blind and part=="biographies"{sec("author-biographies",[Author Biographies])}
  if not meta.is_blind and (part=="cover-letter" or (part=="preview" and has(s("cover-letter")))){
    if part=="preview"{pagebreak(weak:true)}
    sec("cover-letter",[Cover Letter])
  }
}
