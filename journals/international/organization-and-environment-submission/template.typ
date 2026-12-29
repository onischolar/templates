#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in,right:0pt))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named = not meta.is_blind and (mode in ("title","complete","cover","manuscript"))
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:6):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false,leading:15.6pt)
  show heading.where(level:2):set par(first-line-indent:0pt,justify:false,leading:15.6pt)
  show heading.where(level:3):set par(first-line-indent:0pt,justify:false,leading:15.6pt)
  show heading.where(level:6):set par(first-line-indent:0pt,justify:false,leading:15.6pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>strong([#it.body. ])
  show heading.where(level:5):it=>strong(emph([#it.body. ]))
  set figure(numbering:"1",gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let abs()={
    if available("abstract"){
      heading(numbering:none)[Abstract]
      {set par(first-line-indent:0pt);s("abstract")}
      parbreak()
    }
    if meta.keywords_list.len()>0{block(width:100%,pad(left:.5in,[#emph[Keywords:] #meta.keywords_list.join("; ")]))}
  }
  let author-block()=if named{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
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
    let fields=(("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding","funding"),("Data availability","data-availability"))
    heading(numbering:none)[Statements and Declarations]
    for (lab,k) in fields{
      heading(level:2,numbering:none,lab)
      if available(k){s(k)}
      else if k=="conflicts" and g("conflict_status")=="none"{[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}
      else if k=="funding" and g("funding_status")=="none"{[The author(s) received no financial support for the research, authorship, and/or publication of this article.]}
      else if k=="ethics" and g("ethics_status")=="not-required"{[Ethical approval was not required for this study.]}
      else{[Not applicable]}
      parbreak()
    }
    sect("AI use declaration","ai-declaration")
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
  let flow(x)=if has(x){oni-run-in-headings(x,levels:(4,5))}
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
        show heading.where(level:1):h=>block(width:100%,sticky:true,align(center,{
          strong(if starts.len() <= 1{[Appendix]}else{[Appendix #letter]})
          if h.body!=[Appendix]{linebreak();strong(h.body)}
        }))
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
      [#metadata((index:i,body:n.body))<endnote-record>#link(label("endnote-"+str(i)),super(str(i)))]
    }
  }
  let endnotes(include-manual:true)=context{
    let notes=query(<endnote-record>).map(x=>x.value)
    if notes.len()>0 or (include-manual and available("notes")){
      pagebreak(weak:true)
      heading(numbering:none)[Endnotes]
      for n in notes{
        block(width:100%,[#metadata(none)#label("endnote-"+str(n.index)) #super(str(n.index)) #n.body])
      }
      if include-manual and available("notes"){s("notes")}
    }
  }

  let capture(content)={
    show figure:f=>context{
      if f.kind not in (image,table){return f}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:f.at("alt",default:none)))<oae-display>])
      if n!=none {block(width:100%,above:6pt,below:6pt,align(center,[\[Insert #f.supplement #n here\]]))}
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<oae-display>])
      block(width:100%,align(center,[\[Insert table here\]]))
    }
    content
  }
  let displays()=context{
    let rows=query(<oae-display>).map(m=>m.value)
    for kind in (table,image){
      for r in rows.filter(r=>r.kind==kind){
        pagebreak(weak:true)
        {
          set figure(supplement:r.supplement,numbering:if r.n==none{none}else{_=>r.n},alt:r.alt)
          if r.n==none and r.title==none{r.body}
          else{oni-figure(r.body,kind:r.kind,caption:r.title,caption-en:r.translated,note:r.note)}
          if r.footnotes!=none{r.footnotes}
        }
      }
    }
  }
  if mode=="title"{titlepage();endnotes(include-manual:false)}
  else if mode=="supplement"{
    title(t:[Supplementary material])
    s("supplement")
    endnotes(include-manual:false)
    refs()
  }else{
    title()
    if named{author-block()}
    abs()
    capture({flow(s("body"));s("tables");s("figures");appendix()})
    if named{declarations()}
    refs()
    endnotes()
    displays()
    if mode=="complete" and available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
    else if available("supplement"){block(width:100%,[Supplementary material is submitted as a separate file.])}
  }
}
