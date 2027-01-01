#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let kind=m("article_type",default:"research")
  let font-stack=("Minion Pro","Times New Roman")+latin-serif
  let lead=1.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:font-stack,size:11pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+3pt,first-line-indent:(amount:.75cm,all:true),justify:true)
  set par.line(numbering:if m("line_numbers",default:true) and mode in ("main","complete"){"1"}else{none},numbering-scope:"document",number-clearance:8pt)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt+lead,below:3pt+lead,sticky:true)
  show heading.where(level:2):set text(style:"italic",weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:2).or(heading.where(level:3)):set block(above:3pt+lead,below:3pt+lead)
  show heading.where(level:4).or(heading.where(level:5)):set heading(numbering:none)
  show heading.where(level:4).or(heading.where(level:5)):set text(style:"normal",weight:"regular",size:11pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:true)
  show figure.caption:c=>context {
    if measure(c.body).width+48pt < 6.5in {align(center,c)}else{align(left,c)}
  }
  set figure.caption(separator:[: ])
  show figure.caption.where(position:top):set block(below:5pt,sticky:true)
  set figure(gap:6pt)
  set table(align:center+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead)
  show table:set text(size:10pt)
  set math.equation(numbering:"(1)")
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let safe(k)=s(if named{k}else{k+"-blind"})
  let writing=has(s("body")) or has(s("abstract"))
  let field(label,v,required:false)=if has(v) or (required and writing){block(width:100%,above:6pt,below:6pt,{set text(size:10pt);set par(first-line-indent:0pt);[*#label* #v]})}
  let front()={
    set par(first-line-indent:0pt,justify:false)
    block(above:0pt,below:12pt,text(weight:"bold",size:9pt,underline(upper((research:"Article",review:"Review").at(kind)))))
    if has(meta.title){block(above:12pt,below:12pt,text(size:14pt,weight:"bold",meta.title))}
    if named and authors.len()>0{
      block(below:12pt,text(size:11pt,weight:"bold",authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if a.at("equal_contribution",default:false){super("#")}]).join([, ])))
      set text(size:9pt)
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0 {contacts=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
      for a in contacts{[*Corresponding Author:* #a.name#if has(a.at("email",default:"")){[. Email: #a.email]}];parbreak()}
      if has(m("correspondence_address")){m("correspondence_address");parbreak()}
      for a in authors{if has(a.at("present_address",default:"")){[#a.name — #a.present_address];parbreak()}}
      if authors.any(a=>a.at("equal_contribution",default:false)){[#super("#") These authors contributed equally to this work.];parbreak()}
    }
  }
  let abstract()={
    
    if has(s("abstract")){
      block(above:12pt,below:12pt,{
        set text(size:10pt)
        set par(first-line-indent:0pt,justify:true)
        [*ABSTRACT:* #s("abstract")]
      })
    }
    if meta.keywords_list.len()>0{field([KEYWORDS:],meta.keywords_list.join("; "))}
    pdf.artifact(line(length:100%,stroke:.5pt))
  }
  let body-flow()={
    let parts=(("introduction",[Introduction]),("methods",[Materials and Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let iof(el)=if el.func()==heading and el.depth==1{parts.position(p=>lower(number-text(el.body))==lower(number-text(p.last())) or (p.first()=="methods" and lower(number-text(el.body)) in ("methods","material and methods","methodology")))}else{none}
    let explicit=nodes.map(iof).filter(v=>v!=none)
    let done=()
    let ai()=if has(safe("ai-research")){heading(level:2,[Use of AI in research]);safe("ai-research");parbreak()}
    let method=nodes.position(node=>iof(node)==1)
    let stop=if method==none{none}else{let n=nodes.slice(method+1).position(e=>e.func()==heading and e.depth==1);if n==none{nodes.len()}else{method+1+n}}
    let put(i,heading-needed:false)={
      let v=s(parts.at(i).first())
      if has(v) or (i==1 and method==none and has(safe("ai-research"))){
        if heading-needed{heading(parts.at(i).last())}
        if has(v){v;parbreak()}
        if i==1 and method==none{ai()}
      }
    }
    for (idx,node) in nodes.enumerate(){
      if stop==idx{ai()}
      let i=iof(node)
      if i!=none{
        for j in range(i){if j not in explicit and j not in done{put(j,heading-needed:true);done.push(j)}}
        node
        if i not in done{put(i);done.push(i)}
      }else{node}
    }
    if stop==nodes.len(){ai()}
    for i in range(parts.len()){if i not in done{put(i,heading-needed:true)}}
  }
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:lead,hanging-indent:.75cm)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):set heading(numbering:n=>[Appendix #numbering("A",n)])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first()))#n])
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let doc=s("appendix")
    if not doc.at("children",default:(doc,)).any(e=>e.func()==heading and e.depth==1){heading[Appendix material]}
    doc
  }
  let supplemental()=if has(s("supplementary")){
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    heading(numbering:none,[Supplementary Materials]);s("supplementary")
  }
  if mode=="cover"{if named{front();field([Cover Letter:],s("cover-letter"))}}
  else if mode=="supplement"{supplemental();bib()}
  else{
    front();abstract()
    body-flow()
    s("figures")
    s("tables")
    let ack=if named{s("acknowledgements")}else{none}
    let ack-value={ack;if has(ack) and has(safe("ai-declaration")){parbreak()};safe("ai-declaration")}
    field([Acknowledgment:],if named and not has(ack-value) and m("no_acknowledgements",default:false){[Not applicable.]}else{ack-value},required:named)
    field([Funding Statement:],if named and not has(safe("funding")) and m("no_funding",default:false){[The authors received no specific funding for this study.]}else{safe("funding")},required:named)
    field([Author Contributions:],safe("author-contributions"),required:named and authors.len()>1 and kind=="research")
    field([Availability of Data and Materials:],safe("data-availability"),required:named)
    field([Ethics Approval:],if named and not has(safe("ethics")) and m("ethics_not_applicable",default:false){[Not applicable.]}else{safe("ethics")},required:named)
    field([Conflicts of Interest:],if named and not has(safe("competing-interests")) and m("no_competing_interests",default:false){[The authors declare no conflicts of interest to report regarding the present study.]}else{safe("competing-interests")},required:named)
    field([Supplementary Materials:],{s("supplementary-note");if has(s("supplementary")) and mode!="complete"{parbreak();[Supplementary materials are supplied separately.]}})
    if has(s("glossary")){field([Glossary:],s("glossary"))}
    appendix()
    bib()
    if mode=="complete"{supplemental();if named{field([Cover Letter:],s("cover-letter"))}}
    else{if named and has(s("cover-letter")){[The cover letter is supplied separately.];parbreak()}}
  }
}
