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
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x) = units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let enname(x) = if has(x.at("name_en", default: "")) { x.name_en } else { x.name }
  let enunit(x) = if has(x.at("name_en", default: "")) { x.name_en } else { x.name }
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
      if has(g("phone_fax")){block([Phone and fax: #g("phone_fax")])}
      let contacts=a.filter(x=>x.at("corresponding",default:false))
      let e=a.filter(x=>has(x.at("email",default:"")))
      if contacts.len()==0 and e.len()>0{contacts=(e.first(),)}
      for x in contacts {
        if has(x.at("email", default:"")) {
          block(width:100%,[Corresponding author: #x.name (#x.email)])
        }
        if has(x.at("orcid",default:"")) {
          block(width:100%,text(size:12pt,[#x.name: #x.orcid]))
        }
      }
    }
  }
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:20pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:13pt,spacing:13pt)

  set table(inset:(x:4pt,y:4pt))
  let part=g("document_part",d:"main")
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let printed(f)=numbering(f.numbering,fnum(f))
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
    if not query(<composite-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<source-note>).any(m=>m.value==f.note.location()){f}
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

  if part=="title-page" {
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
    if a.len()>0 {
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(","))}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    if not meta.is_blind {
      contact()

    }
  }
  let manuscript-art-source() = {
      s("body")
    if not meta.is_blind {sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding]);sec("author-contributions",[CRediT authorship contribution statement])}
    sec("competing-interests",[Declaration of competing interest])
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
          show heading.where(level:1): h=>block(width:100%,above:20pt,below:15.6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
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
    if has(meta.title) {block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
    if a.len()>0 {
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(","))}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    if not meta.is_blind{contact()}
    sec("abstract",[Abstract])
    let abbr=if has(s("abbreviations")){footnote(s("abbreviations"))}else{[]}
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")#abbr])}
    else if has(s("abbreviations")){block([Abbreviations#abbr])}
    {
      show figure.where(kind:image):it=>record(it)
      show figure.where(kind:table):it=>record(it)
      show table:raw-record
      manuscript-art-source()
    }
    bib([References],12pt,15.6pt)
    if part == "main" {
      if has(s("highlights")){block(width:100%,text(style:"italic",[Highlights supplied separately.]))}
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
          block(width:100%,above:6pt,text(style:"italic",[Figures are supplied separately.]))
        }
      }
    }
    deferred(table)
    if part=="preview"{deferred(image,images:true)}
  }
  if part=="supplement" or (part=="preview" and has(s("supplementary"))) {
    if part=="preview"{pagebreak(weak:true)}
    sec("supplementary",[Supplementary material])
    if part=="supplement" and has(s("supplementary")) {bib([References],12pt,15.6pt)}
  }
  if part=="highlights" or (part=="preview" and has(s("highlights"))){
    if part=="preview"{pagebreak(weak:true)}
    sec("highlights",[Highlights])
  }
  if part in ("captions","figures","tables") {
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
      pdf.artifact(manuscript-art-source())
    }
    if part=="tables"{deferred(table)}
    else if part=="figures"{deferred(image,images:true)}
    else{
      context{
        if query(<ceri-deferred>).any(m=>m.value.kind==image) or has(s("figure-legends")){
          heading(numbering:none,outlined:false)[Figure captions]
          s("figure-legends")
          deferred(image)
        }
      }
    }
  }
}
