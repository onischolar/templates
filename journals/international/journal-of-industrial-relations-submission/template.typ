#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set block(width:100%,above:20pt,below:15.6pt,sticky:true)
  show heading:set align(left)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:12pt,weight:"regular")
  show quote.where(block:false):set smartquote(quotes:(single:("“","”"),double:("‘","’")))
  show quote.where(block:false):set quote(quotes:true)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:true,align(center,strong([
    #if it.numbering!=none{[#it.supplement #context it.counter.display(it.numbering). ]}
    #it.body
  ])))
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt)
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(left,strong(meta.title)))}
  let authors()=if named{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    for a in people{
      let aff=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      let details=aff+("position","email","address","orcid","present_address").map(k=>a.at(k,default:"")).filter(has)
      block(width:100%,sticky:true,[
        #strong(a.name)#if a.at("corresponding",default:false){[ (Corresponding author)]}
        #if details.len()>0{[ — #details.join("; ")]}
      ])
    }
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix()=if present("appendix"){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    counter(heading).update(0)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{numbering("A.1",i+1,..n.pos().slice(1))})
        if cuts.len()==0{heading(numbering:none)[Appendix #letter]}
        pieces.slice(start,end).join()
      }
    }
  }
  let nc=counter("jir-endnote")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if not query(<jir-endnote>).any(x=>x.value.origin==e.note.location()){e}}
  let note-flow(b)={
    show footnote:f=>context{
      nc.step()
      context{
        let i=nc.get().first()
        [#metadata((index:i,body:f.body,origin:f.location()))<jir-endnote>#link(label("jir-note-"+str(i)),super(str(i)))]
      }
    }
    b
  }
  let endnotes(manual:true)=context{
    let entries=query(<jir-endnote>).map(x=>x.value)
    if entries.len()>0 or (manual and present("notes")){
      heading(numbering:none)[Notes]
      for e in entries{block(width:100%,[#metadata(none)#label("jir-note-"+str(e.index))#super(str(e.index)) #e.body])}
      if manual{s("notes")}
    }
  }
  let mode=g("document_part",d:"manuscript")
  let kind=g("article_type",d:"article")
  let selected(k)=if named{s(k)}else{s(k+"-blind")}
  let contact()=if named{
    let corresponding=people.find(a=>a.at("corresponding",default:false))
    if corresponding==none{corresponding=people.find(a=>has(a.at("email",default:"")))}
    if corresponding!=none{
      block(width:100%,above:6pt,[#strong[Corresponding author:] #corresponding.name
      #if has(g("correspondence_address")){[; #g("correspondence_address")]}else if has(corresponding.at("address",default:"")){[; #corresponding.address]}
      #if has(g("correspondence_phone")){[; #g("correspondence_phone")]}
      #if has(corresponding.at("email",default:"")){[; #corresponding.email]}])
    }
  }
  let value(k,fallback:[Not applicable])=if present(k){s(k)}else{fallback}
  let declarations()=if named{
    section("Acknowledgements","acknowledgements")
    if present("writing-assistance"){section("Writing assistance","writing-assistance")}
    section("Author contributions","author-contributions")
    heading(numbering:none)[Statements and Declarations]
    for (label,content) in (
      ([Ethical considerations],value("ethics")),
      ([Consent to participate],value("consent-participate")),
      ([Consent for publication],value("consent-publication")),
      ([Declaration of conflicting interest],value("conflicts",fallback:if g("conflict_status")=="none"{[The authors declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}else{[Not applicable]})),
      ([Funding statement],value("funding",fallback:if g("funding_status")=="none"{[No financial support was received for this research.]}else{[Not applicable]})),
      ([Data availability],value("data-availability"))
    ){
      heading(level:2,numbering:none,label)
      content
      parbreak()
    }
    section("Author information","author-note")
    section("Author biographies","author-bios")
  }
  if mode=="title"{
    title()
    authors()
    contact()
    declarations()
    section("AI disclosure","ai-declaration")
  }else if mode=="cover"{
    title()
    if named{authors();contact();section("Cover letter","cover-letter");section("Writing assistance","writing-assistance");section("Submission note","submission-note")}else{section("Cover letter","cover-letter-blind")}
  }else if mode=="video-abstract"{title();section("Video abstract text","video-abstract")}
  else if mode=="supplement"{
    title();block([Journal of Industrial Relations — Supplementary material]);if named{authors();contact()}
    set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement")
    refs()
  }else{
    title()
    authors()
    if named{contact();declarations();section("AI disclosure","ai-declaration")}
    if kind!="article"{block([#(("research-note":"Research Note","controversy":"Controversy","review-essay":"Review Essay","book-review":"Book Review").at(kind,default:""))])}
    section("Abstract","abstract")
    if has(selected("clinical-registration")){block(width:100%,above:6pt,[#strong[Clinical trial registration:] #selected("clinical-registration")])}
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if present("reviewed-book"){section("Reviewed book","reviewed-book")}
    note-flow({s("body");s("figures");s("tables");appendix()})
    endnotes()
    if not named{
      for (k,label) in (("ethics",[Ethical considerations]),("consent-participate",[Consent to participate]),("consent-publication",[Consent for publication]),("conflicts",[Declaration of conflicting interest]),("funding",[Funding statement]),("data-availability",[Data availability]),("author-contributions",[Author contributions])){
        if has(selected(k)){heading(numbering:none,label);selected(k);parbreak()}
      }
    }
    if not named and has(selected("ai-declaration")){heading(numbering:none)[AI disclosure];selected("ai-declaration");parbreak()}
    refs()
    if mode=="complete"{
      section("Supplementary material","supplement");section("Video abstract text","video-abstract");if named{section("Submission note","submission-note")}
      if named{section("Cover letter","cover-letter")}else{section("Cover letter","cover-letter-blind")}
    }else{
      if present("supplement"){block(width:100%,above:6pt,[Supplementary material is supplied separately.])};if present("video-abstract"){block([Video abstract material is supplied separately.])}
      if named and present("cover-letter"){block(width:100%,above:6pt,[The cover letter is supplied separately.])}
    }
  }
}
