#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("ethics","ai-declaration","ai-methods") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title: if has(meta.title) { meta.title } else { "Manuscript" }, author: a.map(x => x.name))
  let unit-name(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(unit-name(u)))
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,outlined:false,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,outlined:false,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
      else{s("bib_manual")}
    }
  }
  let part=g("document_part",d:"main")
  let print-title()=if has(meta.title){block(width:100%,below:12pt,align(center,strong(meta.title)))}
  let author-front()={
    print-title()
    for x in a{
      block(width:100%,below:5pt,[#strong(x.name)#if has(x.at("orcid",default:"")){[ (#x.orcid)]}])
      for u in units(x){block(width:100%,unit-name(u))}
      if has(x.at("address",default:"")){block(width:100%,x.address)}
      if has(x.at("email",default:"")){block(width:100%,x.email)}
      if has(x.at("phone",default:"")){block(width:100%,x.phone)}
    }
  }
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:(amount:.5in,all:true))
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
    set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:11pt)
  show table.cell: set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  let source-art(content) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context {if not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let art-dest(k,n)=label("jfr-art-"+(if k==table{"table"}else{"figure"})+"-"+str(n))
  show ref:r=>context{
    let f=r.element
    if part=="main" and f!=none and f.func()==figure and query(<export-art>).any(m=>m.value.at("origin",default:none)==f.location()){
      let record=query(<export-art>).find(m=>m.value.at("origin",default:none)==f.location()).value
      if record.n!=none{
        let sup=if r.supplement==auto{f.supplement}else{r.supplement}
        link(art-dest(f.kind,record.n),[#if sup!=none{[#sup ]}#record.n])
      }else{r}
    }else{r}
  }
  let legend-collect(c, fallback:"")={
    if c.func()==image{
      let alt=c.at("alt",default:none)
      (if alt==fallback{none}else{alt},)
    }else{
      let children=c.at("children",default:())
      if c.has("body"){children.push(c.body)}
      children.map(x=>legend-collect(x,fallback:fallback)).flatten()
    }
  }
  let alt-line(c,t)={
    let cap=if t==none{""}else{number-text(t)}
    let alts=legend-collect(c,fallback:cap)
    let valid=alts.filter(has).dedup()
    for alt in valid{block(width:100%,[Alt text: #alt])}
    if alts.len()==0 or alts.any(x=>not has(x)){block(width:100%,[Alt text: Please supply an accessibility description.])}
  }
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if part=="main" and x.n!=none{[#metadata(none)#art-dest(kind,x.n)]}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{x.body}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if kind==image{alt-line(x.body,x.title)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let render-appendix() = {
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
            show heading.where(level:1): h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let all-art()={source-art(s("body"));source-art(s("tables"));source-art(s("figures"));source-art(render-appendix())}
  let capture(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
  }
  let stage=g("submission_stage",d:"initial")
  let ready=stage=="final"
  let revised=stage=="revision" or ready
  let main-part=part=="main"
  let title-data()={
    if not meta.is_blind{
      sec("acknowledgements",[Acknowledgment])
      sec("funding",[Funding])
      heading(numbering:none)[Financial conflict of interest]
      if has(s("conflicts")){s("conflicts")}
      else if g("coi_status")=="none"{for x in a{block(width:100%,[#x.name: No conflict of interest.])}}
      sec("author-note",[Other disclaimers])
      sec("data-availability",[Data availability statement])
      if has(g("running_title")){block([Running title: #g("running_title")])}
      if has(g("jel")){block([JEL classifications: #g("jel")])}
      if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
      if has(g("supplement_note")){block([Supplementary material: #g("supplement_note")])}
    }
  }
  let cover()={
    print-title()
    if not meta.is_blind{
      for x in a{block(width:100%,x.name)}
      sec("cover-letter",[Cover letter])
      if has(s("cover-coi")){sec("cover-coi",[Conflict of interest])}
      else if has(s("conflicts")){sec("conflicts",[Conflict of interest])}
      else if g("coi_status")=="none"{block([The authors declare no conflicts of interest.])}
    }
  }
  let subst()={print-title();sec("supplement",[Online appendix]);bib([References],12pt,15.6pt)}
  if part=="title-page"{set page(numbering:none);author-front();title-data();return}
  if part=="cover-letter"{set page(numbering:none);cover();return}
  if part=="response"{print-title();sec("response-to-reviewers",[Response to reviewers]);return}
  if part=="supplement"{subst();return}
  if part in ("figures","tables"){
    set page(numbering:none)
    all-art();separate-art(if part=="tables"{table}else{image})
    return
  }
  if part=="preview"{author-front();title-data();pagebreak(weak:true)}
  print-title()
  if main-part and not meta.is_blind{
    for x in a{block(width:100%,[#x.name#if units(x).len()>0{[, #units(x).map(unit-name).join("; ")]}])}
  }
  if has(s("abstract")){[#strong[ABSTRACT:] #s("abstract")];parbreak()}
  if has(s("ai-declaration")) or g("ai_status")=="none"{
    heading(numbering:none)[Declaration of Generative AI and AI-Assisted Technologies in the Writing Process]
    if has(s("ai-declaration")){s("ai-declaration")}
    else if g("ai_status")=="none"{[The authors did not use generative AI or AI-assisted technologies in the writing process.]}
  }else if not meta.is_blind{heading(numbering:none)[Declaration of Generative AI and AI-Assisted Technologies in the Writing Process]}
  if has(s("ethics")){block([Ethical approval#footnote(s("ethics"))])}
  let body-layout(doc)={
    show heading.where(level:1):set heading(numbering:n=>numbering("I.",n))
    show heading.where(level:1):h=>context{block(width:100%,above:12pt,below:8pt,sticky:true,align(center,strong([#if h.numbering!=none{counter(heading).display(h.numbering);[ ]}#upper(h.body)])))}
    show heading.where(level:4):h=>strong([#lower(h.body). ])
    show heading.where(level:5):h=>strong([#lower(h.body). ])
    show heading.where(level:6):h=>strong([#lower(h.body). ])
    oni-run-in-headings(doc,levels:(4,5,6))
  }
  let main-art(b)={
    if main-part{
      show figure.where(kind:image):set figure(alt:if revised{"See the separate figure file."}else{"See the figure after the references."})
      show figure.where(kind:image):capture
      if stage!="revision"{
        show figure.where(kind:table):set figure(alt:"See the table after the references.")
        show figure.where(kind:table):capture
        show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
        b
      }else{b}
    }else{b}
  }
  let body=s("body")
  let nodes=if has(body){body.at("children",default:(body,))}else{()}
  let meth=nodes.position(x=>x.func()==heading and x.depth==1 and lower(number-text(x.body)) in ("methods","materials and methods","methodology","material and methods"))
  main-art({
    if meth!=none and has(s("ai-methods")){
      let next=nodes.slice(meth+1).position(x=>x.func()==heading and x.depth==1)
      let stop=if next==none{nodes.len()}else{meth+1+next}
      body-layout([#nodes.slice(0,stop).join()#heading(level:2,numbering:none)[AI use in methods]#s("ai-methods")#nodes.slice(stop).join()])
    }else{
      body-layout(body)
      if has(s("ai-methods")){heading(numbering:none)[AI use in methods];s("ai-methods")}
    }
    s("tables");s("figures")
  })
  bib([References],12pt,15.6pt)
  if main-part{
    context if query(<export-art>).any(m=>m.value.kind==image){pagebreak(weak:true);separate-art(image,legends:revised)}
    if stage!="revision"{context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);separate-art(table)}}
  }
  if has(s("appendix")){
    pagebreak(weak:true)
    if main-part and revised{
      show figure.where(kind:image):set figure(alt:"See the separate figure file.")
      show figure.where(kind:image):f=>{
        let p=oni-parts(f)
        if p==none{f}else{block(width:100%,[ #f.supplement #context counter(figure.where(kind:image)).display(f.numbering). #p.title ]);alt-line(p.body,p.title);if p.note!=none{p.note}}
      }
      render-appendix()
    }else{render-appendix()}
  }
  if part=="preview"{
    if has(s("supplement")){pagebreak(weak:true);sec("supplement",[Online appendix])}
    if not meta.is_blind and (has(s("cover-letter")) or has(s("cover-coi"))){pagebreak(weak:true);cover()}
    if has(s("response-to-reviewers")){pagebreak(weak:true);sec("response-to-reviewers",[Response to reviewers])}
  }
}
