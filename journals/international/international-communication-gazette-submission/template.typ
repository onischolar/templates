#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let decl-empty(k)={
    if k=="ethics" {
      if meta.at("ethics_status",default:"unspecified")=="not-required"{[Ethical approval was not required for this study.]} else{[Not applicable]}
    }else if k in ("conflicts","conflict-of-interest","competing-interests"){
      if meta.at("conflict_status",default:"unspecified")=="none"{[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]} else{[Not applicable]}
    }else if k=="funding"{
      if meta.at("funding_status",default:"unspecified")=="none"{[The author(s) received no financial support for the research, authorship, and/or publication of this article.]} else{[Not applicable]}
    }else{[Not applicable]}
  }

  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","complete","cover","manuscript")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:.42in,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set block(width:100%,above:43.2pt,below:29pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:43.2pt,below:29pt,sticky:true)
  show heading.where(level:4):set block(width:100%,above:43.2pt,below:29pt,sticky:true)
  show heading.where(level:5):set block(width:100%,above:43.2pt,below:29pt,sticky:true)
  show heading.where(level:6):set block(width:100%,above:43.2pt,below:29pt,sticky:true)
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading.where(level:2):set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading.where(level:4):set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading.where(level:5):set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading.where(level:6):set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):it=>emph([#it.body. ])
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:6):set text(size:11pt,weight:"regular",style:"italic")
  set figure(numbering:"1",gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering). ])}
    c.body
  }))
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let abs()={
    if available("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let author-block()=if named{
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      if units.len()>0{block(units.join("; "))}
      for (lab,val) in (("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(val){block([#lab: #val])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    
    sect("Contact details","contact-details")
    sect("Author note","author-note")
  }
  let declarations()=if named{
    sect("Acknowledgments","acknowledgements")
    sect("Author contributions","author-contributions")
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability")) {
      let value=if available(k){s(k)} else{decl-empty(k)}
      if value not in (none,[],[ ],""){heading(level:2,numbering:none,label);value;parbreak()}
    }
    sect("AI use disclosure","ai-declaration")
  }
  let titlepage()={
    title()
    author-block()
    
    declarations()
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let flow(x)=if has(x){
    let parts=x.at("children",default:(x,))
    let at=0
    while at < parts.len(){
      let next=range(at,parts.len()).find(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==3)
      if next==none{parts.slice(at).join();break}
      if next > at{parts.slice(at,next).join()}
      let stop=range(next+1,parts.len()).find(i=>parts.at(i).func()==parbreak and i > next+2)
      if stop==none{stop=parts.len()}
      // Isolate a run-in heading paragraph only, while keeping its semantic heading and labels.
      {
        set par(first-line-indent:0pt)
        oni-run-in-headings(parts.slice(next,stop).join(),levels:(3,))
      }
      if stop < parts.len(){parts.at(stop)}
      at=stop+1
    }
  }
  let appendix()={
    if not available("appendix"){return}
    let raw=s("appendix")
    let items=if raw.has("children"){raw.children}else{(raw,)}
    let starts=range(items.len()).filter(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{starts.at(i)}
      let stop=starts.at(i+1,default:items.len())
      if i>0{pagebreak(weak:true)}
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,align(left,strong([Appendix #letter#if h.body!=[Appendix] {[: #h.body]}])))
        show figure.where(kind:table):set figure(numbering:n=>letter+str(n))
        show figure.where(kind:image):set figure(numbering:n=>letter+str(n))
        set math.equation(numbering:n=>"("+letter+str(n)+")")
        if starts.len()==0{heading(level:1,[Appendix])}
        flow(items.slice(start,stop).join())
      }
    }
  }
  let note-counter=counter("submission-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:n=>context{
    note-counter.step()
    context{
      let i=note-counter.get().first()
      [#metadata((index:i,body:n.body))<endnote-record>#link(label("endnote-"+str(i)),"("+str(i)+")")]
    }
  }
  let endnotes(include-manual:true)=context{
    let notes=query(<endnote-record>).map(x=>x.value)
    if notes.len()>0 or (include-manual and available("notes")){
      pagebreak(weak:true)
      heading(numbering:none)[Endnotes]
      for n in notes{
        block(width:100%,[#metadata(none)#label("endnote-"+str(n.index)) #n.index. #n.body])
      }
      if include-manual and available("notes"){s("notes")}
    }
  }

  let notice(c)=block(width:100%,above:8pt,below:8pt,text(size:10pt,style:"italic",c))
  if mode=="title"{titlepage(); endnotes(include-manual:false) }
  else if mode=="cover"{
    title(t:[Cover letter])
    title()
    if named{author-block();s("cover-letter");endnotes(include-manual:false)}
  }
  else if mode=="supplement"{
    title(t:[Supplementary material])
    title()
    s("supplement")
    endnotes(include-manual:false)
    if available("supplement"){refs()}
  }
  else if mode=="appendix"{
    title()
    appendix()
    endnotes(include-manual:false)
    if available("appendix"){refs()}
  }
  else{
    if named{titlepage();pagebreak(weak:true)}
    title()
    abs()
    flow(s("body"))
    s("tables")
    s("figures")
    endnotes()
    refs()
    if available("appendix"){pagebreak(weak:true);appendix()}
    if mode=="complete"{
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
      if named and available("cover-letter"){pagebreak(weak:true);sect("Cover letter","cover-letter")}
    }else{
      if available("supplement"){notice([Supplementary material is a separate file. Select Separate supplement to export it.])}
    }
  }
}

