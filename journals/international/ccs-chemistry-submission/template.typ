#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,[],[ ],"")
  let part=meta.at("document_part",default:"main")
  let named=not meta.is_blind
  let authors=if named {meta.authors} else {()}
  let corr=authors.filter(a=>a.at("corresponding",default:false))
  let c-mail=corr.filter(a=>a.at("email",default:"")!="")
  let affine(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(t=>t!="").dedup()
  let places=authors.map(affine).flatten().dedup()
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,hyphenate:true,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:15pt,justify:true)
  set heading(numbering:none)
  show heading: set text(weight:"bold",size:14.4pt)
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:18pt,below:10pt,sticky:true)
  show heading.where(level:2): set text(size:12pt)
  show heading.where(level:3): set text(size:11pt)
  show heading.where(level:4): set text(size:11pt,style:"italic")
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size:10pt,style:"italic",weight:"regular")
  set math.equation(numbering:"(1)")
  set figure.caption(separator:[: ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:lead)
  set table(inset:(x:4pt,y:3pt),stroke:(_,y)=>(top:if y==0{0.5pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table: it=>block(breakable:true,stroke:(bottom:.5pt),it)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:3pt)
  show: oni-figures
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  let toc-art(w,h0) = context {
    let img=block(width:w,breakable:false,s("toc-graphic"))
    let h1=measure(img,width:w).height
    let k=if h1<=h0 or h1==0pt {100%} else {h0/h1*100%}
    align(center+horizon,scale(x:k,y:k,reflow:true,img))
  }
  if part=="cover-letter" {
    set par(first-line-indent:0pt,justify:false)
    heading[Cover letter]
    if named {
      if meta.title!="" {block(width:100%,below:12pt,align(center,text(size:14pt,meta.title)))}
      if authors.len()>0 {authors.map(a=>a.name).join(", ");parbreak()}
      if places.len()>0 {places.join("; ");parbreak()}
      if c-mail.len()>0 {c-mail.map(a=>link("mailto:"+a.email,a.email)).join("; ");parbreak()}
      if meta.at("corresponding_postal_address",default:"")!="" {meta.corresponding_postal_address;parbreak()}
      if "cover-letter" in slots {slots.at("cover-letter")}
    }
  } else if part in ("supporting","review-only") {
    set par(first-line-indent:0pt)
    heading(if part=="supporting" {[Supporting Information]} else {[Supporting Information for Review Only]})
    if meta.title!="" {block(width:100%,below:10pt,align(center,text(size:17.28pt,meta.title)))}
    if named and authors.len()>0 {block(width:100%,below:12pt,align(center,authors.map(a=>a.name).join(", ")))}
    if named and places.len()>0 {block(width:100%,below:12pt,align(center,places.join("; ")))}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if part=="supporting" and has(s("supplementary-information")){s("supplementary-information")}
    if part=="review-only" and has(s("review-only-material")){s("review-only-material")}
    if slots.bibliography!=none and slots.bibliography!=[] {
      heading[References]
      render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead)
    }else if has(slots.at("bib_manual",default:none)){heading[References];slots.at("bib_manual")}
  } else if part=="significance" {
    heading[Significance Statement]
    if has(s("significance-statement")){s("significance-statement")}
  } else {
  {
    set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:3pt)
    v(38pt)
    block(width:100%,sticky:authors.len()>0,align(center,{
      set par(leading:8.2pt)
      text(size:17.28pt,meta.title)
    }))
    if named and authors.len()>0 {
      v(12pt)
      block(width:100%,align(center,text(size:12pt,authors.map(a=>{
        let ids=affine(a).map(v=>str(places.position(b=>b==v)+1)).join(",")
        [#a.name#if a in corr {super("*")}#if ids!="" {super(ids)}#if a.at("note",default:"")!=""{footnote(a.note)}]
      }).join(", ",last:", and "))))
      if places.len()>0 {
        v(8pt)
        for (i,p) in places.enumerate() {
          block(width:100%,align(center,text(size:12pt)[#super(str(i+1))#p]))
        }
      }
      if c-mail.len()>0 {
        v(18pt)
        block(width:100%,align(center,text(size:12pt)[\*Email: #c-mail.map(a=>link("mailto:"+a.email,a.email)).join("; ")]))
      }
      if meta.at("corresponding_postal_address",default:"")!="" {block(width:100%,align(center,text(size:10pt,meta.corresponding_postal_address)))}
      if "author-note" in slots {block(width:100%,align(center,text(size:10pt,slots.at("author-note"))))}
    }
    if "abstract" in slots {
      v(16pt)
      pad(x:0pt,{
        set text(size:12pt)
        set par(first-line-indent:0pt,justify:true,leading:lead,spacing:lead)
        block(width:100%,sticky:true,align(center,strong([Abstract])))
        slots.abstract
      })
    }
  }
  if meta.keywords_list.len()>0 {heading[Keywords]; meta.keywords_list.join(", ")}
  if "abbreviations" in slots {heading[Abbreviations];slots.at("abbreviations")}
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
    let art = ("tables","figures","structures","schemes","charts").map(k => groups(s(k), artwork: true).enumerate().map(((i, c)) => (key:k, index:i, body:c))).flatten()
    let paragraphs = parts.map(groups).flatten()
    let found = query(<acs-artwork-position>).map(m => m.value)
    let main-found = query(<acs-main-position>).map(m => m.value)
    let target-first = art.map(chunk => {
      paragraphs.position(paragraph => found.any(m => {
        (m.key, m.index) == (chunk.key, chunk.index) and m.target != none and m.target in references(paragraph) and found.filter(x => x.target == m.target).len() == 1 and m.target not in main-found
      }))
    })
    let put(i, placed) = {
      let chunk = art.at(i)
      let special = chunk.key in ("structures","schemes","charts")
      let label = if chunk.key == "schemes" { [Scheme] } else if chunk.key == "charts" { [Chart] } else if chunk.key == "structures" { [Structure] } else { [Figure] }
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
  let ordered=(("introduction",[Introduction]),("methods",[Experimental Methods]),("results-and-discussion",[Results and Discussion]),("conclusions",[Conclusion]))
  let head-key(h)=if h.func()==heading and h.depth==1{
    let k=lower(h.body.at("text",default:""))
    if k in ("materials and methods","methods","experimental","experimental methods","computational methods","computational details"){return "methods"}
    if k in ("results & discussion","results and discussion"){return "results-and-discussion"}
    if k=="conclusion"{return "conclusions"}
    k
  }else{""}
  let nodes=if has(s("body")){s("body").at("children",default:(s("body"),))}else{()}
  let keys=ordered.map(x=>x.first())
  let seen=nodes.map(head-key).filter(k=>k in keys)
  let sec(k,t)=if has(s(k)){[#heading(numbering:none,t) #s(k)]}
  let missing(start,stop)=ordered.slice(start,stop).filter(x=>x.first() not in seen).map(x=>sec(..x))
  let cursor=if seen.len()==0{2}else{0}
  let parts=missing(0,cursor)
  for n in nodes{
    let key=head-key(n)
    if key in keys{
      let pos=keys.position(x=>x==key)
      if pos>=cursor{parts+=missing(cursor,pos);cursor=pos+1}
    }
    parts.push(n)
    if key in keys and has(s(key)){parts.push(s(key))}
  }
  parts+=missing(cursor,ordered.len())
  print-narrative((parts.join(),))
  sec("supporting-note",[Supporting Information Description])
  sec(if named{"disclosures"}else{"disclosures-blind"},[Disclosures])
  heading(numbering:none)[Conflict of Interest]
  s(if named{"competing-interests"}else{"competing-interests-blind"})
  if named{sec("funding",[Funding Information]);sec("preprint-statement",[Preprint Statement])}
  let ai=if named{s("ai-declaration")}else{s("ai-declaration-blind")}
  if (named and has(s("acknowledgements"))) or has(ai){
    heading[Acknowledgments]
    if named and has(s("acknowledgements")){s("acknowledgements")}
    if has(ai){parbreak();ai}
  }
  if part=="main" {
    if has(s("supplementary-information")){block(width:100%,text(style:"italic")[Supporting Information is submitted separately.])}
    if has(s("review-only-material")){block(width:100%,text(style:"italic")[Review-only materials are submitted separately.])}
    if has(s("significance-statement")){block(width:100%,text(style:"italic")[The significance statement is entered separately in ScholarOne; use the Significance statement export.])}
    if named and has(s("cover-letter")){block(width:100%,text(style:"italic")[The cover letter is submitted separately.])}
  }
  if slots.bibliography!=none and slots.bibliography!=[] {
    heading[References]
    render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead)
  }else if has(slots.at("bib_manual",default:none)){heading[References];slots.at("bib_manual")}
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
        show heading.where(level:1): h=>block(width:100%,above:18pt,below:10pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1,[Appendix])}
        pieces.slice(start,stop).join()
      }
    }
  }
  if has(s("toc-graphic")) {
    pagebreak(weak:true)
    heading[Table of Contents Graphic]
    show figure: f=>f.body
    set par(first-line-indent:0pt,leading:lead,justify:false)
    toc-art(13cm,10cm)
  }
  if part=="preview"{
    if has(s("supplementary-information")){
      pagebreak(weak:true);heading[Supporting Information]
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplementary-information")}
    }
    if has(s("review-only-material")){pagebreak(weak:true);heading[Supporting Information for Review Only];s("review-only-material")}
    if has(s("significance-statement")){pagebreak(weak:true);heading[Significance Statement];s("significance-statement")}
    if named and has(s("cover-letter")){pagebreak(weak:true);heading[Cover letter];s("cover-letter")}
  }
  }
}
