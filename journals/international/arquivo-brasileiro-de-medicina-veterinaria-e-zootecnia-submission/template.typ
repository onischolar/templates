#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",(),[],[ ])
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lang=meta.lang_code
  let tr(en,pt)=if lang=="pt"{pt}else{en}
  let type-name=g("article_type",d:"research")
  show:oni-academic-defaults
  show:oni-figures
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let lead=1.8pt
  set page(paper:"a4",margin:3cm,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:4pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,above:12pt,below:4pt,sticky:true,align(center,upper(h.body)))
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Tab.])
  show figure.caption:it=>context{
    let n=it.counter.display(it.numbering)
    block(width:100%,sticky:it.kind==table,above:3pt,below:3pt)[#if it.kind==table{[Table]}else{[Figure]} #n. #it.body]
  }
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:10pt)
  show table.cell:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  show footnote.entry:_=>[]
  set math.equation(numbering:"(1)",number-align:right)
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let safe(k,label)=section(if named{k}else{"anonymous-"+k},label)
  let field(label,v)=if has(v){block(width:100%)[#strong(label) #v]}
  let title()={
    block(width:100%,align(center,strong(meta.title)))
    if has(g("title_pt")){block(width:100%,align(center,strong(g("title_pt"))))}
  }
  let author-details()=if named{
    let units=authors.map(a=>a.affiliation_list.map(u=>u.at("name",default:""))).flatten().filter(has).dedup()
    let corr=authors.position(a=>a.at("corresponding",default:false))
    for (i,a) in authors.enumerate(){
      let ns=a.affiliation_list.map(u=>units.position(x=>x==u.at("name",default:""))).filter(x=>x!=none).map(x=>str(x+1))
      block(width:100%)[#a.name#super(ns.join(","))#if i==corr or corr==none and i==0{text("*")} #if has(a.at("orcid",default:"")){link("https://orcid.org/"+a.orcid)}]
    }
    for (i,u) in units.enumerate(){block(width:100%)[#super(str(i+1))#u]}
    let a=authors.at(if corr==none{0}else{corr},default:(:))
    field([Correspondence:],a.at("email",default:""))
  }
  let abstract-pt()={
    if has(s("abstract-pt")){heading(numbering:none)[Resumo];text(lang:"pt",region:"BR",s("abstract-pt"))}
    field([Palavras-chave:],g("keywords_pt"))
  }
  let abstract-en()={
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract")}
    field([Keywords:],meta.keywords_list.join("; "))
  }
  let ethics()={
    let value=s(if named{"ethics-statement"}else{"anonymous-ethics-statement"})
    if has(value) or has(s("body")) and g("ethics_status")=="none"{
      heading(numbering:none)[Ethical Aspects]
      if has(value){value}else{[This research has not been submitted to the Ethics Committee.]}
    }
  }
  let data()={
    let value=s(if named{"data-availability"}else{"anonymous-data-availability"})
    if has(s("body"))or has(value){
      heading(numbering:none)[Data Availability Statement]
      if has(value){value}else if g("data_status")=="request"{[The research data are available upon request.]}
      else if g("data_status")=="article"{[The research data are available within the article itself.]}
      else if g("data_status")=="unavailable"{[The research data are not available.]}
      else if g("data_status")=="no-data"{[No research data were generated or used.]}
    }
  }
  let declarations()=if named{
    section("author-contributions",[Contributors])
    section("competing-interests",[Conflict of Interest])
    if has(s("funding")){section("funding",[Financing Statement])}
    else if g("funding_status")=="none"{heading(numbering:none)[Financing Statement];[The research received no financial support.]}
    section("ai-declaration",[AI use])
  }
  let refs()=if has(s("bibliography"))or has(s("bib_manual")){
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0pt)
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,above:12pt,below:4pt,sticky:true)[Appendix #numbering(h.numbering,..counter(heading).at(h.location())) — #h.body]
    if not s("appendix").at("children",default:(s("appendix"),)).any(h=>h.func()==heading and h.depth==1){heading[Additional material]}
    s("appendix")
  }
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
  let put-inline(c,include-ethics:false) = context {
    let art=("tables","figures").map(k=>groups(s(k),artwork:true).enumerate().map(((i,body))=>(key:k,index:i,body:body))).flatten()
    let paragraphs=groups(c)
    let found=query(<vetinline-position>).map(m=>m.value)
    let occupied=query(<vetinline-main>).map(m=>m.value)
    let first=art.map(chunk=>paragraphs.position(p=>found.any(m=>m.key==chunk.key and m.index==chunk.index and m.target!=none and m.target in references(p) and found.filter(x=>x.target==m.target).len()==1 and m.target not in occupied)))
    let emit(i)={
      let chunk=art.at(i)
      show figure:f=>context {
        pdf.artifact([#metadata((key:chunk.key,index:chunk.index,target:f.at("label",default:none)))<vetinline-position>])
        f
      }
      chunk.body
      parbreak()
    }
    let method-position=paragraphs.position(p=>p.at("children",default:(p,)).any(h=>h.func()==heading and h.body in ([Material and Methods],[Materials and Methods],[Casuistry],[MATERIAL AND METHODS],[MATERIALS AND METHODS],[CASUISTRY])))
    if include-ethics and method-position==none{ethics()}
    for (i,p) in paragraphs.enumerate() {
      if include-ethics and i==method-position{ethics()}
      {
        show figure:f=>context { if f.has("label") { pdf.artifact([#metadata(f.label)<vetinline-main>]) }; f }
        p
      }
      parbreak()
      for k in range(art.len()).filter(k=>first.at(k)==i) { emit(k) }
    }
    for i in range(art.len()).filter(i=>first.at(i)==none) { emit(i) }
  }
  let supplemental()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    section("supplementary-statement",[Supplementary material statement])
    section("supplementary-material",[Supplementary material])
    appendix()
  }
  let narrative()={
    let body=s("body")
    show footnote:f=>[ (#f.body)]
    if type-name=="communication"{
      show heading:h=>text(weight:"regular",style:"normal")[#h.body. ]
      ethics();put-inline(oni-run-in-headings(body,levels:range(1,10)))
    }else{
      show heading.where(level:2).or(heading.where(level:3)).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)):h=>text(weight:"regular",style:"normal")[#h.body. ]
      put-inline(oni-run-in-headings(body,levels:range(2,10)),include-ethics:true)
    }
  }
  let figures()=context {
    let entries=query(<vet-art>).map(x=>x.value)
    for (i,f)in entries.enumerate(){
      if i>0{pagebreak(weak:true)}
      align(center,f.body)
      block(width:100%,above:6pt,below:6pt)[Figure #f.n. #f.title]
      if f.note!=none{f.note}
      if f.translated!=none{f.translated}
      f.footnotes
    }
  }
  if mode=="title-page"{title();author-details()}
  else if mode=="declarations"{title();author-details();declarations()}
  else if mode=="cover-letter"{if named{title();author-details();section("cover-letter",[Cover letter])}}
  else if mode=="supplement"{supplemental()}
  else if mode=="figures"{
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote):_=>[]
      show footnote:_=>[]
      show figure.where(kind:table):_=>[]
      show figure.where(kind:image):f=>context{
        let p=oni-parts(f)
        if p!=none{pdf.artifact([#metadata((body:p.body,title:p.title,n:f.counter.at(f.location()).first(),note:p.note,translated:p.translated,footnotes:p.footnotes))<vet-art>])}
      }
      put-inline(s("body"))
    }
    figures()
  }else{
    title()
    if mode=="complete"{author-details()}
    else if named and authors.len()>0{block([Author details are in the separate Title page export.])}
    if mode=="main" and named and has(s("cover-letter")){block([The cover letter is available in its separate export.])}
    if type-name!="communication" or has(s("abstract")){abstract-en()}
    if type-name!="communication"{abstract-pt()}
    section("highlights",[Highlights])
    narrative()
    if type-name=="communication"{abstract-pt()}
    if named{section("acknowledgements",[Acknowledgements])}
    if mode=="complete"{declarations()}else if named and (has(s("author-contributions"))or has(s("funding"))or has(s("competing-interests"))or has(s("ai-declaration"))){
      block([The identifying declarations are available in Author declarations.])
    }
    if not named{safe("competing-interests",[Conflict of Interest]);safe("ai-declaration",[AI use])}
    data()
    refs()
    if mode=="complete"{supplemental();if named{section("cover-letter",[Cover letter])}}
    else if has(s("appendix"))or has(s("supplementary-material")){block([The appendices and supplementary material are available in Supplementary material.])}

  }
}
