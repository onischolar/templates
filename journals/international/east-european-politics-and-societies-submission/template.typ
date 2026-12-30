#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","complete","cover","manuscript")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading.where(level:1):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:2):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right)
  let notice(body)=block(width:100%,above:10pt,below:10pt,text(size:10pt,style:"italic",body))
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let keys()=if meta.keywords_list.len()>0{block(width:100%,above:12pt,below:12pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  let author-block()=if named{
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      if units.len()>0{block(units.join("; "))}
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      if not a.at("corresponding",default:false){for (label,v) in (("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:""))){if has(v){block([#label: #v])}}}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
    }
  }
  let declarations()=if named{
    sect("Author note","author-note")
    sect("Present address details","present-address")
    sect("Author contributions","author-contributions")
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability")){
      heading(level:2,numbering:none,label)
      if available(k){s(k)}else if k=="conflicts" and g("conflict_status")=="none"{[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}else{[Not applicable]}
      parbreak()
    }
    sect("Permissions","permissions")
    if available("ai-declaration"){sect("AI use disclosure","ai-declaration")}
  }
  let titlepage()={
    title()
    author-block()
    for (k,lab) in (("word_count","Word count"),("table_count","Tables"),("figure_count","Figures")) {if has(g(k)){block([#lab: #g(k)])}}
    if named{
      if authors.any(a=>a.at("corresponding",default:false)){block(width:100%,above:12pt,[Corresponding author])}
      for a in authors.filter(x=>x.at("corresponding",default:false)){
        block([#a.name #for (lab,v) in (("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:""))){if has(v){[; #lab: #v]}}])
      }
      if has(g("correspondence_fax")){block([Fax: #g("correspondence_fax")])}
      if available("contact-details"){s("contact-details")}
      sect("Acknowledgments","acknowledgements")
    }
    declarations()

  }
  let abs()={
    let registry=if named and has(g("trial_registration")){g("trial_registration")}else{g("trial_registration_blind")}
    if available("abstract") or has(registry){
      heading(numbering:none)[Abstract]
      set par(first-line-indent:0pt)
      s("abstract")
      if has(registry){block([Trial registration: #registry])}
    }
    keys()
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let flow(x)=if has(x){x}
  let endnote-counter=counter("submission-endnote")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if not query(<submission-endnote>).any(m=>m.value.origin==e.note.location()) and not query(<eeps-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("eeps-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<eeps-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<eeps-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,[#e.mark. #e.body])
    }
  }
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:3pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  show block:b=>if b.at("width",default:auto)==100% and b.body!=none and b.body.func()==table{table-body(b)}else{b}
  let endnotes(include-manual:true)=context{
    let entries=query(<submission-endnote>).map(e=>e.value)
    if entries.len()>0 or (include-manual and available("notes")){
      pagebreak(weak:true)
      heading(numbering:none)[Notes]
      for e in entries {block(width:100%,[#metadata(none)#label("submission-endnote-"+str(e.index))#str(e.index). #e.body])}
      if include-manual and available("notes"){s("notes")}
    }
  }
  let appendix()=if available("appendix"){
    let body=s("appendix")
    let pieces=if body.has("children"){body.children}else{(body,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        counter(heading).update(0)
        show heading.where(level:1):set align(center)
        if cuts.len()==0{heading(level:1,[Appendix])}
        flow(pieces.slice(start,stop).join())
      }
    }
  }
  if mode=="title"{titlepage()}
  else if mode=="cover"{if named{titlepage();sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{title();{show footnote:it=>context{endnote-counter.step();context{let i=endnote-counter.get().first();[#metadata((index:i,body:it.body,origin:it.location()))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]}};sect("Supplementary material","supplement")};endnotes(include-manual:false)}
  else if mode=="references"{heading(numbering:none)[Reference checking copy];refs()}
  else{
    if named{titlepage();if available("body") or available("abstract") or meta.keywords_list.len()>0{pagebreak(weak:true)}}
    title()
    {
      show footnote:it=>context{
        endnote-counter.step()
        context{let i=endnote-counter.get().first();[#metadata((index:i,body:it.body,origin:it.location()))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]}
      }
      abs()
      flow(s("body"));s("tables");s("figures")
      if available("appendix"){pagebreak(weak:true);appendix()}
    }
    if not named{
      for (lab,k) in (("AI use disclosure","ai-declaration-blind"),("Ethical considerations","ethics-blind"),("Consent to participate","consent-blind"),("Consent for publication","consent-publication-blind"),("Declaration of conflicting interest","conflicts-blind"),("Funding statement","funding-blind"),("Data availability","data-availability-blind")){sect(lab,k)}
    }
    endnotes()
    if available("figure-legends"){pagebreak(weak:true);sect("Figure legends","figure-legends")}
    if mode=="complete"{
      if available("bibliography") or available("bib_manual"){refs()}
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
      if named and available("cover-letter"){pagebreak(weak:true);sect("Cover letter","cover-letter")}
    }else{
      if available("bib_manual"){heading(numbering:none)[Additional references];s("bib_manual");parbreak()}
      if available("supplement"){notice([Supplementary material is supplied as a separate supporting file.])}
    }
  }
}
