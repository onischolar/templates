#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots=if meta.is_blind {
    let out=slots
    for k in ("patient-public-involvement","dissemination","ethics","consent-publication","data-availability","competing-interests","transparency","ai-disclosure","author-contributions","funding","acknowledgements",) {out.insert(k,slots.at(k+"-blind",default:none))}
    out
  } else {slots}
  show: oni-academic-defaults
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default: "manuscript")
  let is-main = mode == "manuscript"
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en",default:"") != "" { u.name_en } else { u.at("name",default:"") }
  let units(a) = a.at("affiliation_list",default:()).map(affname).filter(x=>x!="").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let part(k, title) = {
    if has(k) {
      let content = slot(k)
      let cs = content.fields().at("children",default:(content,))
      if not cs.any(el=>el.func()==heading and el.fields().at("depth",default:0)==1) { heading(numbering:none,title) }
      content
      parbreak()
    }
  }
  let field(k, title) = {
    let val=get(k,default:"")
    if val not in ("",none,[]) { [#strong(title) #val]; parbreak() }
  }
  let abs-parts=(("abstract-objective","Objective"),("abstract-design-method","Design/Method"),("abstract-results","Results"),("abstract-conclusion","Conclusion"))
  let has-abstract = has("abstract") or abs-parts.any(x=>has(x.first()))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif,size:12pt,lang:"en",region: "GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent: 0pt, justify:false,leading:15.6pt,spacing:18pt)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:22pt,below:15.6pt,sticky:true)
  show heading.where(level:1): it => { upper(it) }
  show heading.where(level:3).or(heading.where(level:6)): set text(weight:"regular",style:"normal")
  show heading.where(level:4).or(heading.where(level:5)): set text(weight:"regular",style:"italic")
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.caption: it => block(width:100%,sticky:it.position==top,align(left,it))
  show figure: set block(above:18pt,below:18pt)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true): set block(above:16pt,below:16pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(clearance:18pt,gap:5pt)
  show figure.where(kind:image):set figure(alt:"Legend for a separately supplied figure; the original image is intentionally omitted.") if is-main
  show figure.where(kind:image):it=>context {
    if not is-main and mode!="figures"{it}else{
      let parts=oni-parts(it)
      let n=if it.numbering==none{none}else{numbering(it.numbering,..it.counter.at(it.location()))}
      pdf.artifact([#metadata((parts:parts,caption:it.caption,n:n,supplement:it.supplement,body:if parts==none{it.body}else{parts.body}))<fg-legend>])
      if n!=none and mode!="figures" {block(width:100%,above:4pt,below:4pt,[#it.supplement #n is supplied separately.])}
    }
  }
  let end-legends()=context {
    for q in query(<fg-legend>) {
      let v=q.value
      let p=v.parts
      if p==none {
        if v.caption!=none{v.caption}
      }else{
        block(width:100%,above:8pt,below:8pt,sticky:p.body.func()==grid or p.translated!=none or p.note!=none,align(left,{
          if p.number!=none{p.number}
          if p.title!=none{if p.number!=none{[. ]};p.title}
        }))
        if p.body.func()==grid {
          show image:none
          show figure.where(kind:"oni-subfigure"):set figure(alt:"Legend for a separately supplied panel; the original panel image is omitted.")
          p.body
        }
        if p.translated!=none{block(width:100%,above:0.35em,sticky:p.note!=none,align(left,p.translated))}
        if p.note!=none{block(width:100%,above:0.35em,align(left,text(size:0.85em,p.note)))}
        p.footnotes
      }
    }
  }
  let va()={
    set page(width:720pt,height:405pt,margin:0pt,numbering:none)
    set text(font:("Arial",)+latin-sans,size:10pt)
    set par(leading:3pt,spacing:4pt,first-line-indent:0pt)
    place(top+left,dy:19pt,pdf.artifact(rect(width:100%,height:64pt,fill:gradient.linear(rgb("#4F90CC"),rgb("#F29806")),stroke:none)))
    if meta.title!="" {place(top+left,dx:22pt,dy:30pt,block(width:687pt,align(left,text(size:18pt,fill:white,meta.title))))}
    if has("visual-abstract"){
      place(top+left,dx:22pt,dy:90pt,block(width:676pt,height:255pt,breakable:false,{
        set figure(numbering:none)
        set image(height:230pt,fit:"contain")
        align(center,slot("visual-abstract"))
      }))
    }
    place(top+left,dx:9pt,dy:357pt,block(width:681pt,text(size:8pt,fill:rgb("#4F90CC"),{
      if named and authors.len()>0 {authors.first().name;if authors.len()>1{[, et al.]};[ ]}
      [Frontline Gastroenterology]
      if get("visual_year",default:"")!=""{[ #get("visual_year")]}
      if named and get("visual_doi",default:"")!=""{[. DOI: #get("visual_doi")]}
    })))
    place(top+left,dx:9pt,dy:378pt,pdf.artifact(image("fg-cover-mark.png",width:39pt,alt:"Frontline Gastroenterology")))
    place(top+left,dx:59pt,dy:380pt,pdf.artifact(image("bmj-mark.png",width:29pt,alt:"BMJ")))
    place(top+left,dx:100pt,dy:381pt,text(size:11pt,weight:"bold",fill:rgb("#4F90CC"),[fg.bmj.com]))
    place(top+left,dx:195pt,dy:382pt,pdf.artifact(image("social-mark.png",width:16pt,alt:"Social media")))
    place(top+left,dx:211pt,dy:381pt,text(size:11pt,weight:"bold",fill:rgb("#4F90CC"),"@FrontGastro_BMJ"))
  }
  if mode=="visual-abstract"{va()}
  else if mode=="figures"{
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,table):none
      show footnote:none
      show footnote.entry:none
      for k in ("introduction","methods","results","body","discussion","figures","appendix"){slot(k)}
    }
    context for (i,x) in query(<fg-legend>).enumerate(){
      if i>0{pagebreak(weak:true)}
      let v=x.value
      if v.n!=none{block(width:100%,strong([#v.supplement #v.n]))}
      align(center,v.body)
    }
  }
  else if mode == "supplement" {
    if meta.title != "" { block(below:12pt,text(size:14pt,weight:"bold",meta.title)) }
    part("appendix","Supplementary material")
    if has("appendix") and (has("bibliography") or has("bib_manual")) {
      heading(numbering: none)[References]
      if has("bibliography"){render-bib(slots.bibliography, size: 12pt, leading: 15.6pt, entry-spacing: 16pt)}else{slot("bib_manual")}
    }
  } else {
  let paragraphs(c,art:false)=if c==none{()}else{c.at("children",default:(c,)).fold(([],),(out,el)=>if el.func()==parbreak {out+([],)} else if art and ((el.has("child") and el.child.func()==(context none).func()) or el.func() in (figure,table)) {out.slice(0,-1)+(out.last()+el,[],)} else {out.slice(0,-1)+(out.last()+el,)}).filter(c=>c!=[])}
  let references(c)={
    if c.func()==ref {return (c.target,)}
    let children=c.at("children",default:())
    if c.has("body") {children.push(c.body)}
    if c.has("child") {children.push(c.child)}
    children.map(references).flatten()
  }
  let table-chunk(i,c)={
    show figure.where(kind:table):f=>[#if f.has("label"){pdf.artifact([#metadata((i,f.label))<fg-table-position>])}#f]
    c
    parbreak()
  }
  let place-tables(c)=context {
    let chunks=if has("tables") {paragraphs(slot("tables"),art:true).enumerate().map(((i,c))=>table-chunk(i,c))} else {()}
    let labels=query(<fg-table-position>).map(m=>m.value)
    let used=()
    for paragraph in paragraphs(c) {
      paragraph
      parbreak()
      let next=references(paragraph).map(t=>labels.filter(m=>m.last()==t).map(m=>m.first()).dedup().filter(i=>labels.filter(m=>m.last()==t).map(m=>m.first()).dedup().len()==1)).flatten().dedup().filter(i=>i not in used)
      for i in next {chunks.at(i)}
      used+=next
    }
    for (i,chunk) in chunks.enumerate().filter(((i,c))=>i not in used) {chunk}
  }
    {
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if meta.title != "" { block(below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold",meta.title)) }
      if authors.len()>0 {
        block(width:100%,below:12pt,{
          for (i,a) in authors.enumerate() {
            if i>0 { [, ] }
            a.name
            let marks=units(a).map(u=>str(all-units.position(q=>q==u)+1))
            if marks.len()>0 { super(marks.join(",")) }
          }
        })
        for (i,u) in all-units.enumerate() { [#super(str(i+1)) #u]; parbreak() }
        let contacts=authors.filter(a=>a.at("corresponding",default:false))
        if contacts.len()==0 { let eligible=authors.filter(a=>a.at("email",default:"") not in ("",none)); contacts=if eligible.len()>0 {(eligible.first(),)}else{()} }
        for a in contacts {
          [*Corresponding author:* #a.name]
          let email=a.at("email",default:"")
          if email not in ("",none) { [, #link("mailto:"+email,email)] }
          parbreak()
        }
      }
      if named {
        field("correspondence_address",[Correspondence address:])
        if has("correspondence") { slot("correspondence"); parbreak() }
        field("word_count",[Text word count:])
        field("abstract_word_count",[Abstract word count:])
      }
    }
  if has-abstract {
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      heading(numbering:none)[Abstract]
      if has("abstract") { slot("abstract"); parbreak() }
      for (key,title) in abs-parts {
        if has(key) { [#strong(title) #slot(key)]; parbreak() }
      }
  }
  if meta.keywords_list.len()>0 { [*Keywords:* #meta.keywords_list.join(", ")]; parbreak() }
  part("key-known","What is already known on this topic")
  part("key-adds","What this study adds")
  part("key-implications","How this study might affect research, practice or policy")
  let method-extras()={
    part("patient-public-involvement","Patient and public involvement")
    part("dissemination","Dissemination to participants and related patient and public communities")
    if has("ai-disclosure"){heading(level:2,numbering:none,[Use of artificial intelligence in the research]);slot("ai-disclosure");parbreak()}
  }
  let body-with-ai()={
    let c=slot("body")
    let nodes=if c==none{()}else{c.at("children",default:(c,))}
    if has("methods"){nodes.join()}
    else{
      let at=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","design and methods"))
      if at==none{nodes.join();method-extras()}
      else{
        let next=nodes.slice(at+1).position(e=>e.func()==heading and e.depth==1)
        let end=if next==none{nodes.len()}else{at+1+next}
        nodes.slice(0,end).join();method-extras();nodes.slice(end).join()
      }
    }
  }
  place-tables({
  part("introduction","Introduction")
  part("methods","Methods")
  if has("methods"){method-extras()}
  part("results","Results")
  if has("body") or has("ai-disclosure") or has("patient-public-involvement") or has("dissemination") {body-with-ai();parbreak()}
  part("discussion","Discussion")
  })
  part("author-contributions","Author contributions")
  part("funding","Funding")
  part("competing-interests","Competing interests")
  part("ethics","Ethics approval and consent to participate")
  part("consent-publication","Consent for publication")
  part("data-availability","Availability of data and materials")
  part("transparency","Transparency statement")
  part("provenance","Provenance and peer review")
  part("acknowledgements","Acknowledgments")
  if has("bibliography") or has("bib_manual") {
    heading(numbering:none)[References]
    if has("bibliography"){render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16pt)}else{slot("bib_manual")}
  }
  if is-main{
    if has("figures"){slot("figures")}
    context if query(<fg-legend>).len()>0 or has("figure-legends"){
      if has("figure-legends"){part("figure-legends","Figure legends")}else{heading(numbering:none)[Figure legends]}
      end-legends()
    }
  }else{
    part("figure-legends","Figure legends")
    part("figures","Figures")
  }
  if not is-main { part("appendix","Supplementary material") } else if has("appendix") {
      [Appendix material is supplied separately.]
    }
  if has("visual-abstract"){if is-main{[A visual abstract is supplied separately.]}else{pagebreak(weak:true);heading(numbering:none,[Visual Abstract]);slot("visual-abstract")}}
  }
}
