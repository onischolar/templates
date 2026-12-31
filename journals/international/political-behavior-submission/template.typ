#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.at("authors",default:())}else{()}
  let title=g("title")
  set document(title:title,author:if mode=="manuscript" or mode=="complete" or mode=="title"{authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:4pt,spacing:7pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4).or(heading.where(level:5)):h=>emph([#h.body. ])
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:c=>block(width:100%,sticky:true,align(left,[
    #if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);[ ]}
    #c.body
  ]))
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:4pt,spacing:5pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show footnote.entry:e=>context{if not query(<polbeh-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("polbeh-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<polbeh-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<polbeh-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,[#super(e.mark) #e.body])
    }
  }
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  let title-block(t:title)=if has(t){block(width:100%,below:10pt,sticky:true,text(size:14pt,weight:"bold",t))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let author-details()={
    if authors.len()>0{
      let selected=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      for a in authors{
        block(width:100%,sticky:true,strong(a.name))
        let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
        if units.len()>0{block(units.join("; "))}
        if a in selected or (selected.len()==0 and a==fallback){[Corresponding author];parbreak()}
        for (lab,key) in (("E-mail","email"),("ORCID","orcid"),("Department","department"),("Location","location"),("Address","address"),("Present address","present_address"),("Author note","note")){
          let x=a.at(key,default:"")
          if has(x){block([#lab: #x])}
        }
      }
    }
    sect("Group authorship","group-authorship")
    sect("Author note","author-note")
    sect("Contact details","contact-details")
  }
  let prereg(level:1)=if has(g("preregistration_status")){
    heading(level:level,numbering:none)[Pre-registration]
    g("preregistration_status")
    parbreak()
  }
  let private()={
    if has(g("word_count")) or authors.len()>0 or available("body"){block([#strong[Word count:] #g("word_count")])}
    heading(numbering:none)[Statements and Declarations]
    let decl(t,k,level:2)=if available(k){heading(level:level,numbering:none,t);s(k);parbreak()}
    decl("Acknowledgments","acknowledgements")
    if ("ethics","consent-participate","consent-publication").any(available){
      heading(level:2,numbering:none)[Compliance with Ethical Standards and IRB Approval]
      decl("Ethics approval","ethics",level:3)
      decl("Consent to participate","consent-participate",level:3)
      decl("Consent for publication","consent-publication",level:3)
    }
    heading(level:2,numbering:none)[Data Availability]
    s("data-availability")
    decl("Code availability","code-availability")
    heading(level:2,numbering:none)[Disclosures]
    s("conflicts")
    heading(level:2,numbering:none)[Funding Information]
    s("funding")
    decl("Author contributions","author-contributions")
    decl("Use of generative AI","ai-declaration")
    prereg(level:2)
  }
  let abstract()={
    if available("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[#strong[Keywords] #meta.keywords_list.join(" · ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:10pt,leading:4pt,entry-spacing:5pt,hanging-indent:1em)}
    else{s("bib_manual")}
  }
  let appendix()={
    let content=s("appendix")
    if not has(content){return}
    let bits=if content.has("children"){content.children}else{(content,)}
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    if cuts.len()==0{heading(numbering:none)[Appendix A];content}
    else{
      for i in range(cuts.len()){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let stop=cuts.at(i+1,default:bits.len())
        {
          set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #h.body]))
          bits.slice(start,stop).join()
        }
      }
    }
  }
  let supplement()={
    title-block(t:[Online Appendix])
    title-block()
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement")
    sect("Supplementary file captions","supplementary-caption")
  }
  if mode=="title"{title-block();if named{author-details();private()}}
  else if mode=="preregistration"{title-block(t:[Anonymized preregistration plan]);title-block();prereg();s("preregistration-plan")}
  else if mode=="statements"{title-block();if named{author-details();private()}}
  else if mode=="cover"{title-block(t:[Cover letter]);title-block();if named{author-details();sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{supplement();refs()}
  else{
    title-block()
    if named and (authors.len()>0 or ("group-authorship","author-note","contact-details","acknowledgements","funding","conflicts","ethics","consent-participate","consent-publication","author-contributions","data-availability","code-availability","ai-declaration").any(available) or has(g("word_count")) or has(g("preregistration_status")) or available("body")){
      author-details()
      private()
      if available("body") or available("abstract"){pagebreak(weak:true);title-block()}
    }
    abstract()
    oni-run-in-headings(s("body"),levels:(4,5))
    sect("Tables","tables")
    sect("Figures","figures")
    appendix()
    sect("Additional figure captions","figure-legends")
    sect("Data availability constraints and replication","replication-limitation")
    if not named{
      sect("Ethics approval","ethics-blind")
      if available("body") or available("data-availability-blind"){
        heading(numbering:none)[Data Availability]
        s("data-availability-blind")
      }
      sect("Code availability","code-availability-blind")
      prereg()
      sect("Competing interests","conflicts-blind")
      sect("Use of generative AI","ai-declaration-blind")
    }
    refs()
    if mode=="complete"{if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);supplement()};if available("preregistration-plan"){pagebreak(weak:true);title-block(t:[Anonymized preregistration plan]);s("preregistration-plan")};if named{sect("Cover letter","cover-letter")}}
    else{
      if available("supplement") or available("supplementary-caption"){block([Supplementary material accompanies the manuscript as an online appendix.])}
      if available("preregistration-plan"){block([The anonymized preregistration plan accompanies the manuscript separately.])}
      if named and available("cover-letter"){block([The cover letter accompanies the submission separately.])}
    }
  }
}
