#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","complete","cover","manuscript","accepted")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header:none,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:7pt,justify:false)
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):h=>emph([#h.body. ])
  show heading.where(level:4):h=>emph([#h.body. ])
  show heading.where(level:5):h=>emph([#h.body. ])
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right)
  let notice(body)=block(width:100%,above:10pt,below:10pt,text(size:10pt,style:"italic",body))
  let title(note:none)=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,[#strong(meta.title)#if note!=none{note}]))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let keys()=if meta.keywords_list.len()>0{block(width:100%,above:12pt,below:12pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  let author-block()=if named{
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      if units.len()>0{block(units.join("; "))}
      for (label,v) in (("Department",a.at("department",default:"")),("Location",a.at("location",default:"")),("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Author note",a.at("note",default:""))){if has(v){block([#label: #v])}}
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
  }
  let declarations()=if named{
    sect("Author note","author-note")
    sect("Author degrees","author-degree")
    sect("Present address details","present-address")
    sect("Author contributions","author-contributions")
    if ("ethics","consent-participate","consent-publication","conflicts","funding","data-availability").any(available){heading(numbering:none)[Statements and Declarations]}
    for (label,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Data availability","data-availability")) {
      if available(k){heading(level:2,numbering:none,label);s(k);parbreak()}
    }
    sect("Permissions","permissions")
    if available("ai-declaration"){sect("AI use disclosure","ai-declaration")}else{sect("AI use disclosure","anonymous-ai-declaration")}
  }
  let titlepage()={
    title()
    author-block()
    if has(g("word_count")){block([Word count: #g("word_count")])}
    declarations()
    if available("funding") or available("acknowledgements"){pagebreak(weak:true);sect("Funding","funding");sect("Acknowledgments","acknowledgements")}
  }
  let abs-keys=("abstract",)
  let abs()={
    if abs-keys.any(available){
      heading(numbering:none)[Abstract]
      set par(first-line-indent:0pt)
      if available("abstract"){s("abstract");parbreak()}

    }
    keys()
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let flow(x)=if has(x){oni-run-in-headings(x,levels:(3,4,5))}
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let remove-text-notes(x)=if has(x){if x.has("children"){x.children.filter(z=>z.func()!=footnote).join()}else if x.func()!=footnote{x}}
  let appendix(export:false)=if available("appendix"){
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
        show figure.where(kind:image):f=>if mode=="accepted"{f}else{
          f
          let descriptions=graphic-alt(f.body).filter(has)
          let alt=if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}
          let ct=if f.caption==none{none}else{f.caption.body}
          block(width:100%,[#strong[Alt text:] #if has(alt) and number-text(alt)!=number-text(ct){alt}else{[A meaningful image description is needed.]}])
        }
        set math.equation(numbering:n=>[(#letter#n)])
        show heading.where(level:1):h=>if not export{
          block(width:100%,above:24pt,below:15.6pt,sticky:true,align(center,strong([Appendix#if cuts.len()>1{[ #letter]}#if has(h.body) and h.body!=[Appendix]{linebreak();h.body}])))
        }
        if cuts.len()==0 and not export{heading(level:1,[Appendix])}
        flow(if export{remove-text-notes(pieces.slice(start,stop).join())}else{pieces.slice(start,stop).join()})
      }
    }
  }
  let info-note()={
    let rows=if named{(("Replication","replication-data"),("Supplementary material","supplement-link"))}else{(("Replication","replication-data-blind"),("Supplementary material","supplement-link-blind"))}
    if rows.any(r=>available(r.at(1))){footnote({for (l,k) in rows{if available(k){[#l: #s(k)];parbreak()}}})}
  }
  let art(x)={
    if mode=="accepted"{
      show figure.where(kind:image):f=>context{
        let p=oni-parts(f)
        let ct=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let ds=graphic-alt(if p==none{f.body}else{p.body}).filter(has)
        let alt=if ds.len()>0{ds.join("; ")}else{f.at("alt",default:none)}
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        block(width:100%,[#strong([Figure #n.]) #ct])
        block(width:100%,[#strong[Alt text:] #if has(alt) and number-text(alt)!=number-text(ct){alt}else{[A meaningful image description is needed.]}])
        notice([Original figure supplied separately.])
        if p!=none{if p.translated!=none{p.translated};if p.note!=none{p.note};if p.footnotes!=none{p.footnotes}}
      }
      show figure.where(kind:table):f=>{
        f
        let alt=f.at("alt",default:none)
        block(width:100%,[#strong[Alt text:] #if has(alt) and number-text(alt)!="Table"{alt}else{[A meaningful table description is needed.]}])
      }
      x
    }else{x}
  }
  if mode=="title"{title();author-block();abs();if named{if has(g("word_count")){block([Word count: #g("word_count")])};declarations();sect("Funding","funding");sect("Acknowledgments","acknowledgements")}}
  else if mode=="cover"{if named{title();sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");if available("supplement"){refs()}}
  else{
    title(note:info-note())
    if named{author-block();if has(g("word_count")){block([Word count: #g("word_count")])}}
    abs()
    art({flow(s("body"));s("tables");s("figures")})
    if named{declarations();sect("Funding","funding");sect("Acknowledgments","acknowledgements")}
    else{sect("AI use disclosure","anonymous-ai-declaration");sect("Ethical considerations","ethics-blind");sect("Data availability","data-availability-blind")}
    sect("Notes","notes")
    refs()
    sect("Figure legends","figure-legends")
    if available("appendix"){pagebreak(weak:true);art(appendix())}
    if mode=="complete"{
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
      if named and available("cover-letter"){pagebreak(weak:true);sect("Cover letter","cover-letter")}
    }else{
      if available("supplement"){notice([Supplementary material is supplied as a separate supporting file.])}
    }
  }
}
