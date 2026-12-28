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
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"complete")
  let named = not meta.is_blind and mode in ("title","review-copy","complete","manuscript")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading.where(level:1):it=>align(center,strong(upper(it.body)))
  set figure(numbering:"1",gap:7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let field(t,k)=if has(g(k)){block([#strong[#t:] #g(k)])}
  let abstract()={
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let identity()={
    title()
    for a in authors{
      let aff=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      block(strong(a.name))
      for x in (aff.join("; "),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:"")){if has(x){block(x)}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    field("Word count","word_count")
    
    sect("Contact details","contact-details")
    sect("Author note","author-note")
    sect("Acknowledgments","acknowledgements")
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability")) {
      let value=if available(k){s(k)}else{decl-empty(k)}
      if value not in (none,[],[ ],""){heading(level:2,numbering:none,label);value;parbreak()}
    }
    sect("Permissions","permissions")
    sect("Author contributions","author-contributions")
    sect("AI disclosure","ai-declaration")
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let endnote-counter=counter("submission-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode!="displays"
  show footnote.entry:it=>if mode=="displays"{it}else{[]}
  show footnote:it=>if mode=="displays"{it}else{context {
    endnote-counter.step()
    context {
      let i=endnote-counter.get().first()
      [#metadata((index:i,body:it.body))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]
    }
  }}
  let endnotes(include-manual:true)=context {
    let entries=query(<submission-endnote>).map(e=>e.value)
    if entries.len()>0 or (include-manual and available("notes")){
      heading(numbering:none)[Notes]
      for e in entries{
        block(width:100%,[#metadata(none)#label("submission-endnote-"+str(e.index))#super(str(e.index)) #e.body])
      }
      if include-manual and available("notes"){s("notes")}
    }
  }
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let mark(f)=context {block(width:100%,above:12pt,below:12pt,align(center,[[#f.supplement #numbering(f.numbering,fnum(f)) about here — export from Separate displays]]))}
  let record(f,extra:"")=context {
    let p=oni-parts(f)
    if p!=none{
      pdf.artifact([#metadata((kind:f.kind,extra:extra,n:numbering(f.numbering,fnum(f)),supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note))<display-export>])
    }
  }
  let record-table(t,extra:"")=pdf.artifact([#metadata((kind:table,extra:extra,n:none,supplement:none,body:t,title:none,translated:none,note:none))<display-export>])
  let appendix(body,export:false)={
    if has(body){
      let pieces=if body.has("children"){body.children}else{(body,)}
      let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,cuts.len())){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let stop=cuts.at(i+1,default:pieces.len())
        counter(heading).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set figure(numbering:n=>[#letter#n])
          set math.equation(numbering:n=>[(#letter#n)])
          show heading.where(level:1):h=>if not export{block(width:100%,above:24pt,below:15.6pt,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))}
          if cuts.len()==0 and not export{heading(level:1,[Appendix])}
          pieces.slice(start,stop).join()
        }
      }
    }
  }
  if mode=="title"{
    if named{identity()}else{title()}
    endnotes(include-manual:false)
  }else if mode=="abstract"{
    title()
    abstract()
    field("Plain language title","plain_language_title");sect("Plain language summary","plain-language-summary")
    endnotes(include-manual:false)
  }else if mode=="supplement"{
    title()
    sect("Supplementary material","supplement")
    endnotes(include-manual:false)
    if available("supplement"){refs()}
  }else if mode=="displays"{
    {
      set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
      show text:_=>[]
      show heading:_=>[]
      show math.equation:_=>[]
      show footnote:_=>[]
      show ref:_=>[]
      show figure.where(kind:image):set figure(alt:"Separate figure.")
      show figure.where(kind:table):set figure(alt:"Separate table.")
      show figure.where(kind:image):record
      show figure.where(kind:table):record
      show table:record-table
      pdf.artifact({
        s("body")
      {
        show figure.where(kind:image):f=>record(f,extra:"tables")
        show figure.where(kind:table):f=>record(f,extra:"tables")
        show table:t=>record-table(t,extra:"tables")
        s("tables")
      }
      {
        show figure.where(kind:image):f=>record(f,extra:"figures")
        show figure.where(kind:table):f=>record(f,extra:"figures")
        show table:t=>record-table(t,extra:"figures")
        s("figures")
      }
      appendix(s("appendix"),export:true)
      })
    }
    context {
      let all=query(<display-export>).map(x=>x.value)
      for (i,x) in all.enumerate(){
        if i>0{pagebreak(weak:true)}
        set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
        let cap()=if x.title!=none{block(width:100%,above:0pt,below:7pt,sticky:x.kind==table,[#strong[#x.supplement #x.n.] #x.title])}
        if x.kind==table{cap()}
        {
          x.body
        }
        if x.kind==image{v(7pt);cap()}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
      }
    }
    {
      show figure.where(kind:image):_=>pdf.artifact([])
      show figure.where(kind:table):_=>pdf.artifact([])
      show table:_=>pdf.artifact([])
      for key in ("tables","figures"){
        if available(key){s(key)}
      }
    }
    endnotes(include-manual:false)
  }else{
    if named{identity();pagebreak(weak:true)}
    title()
    abstract()
    if mode!="manuscript"{field("Plain language title","plain_language_title");sect("Plain language summary","plain-language-summary")}
    {
      show ref:r=>context {
        let f=r.element
        if mode=="manuscript" and f!=none and f.func()==figure and f.kind in (image,table){
          [#f.supplement #numbering(f.numbering,fnum(f))]
        }else{r}
      }
      show figure.where(kind:image):set figure(alt:"Figure supplied separately.") if mode=="manuscript"
      show figure.where(kind:table):set figure(alt:"Table supplied separately.") if mode=="manuscript"
      show figure.where(kind:image):it=>if mode=="manuscript"{mark(it)}else{it}
      show figure.where(kind:table):it=>if mode=="manuscript"{mark(it)}else{it}
      s("body")
      if mode!="manuscript"{s("tables");s("figures")}
      appendix(s("appendix"))
    }
    endnotes()
    refs()
    if mode!="manuscript"{sect("Supplementary material","supplement")}
  }

  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))

  if meta.at("document_part",default:"complete")=="manuscript" {
    if omitted-slot("supplement") {omission-notice("Supplementary material is not included in this main export. Select Separate supplementary material to view or export it.")}
    if omitted-slot("figures") {omission-notice("The separate Figures section is not included in this main export. Select Separate table/figure file to view or export them.")}
    if omitted-slot("tables") {omission-notice("The separate Tables section is not included in this main export. Select Separate table/figure file to view or export them.")}
  }
}
