#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=meta.at("document_mode",default:"main")
  let named=not meta.is_blind
  let accepted=g("stage")=="accepted"
  let review=g("article_type")=="review"
  let authors=if named and mode!="supplement"{meta.authors}else{()}
  let lead=if accepted{6pt}else{15.6pt}
  let private(k)=s(if named{k}else{k+"-blind"})
  set document(title:if mode=="supplement"{[Supplementary material]}else{meta.title},author:authors.map(a=>a.name))
  set text(font:if accepted{("Calibri","Carlito")+latin-sans}else{latin-serif},size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right,header:if accepted and mode in ("main","complete") and has(g("running_title")){align(right,text(size:10pt,g("running_title")))})
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set par.line(numbering:if mode=="main" and g("line_numbers")!=false{"1"}else{none},numbering-scope:"document",number-align:left,number-clearance:10pt)
  show table:set par.line(numbering:none)
  show figure.caption:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show table.cell:set par(leading:6pt,spacing:0pt)
  show table.cell:set text(font:if accepted{("Calibri","Carlito")+latin-sans}else{latin-serif})
  set table(inset:(x:5pt,y:4pt),align:left+top)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):upper
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  set footnote.entry(separator:none)
  let part(k,l)=if has(s(k)){heading(numbering:none,l);s(k);parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name_en",default:u.name)).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let equal=g("equal_author_numbers").split(regex("[,;\\s]+")).filter(x=>x.match(regex("^[0-9]+$"))!=none).map(int)
  let title()={
    if has(meta.title){block(width:100%,sticky:true,text(weight:"bold",size:14pt,meta.title))}
    if named and authors.len()>0{
      {
        set text(font:("Times New Roman",)+latin-serif)
        authors.enumerate().map(((i,a))=>{
          let corresponding=a.at("corresponding",default:false)
          let marks=units(a).map(u=>str(orgs.position(x=>x==u)+1))+(if i+1 in equal{("&",)}else{()})+(if corresponding and not accepted{("#",)}else{()})
          [#a.name#super(marks.join(","))]
          if corresponding and accepted{footnote(numbering:n=>"#",[
            Correspondence should be addressed to #a.name#if has(g("correspondence_phone")){[, Tel: #g("correspondence_phone")]}#if has(a.at("email",default:"")){[, E-mail: #a.email]}#if has(g("correspondence_address")){[, #g("correspondence_address")]}.
          ])}
          if i==0 and accepted and (equal.len()>1 or has(s("first-author-biography"))){footnote(numbering:n=>"*",{
            if equal.len()>1{[These authors contributed equally to this work. ]}
            if has(s("first-author-biography")){[Biographical notes of the first authors: #s("first-author-biography")]}
          })}
        }).join([, ])
        parbreak()
        for (i,u) in orgs.enumerate(){[#(i+1). #u];parbreak()}
        for a in authors{if has(a.at("present_address",default:"")){pair([Present address (#a.name)],a.present_address)}}
        if not accepted {
          for a in authors.filter(a=>a.at("corresponding",default:false)){
            [#super("#") Correspondence should be addressed to #a.name#if has(g("correspondence_phone")){[, Tel: #g("correspondence_phone")]}#if has(a.at("email",default:"")){[, E-mail: #a.email]}]
            parbreak()
          }
          pair([Correspondence address],g("correspondence_address"))
          if equal.len()>1{[*These authors contributed equally to this work.*];parbreak()}
          pair([Biographical notes of the first authors],s("first-author-biography"))
        }
      }
    }
  }
  let abstract()={
    let rows=(("abstract-objective",[Objective]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusion]))
    if has(s("abstract")) or rows.any(x=>has(s(x.first()))){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in rows{if has(s(k)){if review{s(k);parbreak()}else{pair(l,s(k))}}}
    }
    if meta.keywords_list.len()>0{pair([Key words],meta.keywords_list.map(x=>if x.len()>0{upper(x.slice(0,1))+x.slice(1)}else{x}).join("; "))}
  }
  let declaration(label,key,status:"",fallback:none)={
    heading(numbering:none,label)
    let value=private(key)
    if has(value){value;parbreak()}
    else if status!="" and g(status)=="none" and fallback!=none{fallback;parbreak()}
  }
  let declarations()={
    declaration([Funding],"funding",status:"funding_status",fallback:[No external funding.])
    declaration([Competing interests],"competing-interests",status:"conflict_status",fallback:[None.])
    declaration([Ethics],"ethics",status:"ethics_status",fallback:[This work was not subject to ethical review.])
    heading(numbering:none,[Authors’ contributions])
    if named and has(s("author-contributions")){s("author-contributions");parbreak()}
    heading(numbering:none,[Acknowledgements])
    if named and has(s("acknowledgements")){s("acknowledgements");parbreak()}
    declaration([Data sharing],"data-sharing-statement",status:"data_status",fallback:[No additional data available.])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  show footnote.entry:e=>context if not query(<bes-note>).any(m=>m.value.loc==e.note.location()){e}
  let noted-table(t,key,note:none)={
    let c=counter("bes-note-"+key)
    {
      show footnote:f=>{c.step();context{let n=c.get().first();[#super(str(n))#metadata((key:key,loc:f.location(),mark:n,body:f.body))<bes-note>]}}
      t
    }
    if note!=none{block([#strong(emph([Note.])) #note])}
    context {
      let notes=query(<bes-note>).filter(x=>x.value.key==key)
      if notes.len()>0{block(width:100%,{set par(leading:6pt,spacing:3pt);for (i,n) in notes.enumerate(){if i==0{[#strong(emph([Note.])) ]};[#super(str(n.value.mark)) #n.value.body];parbreak()}})}
    }
  }
  let noted-doc(v,key)=if has(v){
    for (i,e) in v.at("children",default:(v,)).enumerate(){
      let segment=key+"-"+str(i)
      {
        show figure.where(kind:table):f=>context{pdf.artifact([#metadata((segment:segment,p:oni-parts(f),body:f.body))<bes-table>])}
        show table:t=>pdf.artifact([#metadata((segment:segment,p:none,body:t))<bes-table>])
        e
      }
      context for (j,item) in query(<bes-table>).filter(x=>x.value.segment==segment).enumerate(){
        let p=item.value.p
        let k=segment+"-"+str(j)
        if p==none{noted-table(item.value.body,k)}else{
          if accepted and p.number!=none{block(sticky:true,[#strong(p.number) #p.title])}else{block(sticky:true,p.captions)}
          noted-table(p.body,k,note:p.note)
          if p.translated!=none{p.translated}
          p.footnotes
        }
      }
    }
  }
  let body()={
    show heading.where(level:3):h=>if accepted{text(weight:"bold",style:"italic")[#h.body. ]}else{h}
    show heading.where(level:4):it=>if accepted{[#h(1em)#text(weight:"regular",style:"italic")[#it.body. ]]}else{it}
    let content=if accepted{oni-run-in-headings(s("body"),levels:(3,4))}else{s("body")}
    noted-doc(content,"body")
    noted-doc(s("tables"),"tables")
    noted-doc(s("figures"),"figures")
    part("figure-legends",[Additional figure legends])
    pair([Colour printing],g("print_colour"))
  }
  let supp()={
    set par.line(numbering:none)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    show figure.where(kind:image):set figure(supplement:[Supplementary Figure])
    show figure.where(kind:table):set figure(supplement:[Supplementary Table])
    counter(heading).update(0)
    set heading(numbering:none)
    if has(s("appendix")){heading(numbering:none,[Supplementary material]);noted-doc(s("appendix"),"appendix")}
    noted-doc(s("supplementary"),"supplement")
    if mode=="supplement"{refs()}
  }
  let ga()=if has(s("graphical-abstract")){
    set figure(numbering:none)
    s("graphical-abstract")
    s("graphical-abstract-caption")
  }
  let cover()=if named{
    part("cover-letter",[Cover letter])
    part("chinese-cover-information",[中文作者信息])
    part("research-highlights-chinese",[研究亮点与创新点])
  }
  if mode=="highlights"{part("highlights",[Highlights])}
  else if mode=="graphical"{ga()}
  else if mode=="supplement"{supp()}
  else if mode=="cover"{cover()}
  else{
    title();abstract();body();declarations();refs()
    if mode=="complete"{
      if has(s("highlights")){pagebreak(weak:true);part("highlights",[Highlights])}
      if has(s("graphical-abstract")){pagebreak(weak:true);ga()}
      if has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);supp()}
      if named and has(s("cover-letter")){pagebreak(weak:true);cover()}
    }else{
      if has(s("highlights")){[Highlights are supplied separately.];parbreak()}
      if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
      if has(s("appendix")) or has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
    }
  }
}
