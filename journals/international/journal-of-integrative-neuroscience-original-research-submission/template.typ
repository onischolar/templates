#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let has(x)=x not in (none,[],[ ],"",())
  let safe(k)=s(if named{k}else{k+"-blind"})
  let mode=m("document_part",d:"main")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:19.05mm,y:25.4mm),numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:10.5pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:5.1pt,spacing:5.1pt,first-line-indent:21pt,justify:true)
  set par.line(numbering:none)
  set heading(numbering:"1.1")
  show heading:set text(size:10.5pt,weight:"bold")
  show heading:set block(above:12pt,below:8pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
  show figure.caption:it=>context{
    block(width:100%,if it.numbering==none{it.body}else{[#strong([#it.supplement #it.counter.display(it.numbering).]) #it.body]})
  }
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show table.cell:set par(first-line-indent:0pt,leading:5.1pt,spacing:0pt)
  set table(stroke:(x:none,y:.6pt),inset:4pt)
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,above:0pt,below:15.6pt,text(size:18pt,weight:"bold",meta.title))}
  let front()={
    if named{block([Original Research]);title()}
    if named and authors.len()>0{
      align(center,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]).join([, ]))
      for (i,u) in orgs.enumerate(){block(width:100%,[ #super(str(i+1)) #u ])}
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0{
        let c=authors.find(a=>has(a.at("email",default:"")))
        if c!=none{contacts=(c,)}
      }
      for a in contacts{block([Corresponding author: #a.name; #a.at("email",default:"")])}
      if has(m("correspondence")){block(m("correspondence"))}
      if has(m("correspondence_phone")){block([Telephone: #m("correspondence_phone")])}
      if has(m("correspondence_fax")){block([Fax: #m("correspondence_fax")])}
      for (k,label) in (("word_count",[Text word count]),("abstract_word_count",[Abstract word count]),("figure_count",[Number of figures]),("table_count",[Number of tables])){if has(m(k)){block([#label: #m(k)])}}
      for a in authors{
        if has(a.at("orcid",default:"")){block([ORCID (#a.name): #a.orcid])}
        if has(a.at("present_address",default:"")){block([Present address (#a.name): #a.present_address])}
        if has(a.at("note",default:"")){block([#a.name: #a.note])}
      }
    }
  }
  let sec(label,v,level:1)=if has(v){heading(numbering:none,level:level,label);v;parbreak()}
  let methods-note()={
    sec([Ethics statement],safe("ethics"),level:2)
    sec([Informed consent],safe("consent"),level:2)
    sec([Use of artificial intelligence in research],safe("ai-methods"),level:2)
  }
  let note-render(f)={counter("body-note").step();context{super(str(counter("body-note").get().first()));h(.15em);f.body}}
  show footnote:note-render
  show footnote.entry:e=>none
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(4pt,weak:true)}
      context{
        let start=here()
        counter("table-note").update(0)
        {show footnote:f=>{counter("table-note").step();context{let n=counter("table-note").get().first();[#super(str(n))#metadata((mark:n,body:f.body))<jin-table-note>]}};p.body}
        if not p.above{v(4pt,weak:true);p.captions}
        if p.note!=none{block(p.note)}
        context for m in query(selector(<jin-table-note>).after(start).before(here())) {block([#super(str(m.value.mark)) #m.value.body])}
      }
    }else{oni-figure-layout(p)}
  })
  let body()={
    show footnote:note-render
    let b=s("body")
    let pieces=if has(b){b.at("children",default:(b,))}else{()}
    let i=pieces.position(h=>h.func()==heading and h.depth==1 and lower(number-text(h.body)) in ("methods","materials and methods","methodology","material and methods"))
    if i==none{pieces.join();methods-note()}else{
      let n=pieces.slice(i+1).position(h=>h.func()==heading and h.depth==1)
      let cut=if n==none{pieces.len()}else{i+1+n}
      pieces.slice(0,cut).join()
      methods-note()
      pieces.slice(cut).join()
    }
    s("tables");s("figures")
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References and Notes]
      if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:5.1pt,entry-spacing:5.1pt,hanging-indent:21pt)}
      else{s("bib_manual")}
    }
  }
  let appendix()=if has(s("appendix")){
    heading(numbering:none)[Appendix]
    set heading(numbering:"A.1",supplement:[Appendix]);counter(heading).update(0)
    show figure.where(kind:image):set figure(supplement:[Appendix Fig.])
    show figure.where(kind:table):set figure(supplement:[Appendix Table])
    s("appendix")
  }
  let supplement()=if has(s("supplementary")) or has(s("supplementary-caption")){
    title()
    heading(numbering:none)[Supplementary material]
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplementary");s("supplementary-caption")
  }
  if mode=="title-page"{front();return}
  if mode=="cover"{if named{front();sec([Cover letter],s("cover-letter"))};return}
  if mode=="graphical-abstract"{set page(numbering:none);set figure(numbering:none);show figure:f=>f.body;s("graphical-abstract");return}
  if mode=="supplement"{supplement();return}
  if named{front();if has(meta.title){pagebreak(weak:true)}}
  set par.line(numbering:if mode=="main" and m("line_numbers",d:true){"1"}else{none},numbering-scope:"document")
  title()
  heading(numbering:none)[Abstract]
  s("abstract")
  for (k,label) in (("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]),("clinical-trial-registration",[Clinical Trial Registration]),("dataset-identifier",[Dataset identifier])){if has(s(k)){block([#strong(label): #s(k)])}}
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  body()
  sec([Abbreviations],s("abbreviations"))
  sec([Supplementary Material],s("supplementary-caption"))
  appendix()
  heading(numbering:none)[Availability of Data and Materials];safe("data-availability")
  if named{heading(numbering:none)[Author Contributions];s("author-contributions")}
  heading(numbering:none)[Ethics Approval and Consent to Participate];safe("ethics-declaration")
  if named{heading(numbering:none)[Acknowledgment];s("acknowledgements")}
  heading(numbering:none)[Funding];if has(safe("funding")){safe("funding")}else if m("no_funding",d:false) and named{[This research received no external funding.]}
  heading(numbering:none)[Conflicts of Interest];if has(safe("conflicts")){safe("conflicts")}else if m("no_conflict",d:false) and named{[The authors declare no conflicts of interest.]}
  sec([Declaration of AI and AI-assisted Technologies in the Writing Process],safe("ai-writing"))
  refs()
  if mode=="complete"{
    if has(s("supplementary")) or has(s("supplementary-caption")){pagebreak(weak:true);supplement()}
    if has(s("graphical-abstract")){pagebreak(weak:true);sec([Graphical abstract],s("graphical-abstract"))}
    if named and has(s("cover-letter")){pagebreak(weak:true);sec([Cover letter],s("cover-letter"))}
  }else{
    if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
    if has(s("graphical-abstract")){[The graphical abstract is supplied separately.];parbreak()}
    if named and has(s("cover-letter")){[The cover letter is supplied separately.];parbreak()}
  }
}
