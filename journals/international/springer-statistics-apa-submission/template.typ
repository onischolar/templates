#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let sankhya=g("target_journal",d:"lda")=="sankhya-b"
  let venue=if sankhya{"Sankhya B"}else{"Lifetime Data Analysis"}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let body-size=if sankhya{10pt}else{12pt}
  let leading=if sankhya{4pt}else{8.7pt}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:if sankhya{(x:32mm,y:28mm)}else{25.4mm},numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:body-size,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:6pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:body-size,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:body-size+2pt)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set heading(numbering:none)
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>emph([#h.body. ])
  set footnote(numbering:"1")
  show footnote.entry:set text(size:if sankhya{8pt}else{10pt})
  show footnote.entry:set par(leading:3pt,spacing:4pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:body-size)
  show figure.caption:set block(width:100%,above:5pt,below:5pt,sticky:true)
  show table.cell:set par(first-line-indent:0pt,leading:leading,spacing:4pt)
  let note-counter=counter("stats-table-note")
  show footnote.entry:e=>context if not query(<stats-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let body-table(body)=context{
    let owner=here()
    note-counter.update(0)
    {
      show footnote:f=>context{
        note-counter.step()
        context{
          let mark=numbering("a",note-counter.get().first())
          [#super(mark)#metadata((owner:owner,loc:f.location(),body:f.body,mark:mark))<stats-table-note>]
        }
      }
      body
    }
    context{
      let notes=query(<stats-table-note>).map(m=>m.value).filter(x=>x.owner==owner)
      for n in notes{block(width:100%,above:4pt,[#super(n.mark) #n.body])}
      if notes.len()>0{counter(footnote).update(n=>n - notes.len())}
    }
  }
  show:oni-figures.with(layout:p=>{
    let captions={
      p.words
      if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}
    }
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    if p.kind!=table{p.footnotes}
  })
  let section(title,k)=if available(k){heading(numbering:none,title);s(k);parbreak()}
  let declaration(title,k,required:false)=if has(safe(k)) or required{
    heading(level:2,numbering:none,title)
    if has(safe(k)){safe(k);parbreak()}
  }
  let title()=if has(meta.title){block(width:100%,below:14pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  let identity()=if named{
    let marked=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a.at("corresponding",default:false) or (marked.len()==0 and a==fallback){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
      if has(a.at("present_address",default:"")){block([#a.name: #a.present_address])}
    }
    section([Contact details],"contact-details")
  }
  let title-notes()={
    if has(safe("source-note")){footnote(numbering:n=>"")[#safe("source-note")]}
    if named{section([Author note],"author-note")}
  }
  let front()={
    title()
    identity()
    title-notes()
    if sankhya and named{section([Acknowledgements],"acknowledgements")}
  }
  let abstracts()={
    section([Abstract],"abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    if sankhya and has(g("jel")){block([*JEL classification:* #g("jel")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:body-size,leading:leading,entry-spacing:6pt,hanging-indent:1.25em)}else{s("bib_manual")}
  }
  let declarations(portal:false)={
    heading(numbering:none)[Statements and Declarations]
    declaration([Funding],"funding",required:false)
    if not sankhya or portal{
      declaration([Competing interests],"competing-interests",required:true)
      declaration([Author contributions],"author-contributions")
    }
    declaration([Ethics approval],"ethics")
    declaration([Consent],"consent")
    declaration([Data availability],"data-availability",required:sankhya)
    declaration([Materials availability],"materials-availability")
    declaration([Code availability],"code-availability")
  }
  let portal()=if sankhya and (has(safe("competing-interests")) or has(safe("author-contributions"))){
    heading(numbering:none)[Submission-system declarations]
    declaration([Competing interests],"competing-interests",required:true)
    declaration([Author contributions],"author-contributions")
  }
  let body()=oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let ai()=if has(safe("ai-declaration")){heading(level:2,numbering:none)[AI use declaration];safe("ai-declaration");parbreak()}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{ai()};x}
    if stop==none{ai()}
  },levels:(4,5))
  let appendix()=if available("appendix"){
    let a=s("appendix")
    let nodes=a.at("children",default:(a,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[Appendix]}
        oni-run-in-headings(nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join(),levels:(4,5))
      }
    }
  }
  let supplement()={
    title()
    block(venue)
    identity()
    heading(numbering:none)[Supplementary information]
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    section([Supplementary material captions],"supplementary-caption")
    s("supplement")
  }
  if mode=="title"{front();abstracts();return}
  if mode=="declarations"{title();identity();declarations(portal:true);return}
  if mode=="cover"{title();identity();if named{section([Cover letter],"cover-letter")};return}
  if mode=="supplement"{supplement();refs();return}
  front()
  abstracts()
  counter(footnote).update(0)
  body()
  s("figures")
  s("tables")
  section([Additional notes],"notes")
  appendix()
  if not sankhya and named{section([Acknowledgements],"acknowledgements")}
  if available("body") or available("abstract") or has(safe("competing-interests")){declarations()}
  refs()
  if sankhya and has(safe("competing-interests")) or sankhya and has(safe("author-contributions")){
    if mode=="complete"{portal()}else{block([Competing interests and author contributions are supplied through the submission system. Export the declarations file to review them.])}
  }
  section([Figure legends],"figure-legends")
  section([Table legends],"table-legends")
  if mode=="complete"{
    if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);supplement()}
    if named and available("cover-letter"){pagebreak(weak:true);section([Cover letter],"cover-letter")}
  }else{
    section([Supplementary material captions],"supplementary-caption")
    if available("supplement"){block([Supplementary information accompanies the manuscript separately.])}
    if named and available("cover-letter"){block([The cover letter accompanies the submission separately.])}
  }
}
