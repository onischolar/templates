#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let locale-notice(en,zh,tw)=if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.at("lang_code",default:"en")=="zh"{zh}else{en}
  show: oni-academic-defaults
  let s(k)=slots.at(if (meta.is_blind) and k in ("competing-interests","data-availability") {k+"-blind"} else {k},default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none, "", [], (), [ ])
  let part=g("document_part",d:"main")
  let authors=if meta.is_blind {()} else {meta.authors}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set block(above:18pt,below:10pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:3):set text(size:11pt,style:"italic")
  show selector(heading.where(level:4)).or(heading.where(level:5)):set text(size:10pt,style:"italic",weight:"regular")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:4pt,spacing:4pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:(_,y)=>if y==0{(top:1pt,bottom:1pt)},inset:(x:4pt,y:4pt))
  show table:set text(size:10pt)
  show table.cell:set par(leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  let section(k,title)=if has(s(k)){heading(level:1,outlined:false,title);s(k)}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(level:1,numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:18pt)}
    else{s("bib_manual")}
  }
  let front()={
    if has(meta.title){block(width:100%,above:0pt,below:12pt,sticky:authors.len()>0,text(size:16pt,weight:"bold",meta.title))}
    if has(g("running_title")){block(width:100%,below:6pt,[*Running title:* #g("running_title")])}
    if authors.len()>0{
      block(width:100%,below:8pt,authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a in contacts{super("*")}]).join([, ]))
      for (i,u) in orgs.enumerate(){block(width:100%,below:5pt,[#super(str(i+1)) #u])}
      for a in authors{
        if has(a.at("email",default:"")){block(width:100%,below:4pt,[#a.name: #link("mailto:"+a.email,a.email)])}
        if has(a.at("present_address",default:"")){block(width:100%,below:4pt,[Present address (#a.name): #a.present_address])}
        if has(a.at("note",default:"")){block(width:100%,below:4pt,[#a.name: #a.note])}
      }
      let equal=authors.filter(a=>a.at("equal_contribution",default:false))
      if equal.len()>1{block(width:100%,below:4pt,[#equal.map(a=>a.name).join(", ") contributed equally.])}
      if contacts.len()>0{
        block(width:100%,below:4pt,[*Corresponding author(s):* #contacts.map(a=>a.name).join(", ")])
        if has(g("corresponding_phone")){block(width:100%,below:4pt,[Telephone: #g("corresponding_phone")])}
        if has(g("corresponding_address")){block(width:100%,below:4pt,[Address: #g("corresponding_address")])}
        if has(g("corresponding_fax")){block(width:100%,below:4pt,[Fax: #g("corresponding_fax")])}
      }
    }
  }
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
    let art = ("tables", "figures").map(k => groups(s(k), artwork: true).enumerate().map(((i, c)) => (key:k, index:i, body:c))).flatten()
    let paragraphs = parts.map(groups).flatten()
    let found = query(<lam-artwork-position>).map(m => m.value)
    let main-found = query(<lam-main-position>).map(m => m.value)
    let target-first = art.map(chunk => {
      paragraphs.position(paragraph => found.any(m => {
        (m.key, m.index) == (chunk.key, chunk.index) and m.target != none and m.target in references(paragraph) and found.filter(x => x.target == m.target).len() == 1 and m.target not in main-found
      }))
    })
    let put(i) = {
      let chunk = art.at(i)
      show figure: f => context {
        pdf.artifact([#metadata((key:chunk.key,index:chunk.index,target:f.at("label",default:none)))<lam-artwork-position>])
        f
      }
      chunk.body
      parbreak()
    }
    for (i, paragraph) in paragraphs.enumerate() {
      {
        show figure: f => context {
          if f.has("label") { pdf.artifact([#metadata(f.label)<lam-main-position>]) }
          f
        }
        paragraph
      }
      parbreak()
      for j in range(art.len()).filter(j=>target-first.at(j)==i) {
        put(j)
      }
    }
    for j in range(art.len()).filter(j=>target-first.at(j)==none) {
      put(j)
    }
  }
  let source-art(content, inline-cues:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if inline-cues{
          if f.kind==table{block(width:100%,emph([Insert #f.supplement #n here.]))}
          else{block(width:100%,{
            if n!=none or p.title!=none{[#f.supplement #n. #if p.title!=none{p.title}];linebreak()}
            emph(locale-notice("Figure supplied in the separate figures file.","图件另见独立图件文件。","圖件另見獨立圖件文件。"))
          })}
        }
      }
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art> #if inline-cues{emph(locale-notice("Table is placed at the end of the manuscript.","表格已排在文末。","表格已排在文末。"))}])
    }
    if inline-cues{content}else{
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
          let mark=numbering("1",counter("export-table-note").get().first())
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
  show: oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(6pt,weak:true)}
    table-body(p.body)
    if not p.above{v(6pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  let separate-art(kind, legends:false)=context {
    for (i,x) in query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let appendix()=if has(s("appendix")){
        counter(heading).update(0)
        let ap=s("appendix")
        let nodes=if ap.has("children"){ap.children}else{(ap,)}
        set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1 {[Appendix #numbering("A",n.first()):]}else{numbering("A.1",..n)}},supplement:[Appendix])
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let number(n)=numbering("A.1",calc.max(1,counter(heading).get().first()),n)
        set figure(numbering:number)
        set math.equation(numbering:n=>[(#number(n))])
        if not nodes.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(level:1,numbering:none)[Appendix]}
        ap
  }
  let inline-notes(x)={
    if x.func()==footnote {[ (#x.body)]}
    else if x.has("children"){x.children.map(inline-notes).join()}
    else if x.func() in (emph,strong,underline,strike){x.func()(inline-notes(x.body))}
    else{x}
  }
  let methods()={
    if has(s("methods")){heading(level:1)[Materials and methods];inline-notes(s("methods"))}
    if has(s("code-availability")){heading(level:2)[Code availability];s("code-availability")}
    if has(s("data-availability")){heading(level:2)[Data availability];s("data-availability")}
  }
  let declarations()={
    if not meta.is_blind{
      section("acknowledgements",[Acknowledgements])
      section("funding",[Funding])
      section("author-contributions",[Author Contributions])
    }
    section("competing-interests",[Conflict of Interest])
  }
  if part=="supplement"{
    heading(level:1)[Supplementary Information]
    front()
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    show heading.where(level:1):set heading(numbering:"S1")
    s("supplementary-information")
    section("supplement-summary",[Supplementary file descriptions])
    refs()
  }else if part=="figures-file"{
    for content in (s("abstract"),s("body"),methods(),s("tables"),s("figures"),appendix()){
      source-art(content)
    }
    separate-art(image)
  }else if part=="cover"{
    if not meta.is_blind{
      heading(level:1)[Cover letter]
      front()
      s("cover-letter")
    }
  }else{
    front()
    if part=="revision"{
      source-art(section("abstract",[Abstract]),inline-cues:true)
      if meta.keywords_list.len()>0{block(width:100%,above:6pt,[*Keywords:* #meta.keywords_list.join(", ")])}
      for content in (inline-notes(s("body")),methods(),s("tables"),s("figures"),appendix()){
        source-art(content,inline-cues:true)
      }
      refs()
      declarations()
      section("figure-legends",[Figure legends])
      separate-art(image,legends:true)
      context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);separate-art(table)}
    }else{
      section("abstract",[Abstract])
      if meta.keywords_list.len()>0{block(width:100%,above:6pt,[*Keywords:* #meta.keywords_list.join(", ")])}
      print-narrative((inline-notes(s("body")),methods()))
      appendix()
      declarations()
      refs()
      section("figure-legends",[Figure legends])
    }
    if part=="complete"{
      if not meta.is_blind and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover letter])}
      if has(s("supplementary-information")){pagebreak(weak:true);section("supplementary-information",[Supplementary Information])}
    }else if has(s("supplementary-information")){
      block(width:100%,emph(locale-notice("Supplementary information is supplied separately.","补充材料另交。","補充材料另交。")))
    }
    section("supplement-summary",[Supplementary file descriptions])
  }
}
