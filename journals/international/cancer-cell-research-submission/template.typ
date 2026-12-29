#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"),("competing-interests","anonymous-competing-interests"),("ai-declaration","anonymous-ai-declaration")) {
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
  let title = meta.title
  set document(title: title, author: a.map(x => x.name))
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
  let contact() = {
    if not meta.is_blind {
      let val = g("correspondence")
      if has(val) { block(width:100%,val) }
      if has(s("contact-details")) { s("contact-details");parbreak() }
      if has(g("present_address")){block([Present address: #g("present_address")])}
      for x in a.filter(x=>x.at("lead_contact",default:false)){block([Lead contact: #x.name #x.at("email",default:"")])}
      let contacts=a.filter(x=>x.at("corresponding",default:false))
      let e=a.filter(x=>has(x.at("email",default:"")))
      if contacts.len()==0 and e.len()>0{contacts=(e.first(),)}
      for x in contacts {
        if has(x.at("email", default:"")) {
          block(width:100%,[Corresponding author: #x.name (#x.email)])
        }
        if has(x.at("orcid",default:"")) {
          block(width:100%,text(size:11pt,[#x.name: #x.orcid]))
        }
      }
    }
  }
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:center)
  set text(font:latin-sans,size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:4.5pt,spacing:7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:13pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:11pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption: set par(first-line-indent:0pt,leading:4.5pt,spacing:7pt,justify:false)
  show figure.caption.where(position:top): set block(sticky:true)
  show table.cell: set par(leading:4.5pt,spacing:4.5pt,first-line-indent:0pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set table(inset:(x:4pt,y:4pt))
  let part=g("document_part",d:"initial")
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let printed(f)=numbering(f.numbering,fnum(f))
  let dest(kind,num)=label("cancer-artwork-"+(if kind==table{"table"}else{"image"})+"-"+str(num))
  let record(f)=context {
    let p=oni-parts(f)
    if p==none{return f}
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,num:printed(f),supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<cancer-artwork>])
  }
  let raw-record(body)=pdf.artifact([#metadata((origin:none,kind:table,num:none,supplement:[Table],body:body,title:none,translated:none,note:none,footnotes:[]))<cancer-artwork>])
  show ref:r=>context {
    let x=r.element
    if x!=none and x.func()==figure and x.kind in (image,table) and query(<cancer-artwork>).any(m=>m.value.origin==x.location()){
      let label-text=if r.supplement==auto{x.supplement}else{r.supplement}
      link(dest(x.kind,query(<cancer-artwork>).position(m=>m.value.origin==x.location())),[#if label-text!=none{[#label-text ]}#printed(x)])
    }else{r}
  }
  show footnote.entry:f=>context {
    if not query(<cancer-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<source-note>).any(m=>m.value==f.note.location()){f}
  }
  let table-body(body)=context {
    let start=here()
    counter("cancer-table-note").update(0)
    {
      show footnote:f=>{
        counter("cancer-table-note").step()
        context{
          let mark=numbering("a",counter("cancer-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<cancer-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<cancer-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let deferred(kind,images:false)=context {
    let items=query(<cancer-artwork>).enumerate().filter(((i,m))=>m.value.kind==kind)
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
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:18pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)) or x.at("lead_contact",default:false) or x.at("corresponding",default:false){super([#marks(x)#if x.at("lead_contact",default:false){[†]}#if x.at("corresponding",default:false){text("*")}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:10pt,[#super(str(i+1)) #u.name]))}
      contact()
    }
    sec("abstract",[Summary])
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let body-and-statements()={
    s("body")
    if part=="final" or ("lead-contact","materials-availability","data-availability","resource-availability").any(k=>has(s(k))){
      heading(numbering:none)[Resource Availability]
      if not meta.is_blind{
        s("resource-availability")
        if part=="final" or has(s("lead-contact")){heading(level:2,numbering:none)[Lead Contact];s("lead-contact")}
      }
      for (k,t) in (("materials-availability",[Materials Availability]),("data-availability",[Data and Code Availability])){
        if part=="final" or has(s(k)){heading(level:2,numbering:none,t);s(k)}
      }
    }
    if not meta.is_blind{
      sec("acknowledgements",[Acknowledgments])
      sec("funding",[Funding])
      if part=="final" and not has(s("author-contributions")){heading(numbering:none)[Author Contributions]}else{sec("author-contributions",[Author Contributions])}
    }
    if part=="final" and not has(s("competing-interests")){heading(numbering:none)[Declaration of Interests]}else{sec("competing-interests",[Declaration of Interests])}
    sec("ai-declaration",[Declaration of Generative AI and AI-assisted Technologies])
    s("figures")
    s("tables")
  }
  let methods()={
    let parts=(("model-details",[Experimental Model and Study Participant Details]),("method-details",[Method Details]),("statistics",[Quantification and Statistical Analysis]),("additional-resources",[Additional Resources]))
    if has(s("star-methods")) or parts.any(x=>has(s(x.first()))){
      heading(numbering:none)[STAR★METHODS]
      s("star-methods")
      for (k,t) in parts{if has(s(k)){heading(level:2,numbering:none,t);s(k)}}
    }
    sec("supplementary-caption",[Supplemental Video and Excel Table Titles and Legends])
  }
  let capture-artwork(body)={
    show figure.where(kind:image):record
    show figure.where(kind:table):record
    show table:raw-record
    body
  }
  let supplement()={
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    set heading(numbering:none)
    sec("appendix",[Supplemental Appendices])
    sec("supplementary",[Supplemental Information])
  }
  if part in ("initial","final","complete"){
    front()
    if part=="final"{
      capture-artwork(body-and-statements())
      context{
        if query(<cancer-artwork>).any(m=>m.value.kind==image) or has(s("figure-legends")){
          heading(numbering:none)[Figure Titles and Legends]
          s("figure-legends")
          deferred(image)
          if query(<cancer-artwork>).any(m=>m.value.kind==image){block(width:100%,text(style:"italic",[Original figures are supplied separately.]))}
        }
      }
      context{if query(<cancer-artwork>).any(m=>m.value.kind==table){heading(numbering:none)[Tables];deferred(table)}}
      capture-artwork(methods())
    }else{
      body-and-statements()
      sec("figure-legends",[Figure Titles and Legends])
      methods()
    }
    bib([References],11pt,4.5pt)
    if part=="complete" or part=="initial"{
      if has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);supplement()}
      if has(s("key-resources-table")){pagebreak(weak:true);sec("key-resources-table",[Key Resources Table])}
    }else{
      for (ks,msg) in ((("appendix","supplementary"),[Supplemental information is supplied separately.]),(("key-resources-table",),[The Key Resources Table is supplied separately.])){
        if ks.any(k=>has(s(k))){block(width:100%,text(style:"italic",msg))}
      }
    }
    if part!="complete"{
      for (ks,msg) in ((("highlights","etoc-blurb"),[Highlights and the eTOC blurb are supplied separately.]),(("graphical-abstract",),[The graphical abstract is supplied separately.]),(("cover-letter",),[The cover letter is supplied separately.])){
        if ks.any(k=>has(s(k))){block(width:100%,text(style:"italic",msg))}
      }
    }
    if part=="complete"{
      for (k,t) in (("highlights",[Highlights]),("etoc-blurb",[eTOC Blurb]),("graphical-abstract",[Graphical Abstract]),("cover-letter",[Cover Letter])){
        if has(s(k)){pagebreak(weak:true);sec(k,t)}
      }
    }
  }
  if part=="supplement"{
    set page(numbering:none)
    supplement()
    bib([References],11pt,4.5pt)
  }
  if part=="krt"{sec("key-resources-table",[Key Resources Table])}
  if part=="highlights"{sec("highlights",[Highlights]);sec("etoc-blurb",[eTOC Blurb])}
  if part=="graphical-abstract"{sec("graphical-abstract",[Graphical Abstract])}
  if part=="cover" and not meta.is_blind{sec("cover-letter",[Cover Letter])}
  if part=="figures"{
    set footnote.entry(separator:none)
    {
      show figure:f=>if f.kind in (image,table){record(f)}
      show table:raw-record
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact({body-and-statements();methods()})
    }
    deferred(image,images:true)
  }
}
