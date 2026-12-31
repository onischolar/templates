#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,[],[ ],"")
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let aa=if named {meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=aa.map(units).flatten().dedup()
  let contacts=aa.filter(a=>a.at("corresponding",default:false))
  if contacts.len()==0 {contacts=aa.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,aa.filter(a=>has(a.at("email",default:""))).len()))}
  let lead=if g("review_spacing",d:"double")=="double"{15.6pt}else{8.7pt}
  let small-lead=if g("review_spacing",d:"double")=="double"{14.3pt}else{8pt}
  let lang=meta.at("lang_code",default:"en")
  set document(title:meta.title,author:aa.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1")
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+5pt,below:lead,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular")
  show heading.where(level:5):set text(size:11pt,weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:small-lead,spacing:small-lead,first-line-indent:0pt)
  set table(inset:(x:4pt,y:4pt),align:left+top)
  show table:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:small-lead,spacing:small-lead)
  set math.equation(numbering:"(1)")
  let title()=if has(meta.title){block(width:100%,below:10pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))}
  let people()=if aa.len()>0{
    block(width:100%,below:8pt,align(center,aa.map(a=>[
      #a.name
      #let marks=units(a).map(u=>str(orgs.position(x=>x==u)+1))
      #if marks.len()>0{super(marks.join(","))}
      #if a in contacts{super("*")}
    ]).join([, ])))
    for (i,u) in orgs.enumerate(){block(width:100%,below:3pt,align(center,[#super(str(i+1)) #u]))}
    for a in contacts{if has(a.at("email",default:"")){block(width:100%,below:4pt,align(center,[*Corresponding author:* #a.name, #link("mailto:"+a.email,a.email)]))}}
    if has(s("author-note")){s("author-note")}
  }
  let sect(k,label,allow:true)=if allow and has(s(k)){
    heading(numbering:none,outlined:false,label)
    s(k)
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,outlined:false)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:14pt)}else{s("bib_manual")}
    }
  }
  let toc()={
    if has(s("toc-graphic")){
      heading(numbering:none,outlined:false)[TOC Graphic]
      show figure:f=>f.body
      set image(width:3.25in,height:1.75in,fit:"contain")
      align(center,s("toc-graphic"))
    }
  }
  let notice(k,label)=if has(s(k)){
    block(width:100%,above:6pt,below:6pt,text(style:"italic",label))
  }
  let supporting()={
    if has(s("supporting-information")){
      heading(numbering:none)[Supporting Information]
      title()
      people()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      show figure.where(kind:image):set figure(numbering:"S1")
      show figure.where(kind:table):set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      if has(s("supporting-information")){s("supporting-information")}
      
    }
  }
  if mode=="supporting"{
    set page(numbering:"S1")
    supporting()
    refs()
    return
  }
  if mode=="review-only"{
    heading(numbering:none)[Information for Review Only]
    title()
    people()
    if has(s("review-only")){s("review-only")}
    refs()
    return
  }
  if mode=="toc-graphic"{
    set page(width:3.25in,height:1.75in,margin:0pt,numbering:none)
    if has(s("toc-graphic")){
      show figure:f=>f.body
      set image(width:3.25in,height:1.75in,fit:"contain")
      align(center+horizon,s("toc-graphic"))
    }
    return
  }
  title()
  people()
  sect("abstract",[Abstract])
  if meta.keywords_list.len()>0 {block(width:100%,above:6pt,below:8pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  let artwork-node(el) = el.func() in (figure, table) or (el.has("child") and el.child.func() == (context none).func())
  let groups(c, artwork: false) = if not has(c) { () } else {
    c.at("children", default: (c,)).fold(([],), (acc, el) => {
      if el.func() == parbreak { acc + ([],) }
      else if artwork and artwork-node(el) { acc + (el, []) }
      else { acc.slice(0, -1) + (acc.last() + el,) }
    }).filter(has)
  }
  let references(c) = {
    if c.func() == ref { return (c.target,) }
    if c.has("children") { return c.children.map(references).flatten() }
    if c.has("body") { return references(c.body) }
    if c.has("child") { return references(c.child) }
    ()
  }
  let print-narrative() = context {
    let art = ("schemes", "charts", "graphs").map(k => groups(s(k), artwork: true).enumerate().map(((i, c)) => (key:k, index:i, body:c))).flatten()
    let communication = true
    let experimental-run = false
    let narrative(k) = if (if k=="body" { communication } else { experimental-run }) and has(s(k)) { oni-run-in-headings(s(k), levels:range(1,10)) } else { s(k) }
    let paragraphs = groups(narrative("body")) + groups(narrative("experimental-methods"))
    let body-length = groups(narrative("body")).len()
    let found = query(<acs-artwork-position>).map(m => m.value)
    let main-found = query(<acs-main-position>).map(m => m.value)
    let target-first = art.map(chunk => {
      let token = (chunk.key, chunk.index)
      paragraphs.position(paragraph => found.any(m => {
        (m.key, m.index) == token and m.target != none and m.target in references(paragraph) and found.filter(x => x.target == m.target).len() == 1 and m.target not in main-found
      }))
    })
    // Each native artwork gets an independent Scheme/Chart number; the original Figure counter
    // is restored after that element, so an ordinary Figure or a legacy graph remains sequential.
    let put(i, placed) = {
      let chunk = art.at(i)
      let special = chunk.key in ("schemes", "charts")
      let label = if chunk.key == "schemes" { [Scheme] } else if chunk.key == "charts" { [Chart] } else { [Figure] }
      let number = placed.filter(j => art.at(j).key == chunk.key and found.any(m => (m.key, m.index) == (chunk.key, art.at(j).index) and m.image)).len() + 1
      show figure.where(kind:image): set figure(supplement:label, numbering: _ => str(number)) if special
      show figure.where(kind:image): set figure.caption(position:top) if special
      {
        show figure: f => context {
          pdf.artifact([#metadata((key:chunk.key,index:chunk.index,target:f.at("label",default:none),image:f.kind==image))<acs-artwork-position>])
          f
        }
        chunk.body
      }
      if special and found.any(m => (m.key,m.index)==(chunk.key,chunk.index) and m.image) {
        counter(figure.where(kind:image)).update(n=>calc.max(n - 1, 0))
      }
      parbreak()
    }
    let placed = ()
    for (i, paragraph) in paragraphs.enumerate() {
      if i == body-length and has(s("experimental-methods")) and not experimental-run {
        heading(numbering:none,outlined:false)[Experimental Section]
      }
      {
        show figure: f => context {
          if f.has("label") { pdf.artifact([#metadata(f.label)<acs-main-position>]) }
          f
        }
        if (if i < body-length { communication } else { experimental-run }) {
          show heading: h => text(size:12pt,weight:"regular",style:"normal",h.body)+[. ]
          paragraph
        } else { paragraph }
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
  print-narrative()
  sect("supporting-note",[Supporting Information])
  if (named and has(s("acknowledgements"))) or has(s("ai-declaration")){
    heading(numbering:none,outlined:false)[Acknowledgments]
    if named and has(s("acknowledgements")){s("acknowledgements")}
    if has(s("ai-declaration")){
      if named and has(s("acknowledgements")){parbreak()}
      s("ai-declaration")
    }
  }
  sect("funding",[Funding],allow:named)
  sect("author-contributions",[Author Contributions],allow:named)
  sect("competing-interests",[Notes],allow:named)
  sect("data-availability",[Data Availability Statement])
  sect("abbreviations",[Abbreviations])
  if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    {
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let letter=numbering("A",counter(heading).at(h.location()).first())
        block(width:100%,above:lead+5pt,below:lead,sticky:true,strong([Appendix #letter. #h.body]))
      }
      let an(n)=[#numbering("A",counter(heading).get().first()).#n]
      set figure(numbering:an)
      set math.equation(numbering:n=>[(#an(n))])
      s("appendix")
    }
  }
  refs()
  toc()
  if mode=="main"{
    notice("supporting-information",[Supporting information: export separately using Document output → Supporting information.])
    notice("review-only",[Review-only material: export separately using Document output → Review-only information.])
  }
  if mode=="preview"{
    if has(s("supporting-information")){
      pagebreak(weak:true)
      supporting()
    }
    if has(s("review-only")){
      pagebreak(weak:true)
      sect("review-only",[Information for Review Only])
    }
  }
}
