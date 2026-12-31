#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults.with(quote-inset:(x:1in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","title","cover","cv","review-copy","supplement")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:(..n)=>{
    let v=n.pos()
    numbering(if v.len()==1{"I."}else if v.len()==2{"A."}else if v.len()==3{"1."}else if v.len()==4{"a."}else{"i."},v.last())
  })
  show heading:set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show quote.where(block:true):set quote(quotes:false)
  show quote.where(block:true):set par(leading:1.8pt,spacing:1.8pt,justify:false)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(gap:15.6pt,clearance:12pt)
  show: oni-figures.with(layout:p=>{
    if p.kind==image or p.kind==table{
      if p.kind==table{p.words;p.captions;v(4pt,weak:true);p.body}
      else{p.body;p.captions}
      if has(p.note){block(width:100%,above:4pt,text(size:10pt,p.note))}
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(center,strong(meta.title)))}
  let sect(l,k)=if available(k){heading(numbering:none,outlined:false,l);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
      if units.len()>0{block(units.join("; "))}
      for (label,k) in (("Department","department"),("Location","location"),("Address","address"),("Telephone","phone"),("Email","email"),("ORCID","orcid"),("Present address","present_address"),("Author note","note")){
        let v=a.at(k,default:"")
        if has(v){block([#label: #v])}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Contact details","contact-details")
  }
  let front()={
    if available("abstract"){heading(numbering:none,outlined:false)[Abstract];block(width:100%,below:15.6pt,emph(s("abstract")))}
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let private()=if named{
    sect("Funding","funding")
    sect("Competing interests","conflicts")
    sect("Author contributions","author-contributions")
    sect("AI use disclosure","ai-disclosure")
    sect("AI use statement","ai-declaration")
  }
  let byline()=if named and (authors.len()>0 or ("biography","author-note","acknowledgements","contact-details").any(available)){
    let bio={
      for a in authors{
        let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
        [#a.name#if units.len()>0{[, #units.join("; ")]}#if a.at("corresponding",default:false){[ (Corresponding author)]}#for key in ("address","location","email","phone","fax","present_address","note"){let v=a.at(key,default:"");if has(v){[, #v]}}. ]
      }
      for k in ("biography","author-note","acknowledgements","contact-details"){if available(k){s(k);parbreak()}}
    }
    block(width:100%,align(center,[#authors.map(a=>a.name).join(", ")#if has(bio){footnote(numbering:n=>"*",bio)}]))
    counter(footnote).update(0)
  }
  let public()={
    sect("Ethics statement",if named{"ethics"}else{"ethics-blind"})
    sect("Data availability",if named{"data-availability"}else{"data-availability-blind"})
    sect("Data access restrictions",if named{"data-restriction"}else{"data-restriction-blind"})
  }
  let appendix()=if available("appendix"){
    set heading(numbering:"A.1.",supplement:[Appendix])
    counter(heading).update(0)
    let material=s("appendix")
    let pieces=if material.has("children"){material.children}else{(material,)}
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      if i==0 and starts.len()>0{pieces.slice(0,starts.first()).join()}
      if starts.len()>0{
        let h=pieces.at(starts.at(i))
        let new=heading(level:1,numbering:_=>[Appendix #letter. ],supplement:[Appendix],h.body)
        let lab=h.at("label",default:none)
        if lab==none{new}else{[#new#lab]}
      }else{heading(level:1,numbering:_=>[Appendix #letter],supplement:[Appendix],[])}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        let body=if starts.len()>0{pieces.slice(starts.at(i)+1,starts.at(i+1,default:pieces.len())).join()}else{material}
        body
      }
    }
  }
  let manual()=if available("bib_manual"){
    [Additional source references.#footnote(s("bib_manual"))]
  }
  let article-body()={
    let body=s("body")
    if has(body){
      let parts=if body.has("children"){body.children}else{(body,)}
      for x in parts{
        if x.func()==heading and x.at("depth",default:1)==1 and lower(number-text(x.body)) in ("introduction","conclusion"){
          let h=heading(level:1,numbering:none,x.body)
          let label=x.at("label",default:none)
          if label==none{h}else{[#h#label]}
          if lower(number-text(x.body))=="introduction"{counter(heading).update(0)}
        }else{x}
      }
    }
  }
  if mode=="title"{title();ident();if named{sect("Author biography","biography");sect("Author note","author-note");sect("Acknowledgments","acknowledgements");private();public()}}
  else if mode=="cover"{if named{title();ident();sect("Cover letter","cover-letter");sect("Response to reviewers","response-to-reviewers")}}
  else if mode=="cv"{if named{title();ident();sect("Curriculum vitae","curriculum-vitae");private()}}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");public();manual()}
  else{
    title()
    byline()
    front()
    if g("show_contents",d:true) and available("body"){outline(title:[Table of Contents],depth:3);parbreak()}
    article-body()
    s("tables")
    s("figures")
    if available("notes"){block(width:100%,[#strong[Additional explanatory material:] #s("notes")])}
    private()
    public()
    if not named{sect("AI use disclosure","ai-disclosure-blind");sect("AI use statement","ai-declaration-blind")}
    if available("appendix"){pagebreak(weak:true);appendix()}
    manual()
    if mode=="review-copy"{
      if named and (authors.len()>0 or available("contact-details")){pagebreak(weak:true);heading(numbering:none)[Author contact details];ident()}
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
      if named and ("cover-letter","response-to-reviewers","curriculum-vitae").any(available){
        pagebreak(weak:true)
        sect("Cover letter","cover-letter")
        sect("Response to reviewers","response-to-reviewers")
        sect("Curriculum vitae","curriculum-vitae")
      }
    }else{
      if available("supplement"){block(width:100%,text(size:10pt,style:"italic",[Supporting material is supplied separately.]))}
      if named and ("cover-letter","curriculum-vitae").any(available){block(width:100%,text(size:10pt,style:"italic",[Cover letter and curriculum vitae are supplied separately.]))}
    }
  }
}
