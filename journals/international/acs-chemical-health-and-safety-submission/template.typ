#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  let named=not meta.is_blind
  let part=g("document_part",d:"main")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(n)=("†","‡","§","‖","⊥","#").at(calc.rem(n,6))*(calc.floor(n/6)+1)
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1")
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:15.6pt,below:10pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(weight:"regular")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  let note-scope=state("achs-note-scope","main")
  show footnote:f=>{counter("achs-note").step();context{let mark=numbering("a",counter("achs-note").get().first());[ [Note #mark]#pdf.artifact([#metadata((scope:note-scope.get(),mark:mark,body:f.body))<achs-note>])]}}
  show footnote.entry:none
  set footnote.entry(separator:none)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  set figure(gap:5pt)
  show figure: set block(above:8pt,below:8pt)
  show figure.caption:set text(size:12pt)
  set table(inset:(x:5pt,y:7.8pt),align:left+top)
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt).flatten()+image-alt(c.at("body",default:none))}
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      context {
        let start=here()
        counter("acsid-table-note").update(0)
        p.words
        p.captions
        {
          show footnote:f=>{
            counter("acsid-table-note").step()
            context{
              let mark=numbering("a",counter("acsid-table-note").get().first())
              [#super(emph(mark))#pdf.artifact([#metadata((mark:mark,body:f.body))<acsid-table-note>])]
            }
          }
          p.body
        }
        context for m in query(selector(<acsid-table-note>).after(start).before(here())){
          block(width:100%,above:4pt,[#super(emph(m.value.mark)) #m.value.body])
        }
        if p.note!=none{block(width:100%,above:4pt,p.note)}
        p.footnotes
      }
    }else{
      oni-figure-layout(p)
    }
    if p.kind==image{
      let a=image-alt(p.body).filter(x=>x not in (none,"") and x!=alt-plain(p.title)).dedup()
      if a.len()>0{block(width:100%,above:4pt,[*Alt text:* #a.join("; ")])}
    }
  })
  let title()=if has(meta.title){block(width:100%,below:10pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))}
  let people()=if authors.len()>0{
    block(width:100%,below:8pt,align(center,authors.map(a=>[
      #a.name
      #let ids=units(a).map(u=>marks(orgs.position(x=>x==u)))
      #if ids.len()>0{super(ids.join(","))}
      #if a in contacts{super("*")}
    ]).join(", ",last:", and ")))
    for (i,u) in orgs.enumerate(){block(width:100%,below:3pt,[#super(marks(i)) #u])}
    for a in contacts{
      let email=a.at("email",default:"")
      if has(email){block(width:100%,below:3pt,[*Corresponding author:* #a.name — #link("mailto:"+email,email)])}
    }
    if has(g("corresponding_postal_address")){block(width:100%,below:3pt,[*Postal address:* #g("corresponding_postal_address")])}
    if has(g("corresponding_phone")){block(width:100%,below:4pt,[*Telephone:* #g("corresponding_phone")])}
  }
  let field(k,label,allow:true)=if allow and has(s(k)){heading(numbering:none,outlined:false,label);s(k)}
  let keywords()=if meta.keywords_list.len()>0{block(width:100%,above:8pt,below:8pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:16pt)}else{s("bib_manual")}
  }
  let endnotes(scope:"main")=context{
    let notes=query(<achs-note>).filter(x=>x.value.scope==scope)
    if notes.len()>0{heading(numbering:none)[Notes];for x in notes{block(width:100%,[#x.value.mark. #x.value.body])}}
  }
  let author-notes()=if named{
    let present=authors.filter(a=>has(a.at("present_address",default:"")) or has(a.at("note",default:"")))
    if present.len()>0 or has(s("author-note")){
      heading(numbering:none)[Author Notes]
      for a in present{
        if has(a.at("present_address",default:"")){block([#a.name — Present address: #a.present_address])}
        if has(a.at("note",default:"")){block([#a.name — #a.note])}
      }
      s("author-note")
    }
  }
  let graph()=if has(s("toc-graphic")){
    block(width:100%,below:8pt,[For Table of Contents Only])
    show figure:f=>f.body
    set image(width:3.25in,height:1.75in,fit:"contain")
    align(center,s("toc-graphic"))
  }
  let si-content()={
    counter(heading).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    if has(s("appendix")){heading(numbering:none)[Supplementary material];s("appendix")}
    if has(s("supplementary-information")){s("supplementary-information")}
    if has(s("supporting-information")){s("supporting-information")}
    field("supplementary-caption",[Supplementary captions])
  }
  let supplement()={
    set page(numbering:"S1")
    counter(page).update(1)
    note-scope.update("supplement")
    counter("achs-note").update(0)
    heading(numbering:none,outlined:false)[Supporting Information]
    title();people()
    if ("appendix","supporting-information","supplementary-information","supplementary-caption").filter(k=>has(s(k))).len()>1{heading(numbering:none)[Contents];for (k,label) in (("appendix",[Supplementary material]),("supporting-information",[Supporting information]),("supplementary-information",[Additional supplementary information]),("supplementary-caption",[Supplementary captions])){if has(s(k)){block(label)}}}
    pagebreak(weak:true)
    si-content()
  }
  let cover()={
    heading(numbering:none,outlined:false)[Cover letter]
    title();people();keywords()
    field("cover-letter",[Relevance and intended audience],allow:named)
  }
  if part=="cover-letter"{cover();return}
  if part=="supporting"{supplement();refs();endnotes(scope:"supplement");return}
  if part=="toc-graphic"{set page(width:3.25in,height:1.75in,margin:0pt,numbering:none);set image(width:3.25in,height:1.75in,fit:"contain");show figure:f=>f.body;s("toc-graphic");return}
  title();people()
  field("abstract",[Abstract])
  keywords()
  let groups(c, artwork: false) = if not has(c) { () } else {
    c.at("children", default: (c,)).fold(([],), (acc, el) => {
      if el.func() == parbreak { acc + ([],) }
      else if artwork and (el.func() in (figure, table) or (el.has("child") and el.child.func() == (context none).func())) { acc + (el, []) }
      else { acc.slice(0, -1) + (acc.last() + el,) }
    }).filter(has)
  }
  let references(c) = if c.func() == ref { (c.target,) }
    else if c.has("children") { c.children.map(references).flatten() }
    else if c.has("body") { references(c.body) }
    else if c.has("child") { references(c.child) }
    else { () }
  let print-narrative(parts) = context {
    let art = ("schemes", "charts", "graphs", "figures", "tables").map(k => groups(s(k), artwork: true).enumerate().map(((i, c)) => (key:k, index:i, body:c))).flatten()
    let paragraphs = parts.map(groups).flatten()
    let found = query(<acs-artwork-position>).map(m => m.value)
    let main-found = query(<acs-main-position>).map(m => m.value)
    let target-first = art.map(chunk => {
      let token = (chunk.key, chunk.index)
      paragraphs.position(paragraph => found.any(m => {
        (m.key, m.index) == token and m.target != none and m.target in references(paragraph) and found.filter(x => x.target == m.target).len() == 1 and m.target not in main-found
      }))
    })
    let put(i, placed) = {
      let chunk = art.at(i)
      let special = chunk.key in ("schemes", "charts")
      let label = if chunk.key == "schemes" { [Scheme] } else if chunk.key == "charts" { [Chart] } else { [Figure] }
      let number = placed.filter(j => art.at(j).key == chunk.key and found.any(m => (m.key, m.index) == (chunk.key, art.at(j).index) and m.image)).len() + 1
      show figure.where(kind:image): set figure(supplement:label, numbering: _ => str(number)) if special
      show figure.where(kind:image): set figure.caption(position:top) if special
      show figure: f => context {
        pdf.artifact([#metadata((key:chunk.key,index:chunk.index,target:f.at("label",default:none),image:f.kind==image))<acs-artwork-position>])
        f
      }
      chunk.body
      if special and found.any(m => (m.key,m.index)==(chunk.key,chunk.index) and m.image) {
        counter(figure.where(kind:image)).update(n=>calc.max(n - 1, 0))
      }
      parbreak()
    }
    let placed = ()
    for (i, paragraph) in paragraphs.enumerate() {
      {
        show figure: f => context {
          if f.has("label") { pdf.artifact([#metadata(f.label)<acs-main-position>]) }
          f
        }
        paragraph
      }
      parbreak()
      for j in range(art.len()).filter(j=>target-first.at(j)==i) {
        put(j, placed)
        placed.push(j)
      }
    }
    for j in range(art.len()).filter(j=>target-first.at(j)==none) {
      put(j, placed)
      placed.push(j)
    }
  }
  let method-name(h)=lower(number-text(h.body)) in ("methods","materials and methods","experimental section","experimental methods","materials & methods")
  let body=s("body")
  let children=if has(body){body.at("children",default:(body,))}else{()}
  let main-head(h)=h.func()==heading and h.at("depth",default:1)==1
  let method-start=children.position(h=>main-head(h) and method-name(h))
  let has-method=method-start!=none
  let method-note()={
    if has(s("methods")){s("methods");parbreak()}
    if named{field("ethics-approval",[Ethics approval]);field("consent",[Informed consent])}
    else{field("ethics-blind",[Ethics approval]);field("consent-blind",[Informed consent])}
  }
  let has-note=has(s("methods")) or (if named {has(s("ethics-approval")) or has(s("consent"))}else{has(s("ethics-blind")) or has(s("consent-blind"))})
  let method-insert=children.position(h=>main-head(h) and lower(number-text(h.body)) in ("results","results and discussion","discussion","conclusions"))
  let idx=if has-method{method-start+1}else if method-insert!=none{method-insert}else{children.len()}
  let middle=if has-note{if not has-method{heading[Methods]};method-note()}else{[]}
  let contents=children.slice(0,idx).join()+middle+children.slice(idx).join()
  if has(s("introduction")){if not children.any(h=>main-head(h) and lower(number-text(h.body))=="introduction"){heading[Introduction]};s("introduction");parbreak()}
  if ("schemes","charts","graphs","figures","tables").any(k=>has(s(k))){print-narrative((contents,))}else{contents}
  field("figure-legends",[Figure legends])
  field("supporting-note",[Supporting Information])
  let has-si=("appendix","supplementary-information","supporting-information","supplementary-caption").any(k=>has(s(k)))
  if has-si and not has(s("supporting-note")){heading(numbering:none)[Supporting Information];block([Supporting information is supplied separately.])}
  if part=="main" and has-si{
    block([Supplementary material is supplied in a separate file.])
    {show selector(text).or(parbreak,heading,ref,raw,list,enum,quote,math.equation,line,rect):none
     show figure:f=>context{pdf.artifact([#metadata(f.location())])}
     show table: _=>none
     show footnote:none
     si-content()}
  }
  field("acknowledgements",[Acknowledgments],allow:named)
  field("funding",[Funding],allow:named)
  field("competing-interests",[Competing interests],allow:named)
  field("competing-interests-blind",[Competing interests],allow:not named)
  field("author-contributions",[Author Contributions],allow:named)
  field("data-availability",[Data Availability],allow:named)
  field("data-availability-blind",[Data Availability],allow:not named)
  field("ai-declaration",[Declaration of AI-assisted writing])
  refs();endnotes();author-notes()
  if has(s("toc-graphic")){pagebreak(weak:true);graph()}
  if part=="complete"{
    if has-si{pagebreak(weak:true);supplement();endnotes(scope:"supplement")}
    if named and has(s("cover-letter")){pagebreak(weak:true);cover()}
  }else if named and has(s("cover-letter")){block([The cover letter is supplied separately.])}
}
