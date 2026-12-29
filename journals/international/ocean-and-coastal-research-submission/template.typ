#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",(),[],[ ])
  let mode=g("document_part",d:"main")
  let type-name=g("article_type",d:"research")
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let lead=5.25pt
  show:oni-academic-defaults
  show:oni-figures
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(width:195mm,height:260mm,margin:(left:57.8pt,right:56.6pt,top:51.05pt,bottom:51.05pt),
    header:context{if counter(page).get().first()>1 {set text(size:8pt,fill:rgb("#777777"));grid(columns:(1fr,1fr),align:(left,right),if named and authors.len()>0{[ #authors.first().name#if authors.len()>1{[ et al.]}]}else{[]},g("running_title"))}},
    footer:context{if counter(page).get().first()>1 {line(length:100%,stroke:0.4pt+gray);align(right,text(size:8pt,[Ocean and Coastal Research #h(6pt) #counter(page).display("1")]))}})
  set page(header:none,footer:none,numbering:none) if mode in ("figures","tables","captions","supplement","cover-letter","graphical-abstract")
  set text(font:("Calibri",)+latin-sans,size:9.5pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:14.15pt,all:true))
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",fill:rgb("#134272"))
  show heading:set block(width:100%,above:14.5pt,below:11.65pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):h=>block(width:100%,above:14.5pt,below:11.65pt,sticky:true,upper(h.body))
  show heading.where(level:2):set text(size:11pt,weight:"bold")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  set table(align:center+top,inset:4pt)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:9.5pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let safe-slot(k)=s(if named{k}else{"anonymous-"+k})
  let title-sheet()={
    set par(first-line-indent:0pt)
    block(width:100%,below:10pt,grid(columns:(1fr,auto),align:(left,right),text(size:14pt,weight:"bold",fill:rgb("#134272"))[Ocean and Coastal Research],text(size:11pt,weight:"bold",fill:rgb("#134272"))[For peer review]))
    if has(g("running_title")){block(width:100%,align(right,text(size:9pt,style:"italic")[Running title: #g("running_title")]))}
    block(width:100%,above:12pt,below:6pt,align(center,par(justify: false, first-line-indent: 0pt, text(size:16pt,weight:"bold",hyphenate:false,meta.title))))
    if named{
      let units=authors.map(a=>a.affiliation_list.map(u=>u.at("name",default:""))).flatten().filter(has).dedup()
      let corr=authors.position(a=>a.at("corresponding",default:false))
      let rows=authors.enumerate().map(((i,a))=>{
        let ns=a.affiliation_list.map(u=>units.position(x=>x==u.at("name",default:""))).filter(x=>x!=none).map(x=>str(x+1))
        [#a.name#if units.len()>1{super(ns.join(","))}#if i==corr or corr==none and i==0 {text("*")}]
      })
      if rows.len()>0{block(width:100%,align(center,rows.join([, ])))}
      set text(size:8pt)
      for a in authors.filter(a=>has(a.at("orcid",default:""))){block(width:100%)[#a.name: #link("https://orcid.org/"+a.orcid)]}
      for (i,u)in units.enumerate(){block(width:100%)[#if units.len()>1{super(str(i+1))}#u]}
      let a=authors.at(if corr==none{0}else{corr},default:(:))
      if has(a.at("email",default:"")){block(width:100%)[*Corresponding author:* #a.email]}
    }
  }
  let abstract-block()={
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract")}
    if meta.keywords_list.len()>0{block(width:100%,above:lead)[#text(weight:"bold",fill:rgb("#134272"))[Keywords:] #meta.keywords_list.join(", ")]}
  }
  let declaration(label,k,fallback:none,private:false,required:true)={
    let value=if private{if named{s(k)}else{none}}else{safe-slot(k)}
    if has(value)or (required and has(s("body")) and (not private or named)){
      heading(numbering:none,label)
      if has(value){value}else if has(fallback){fallback}
      parbreak()
    }
  }
  let funding()=declaration([Funding],"funding",fallback:if g("funding_status")=="none"{[This research received no external funding.]},private:true)
  let conflict()=declaration([Conflicts of Interest],"competing-interests",fallback:if g("competing_status")=="none"{[The authors declare no conflicts of interest.]})
  let data()=declaration([Data Availability Statement],"data-availability",fallback:if g("data_status")=="no-data"{[This study does not involve any data.]}else if g("data_status")=="request"{[All data are available from the corresponding author upon reasonable request.]})
  let ai()=declaration([AI Use Disclosure],"ai-declaration",fallback:if g("ai_status")=="none"{[The authors declare that no generative artificial intelligence (AI) tools were used in the preparation, writing, or editing of this manuscript.]})
  let contributions()=if named and authors.len()>1{declaration([Author Contributions],"author-contributions",private:true)}
  else if named and has(s("author-contributions")){if mode=="complete"{section("author-contributions",[Author Contributions])}else{block([A contribution statement is not used in a single-author submission; it remains in the Complete checking copy.])}}
  let refs()=if has(s("bibliography"))or has(s("bib_manual")){
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:9.5pt,leading:lead,entry-spacing:6pt,hanging-indent:34pt)
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context {block(width:100%,above:lead,below:lead,sticky:true)[Appendix #numbering(h.numbering,..counter(heading).at(h.location())) — #h.body]}
    if not s("appendix").at("children",default:(s("appendix"),)).any(h=>h.func()==heading and h.depth==1){heading[Additional material]}
    s("appendix")
  }
  let supplemental()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    section("supplementary-material",[Supplementary material])
    appendix()
  }
  let record(f, external: false) = context {
    let p = oni-parts(f)
    if p == none { return f }
    let n = f.counter.at(f.location()).first()
    pdf.artifact([#metadata((kind: f.kind, n: n, external: external, target: f.at("label", default: none), numbering: f.numbering, supplement: if f.kind==table {[Table]}else{[Figure]}, body: p.body, title: p.title, translated: p.translated, note: p.note, footnotes: p.footnotes))<ba-art>])
    if mode == "main" and not external {
      block(width: 100%, above: lead, below: lead, align(center, [#f.supplement #numbering(f.numbering,n) is supplied in the separate #if f.kind==table{[Tables]}else{[Figures]} #if f.kind==table{[] }else{[and Figure captions]} export.]))
    }
  }
  let artwork(kind:none,legends:false)=context {
    let entries=query(<ba-art>).map(x=>x.value).filter(x=>kind==none or x.kind==kind)
    if legends and entries.len()>0{heading(numbering:none)[Figure captions]}
    for (index,i)in entries.enumerate(){
      if not legends and index>0 {pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      let cap=block(width:100%,above:6pt,below:6pt,sticky:i.kind==table)[#strong[#i.supplement #numbering(i.numbering,i.n).] #if i.title!=none{i.title}]
      if i.kind==table {cap;i.body}
      else if legends{cap}
      else if mode=="figures"{align(center,i.body)}
      else{i.body;cap}
      if mode!="figures"{
        if i.translated!=none{block(i.translated)}
        if i.note!=none{block(i.note)}
        i.footnotes
      }
    }
  }
  let references(c) = {
    if c.func() == ref { return (c.target,) }
    if c.has("children") { return c.children.map(references).flatten() }
    if c.has("body") { return references(c.body) }
    if c.has("child") { return references(c.child) }
    ()
  }
  let body-with-markers(c) = context {
    let items = query(<ba-art>).map(x => x.value).filter(x => x.external)
    let used = ()
    let groups = c.at("children", default: (c,)).fold(([],), (acc, el) => {
      if el.func() == parbreak { acc + ([],) } else { acc.slice(0,-1) + (acc.last() + el,) }
    }).filter(has)
    let marker(i) = block(width: 100%, above: lead, below: lead, align(center, [#i.supplement #numbering(i.numbering,i.n) is supplied in the separate #if i.kind==table{[Tables]}else{[Figures]} #if i.kind==table{[] }else{[and Figure captions]} export.]))
    let result = []
    for paragraph in groups {
      result += paragraph + parbreak()
      let targets = references(paragraph)
      if mode == "main" {
        for target in targets.dedup() {
          let matching = range(items.len()).filter(i => items.at(i).target != none and items.at(i).target == target)
          if matching.len() == 1 and matching.first() not in used {
            let i = matching.first()
            result += marker(items.at(i))
            used += (i,)
          }
        }
      }
    }
    if mode == "main" { for i in range(items.len()).filter(i => i not in used) { result += marker(items.at(i)) } }
    result
  }
  let capture-files()={
    show figure.where(kind:image):f=>record(f,external:true)
    show figure.where(kind:table):f=>record(f,external:true)
    s("tables")
    s("figures")
  }
  let methods-with-ethics(c)={
    let ethical=safe-slot("ethics-statement")
    if not has(ethical){return c}
    let items=c.at("children",default:(c,))
    let first=items.position(h=>h.func()==heading and h.body in ([Methods],[METHODS],[Material and Methods],[MATERIAL AND METHODS],[Materials and Methods],[Patients and Methods]))
    let disclosure=if type-name in ("short","essay"){[*Ethical approvals:* #ethical]}else{heading(level:2,numbering:none)[Ethical approvals]+ethical}
    if first==none{return c+parbreak()+disclosure}
    let end=range(first+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).depth<=items.at(first).depth)
    let stop=if end==none{items.len()}else{end}
    items.slice(0,stop).join()+parbreak()+disclosure+parbreak()+items.slice(stop).join()
  }
  let narrative()=if has(s("body")){
    let body=methods-with-ethics(s("body"))
    if type-name in ("short","essay"){
      show heading:h=>text(weight:"regular",style:"normal")[#h.body. ]
      body-with-markers(oni-run-in-headings(body,levels:range(1,10)))
    }else{body-with-markers(body)}
  }
  let capture()={
    show figure.where(kind:image):record
    show figure.where(kind:table):record
    narrative()
    capture-files()
  }
  let quiet-capture()={
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):_=>[]
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<ba-hidden-note>])}
    capture()
  }
  set footnote.entry(separator:none) if mode in ("figures","tables","captions")
  show footnote.entry:e=>context{if not query(<ba-hidden-note>).any(x=>x.value==e.note.location()){e}}
  if mode=="cover-letter"{if named{title-sheet();section("cover-letter",[Cover letter])}}
  else if mode=="supplement"{supplemental()}
  else if mode=="graphical-abstract"{set page(width:13cm,height:auto,margin:0pt,numbering:none,header:none,footer:none);s("graphical-abstract")}
  else if mode in ("figures","tables","captions"){
    quiet-capture()
    if mode=="figures"{artwork(kind:image)}
    else if mode=="tables"{artwork(kind:table)}
    else{artwork(kind:image,legends:true)}
  }else{
    title-sheet()
    abstract-block()
    {
      set par.line(numbering:if g("line_numbers",d:"yes")=="yes"{n=>text(size:8pt,str(n))}else{none},numbering-scope:"document",number-clearance:7pt)
      show heading:set par.line(numbering:none)
      show selector(figure).or(table,raw,footnote.entry):set par.line(numbering:none)
      show figure.where(kind:image):record
      show figure.where(kind:table):record
      narrative()
      ai()
      data()
      if has(s("body"))or has(s("supplementary-statement")){heading(numbering:none)[Supplementary material];s("supplementary-statement")}
      if has(s("appendix"))or has(s("supplementary-material")){if mode!="complete"{block([The supplementary files and appendices are available in Supplementary material.])}}
      if named{declaration([Acknowledgments],"acknowledgements",private:true)}
      funding()
      contributions()
      conflict()
      refs()
    }
    capture-files()
    if mode=="complete"{
      artwork(kind:table)
      artwork(kind:image)
      supplemental()
    }
    if named and has(s("cover-letter")){if mode=="complete"{section("cover-letter",[Cover letter])}else{block([The cover letter is available in its separate export.])}}
    if has(s("graphical-abstract")){if mode=="complete"{section("graphical-abstract",[Graphical abstract])}else{block([The graphical abstract is available in its separate export after acceptance.])}}
  }
}
