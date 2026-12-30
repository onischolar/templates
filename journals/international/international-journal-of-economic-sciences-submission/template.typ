#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let part=m("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k)=if named{k}else{k+"-blind"}
  let navy=rgb("#000080")
  let calibri=("Calibri","Carlito")+latin-sans
  set document(title:meta.title,author:if part in ("manuscript","complete","cover","title"){authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:(x:.75in,y:1in),header:context if counter(page).get().first()>1{
    set text(font:calibri,size:8pt)
    set par(first-line-indent:0pt,leading:1.77pt,spacing:0pt)
    block(width:100%,emph[International Journal of Economic Sciences])
    if has(m("publication_details")){align(right,m("publication_details"))}
  },header-ascent:28.8pt,numbering:"1",number-align:bottom+right)
  set text(font:calibri,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:17.85pt,all:true),leading:2.65pt,spacing:2.65pt,justify:true)
  set heading(numbering:(..n)=>if n.pos().len()==1{str(n.pos().first())+"."}else{n.pos().map(str).join(".")})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:2.65pt,spacing:0pt)
  show heading:set block(width:100%,above:14.65pt,below:14.65pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context{
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:2.43pt,spacing:0pt,justify:false)
    block(width:100%,sticky:true,align(center,{
      if c.kind==table{
        if c.numbering!=none{strong([#c.supplement #c.counter.display(c.numbering)]);linebreak()}
        c.body
      }else{
        if c.numbering!=none{strong([#c.supplement #c.counter.display(c.numbering). ])}
        c.body
      }
    }))
  }
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:2.21pt,spacing:0pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:2.21pt,spacing:0pt)
  show figure.where(kind:"algorithm"):set par(spacing:6pt)
  show figure.where(kind:"algorithm"):set block(above:6pt,below:6pt)
  show raw.where(block:true):set block(above:6pt,below:6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.21pt,spacing:0pt)
  let flow(x)=if has(x){x}
  let field(t,k)=if has(s(k)){heading(numbering:none,t);flow(s(k));parbreak()}
  let masthead()={
    set par(first-line-indent:0pt,justify:false)
    block(width:100%,stroke:(bottom:.6pt+navy),inset:(bottom:8pt),align(center,[
      #text(size:14pt,fill:navy)[International Journal of Economic Sciences]
      #linebreak()
      #text(size:8pt,fill:navy)[Journal homepage: www.ijes-journal.org]
      #linebreak()
      #text(size:8pt,fill:navy)[eISSN: 1804-9796]
    ]))
    v(12pt)
  }
  let title()=if has(meta.title){block(width:100%,above:6pt,below:12pt,sticky:true,align(left,text(size:16pt,fill:navy,hyphenate:false,meta.title)))}
  let identity()=if named and authors.len()>0{
    set par(first-line-indent:0pt,justify:false)
    let aff(a)=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
    let units=authors.map(aff).flatten().dedup()
    block(width:100%,below:5pt,authors.map(a=>[
      #a.name#if aff(a).len()>0{super(aff(a).map(u=>str(units.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super[\*]}
    ]).join(", "))
    set text(size:8pt)
    set par(leading:1.77pt)
    for (i,u) in units.enumerate(){block([#super(str(i+1)) #u])}
    for a in authors{
      if a.at("corresponding",default:false) or has(a.at("email",default:"")){block([#a.name#if a.at("corresponding",default:false){[ (\* Corresponding author)]}#if has(a.at("email",default:"")){[: #a.email]}])}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      if has(a.at("present_address",default:"")){block([Present address for #a.name: #a.present_address])}
      if has(a.at("address",default:"")){block(a.address)}
    }
    if has(s("contact-details")){flow(s("contact-details"))}
    if has(s("present-address")){block(above:6pt,[Present address details]);flow(s("present-address"))}
    v(10pt)
  }
  let front()=if has(s("abstract")) or meta.keywords_list.len()>0{
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:1.99pt,spacing:0pt,justify:false)
    let info={
      strong[ARTICLE INFO]
      linebreak()
      for (label,key) in (("Received","received_date"),("Revised","revised_date"),("Accepted","accepted_date"),("Available online","online_date")){
        if has(m(key)){block(text(size:8pt,[#label #m(key)]))}
      }
      if meta.keywords_list.len()>0{block(above:6pt,emph(strong[Keywords:]));meta.keywords_list.join("; ")}
    }
    let abs={
      strong[ABSTRACT]
      parbreak()
      set par(first-line-indent:0pt,justify:true,leading:1.99pt,spacing:0pt)
      flow(s("abstract"))
    }
    block(width:100%,stroke:(top:.55pt,bottom:.55pt),inset:(y:6pt),grid(columns:(.37fr,.63fr),column-gutter:8pt,info,abs))
    v(14.65pt)
  }
  let declarations()={
    let substantive=has(s("body")) or has(s("abstract"))
    if named{
      field("Author Contributions","author-contributions")
      if has(s("funding")){field("Funding","funding")}else if m("funding_status")=="none"{heading(numbering:none)[Funding];[This research received no external funding.];parbreak()}else if substantive{heading(numbering:none)[Funding]}
    }
    if has(s(safe("data-availability"))){field("Data Availability Statement",safe("data-availability"))}else if substantive and named{heading(numbering:none)[Data Availability Statement]}
    if named{
      if has(s("conflicts")){field("Conflicts of Interest","conflicts")}else if m("conflicts_status")=="none"{heading(numbering:none)[Conflicts of Interest];[The authors declare no conflict of interest.];parbreak()}else if substantive{heading(numbering:none)[Conflicts of Interest]}
      if has(s("acknowledgements")){field("Acknowledgement","acknowledgements")}else if m("funding_status")=="none"{heading(numbering:none)[Acknowledgement];[This research was not funded by any grant.];parbreak()}else if substantive{heading(numbering:none)[Acknowledgement]}
      field("Ethics approval","ethics")
      field("Consent to participate","consent-participate")
      field("Consent for publication","consent-publication")
    }else{field("Ethics approval","ethics-blind")}
    field("Declaration of generative AI and AI-assisted technologies",safe("ai-declaration"))
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2.21pt,entry-spacing:0pt,hanging-indent:24.5pt)}
    else{flow(s("bib_manual"))}
  }
  let appendix()=if has(s("appendix")){
    let material=s("appendix")
    let bits=if material.has("children"){material.children}else{(material,)}
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
      {
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:14.65pt,below:14.65pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1,[Appendix])}
        flow(bits.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:bits.len())).join())
      }
    }
  }
  let supplement()={
    title()
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field("Supplementary material","supplement")
    field("Supplementary material","supplementary")
    field("Supplementary captions","supplementary-caption")
  }
  if part=="title"{masthead();title();identity();front()}
  else if part=="cover"{title();if named{identity();field("Cover letter","cover-letter")}}
  else if part=="supplement"{supplement();refs()}
  else{
    masthead();title();identity();front()
    let body=s("body")
    let bits=if not has(body){()}else if body.has("children"){body.children}else{(body,)}
    let merged=()
    let shown=()
    let sections=(("Introduction","introduction"),("Materials and Methods","methods"),("Results","results"),("Discussion","discussion"),("Conclusion","conclusion"))
    for n in bits{
      merged.push(n)
      if n.func()==heading and n.depth==1 and n.body.func()==text{
        let words=lower(n.body.text)
        for (label,key) in sections{
          if (lower(label)==words or (key=="methods" and words in ("method","methods","methodology"))) and key not in shown and has(s(key)){merged.push(parbreak());merged.push(s(key));merged.push(parbreak());shown.push(key)}
        }
      }
    }
    if "introduction" not in shown{field("Introduction","introduction")}
    flow(merged.join())
    for (label,key) in sections.slice(1){if key not in shown{field(label,key)}}
    flow(s("tables"));flow(s("figures"));appendix()
    field("Supplementary materials","supplementary-list")
    if has(s("supplement")) or has(s("supplementary")) or has(s("supplementary-caption")){
      if part=="complete"{pagebreak(weak:true);supplement()}
      else{block([Supplementary material is supplied separately.])}
    }
    declarations();refs()
    if named and has(s("cover-letter")){
      if part=="complete"{pagebreak(weak:true);field("Cover letter","cover-letter")}
      else{block([The cover letter is supplied independently.])}
    }
  }
}
