#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[],[ ])
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=get("document_part")
  let full=mode=="complete"
  let affinity(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(v=>v!="").dedup()
  let units=people.map(affinity).flatten().dedup()
  let marked=people.filter(a=>a.at("corresponding",default:false))
  let eligible=people.filter(a=>a.at("email",default:"")!="")
  let contacts=if marked.len()>0{marked}else{eligible.slice(0,calc.min(1,eligible.len()))}
  let cor(a)=a in contacts
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:"1")
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:1.65pt,spacing:6pt,first-line-indent:0pt,justify:true)
  set heading(numbering:none)
  show heading:set block(above:10pt,below:6pt,sticky:true)
  show heading:set text(size:13pt,weight:"bold")
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt,style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10.5pt,style:"italic")
  set math.equation(numbering:n=>strong[(#str(n))],number-align:right)
  set figure.caption(separator:[. ])
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:2.5pt,spacing:3pt,first-line-indent:0pt,justify:false)
  set table(stroke:(_,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none},inset:(x:5pt,y:3pt))
  show table:set text(size:10pt)
  show table.cell:set par(leading:2.5pt,spacing:3pt,first-line-indent:0pt)
  show table:set footnote(numbering:"[a]")
  show footnote.entry:f=>context if not query(<tcr-table-note>).any(m=>m.value.loc==f.note.location()){f}
  let table-body(body)=context {
    let start=here()
    counter("tcr-table-note").update(0)
    {
      show footnote:f=>{
        counter("tcr-table-note").step()
        context {
          let mark="["+numbering("a",counter("tcr-table-note").get().first())+"]"
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<tcr-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<tcr-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,text(size:9pt)[#m.value.mark #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table {
      p.words
      if p.above{p.captions;v(4pt,weak:true)}
      table-body(p.body)
      if not p.above{p.captions}
      if p.note!=none{block(above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2.5pt,spacing:3pt,first-line-indent:0pt)
  let sec(label,key)={if has(key){heading(numbering:none,outlined:false,level:1,label);s(key)}}
  let initialed(n)={
    let words=n.split(" ").filter(x=>x!="")
    if words.len()<=1{n}
    else{words.slice(0,-1).map(s=>s.split("-").map(k=>if k==""{""}else{k.clusters().first()+"."}).join("-")).join(" ")+" "+words.last()}
  }
  let name-line={
    if get("article_type") in ("review","perspective"){block(width:100%,below:4pt,if get("article_type")=="review"{[Review]}else{[Perspective]})}
    if meta.title!=""{block(width:100%,below:8pt,text(size:16pt,weight:"bold",meta.title))}
    if named and people.len()>0{
      let firsts=get("cofirst_authors").split(regex("\\s*;\\s*"))
      block(width:100%,below:6pt,people.map(a=>[#a.name#if cor(a){super("*")}#if a.name in firsts{super("+")}#if a.at("note",default:"")!=""{footnote(a.note)}]).join(", "))
      for u in units{
        let group=people.filter(a=>u in affinity(a))
        let mails=group.filter(cor).map(a=>a.at("email",default:"")).filter(v=>v!="").dedup()
        block(width:100%,below:5pt,text(size:10pt)[#group.map(a=>initialed(a.name)).join(", ")#linebreak()#u#if mails.len()>0{[#linebreak()E-mail: #mails.map(e=>link("mailto:"+e,e)).join("; ")]}])
      }
      let other=people.filter(a=>affinity(a).len()==0 and cor(a)).map(a=>a.at("email",default:"")).filter(v=>v!="").dedup()
      if other.len()>0{block(width:100%,below:4pt,text(size:10pt)[E-mail: #other.map(e=>link("mailto:"+e,e)).join("; ")])}
      if firsts.any(v=>people.any(a=>a.name==v)){block(width:100%,text(size:10pt)[#super("+") These authors contributed equally to this work.])}
      if get("corresponding_postal_address")!=""{block(width:100%,below:4pt,text(size:10pt)[Correspondence: #get("corresponding_postal_address")])}
      for a in people{
        let orcid=a.at("orcid",default:"")
        if orcid!=""{block(width:100%,below:3pt,text(size:9pt)[#a.name: ORCID #orcid])}
      }
    }
    if named{
      if has("dedication"){block(below:6pt,emph(s("dedication")))}
      if has("author-addresses"){s("author-addresses")}
      if has("author-note"){s("author-note")}
    }
  }
  let refs()=if has("bibliography") or has("bib_manual"){
    heading(numbering:none,outlined:false)[References]
    if has("bibliography"){render-bib(slots.bibliography,size:10pt,leading:3pt,entry-spacing:3pt)}
    else{s("bib_manual")}
  }
  let supporting(include-bib:true)={
    heading(numbering:none,outlined:false)[Supporting Information]
    name-line
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has("supporting-contents"){
      heading(numbering:none,outlined:false)[Contents]
      s("supporting-contents")
    }else if include-bib{
      outline(title:[Contents],depth:3)
    }
    if has("supporting-information"){s("supporting-information")}
    if include-bib{refs()}
  }
  let letter()={
    heading(numbering:none)[Cover Letter]
    name-line
    if named and has("cover-letter"){s("cover-letter")}
  }
  if mode=="supporting"{supporting()}
  else if mode=="cover-letter"{letter()}
  else{
    name-line
    if has("abstract"){block(width:100%,above:8pt,below:7pt,[*Abstract:* #s("abstract")])}
    if meta.keywords_list.len()>0{block(width:100%,below:9pt,[*Keywords:* #meta.keywords_list.sorted(key:x=>lower(x)).join(" · ")])}
    let has-value(v)=v not in (none,[],[ ],"")
  let groups(c, artwork: false) = if not has-value(c) { () } else {
    c.at("children", default: (c,)).fold(([],), (acc, el) => {
      if el.func() == parbreak { acc + ([],) }
      else if artwork and (el.func() in (figure, table) or (el.has("child") and el.child.func() == (context none).func())) { acc + (el, []) }
      else { acc.slice(0, -1) + (acc.last() + el,) }
    }).filter(has-value)
  }
  let references(c) = if c.func() == ref { (c.target,) }
    else if c.has("children") { c.children.map(references).flatten() }
    else if c.has("body") or c.has("child") { references(c.at("body",default:c.at("child",default:none))) }
    else { () }
  let print-narrative(parts) = context {
    let art = ("schemes","tables","figures").map(k => groups(s(k), artwork: true).enumerate().map(((i, c)) => (key:k, index:i, body:c))).flatten()
    let paragraphs = parts.map(groups).flatten()
    let found = query(<ce-artwork-position>).map(m => m.value)
    let main-found = query(<ce-main-position>).map(m => m.value)
    let target-first = art.map(chunk => paragraphs.position(paragraph => found.any(m => {
      (m.key, m.index) == (chunk.key, chunk.index) and m.target != none and m.target in references(paragraph) and found.filter(x => x.target == m.target).len() == 1 and m.target not in main-found
    })))
    let put(i, placed) = {
      let chunk = art.at(i)
      let special = chunk.key=="schemes"
      let number = placed.filter(j => art.at(j).key == chunk.key and found.any(m => (m.key, m.index) == (chunk.key, art.at(j).index) and m.image)).len() + 1
      show figure.where(kind:image): set figure(supplement:[Scheme], numbering: _ => str(number)) if special
      show figure.where(kind:image): set figure.caption(position:top) if special
      show figure: f => context {
        pdf.artifact([#metadata((key:chunk.key,index:chunk.index,target:f.at("label",default:none),image:f.kind==image))<ce-artwork-position>])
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
          if f.has("label") { pdf.artifact([#metadata(f.label)<ce-main-position>]) }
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
    print-narrative((s("body"),))
    sec([Experimental Section],"experimental-methods")
    if has("summary-outlook"){heading[Summary and Outlook];s("summary-outlook")}
    sec([Glossary],"glossary")
    sec([Ethics Statement],if named{"ethics-statement"}else{"ethics-statement-blind"})
    if has("supporting-note"){sec([Supporting Information],"supporting-note")}
    if (has("supporting-information") or has("supporting-contents")) and not full{block(width:100%,above:6pt,text(style:"italic")[Supporting Information is provided as a separate file.])}
    let ai=if named{"ai-declaration"}else{"ai-declaration-blind"}
    if (named and (has("acknowledgements") or has("funding-statement"))) or has(ai){
      heading(numbering:none,outlined:false)[Acknowledgements]
      if named and has("acknowledgements"){s("acknowledgements")}
      if named and has("funding-statement"){parbreak();s("funding-statement")}
      if has(ai){parbreak();s(ai)}
    }
    if named{sec([Author Contributions],"author-contributions")}
    let conflict=if named{"conflict-of-interest"}else{"conflict-of-interest-blind"}
    if has(conflict) or meta.at("no_conflict",default:false) or has("body") or has("abstract"){
      heading(numbering:none,outlined:false)[Conflict of Interest]
      if has(conflict){s(conflict)}else if meta.at("no_conflict",default:false){[The authors declare no conflict of interest.]}
    }
    let data=if named{"data-availability"}else{"data-availability-blind"}
    if has(data) or has("body") or has("abstract"){
      heading(numbering:none,outlined:false)[Data Availability Statement]
      if has(data){s(data)}
    }
    if not full and named and has("cover-letter"){block(width:100%,above:6pt,text(style:"italic")[The cover letter is submitted separately.])}
    refs()
    if has("appendix"){
      let pieces=s("appendix").at("children",default:(s("appendix"),))
      let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
      for i in range(calc.max(1,starts.len())){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{starts.at(i)}
        let stop=starts.at(i+1,default:pieces.len())
        counter(heading).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
          set figure(numbering:n=>numbering("A.1",i+1,n))
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          if starts.len()==0{heading[Appendix]}
          pieces.slice(start,stop).join()
        }
      }
    }
    if named{sec([Biographical Sketches],"author-biographies")}
    if get("toc_text")!="" or has("toc-text") or has("toc-graphic"){
      pagebreak(weak:true)
      heading(numbering:none,outlined:false)[Graphical Abstract]
      if get("toc_text")!=""{block(width:100%,below:6pt,get("toc_text"))}
      if has("toc-text"){s("toc-text")}
      if has("toc-graphic"){
        show figure:f=>f.body
        let wide=get("toc_shape")=="wide"
        let w=if wide{115mm}else{55mm}
        let ht=if wide{25mm}else{50mm}
        set image(width:w,height:ht,fit:"contain")
        align(left,block(width:w,height:ht,align(center+horizon,s("toc-graphic"))))
      }
      if meta.keywords_list.len()>0{block(width:100%,above:6pt,[*Keywords:* #meta.keywords_list.sorted(key:x=>lower(x)).join(" · ")])}
    }
    if full and (has("supporting-information") or has("supporting-contents")){pagebreak(weak:true);supporting(include-bib:false)}
    if full and named and has("cover-letter"){pagebreak(weak:true);letter()}
  }
}
