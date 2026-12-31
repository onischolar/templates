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
  show heading.where(level:1): h=>if lower(number-text(h.body))=="introduction"{[]}else{h}
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(weight:"regular")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  show footnote:f=>[ (#f.body)]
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
      #if has(a.at("present_address",default:"")){super(numbering("1",authors.filter(v=>has(v.at("present_address",default:""))).position(v=>v==a)+1))}
    ]).join(", ",last:", and ")))
    for (i,u) in orgs.enumerate(){block(width:100%,below:3pt,[#super(marks(i)) #u])}
    for (i,a) in authors.filter(v=>has(v.at("present_address",default:""))).enumerate(){block(width:100%,below:3pt,[#super(numbering("1",i+1)) Present address — #a.name: #a.present_address])}
    for a in contacts{
      let email=a.at("email",default:"")
      if has(email){block(width:100%,below:3pt,[*Corresponding author:* #a.name — #link("mailto:"+email,email)])}
    }
    if has(g("corresponding_postal_address")){block(width:100%,below:3pt,[*Postal address:* #g("corresponding_postal_address")])}
    if has(g("corresponding_phone")){block(width:100%,below:4pt,[*Telephone:* #g("corresponding_phone")])}
    if has(s("author-note")){s("author-note")}
  }
  let field(k,label,allow:true)=if allow and has(s(k)){heading(numbering:none,outlined:false,label);s(k)}
  let keywords()=if meta.keywords_list.len()>0{block(width:100%,above:8pt,below:8pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:8pt,hanging-indent:16pt)}else{s("bib_manual")}
  }
  let graph()=if has(s("toc-graphic")){
    block(width:100%,below:8pt,[For Table of Contents Only])
    show figure:f=>f.body
    set image(width:3.25in,height:1.75in,fit:"contain")
    align(center,s("toc-graphic"))
  }
  let supplement()={
    heading(numbering:none,outlined:false)[Supporting Information]
    title();people()
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    if has(s("supplementary-information")){s("supplementary-information")}
    if has(s("supporting-information")){s("supporting-information")}
    field("supplementary-caption",[Supplementary captions])
  }
  let cover()={
    heading(numbering:none,outlined:false)[Cover letter]
    title();people();keywords()
    field("cover-letter",[Rationale and novelty],allow:named)
    field("lay-summary",[Lay summary],allow:named)
    field("previous-submission",[Editor discussion and preprint details],allow:named)
  }
  if part=="cover-letter"{cover();return}
  if part=="supporting"{supplement();refs();return}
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
  let method-end=if method-start!=none{let n=children.slice(method-start+1).position(main-head);if n==none{children.len()}else{method-start+n+1}}else{0}
  let has-method=method-start!=none
  let rest=if has-method{(children.slice(0,method-start)+children.slice(method-end)).join()}else{body}
  let method-note()={
    if has(s("methods")){s("methods");parbreak()}
    if named{field("ethics-approval",[Ethics approval]);field("consent",[Informed consent])}
    else{field("ethics-blind",[Ethics approval]);field("consent-blind",[Informed consent])}
  }
  let has-note=has(s("methods")) or (if named {has(s("ethics-approval")) or has(s("consent"))}else{has(s("ethics-blind")) or has(s("consent-blind"))})
  let tail=if has-method{children.at(method-start)+method-note()+children.slice(method-start+1,method-end).join()}else{[]}
  if ("schemes","charts","graphs","figures","tables").any(k=>has(s(k))){print-narrative((s("introduction"),rest,tail))}else{if has(s("introduction")){s("introduction");parbreak()};rest;parbreak();tail}
  if not has-method and has-note{heading[Methods];method-note()}
  field("figure-legends",[Figure legends])
  field("supporting-note",[Supporting Information])
  if has(s("supplementary-information")) or has(s("supporting-information")) or has(s("supplementary-caption")){
    if not has(s("supporting-note")){block(width:100%,above:5pt,[Supporting Information is supplied in a separate file.])}
  }
  field("acknowledgements",[Acknowledgments],allow:named)
  field("abbreviations",[Abbreviations Used])
  field("funding",[Funding],allow:named)
  field("competing-interests",[Competing interests],allow:named)
  field("competing-interests-blind",[Competing interests],allow:not named)
  field("author-contributions",[Author Contributions],allow:named)
  field("data-availability",[Data Availability],allow:named)
  field("data-availability-blind",[Data Availability],allow:not named)
  field("ai-declaration",[Declaration of AI-assisted writing])
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:15.6pt,below:10pt,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))
    }
    let tag(n)=[#numbering("A",calc.max(1,counter(heading).get().first())).#n]
    set figure(numbering:tag)
    set math.equation(numbering:n=>[(#tag(n))])
    if not s("appendix").at("children",default:(s("appendix"),)).any(h=>h.func()==heading and h.at("depth",default:1)==1){heading[Appendix]}
    s("appendix")
  }
  refs()
  if part=="complete"{
    if has(s("supplementary-information")) or has(s("supporting-information")) or has(s("supplementary-caption")){pagebreak(weak:true);supplement()}
    if named and ("cover-letter","lay-summary","previous-submission").any(k=>has(s(k))){pagebreak(weak:true);cover()}
  }
  if has(s("toc-graphic")){pagebreak(weak:true);graph()}
}
