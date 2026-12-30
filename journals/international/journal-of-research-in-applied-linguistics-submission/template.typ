#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults.with(quote-inset:(left:37.7pt,right:0pt))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","title","complete","cover")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:2cm,y:1in),header:context{if counter(page).get().first()==1{align(center,text(size:10pt,weight:"bold",[Journal of Research in Applied Linguistics (RALS)]))}},footer:none)
  set text(font:("Times New Roman","B Zar")+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:36pt,all:true),leading:3.25pt,spacing:9.25pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:10pt,weight:"regular",style:"normal")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:9pt,below:0pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:1):set block(above:12pt,below:0pt)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):h=>block(width:100%,above:9pt,below:0pt,sticky:true,[#if h.numbering!=none{context counter(heading).display(h.numbering)} #h.body#if not number-text(h.body).ends-with("."){[.]}])
  show quote.where(block:true):set text(size:9.5pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:3.05pt,spacing:6pt)
  set figure(gap:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:true,{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:3.25pt,spacing:0pt,justify:false)
    let cap=if c.numbering==none{[]}else{[#c.supplement #context c.counter.display(c.numbering).]}
    if c.kind==table{align(left,[#cap #emph(c.body)])}
    else{align(center,[#emph(cap) #c.body])}
  })
  set table(align:left+top,inset:(x:4pt,y:0.8pt),stroke:(_,y)=>(left:none,right:none,top:if y==0{0.5pt},bottom:if y==0{0.5pt}))
  show table:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right)
  let title()=if has(meta.title){block(width:100%,below:3pt,sticky:true,align(center,text(size:14pt,weight:"bold",meta.title)))}
  let sect(l,k)=if available(k){
    {show heading.where(level:1):set align(left);heading(level:1,numbering:none,l)}
    set par(first-line-indent:0pt)
    s(k)
    parbreak()
  }
  let authors-block()=if named{
    block(width:100%,above:3pt,below:6pt,align(center,strong(authors.enumerate().map(((i,a))=>[#a.name#super(str(i+1))]).join(", ",last:", & "))))
    for (i,a) in authors.enumerate(){
      block(width:100%,above:4pt,below:0pt,align(center,text(size:8pt,{
        set par(first-line-indent:0pt,leading:2.6pt,spacing:0pt,justify:false)
        super(str(i+1))
        let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
        let vals=(if a.at("corresponding",default:false){[Corresponding author]}else{none},if units.len()>0{units.join(", ")}else{none},a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:"")).filter(has)
        vals.join(", ")
        if has(a.at("present_address",default:"")){[; Present address: #a.present_address]}
        if has(a.at("phone",default:"")){[; Telephone: #a.phone]}
        for (label,k) in (("Department","department"),("Location","location"),("Author note","note")){if has(a.at(k,default:"")){[; #label: #a.at(k)]}}
      })))
    }
    if available("present-address"){sect("Present address details","present-address")}
  }
  let abstract()={
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,above:3pt,below:3pt,[#strong(emph[Keywords])#strong[: ]#meta.keywords_list.join("; ").])}
  }
  let endnote-counter=counter("rals-endnote")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if not query(<rals-endnote>).any(m=>m.value.origin==e.note.location()){e}}
  let endnotes()=context{
    let rows=query(<rals-endnote>).map(m=>m.value)
    if rows.len()>0 or available("notes"){
      {show heading.where(level:1):set align(left);heading(level:1,numbering:none)[Notes]}
      for r in rows{block(width:100%,[#metadata(none)#label("rals-endnote-"+str(r.index))#super(str(r.index))#r.body])}
      if available("notes"){s("notes")}
    }
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(level:1,numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:10pt,leading:3.25pt,entry-spacing:8.25pt,hanging-indent:21.3pt)}
    else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    let body=s("appendix")
    let pieces=if body.has("children"){body.children}else{(body,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      {
        set heading(numbering:none)
        show heading.where(level:1):set align(left)
        let head=if cuts.len()>0{pieces.at(cuts.at(i)).body}else{none}
        heading(level:1,numbering:none,[Appendix #str(i+1)#if has(head) and head!=[Appendix]{[. #head]}])
        if i==0 and cuts.len()>0 and start < cuts.at(i){pieces.slice(start,cuts.at(i)).join()}
        pieces.slice(if cuts.len()>0{cuts.at(i)+1}else{start},stop).join()
      }
    }
  }
  let disclosures()={
    if named{sect("Acknowledgments","acknowledgements");sect("Author note","author-note");sect("Author degrees","author-degree")}
    sect("Information on Informed Consent or any Data Privacy Statements",if named{"privacy-statement"}else{"privacy-statement-blind"})
    sect("Consent to participate",if named{"consent-participate"}else{"consent-blind"})
    sect("Consent for publication",if named{"consent-publication"}else{"consent-publication-blind"})
    sect("Author Contributions",if named{"author-contributions"}else{"author-contributions-blind"})
    sect("Conflict of Interest",if named{"conflicts"}else{"conflicts-blind"})
    sect("Ethics Board Approval Statements",if named{"ethics"}else{"ethics-blind"})
    sect("Funding",if named{"funding"}else{"funding-blind"})
    sect("Data availability",if named{"data-availability"}else{"data-availability-blind"})
    if named{sect("Permissions","permissions");sect("AI use disclosure","ai-declaration")}else{sect("AI use disclosure","anonymous-ai-declaration")}
  }
  if mode=="title"{title();authors-block();abstract();if named and has(g("word_count")){block([Word count: #g("word_count")])}}
  else if mode=="cover"{
    if named{title();authors-block();sect("Cover letter","cover-letter");sect("Authorship form","authorship-form");sect("Conflict of interest form","conflict-form")}
  }
  else if mode=="supplement"{title();sect("Supplementary material","supplement");if available("supplement"){refs()}}
  else{
    title()
    authors-block()
    abstract()
    counter(heading).update(0)
    {
      show footnote:it=>context{
        endnote-counter.step()
        context{let i=endnote-counter.get().first();[#metadata((index:i,body:it.body,origin:it.location()))<rals-endnote>#link(label("rals-endnote-"+str(i)),super(str(i)))]}
      }
      s("body")
      s("tables")
      s("figures")
      sect("Figure legends","figure-legends")
    }
    endnotes()
    disclosures()
    refs()
    appendix()
    if mode=="complete"{
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
      if named{if ("cover-letter","authorship-form","conflict-form").any(available){pagebreak(weak:true);sect("Cover letter","cover-letter");sect("Authorship form","authorship-form");sect("Conflict of interest form","conflict-form")}}
    }else{
      if available("supplement"){block(width:100%,text(size:9pt,style:"italic",[Supplementary material is supplied separately.]))}
      if named and ("authorship-form","conflict-form").any(available){block(width:100%,text(size:9pt,style:"italic",[Authorship and disclosure forms are supplied separately.]))}
    }
  }
}
